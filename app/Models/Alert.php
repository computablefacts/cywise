<?php

namespace App\Models;

use App\Traits\HasTranslatableAttributes;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * @property int id
 * @property Carbon created_at
 * @property Carbon updated_at
 * @property int port_id
 * @property ?string uid
 * @property string type
 * @property ?string level
 * @property ?string title
 * @property ?string vulnerability
 * @property ?string ai_remediation
 * @property ?string remediation
 * @property bool false_positive
 * @property ?string cve_id
 * @property ?string cve_cvss
 * @property ?string cve_vendor
 * @property ?string cve_product
 */
class Alert extends Model
{
    use HasFactory, HasTranslatableAttributes;

    protected $table = 'am_alerts';

    protected $fillable = [
        'port_id',
        'type',
        'vulnerability',
        'remediation',
        'ai_remediation',
        'false_positive',
        'level',
        'uid',
        'cve_id',
        'cve_cvss',
        'cve_vendor',
        'cve_product',
        'title',
        'flarum_slug',
    ];

    protected $casts = [
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'false_positive' => 'boolean',
    ];

    protected $hidden = [
        'ai_remediation'
    ];

    public static function forAssets(?Collection $assets = null): Builder
    {
        static $cachedHiddenAlerts = null;
        if ($cachedHiddenAlerts === null) {
            $cachedHiddenAlerts = HiddenAlert::whereNotNull('uid')
                ->orWhereNotNull('type')
                ->orWhereNotNull('title')
                ->get();
        }
        $hiddenAlerts = $cachedHiddenAlerts;
        $hiddenUids = $hiddenAlerts
            ->filter(fn(HiddenAlert $marker) => !empty($marker->uid))
            ->map(fn(HiddenAlert $marker) => $marker->uid);
        $hiddenTypes = $hiddenAlerts
            ->filter(fn(HiddenAlert $marker) => !empty($marker->type))
            ->map(fn(HiddenAlert $marker) => $marker->type);
        $hiddenTitles = $hiddenAlerts
            ->filter(fn(HiddenAlert $marker) => !empty($marker->title))
            ->map(fn(HiddenAlert $marker) => addslashes($marker->title));

        $ifUids = $hiddenUids->isEmpty() ? 'false' : "am_alerts.uid IN ('{$hiddenUids->join("','")}')";
        $ifTypes = $hiddenTypes->isEmpty() ? 'false' : "am_alerts.type IN ('{$hiddenTypes->join("','")}')";
        $ifTitles = $hiddenTitles->isEmpty() ? 'false' : "am_alerts.title IN ('{$hiddenTitles->join("','")}')";
        $case = "CASE WHEN {$ifUids} OR {$ifTypes} OR {$ifTitles} THEN true ELSE false END AS is_hidden";
        $assetIds = $assets ? $assets->pluck('id')->toArray() : [];
        $base = Alert::select('am_alerts.*', 'am_assets.id as asset_id', DB::raw($case))
            ->join('am_ports', 'am_ports.id', '=', 'am_alerts.port_id')
            ->join('am_scans', 'am_scans.id', '=', 'am_ports.scan_id')
            ->join('am_assets', 'am_assets.cur_scan_id', '=', 'am_scans.ports_scan_id')
            ->when(!empty($assetIds), fn($query) => $query->whereIn('am_assets.id', $assetIds))
            ->where('am_alerts.false_positive', false);

        // Dedup alerts to keep only one alert per UID (or ID if UID is null) per Asset
        $withRowNum = (clone $base)->select([
            'am_alerts.*',
            'am_assets.id as asset_id',
            DB::raw($case),
            DB::raw("ROW_NUMBER() OVER (PARTITION BY am_assets.id, COALESCE(am_alerts.uid, CAST(am_alerts.id AS CHAR)) ORDER BY am_alerts.updated_at DESC, am_alerts.id DESC) AS rn"),
        ]);

        return Alert::query()
            ->fromSub($withRowNum, 'alerts_dedup')
            ->select('alerts_dedup.*')
            ->where('rn', 1);
    }

    public function asset(): Asset
    {
        return Asset::select('am_assets.*')
            ->join('am_scans', 'am_scans.asset_id', '=', 'am_assets.id')
            ->join('am_ports', 'am_ports.scan_id', '=', 'am_scans.id')
            ->join('am_alerts', 'am_alerts.port_id', '=', 'am_ports.id')
            ->where('am_alerts.id', $this->id)
            ->first();
    }

    public function port(): BelongsTo
    {
        return $this->belongsTo(Port::class);
    }

    public function events(?int $attackerId = null): Builder
    {
        /** @var array $ips */
        $ips = config('towerify.adversarymeter.ip_addresses');
        $cveId = Str::trim(Str::upper($this->cve_id));
        $events = HoneypotEvent::query()
            ->join('am_honeypots', 'am_honeypots.id', '=', 'am_honeypots_events.honeypot_id')
            ->where('am_honeypots_events.event', 'cve_tested')
            ->whereLike('am_honeypots_events.details', 'CVE-%')
            ->whereNotIn('am_honeypots_events.ip', $ips)
            ->whereRaw("TRIM(UPPER(am_honeypots_events.details)) = '{$cveId}'");
        if ($attackerId) {
            $events->where('am_honeypots_events.attacker_id', $attackerId);
        }
        return $events;
    }

    public function isCritical(): bool
    {
        return !$this->false_positive && $this->level === 'Critical';
    }

    public function isHigh(): bool
    {
        return !$this->false_positive && ($this->isCritical() || $this->level === 'High');
    }

    public function isMedium(): bool
    {
        return !$this->false_positive && $this->level === 'Medium';
    }

    public function isLow(): bool
    {
        return !$this->false_positive && $this->level === 'Low';
    }

    public function isUnverified(): bool
    {
        return !$this->false_positive && $this->level === 'High (unverified)';
    }

    /**
     * Get the remediation text before the bash script section.
     * @deprecated Fix code in `EndVulnsScanListener.php`
     */
    public function remediationText(): string
    {
        $content = $this->ai_remediation ?? '';
        $marker = '/Script de remédiation \(BASH\)/iu';

        if (preg_match($marker, $content)) {
            $content = trim(preg_split($marker, $content)[0]);
        }
        if (Str::contains($content, '#')) {
            $parts = explode('#', $content, 2);
            $content = '#' . $parts[1];
        }
        return Str::trim($content);
    }

    /**
     * Extract the bash script from the remediation content.
     * @deprecated Fix code in `EndVulnsScanListener.php`
     */
    public function remediationScript(): ?string
    {
        $content = $this->ai_remediation ?? '';
        $marker = '/Script de remédiation \(BASH\)/iu';

        if (!preg_match($marker, $content)) {
            return null;
        }

        $afterMarker = preg_split($marker, $content)[1];

        if (preg_match('/```bash\n(.*?)\n```/s', $afterMarker, $matches)) {
            return $matches[1];
        }
        if (preg_match('/```\n(.*?)\n```/s', $afterMarker, $matches)) {
            return $matches[1];
        }
        return null;
    }
}
