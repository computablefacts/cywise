<?php

namespace App\Traits;

use App\Models\AssetTag;
use App\Models\AssetTagHash;
use App\Models\Tenant;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Auth;

/**
 * This trait scopes a query using the `created_by` field of the model it is added to.
 *
 * @property ?int $created_by
 */
trait HasTenant
{
    protected static function booted()
    {
        parent::booted();
        static::addGlobalScope('tenant_scope', function (Builder $builder) {

            $user = Auth::user();
            static $cachedTenantId = -1;
            static $cachedCustomerId = -1;
            static $cachedEmail = null;

            if ($cachedTenantId === -1) {
                $cachedTenantId = $user?->tenant_id;
                $cachedCustomerId = $user?->customer_id;
                $cachedEmail = $user?->email;
            }

            $tenantId = $cachedTenantId;

            if ($tenantId) {

                $customerId = $cachedCustomerId;

                if ($customerId) {
                    $users = User::select('id')->where('tenant_id', $tenantId)->where('customer_id', $customerId);
                } else {
                    $users = User::select('id')->where('tenant_id', $tenantId);
                }

                // dump('---- $users->get()->toArray() ----');
                // dump(User::select(['id', 'email'])->where('tenant_id', $tenantId)->get()->toArray());

                if ($builder->getModel()->getTable() === 'am_assets') {
                    // Get all hashes (= shares) for current user
                    $hashes = AssetTagHash::withoutGlobalScope('tenant_scope')->where('hash', '=', $cachedEmail)->get();

                    if ($hashes->isNotEmpty()) {
                        // Pre-fetch all sharing users and their tenant IDs to avoid N+1 queries
                        $sharingUserIds = $hashes->pluck('created_by')->unique();
                        $sharingTenants = User::whereIn('id', $sharingUserIds)
                            ->select('id', 'tenant_id')
                            ->get()
                            ->groupBy('tenant_id');

                        $tags = collect();
                        foreach ($sharingTenants as $tenantId => $sharingUsers) {
                            $hashesForTenant = $hashes->whereIn('created_by', $sharingUsers->pluck('id'));
                            $tagNames = $hashesForTenant->pluck('tag')->unique();

                            $sharingTenantUsers = User::select('id')->where('tenant_id', $tenantId);

                            $tags = $tags->concat(
                                AssetTag::withoutGlobalScope('tenant_scope')
                                    ->whereIn('tag', $tagNames)
                                    ->whereIn('created_by', $sharingTenantUsers)
                                    ->get()
                            );
                        }
                    } else {
                        $tags = collect();
                    }
                    // dump('---- $tags->toArray() ----');
                    // dump($tags->toArray());

                    // Get all asset_ids from tags without duplicates
                    $assetIds = $tags->pluck('asset_id')->unique()->values();

                    if ($assetIds->isNotEmpty()) {
                        // dump('---- $assetIds ----');
                        // dump($assetIds);
                        $builder->whereIn("{$builder->getModel()->getTable()}.created_by", $users)
                            ->orWhereNull("{$builder->getModel()->getTable()}.created_by")
                            ->orWhereIn("{$builder->getModel()->getTable()}.id", $assetIds);
                    } else {
                        $builder->whereIn("{$builder->getModel()->getTable()}.created_by", $users)
                            ->orWhereNull("{$builder->getModel()->getTable()}.created_by");
                    }
                } else {
                    $builder->whereIn("{$builder->getModel()->getTable()}.created_by", $users)
                        ->orWhereNull("{$builder->getModel()->getTable()}.created_by");
                }
            }
        });
    }

    public function createdBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by', 'id');
    }

    public function tenant(): ?Tenant
    {
        return $this->createdBy?->tenant();
    }
}
