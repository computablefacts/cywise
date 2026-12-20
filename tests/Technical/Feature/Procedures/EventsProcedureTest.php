<?php

namespace Tests\Technical\Feature\Procedures;

use App\Http\Procedures\EventsProcedure;
use App\Http\Requests\JsonRpcRequest;
use App\Models\User;
use App\Models\YnhOsquery;
use App\Models\YnhOsqueryRule;
use App\Models\YnhServer;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\Technical\Support\TestCaseWithDb;

class EventsProcedureTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_counts_is_optimized()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        $servers = YnhServer::factory()->count(10)->create();
        $ruleHigh = YnhOsqueryRule::factory()->create(['score' => 80, 'enabled' => true]);
        $ruleMedium = YnhOsqueryRule::factory()->create(['score' => 60, 'enabled' => true]);
        $ruleLow = YnhOsqueryRule::factory()->create(['score' => 30, 'enabled' => true]);

        foreach ($servers as $server) {
            YnhOsquery::factory()->create([
                'ynh_server_id' => $server->id,
                'ynh_osquery_rule_id' => $ruleHigh->id,
                'calendar_time' => now(),
            ]);
            YnhOsquery::factory()->create([
                'ynh_server_id' => $server->id,
                'ynh_osquery_rule_id' => $ruleMedium->id,
                'calendar_time' => now(),
            ]);
            YnhOsquery::factory()->create([
                'ynh_server_id' => $server->id,
                'ynh_osquery_rule_id' => $ruleLow->id,
                'calendar_time' => now(),
            ]);
        }

        $procedure = new EventsProcedure();
        $request = new JsonRpcRequest();

        DB::enableQueryLog();
        $results = $procedure->counts($request);
        $queryCount = count(DB::getQueryLog());
        DB::disableQueryLog();

        $this->assertEquals(10, $results['high']);
        $this->assertEquals(10, $results['medium']);
        $this->assertEquals(10, $results['low']);

        // Currently it does 1 query for servers + 3 queries for counts = 4 queries.
        // But it loads ALL servers in memory.
        // We want it to stay low and efficient.
        $this->assertLessThan(5, $queryCount, "Too many queries executed: " . $queryCount);
    }
}
