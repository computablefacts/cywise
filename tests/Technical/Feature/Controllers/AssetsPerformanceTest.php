<?php

namespace Tests\Technical\Feature\Controllers;

use App\Models\Alert;
use App\Models\Asset;
use App\Models\Attacker;
use App\Models\Honeypot;
use App\Models\HoneypotEvent;
use App\Models\Port;
use App\Models\Scan;
use App\Models\User;
use App\Models\YnhOsquery;
use App\Models\YnhOsqueryRule;
use App\Models\YnhServer;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Laravel\Telescope\Telescope;
use Tests\Technical\Support\TestCaseWithDb;

class AssetsPerformanceTest extends TestCaseWithDb
{
    use RefreshDatabase;

    private const MAX_PAGE_BYTES = 8_000_000;
    private const MAX_DURATION_MS = 3000;

    public function test_assets_performance_under_heavy_load()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        // 100 monitored assets with 3 alerts each (300 alerts total)
        $assets = Asset::factory()->count(100)->create(['is_monitored' => true]);
        foreach ($assets as $asset) {
            $scan = Scan::factory()->create(['asset_id' => $asset->id, 'ports_scan_id' => 20000 + $asset->id]);
            $asset->update(['cur_scan_id' => $scan->ports_scan_id]);
            $port = Port::factory()->create(['scan_id' => $scan->id]);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'High']);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'Medium']);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'Low']);
        }

        // 100 honeypots with 10 events each (1000 events total)
        $honeypots = collect(range(1, 100))->map(fn($i) => Honeypot::create([
            'dns' => "honeypot-$i.test",
            'cloud_sensor' => 'SSH',
        ]));
        $attacker = Attacker::create(['name' => 'Attacker 1', 'first_contact' => now(), 'last_contact' => now()]);
        foreach ($honeypots as $honeypot) {
            for ($i = 0; $i < 10; $i++) {
                HoneypotEvent::create([
                    'uid' => \Illuminate\Support\Str::uuid()->toString(),
                    'honeypot_id' => $honeypot->id,
                    'attacker_id' => $attacker->id,
                    'timestamp' => now(),
                    'ip' => "192.168.1.$i",
                    'event' => 'ssh_login',
                    'details' => '{}',
                    'endpoint' => '/',
                    'request_uri' => '/',
                    'user_agent' => 'Mozilla',
                    'feed_name' => 'test',
                ]);
            }
        }

        // 100 servers with 10 IoCs each (1000 IoCs total)
        $servers = YnhServer::factory()->count(100)->create();
        $ruleHigh = YnhOsqueryRule::factory()->create(['score' => 80, 'enabled' => true]);
        foreach ($servers as $server) {
            YnhOsquery::factory()->count(10)->create([
                'ynh_server_id' => $server->id,
                'ynh_osquery_rule_id' => $ruleHigh->id,
                'calendar_time' => now(),
            ]);
        }

        DB::flushQueryLog();
        DB::enableQueryLog();

        $startTime = microtime(true);
        $response = $this->get('/assets');
        $endTime = microtime(true);

        $queries = DB::getQueryLog();
        $queryCount = count($queries);
        DB::disableQueryLog();

        // Print queries for debugging if failed
        if ($queryCount >= 80) {
            foreach ($queries as $query) {
                echo $query['query'] . "\n";
            }
        }

        $durationMs = ($endTime - $startTime) * 1000;

        $response->assertStatus(200);

        // We aim for a stable number of queries. 450 is a safe upper bound.
        $this->assertLessThan(450, $queryCount, "Assets page generated $queryCount queries, which is too many.");
    }

    public function test_assets_render_under_heavy_load()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        // 2 000 assets: bigcorp-test.com and 1 500 subdomains, 40 domains with 11 subdomains, 19 IPs.
        // Inserted in bulk: no observer (discovery, scans) runs.
        $now = now();
        $names = ['bigcorp-test.com' => 'bigcorp-test.com'];
        foreach (range(1, 1500) as $i) {
            $names["host{$i}.bigcorp-test.com"] = 'bigcorp-test.com';
        }
        foreach (range(1, 40) as $d) {
            $names["domain{$d}-test.com"] = "domain{$d}-test.com";
            foreach (range(1, 11) as $i) {
                $names["sub{$i}.domain{$d}-test.com"] = "domain{$d}-test.com";
            }
        }
        foreach (range(1, 19) as $i) {
            $names["198.51.100.{$i}"] = null;
        }
        $rows = collect($names)->map(fn(?string $tld, string $name) => [
            'asset' => $name,
            'type' => $tld ? 'DNS' : 'IP',
            'tld' => $tld,
            'is_monitored' => false,
            'created_by' => $user->id,
            'created_at' => $now,
            'updated_at' => $now,
        ]);
        foreach ($rows->chunk(500) as $chunk) {
            DB::table('am_assets')->insert($chunk->values()->all());
        }
        $this->assertEquals(2000, Asset::count());

        // 80 monitored assets with 2 alerts each (160 alerts)
        foreach (Asset::orderBy('id')->get()->nth(25)->take(80) as $asset) {
            $scan = Scan::factory()->create(['asset_id' => $asset->id, 'ports_scan_id' => 50000 + $asset->id]);
            DB::table('am_assets')->where('id', $asset->id)->update(['is_monitored' => true, 'cur_scan_id' => $scan->ports_scan_id]);
            $port = Port::factory()->create(['scan_id' => $scan->id]);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'High']);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'Medium']);
        }

        // Measure the page, not Telescope: its watchers record each of the 2 000 rows (views, models)
        Telescope::stopRecording();

        $startTime = microtime(true);
        $response = $this->get('/assets');
        $durationMs = (microtime(true) - $startTime) * 1000;
        $sizeBytes = strlen($response->getContent());

        // The duration depends on the machine (the CI is 5 to 30 times slower): print it, do not assert it
        if ($durationMs > self::MAX_DURATION_MS) {
            fwrite(STDERR, "Assets page took {$durationMs} ms for 2 000 assets.\n");
        }

        // The list renders the rows only: the panels are loaded on click (/assets/{asset}/panel)
        $response->assertStatus(200);
        $response->assertDontSee('share-asset-', false);

        // 20.4 MB with one panel per row, 6.4 MB without
        $this->assertLessThan(self::MAX_PAGE_BYTES, $sizeBytes, "Assets page is {$sizeBytes} bytes for 2 000 assets.");
    }
}
