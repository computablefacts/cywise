<?php

namespace Tests\Technical\Feature\Controllers;

use App\Models\Attacker;
use App\Models\Honeypot;
use App\Models\HoneypotEvent;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\Technical\Support\TestCaseWithDb;

class DashboardHoneypotsTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_honeypots_loading_is_optimized()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        // Create 10 honeypots
        $honeypots = collect(range(1, 10))->map(fn($i) => Honeypot::create([
            'dns' => "honeypot-$i.test",
            'cloud_sensor' => 'SSH',
        ]));
        $attacker = Attacker::create([
            'name' => 'Attacker 1',
            'first_contact' => now(),
            'last_contact' => now(),
        ]);

        foreach ($honeypots as $honeypot) {
            for ($i = 0; $i < 5; $i++) {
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

        // Enable query log
        DB::flushQueryLog();
        DB::enableQueryLog();
        
        $response = $this->get('/dashboard');
        
        $queries = DB::getQueryLog();
        $queryCount = count($queries);
        DB::disableQueryLog();

        // Print queries for debugging
        if ($queryCount >= 40) {
            foreach ($queries as $query) {
                fwrite(STDERR, $query['query'] . "\n");
            }
        }

        $response->assertStatus(200);

        // Currently, it does:
        // 2 x Honeypot::all() (lines 103 and 123)
        // For each honeypot (10):
        //   - 1 query in HoneypotsProcedure::counts (line 71, findOrFail)
        //   - 1 query in HoneypotsProcedure::counts (line 76, aggregation)
        //   - 1 query in HoneypotsProcedure::events (line 114, Honeypot::all() inside pluck)
        //   - 1 query in HoneypotsProcedure::events (line 123, list events)
        // Total for honeypots alone: 2 + 10 * 4 = 42 queries.
        // We want it to be much less and constant.
        $this->assertLessThan(40, $queryCount, "Too many queries executed: " . $queryCount);
    }
}
