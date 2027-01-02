<?php

use App\Enums\AssetTypesEnum;
use App\Models\Asset;
use App\Models\Port;
use App\Models\Scan;

uses(Tests\Technical\Support\TestCaseWithDb::class);

test('isIpAddressMissing returns false if type is IP', function (): void {
    $ip = '1.2.3.4';
    $asset = Asset::factory()->make([
        'asset' => $ip,
        'type' => AssetTypesEnum::IP,
    ]);
    expect($asset->isIpAddressMissing())->toBeFalse();
});

test('ipAddresses returns scan IP if available for DNS asset', function (): void {
    $domain = 'scan-ip-test.example.com';
    $scanIp = '192.168.1.100';

    $asset = Asset::factory()->create([
        'asset' => $domain,
        'type' => AssetTypesEnum::DNS,
    ]);

    $scan = Scan::factory()->create([
        'asset_id' => $asset->id,
        'ports_scan_ends_at' => now(),
    ]);

    Port::factory()->create([
        'scan_id' => $scan->id,
        'ip' => $scanIp,
    ]);

    expect($asset->ip_addresses)->toBe([$scanIp]);
});

test('ipAddresses scan lookup is not cached', function (): void {
    Cache::spy();
    $domain = 'scan-no-cache.example.com';
    $scanIp = '1.2.3.4';

    $asset = Asset::factory()->create([
        'asset' => $domain,
        'type' => AssetTypesEnum::DNS,
    ]);

    $scan = Scan::factory()->create([
        'asset_id' => $asset->id,
        'ports_scan_ends_at' => now(),
    ]);

    Port::factory()->create([
        'scan_id' => $scan->id,
        'ip' => $scanIp,
    ]);

    // First call
    $result1 = $asset->ip_addresses;
    expect($result1)->toBe([$scanIp]);

    // Second call
    $result2 = $asset->ip_addresses;
    expect($result2)->toBe([$scanIp]);

    // remember should not be called for scan IP
    Cache::shouldNotHaveReceived('remember');
});

test('ip_addresses returns empty array for DNS asset without scan', function (): void {
    $domain = 'no-scan.example.com';

    $asset = Asset::factory()->create([
        'asset' => $domain,
        'type' => AssetTypesEnum::DNS,
    ]);

    expect($asset->ip_addresses)->toBe([]);
});
