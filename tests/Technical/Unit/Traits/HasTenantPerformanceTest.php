<?php

namespace Tests\Technical\Unit\Traits;

use App\Models\Asset;
use App\Models\AssetTag;
use App\Models\AssetTagHash;
use App\Models\User;
use Illuminate\Support\Facades\DB;

// Use Pest syntax as the helpers seem to expect it
uses(\Tests\Technical\Support\TestCaseWithDb::class);

test('it does not perform n plus 1 queries for shares', function (): void {
    // 1. Create a user to share with
    asTenant2User();
    $targetUser = tenant2User();

    // 2. Create multiple shares from Tenant 1
    asTenant1User();
    $sharingUser = tenant1User();

    $numShares = 20;
    for ($i = 0; $i < $numShares; $i++) {
        $asset = Asset::factory()->create(['created_by' => $sharingUser->id]);
        $tag = "shared-tag-$i";
        AssetTag::factory()->create([
            'asset_id' => $asset->id,
            'tag' => $tag,
            'created_by' => $sharingUser->id
        ]);
        AssetTagHash::factory()->create([
            'hash' => $targetUser->email,
            'tag' => $tag,
            'created_by' => $sharingUser->id
        ]);
    }

    // 3. Switch to target user
    asTenant2User();

    // 4. Count queries
    DB::enableQueryLog();
    Asset::all();
    $queries = DB::getQueryLog();
    DB::disableQueryLog();

    // 5. Analyze queries
    $userQueries = array_filter($queries, function ($query) {
        return str_contains($query['query'], '`users`');
    });

    // 1 query for sharing users, 1 query for tags subquery, 1 query for assets subquery
    expect(count($userQueries))->toBe(3);
});
