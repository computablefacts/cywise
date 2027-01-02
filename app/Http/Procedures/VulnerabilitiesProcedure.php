<?php

namespace App\Http\Procedures;

use App\Http\Requests\JsonRpcRequest;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\HiddenAlert;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Sajya\Server\Procedure;

class VulnerabilitiesProcedure extends Procedure
{
    public static string $name = 'vulnerabilities';

    #[RpcMethod(
        description: "Compute the number of high, medium and low vulnerabilities for a given user.",
        params: [],
        result: [
            "high" => "The number of vulnerabilities with criticality high.",
            "medium" => "The number of vulnerabilities with criticality medium.",
            "low" => "The number of vulnerabilities with criticality low.",
        ],
    )]
    public function counts(JsonRpcRequest $request): array
    {
        $hiddenAlerts = HiddenAlert::whereNotNull('uid')
            ->orWhereNotNull('type')
            ->orWhereNotNull('title')
            ->get();

        $hiddenUids = $hiddenAlerts->filter(fn(HiddenAlert $marker) => !empty($marker->uid))->map(fn(HiddenAlert $marker) => $marker->uid);
        $hiddenTypes = $hiddenAlerts->filter(fn(HiddenAlert $marker) => !empty($marker->type))->map(fn(HiddenAlert $marker) => $marker->type);
        $hiddenTitles = $hiddenAlerts->filter(fn(HiddenAlert $marker) => !empty($marker->title))->map(fn(HiddenAlert $marker) => addslashes($marker->title));

        $ifUids = $hiddenUids->isEmpty() ? 'false' : "am_alerts.uid IN ('{$hiddenUids->join("','")}')";
        $ifTypes = $hiddenTypes->isEmpty() ? 'false' : "am_alerts.type IN ('{$hiddenTypes->join("','")}')";
        $ifTitles = $hiddenTitles->isEmpty() ? 'false' : "am_alerts.title IN ('{$hiddenTitles->join("','")}')";
        $case = "CASE WHEN {$ifUids} OR {$ifTypes} OR {$ifTitles} THEN true ELSE false END AS is_hidden";

        $base = Alert::select('am_alerts.*', DB::raw($case))
            ->join('am_ports', 'am_ports.id', '=', 'am_alerts.port_id')
            ->join('am_scans', 'am_scans.id', '=', 'am_ports.scan_id')
            ->join('am_assets', 'am_assets.cur_scan_id', '=', 'am_scans.ports_scan_id')
            ->where('am_assets.is_monitored', true)
            ->where('am_alerts.false_positive', false);

        $withRowNum = Alert::query()
            ->fromSub($base, 'base_alerts')
            ->select([
                'base_alerts.*',
                DB::raw("ROW_NUMBER() OVER (PARTITION BY COALESCE(base_alerts.uid, CAST(base_alerts.id AS CHAR))) AS rn"),
            ]);

        $deduped = Alert::query()
            ->fromSub($withRowNum, 'alerts_dedup')
            ->where('rn', 1)
            ->where('is_hidden', false);

        $counts = Alert::query()
            ->fromSub($deduped, 'final_alerts')
            ->select('level', DB::raw('count(*) as aggregate'))
            ->groupBy('level')
            ->get()
            ->pluck('aggregate', 'level');

        return [
            'high' => ($counts['Critical'] ?? 0) + ($counts['High'] ?? 0),
            'medium' => $counts['Medium'] ?? 0,
            'low' => $counts['Low'] ?? 0,
        ];
    }

    #[RpcMethod(
        description: "List the user's vulnerabilities.",
        params: [
            "asset_id" => "An optional asset id.",
            "asset" => "An optional asset as a domain or an IP address. (string|nullable|min:1|max:191)",
            "level" => "An optional criticality level such as high, medium or low. (string|nullable|min:3|max:6|in:high,medium,low)",
            "tags" => "An optional list of assets tags to match.",
            "port_tags" => "An optional list of ports tags to match.",
        ],
        result: [
            "high" => "A list of vulnerabilities with critical severity.",
            "medium" => "A list of vulnerabilities with medium severity.",
            "low" => "A list of vulnerabilities with low severity.",
        ],
        ai_examples: [
            "if the request is 'quelles sont mes vulnérabilités ?', the input should be '{}'",
            "if the request is 'quelles sont mes vulnérabilités critiques ?', the input should be '{\"level\":\"high\"}'",
            "if the request is 'quelles sont les vulnérabilités de example.com ?', the input should be '{\"tld\":\"example.com\"}'",
            "if the request is 'quelles sont les vulnérabilités de www.example.com ?', the input should be '{\"asset\":\"www.example.com\"}'",
            "if the request is 'quelles sont les vulnérabilités de criticité basse de blog.example.com ?', the input should be '{\"asset\":\"blog.example.com\",\"level\":\"low\"}'",
            "if the request is 'quelles sont les vulnérabilités de criticité moyenne du serveur 192.168.1.1 ?', the input should be '{\"asset\":\"192.168.1.1\",\"level\":\"medium\"}'",
        ],
        ai_result: "
@foreach(\$result as \$key => \$value)
@if(empty(\$value))
There are no vulnerabilities of {{ \$key }} severity.
@else
@php
\$alerts = collect(\$value ?? [])->map(fn(array \$event) => (new \App\Models\Alert())->forceFill(\$event));
@endphp
# Vulnerabilities of {{ \$key }} severity
@foreach(\$alerts as \$alert)
@php
if (empty(\$alert->cve_id)) {
   \$cve = '';
} else {
   \$cve = '**Note.** Cette vulnérabilité a pour identifiant [' . \$alert->cve_id . '](https://nvd.nist.gov/vuln/detail/' . \$alert->cve_id . ').';
}
\$vulnerability = \$alert->translated('vulnerability');
\$remediation = \$alert->translated('remediation');
@endphp
## {{ \$alert->title }}

**Actif concerné.** L'actif concerné est {{ \$alert->asset()?->asset }} pointant vers le serveur {{ \$alert->port?->ip }}. Le port {{ \$alert->port?->port }} de ce serveur est ouvert et expose un service {{ \$alert->port?->service }} ({{ \$alert->port?->product }}).

**Description détaillée.** {{ \$vulnerability }}

**Remédiation.** {{ \$remediation }}

{{ \$cve }}

@endforeach
@endif
@endforeach
        ",
    )]
    public function list(JsonRpcRequest $request): array
    {
        $params = $request->validate([
            'asset_id' => 'integer|nullable|prohibited_if:asset,true|exists:am_assets,id',
            'asset' => 'string|nullable|prohibited_if:asset_id,true|min:1|max:191',
            'level' => 'string|nullable|min:3|max:6|in:high,medium,low',
            'tags' => 'array|nullable|min:1|max:10',
            'tags.*' => 'string',
            'port_tags' => 'array|nullable|min:1|max:10',
            'port_tags.*' => 'string',
        ]);

        $asset = $params['asset'] ?? null;
        $assetId = $params['asset_id'] ?? null;
        $tags = $params['tags'] ?? null;
        $portTags = $params['port_tags'] ?? null;
        $assets = Asset::query()
            ->where('is_monitored', true)
            ->when($assetId, fn($query, $assetId) => $query->where('id', $assetId))
            ->when($asset, fn($q, $asset) => $q->where(fn($q) => $q->whereLike('am_assets.tld', '%' . Str::lower($asset) . '%')->orWhereLike('am_assets.asset', '%' . Str::lower($asset) . '%')))
            ->when($tags && count($tags) > 0, function ($q) use ($tags): void {
                $q->whereHas('tags', function ($sub) use ($tags): void {
                    $sub->whereIn('tag', $tags);
                });
            })
            ->get();

        $query = Alert::forAssets($assets);

        if (($params['level'] ?? '') === 'high') {
            $query->whereIn('level', ['Critical', 'High']);
        } else if (($params['level'] ?? '') === 'medium') {
            $query->where('level', 'Medium');
        } else if (($params['level'] ?? '') === 'low') {
            $query->where('level', 'Low');
        }

        if ($portTags) {
            $query->join('am_ports_tags', 'am_ports_tags.port_id', '=', 'alerts_dedup.port_id')
                ->whereIn('am_ports_tags.tag', $portTags);
        }

        $alerts = $query->distinct()
            ->with(['port', 'port.tags'])
            ->get()
            ->filter(fn(Alert $alert) => empty($alert->is_hidden));

        // Map alerts to include asset string for timeline (AbstractTimelineController expect this)
        $assetsById = $assets->keyBy('id');
        $alerts->each(function (Alert $alert) use ($assetsById): void {
            $asset = $assetsById->get($alert->asset_id);
            if ($asset) {
                $alert->asset = $asset->asset;
            }
        });

        $high = $alerts->filter(fn(Alert $alert) => $alert->isHigh());
        $medium = $alerts->filter(fn(Alert $alert) => $alert->isMedium());
        $low = $alerts->filter(fn(Alert $alert) => $alert->isLow());

        return [
            'high' => $high->values(),
            'medium' => $medium->values(),
            'low' => $low->values(),
        ];
    }

    #[RpcMethod(
        description: "Hide/Show one or more vulnerabilities.",
        params: [
            'uid' => 'The vulnerability unique identifier (optional).',
            'type' => 'The vulnerability type (optional).',
            'title' => 'The vulnerability title (optional).',
        ],
        result: [
            "msg" => "A success message.",
        ]
    )]
    public function toggleVisibility(JsonRpcRequest $request): array
    {
        $params = $request->validate([
            'uid' => 'nullable|string',
            'type' => 'nullable|string',
            'title' => 'nullable|string',
        ]);

        $uid = trim($params['uid'] ?? '');
        $type = trim($params['type'] ?? '');
        $title = trim($params['title'] ?? '');

        if (empty($uid) && empty($type) && empty($title)) {
            throw new \Exception('At least one of uid, type or title must be present.');
        }

        $query = HiddenAlert::query();

        if (!empty($uid)) {
            $query->where('uid', $uid);
        } else if (!empty($type)) {
            $query->where('type', $type);
        } else if (!empty($title)) {
            $query->where('title', $title);
        }

        /** @var HiddenAlert $marker */
        $marker = $query->first();

        if ($marker) {
            $marker->delete();
            $isVisible = true;
        } else {
            $marker = HiddenAlert::create([
                'uid' => $uid,
                'type' => $type,
                'title' => $title,
            ]);
            $isVisible = false;
        }
        return [
            "msg" => $isVisible ?
                "Your alerts will be visible from now on!" :
                "Your alerts will be hidden from now on!",
        ];
    }

    #[RpcMethod(
        description: "Flag a given vulnerability as resolved and trigger a new scan.",
        params: [
            'vulnerability_id' => 'The vulnerability id.',
        ],
        result: [
            "msg" => "A success message.",
        ]
    )]
    public function markAsResolved(JsonRpcRequest $request): array
    {
        $params = $request->validate([
            'vulnerability_id' => 'required|integer|exists:am_alerts,id',
        ]);

        /** @var Alert $alert */
        $alert = Alert::find($params['vulnerability_id']);
        $request = $request->replace(['asset_id' => $alert->asset()->id]);
        (new AssetsProcedure())->restartScan($request);

        return [
            'msg' => "The vulnerability has been marked as resolved and will be re-scanned soon.",
        ];
    }
}