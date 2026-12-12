<?php

namespace App\Http\Controllers\Iframes;

use App\Http\Controllers\Controller;
use App\Http\Procedures\AssetsProcedure;
use App\Http\Procedures\EventsProcedure;
use App\Http\Procedures\HoneypotsProcedure;
use App\Http\Procedures\VulnerabilitiesProcedure;
use App\Http\Requests\JsonRpcRequest;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\Honeypot;
use App\Models\Leak;
use App\Models\YnhServer;
use Wave\Page;
use Illuminate\Http\Request;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function __invoke(Request $request): View
    {
        $hasAssets = Asset::query()->exists();
        $hasServers = YnhServer::query()->exists();

        // First visit: nothing monitored yet, guide the user instead of showing empty metrics.
        if (!$hasAssets && !$hasServers) {
            return view('theme::pages.dashboard', [
                'onboarding' => true,
            ]);
        }

        $procedure = new AssetsProcedure();

        $counts = $procedure->counts(JsonRpcRequest::createFrom($request));
        $nbMonitored = $counts['monitored'];
        $nbMonitorable = $counts['monitorable'];

        $procedure = new EventsProcedure();

        $counts = $procedure->counts(JsonRpcRequest::createFrom($request));
        $nbIocsHigh = $counts['high'];
        $nbIocsMedium = $counts['medium'];
        $nbIocsLow = $counts['low'];

        $req = JsonRpcRequest::createFrom($request);
        $req->merge(['min_score' => 25]);
        $iocs = $procedure->list($req)['events'];
        $investigate = $iocs->sortBy([
            ['score', 'desc'],
            ['calendar_time', 'desc'],
        ])->values()->take(5);

        $procedure = new VulnerabilitiesProcedure();

        $counts = $procedure->counts(JsonRpcRequest::createFrom($request));
        $nbVulnsHigh = $counts['high'];
        $nbVulnsMedium = $counts['medium'];
        $nbVulnsLow = $counts['low'];

        $req = JsonRpcRequest::createFrom($request);
        $req->merge(['level' => 'high']);
        $alerts = $procedure->list($req)['high'];

        if ($alerts->count() < 5) {
            $req->merge(['level' => 'medium']);
            $alerts = $alerts->concat($procedure->list($req)['medium']);
        }
        if ($alerts->count() < 5) {
            $req->merge(['level' => 'low']);
            $alerts = $alerts->concat($procedure->list($req)['low']);
        }

        $leaks = Leak::orderByDesc('leak_date')
            ->limit(10)
            ->get();

        $reports = Page::where('author_id', $request->user()?->id)
            ->orderByDesc('created_at')
            ->get()
            ->unique('title')
            ->values();

        $todo = $alerts->sortBy(function (Alert $alert) {
            if ($alert->isCritical()) {
                return 0;
            }
            if ($alert->isHigh()) {
                return 1;
            }
            if ($alert->isMedium()) {
                return 2;
            }
            if ($alert->isLow()) {
                return 3;
            }
            return 4;
        })
            ->values()
            ->take(5);

        $allHoneypots = Honeypot::all();
        $honeypotIds = $allHoneypots->pluck('id');
        $cywiseIpAddresses = config('towerify.adversarymeter.ip_addresses');
        $cutOffTime = \Carbon\Carbon::now()->startOfDay()->subMonth();

        $allCounts = HoneypotEvent::select(
            'honeypot_id',
            DB::raw("DATE_FORMAT(timestamp, '%Y-%m-%d') AS date"),
            DB::raw("SUM(CASE WHEN human = 1 OR targeted = 1 THEN 1 ELSE 0 END) AS human_or_targeted"),
            DB::raw("SUM(CASE WHEN human = 0 AND targeted = 0 THEN 1 ELSE 0 END) AS not_human_or_targeted")
        )
            ->whereIn('honeypot_id', $honeypotIds)
            ->where('timestamp', '>=', $cutOffTime)
            ->whereNotIn('am_honeypots_events.ip', $cywiseIpAddresses)
            ->groupBy('honeypot_id', 'date')
            ->orderBy('date', 'desc')
            ->get()
            ->groupBy('honeypot_id');

        $honeypots = $allHoneypots
            ->map(function (Honeypot $honeypot) use ($allCounts) {
                $counts = ($allCounts->get($honeypot->id) ?? collect())
                    ->take(10)
                    ->sortBy('date')
                    ->values()
                    ->toArray();

                $max = collect($counts)->max(fn($count) => $count['human_or_targeted'] + $count['not_human_or_targeted']);
                $sum = collect($counts)->sum(fn($count) => $count['human_or_targeted'] + $count['not_human_or_targeted']);
                return [
                    'name' => $honeypot->dns,
                    'type' => $honeypot->cloud_sensor,
                    'counts' => $counts,
                    'max' => $max,
                    'sum' => $sum,
                ];
            })
            ->sortBy(fn(array $honeypot) => [-$honeypot['sum'], $honeypot['name']])
            ->values()
            ->take(3)
            ->toArray();

        $topHoneypotIds = collect($honeypots)->map(function ($h) use ($allHoneypots) {
            return $allHoneypots->firstWhere('dns', $h['name'])?->id;
        })->filter()->values();

        $allEvents = HoneypotEvent::select(
            'am_honeypots_events.*',
            DB::raw("CASE WHEN am_attackers.name IS NULL THEN '-' ELSE am_attackers.name END AS internal_name"),
            DB::raw("CASE WHEN am_attackers.id IS NULL THEN '-' ELSE am_attackers.id END AS attacker_id"),
        )
            ->whereIn('honeypot_id', $topHoneypotIds)
            ->whereNotIn('ip', $cywiseIpAddresses)
            ->leftJoin('am_attackers', 'am_attackers.id', '=', 'am_honeypots_events.attacker_id')
            ->orderBy('timestamp', 'desc')
            ->get()
            ->groupBy('honeypot_id');

        $mostRecentHoneypotEvents = collect($honeypots)
            ->map(function (array $h) use ($allHoneypots, $allEvents) {
                $honeypot = $allHoneypots->firstWhere('dns', $h['name']);
                $events = ($allEvents->get($honeypot->id) ?? collect())
                    ->take(5)
                    ->map(function (HoneypotEvent $event) {
                        return [
                            'timestamp' => $event->timestamp->utc()->format('Y-m-d H:i:s') . ' UTC',
                            'event_type' => $event->event,
                            'event_details' => $event->details,
                            'attacker_ip' => $event->ip,
                            'attacker_name' => $event->internal_name,
                            'attacker_id' => $event->attacker_id,
                        ];
                    })
                    ->toArray();

                return [
                    'name' => $h['name'],
                    'events' => $events,
                ];
            })
            ->toArray();

        return view('theme::pages.dashboard', [
            'onboarding' => false,
            'has_servers' => $hasServers,
            'nb_monitored' => $nbMonitored,
            'nb_monitorable' => $nbMonitorable,
            'nb_vulns_high' => $nbVulnsHigh,
            'nb_vulns_medium' => $nbVulnsMedium,
            'nb_vulns_low' => $nbVulnsLow,
            'nb_iocs_high' => $nbIocsHigh,
            'nb_iocs_medium' => $nbIocsMedium,
            'nb_iocs_low' => $nbIocsLow,
            'todo' => $todo,
            'investigate' => $investigate,
            'reports' => $reports,
            'leaks' => $leaks,
            'honeypots' => $honeypots,
            'most_recent_honeypot_events' => $mostRecentHoneypotEvents,
        ]);
    }
}
