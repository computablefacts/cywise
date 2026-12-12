<?php

namespace Tests\Feature\Controllers;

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
use Tests\TestCaseWithDb;

class DashboardPerformanceTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_dashboard_performance_under_heavy_load()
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
        $response = $this->get('/dashboard');
        $endTime = microtime(true);
        
        $queries = DB::getQueryLog();
        $queryCount = count($queries);
        DB::disableQueryLog();

        $durationMs = ($endTime - $startTime) * 1000;

        // Print queries for debugging if failed
        if ($durationMs > 3000 || $queryCount >= 80) {
            foreach ($queries as $query) {
                fwrite(STDERR, $query['query'] . "\n");
            }
        }

        $response->assertStatus(200);

        // Before optimization, this would have generated THOUSANDS of queries.
        // We aim for a stable number of queries. 80 is a safe upper bound for the whole app bootstrap + dashboard.
        $this->assertLessThan(80, $queryCount, "Dashboard generated $queryCount queries, which is too many.");
        
        // Response time should be acceptable (e.g. under 3s in test environment with SQLite/In-memory DB and large factory creation)
        $this->assertLessThan(3000, $durationMs, "Dashboard response time ($durationMs ms) is too slow.");
    }
}
