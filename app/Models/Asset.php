<?php

namespace App\Models;

use App\Enums\AssetTypesEnum;
use App\Traits\HasTenant;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * @property int id
 * @property Carbon created_at
 * @property Carbon updated_at
 * @property string asset
 * @property AssetTypesEnum type
 * @property ?string tld
 * @property ?string prev_scan_id
 * @property ?string cur_scan_id
 * @property ?string next_scan_id
 * @property ?string discovery_id
 * @property bool is_monitored
 * @property bool auto_monitor_new_subdomains
 * @property int created_by
 * @property int ynh_trial_id
 */
class Asset extends Model
{
    use HasFactory, HasTenant;

    protected $table = 'am_assets';

    protected $fillable = [
        'asset',
        'type',
        'tld',
        'prev_scan_id',
        'cur_scan_id',
        'next_scan_id',
        'discovery_id',
        'is_monitored',
        'auto_monitor_new_subdomains',
        'created_by',
        'ynh_trial_id',
    ];

    protected $casts = [
        'type' => AssetTypesEnum::class,
        'is_monitored' => 'boolean',
        'auto_monitor_new_subdomains' => 'boolean',
        'ynh_trial_id' => 'integer',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    /** @var array $appends */
    protected $appends = ['ip_addresses', 'has_agent', 'is_protected_by_cloudflare', 'is_ip_address_missing'];

    public function trial(): BelongsTo
    {
        return $this->belongsTo(Trial::class, 'ynh_trial_id', 'id');
    }

    public function isRange(): bool
    {
        return $this->type === AssetTypesEnum::RANGE;
    }

    public function tld(): ?string
    {
        if ($this->isDns()) {
            if ($this->getRawOriginal('tld')) {
                return $this->tld;
            }

            // Url need to start with protocol
            if (substr($this->asset, 0, 7) === "http://" || substr($this->asset, 0, 8) === "https://") {
                $UrlElements = explode(".", parse_url($this->asset, PHP_URL_HOST));
            } else {
                $UrlElements = explode(".", parse_url('http://' . $this->asset, PHP_URL_HOST));
            }

            $lastElement = end($UrlElements);
            $prevElement = prev($UrlElements);

            if (count($UrlElements) >= 2) {
                $this->tld = mb_strtolower($prevElement . '.' . $lastElement);
                $this->save();
                return $this->tld;
            }
        }
        return null;
    }

    public function isDns(): bool
    {
        return $this->type === AssetTypesEnum::DNS;
    }

    public function tags(): HasMany
    {
        return $this->hasMany(AssetTag::class, 'asset_id', 'id');
    }

    public function ports(): Builder
    {
        return Port::select('am_ports.*')
            ->join('am_scans', 'am_scans.id', '=', 'am_ports.scan_id')
            ->join('am_assets', 'am_assets.cur_scan_id', '=', 'am_scans.ports_scan_id')
            ->where('am_assets.id', $this->id);
    }

    public function alerts(): Builder
    {
        return Alert::forAssets(collect([$this]));
    }

    public function alertsWithCriticalityHigh(): Builder
    {
        return $this->alerts()->whereIn('level', ['Critical', 'High']);
    }

    public function alertsWithCriticalityMedium(): Builder
    {
        return $this->alerts()->where('level', 'Medium');
    }

    public function alertsWithCriticalityLow(): Builder
    {
        return $this->alerts()->where('level', 'Low');
    }

    public function alertsWithCriticalityUnverified(): Builder
    {
        return $this->alerts()->where('level', 'High (unverified)');
    }

    /**
     * This method name is misleading because it does not tells you if all running scans on this asset completed.
     * It tells you what are the Scan objects for the last successful scan of this asset.
     *
     * @return Collection a list of scans
     * @deprecated
     */
    public function scanCompleted(): Collection
    {
        return Scan::where('asset_id', $this->id)
            ->where('ports_scan_id', $this->cur_scan_id)
            ->get();
    }

    public function scanInProgress(): Collection
    {
        return Scan::where('asset_id', $this->id)
            ->where('ports_scan_id', $this->next_scan_id)
            ->get();
    }

    public function isProtectedByCloudflare(): bool
    {
        return DB::table('am_ports')
            ->join('am_ports_tags', 'am_ports.id', '=', 'am_ports_tags.port_id')
            ->join('am_scans', 'am_scans.id', '=', 'am_ports.scan_id')
            ->where('am_scans.asset_id', $this->id)
            ->where('am_ports_tags.tag', 'like', '%cloudflare%')
            ->exists();
    }

    public function isIpAddressMissing(): bool
    {
        return empty($this->ip_addresses);
    }

    public function hasAgent(): bool
    {
        return $this->has_agent;
    }

    public function getHasAgentAttribute(): bool
    {
        if (array_key_exists('has_agent', $this->attributes)) {
            return (bool)$this->attributes['has_agent'];
        }
        $ips = $this->ip_addresses;
        return !empty($ips) && YnhServer::whereIn('ip_address', $ips)->exists();
    }

    public function isIp(): bool
    {
        return $this->type === AssetTypesEnum::IP;
    }

    public function getIsProtectedByCloudflareAttribute(): bool
    {
        if (array_key_exists('is_protected_by_cloudflare', $this->attributes)) {
            return (bool)$this->attributes['is_protected_by_cloudflare'];
        }
        return $this->isProtectedByCloudflare();
    }

    public function getIsIpAddressMissingAttribute(): bool
    {
        if (array_key_exists('is_ip_address_missing', $this->attributes)) {
            return (bool)$this->attributes['is_ip_address_missing'];
        }
        return empty($this->ip_addresses);
    }

    public function getIpAddressesAttribute(): array
    {
        if ($this->relationLoaded('ip_addresses')) {
            return $this->getRelation('ip_addresses');
        }
        if ($this->isIp()) {
            return [$this->asset];
        }
        if ($this->isDns()) {

            $scanIp = DB::table('am_ports')
                ->join('am_scans', 'am_scans.id', '=', 'am_ports.scan_id')
                ->where('am_scans.asset_id', $this->id)
                ->whereNotNull('am_scans.ports_scan_ends_at')
                ->orderByDesc('am_scans.ports_scan_ends_at')
                ->value('am_ports.ip');

            if ($scanIp) {
                return [$scanIp];
            }
        }
        return [];
    }
}
