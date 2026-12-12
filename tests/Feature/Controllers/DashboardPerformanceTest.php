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

    public function test_dashboard_performance_under_load()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        // 50 monitored assets with 3 alerts each
        $assets = Asset::factory()->count(50)->create(['is_monitored' => true]);
        foreach ($assets as $asset) {
            $scan = Scan::factory()->create(['asset_id' => $asset->id, 'ports_scan_id' => 20000 + $asset->id]);
            $asset->update(['cur_scan_id' => $scan->ports_scan_id]);
            $port = Port::factory()->create(['scan_id' => $scan->id]);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'High']);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'Medium']);
            Alert::factory()->create(['port_id' => $port->id, 'level' => 'Low']);
        }

        // 20 honeypots with 10 events each
        $honeypots = collect(range(1, 20))->map(fn($i) => Honeypot::create([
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

        // 50 servers with 3 IoCs each
        $servers = YnhServer::factory()->count(50)->create();
        $ruleHigh = YnhOsqueryRule::factory()->create(['score' => 80, 'enabled' => true]);
        foreach ($servers as $server) {
            YnhOsquery::factory()->count(3)->create([
                'ynh_server_id' => $server->id,
                'ynh_osquery_rule_id' => $ruleHigh->id,
                'calendar_time' => now(),
            ]);
        }

        DB::flushQueryLog();
        DB::enableQueryLog();
        
        $response = $this->get('/dashboard');
        
        $queries = DB::getQueryLog();
        $queryCount = count($queries);
        DB::disableQueryLog();

        // Print queries for debugging
        foreach ($queries as $query) {
            echo $query['query'] . "\n";
        }

        $response->assertStatus(200);

        // Before optimization, this would have generated THOUSANDS of queries.
        // We aim for less than 70 total queries.
        $this->assertLessThan(70, $queryCount, "Dashboard generated $queryCount queries, which is too many.");
    }
}
