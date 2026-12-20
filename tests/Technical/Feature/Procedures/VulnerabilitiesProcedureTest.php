<?php

namespace Tests\Technical\Feature\Procedures;

use App\Http\Procedures\VulnerabilitiesProcedure;
use App\Http\Requests\JsonRpcRequest;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\Port;
use App\Models\Scan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\Technical\Support\TestCaseWithDb;

class VulnerabilitiesProcedureTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_counts_is_optimized()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        // Create several monitored assets
        $assets = Asset::factory()->count(10)->create(['is_monitored' => true]);

        foreach ($assets as $asset) {
            $scan = Scan::factory()->create([
                'asset_id' => $asset->id,
                'ports_scan_id' => 12345 + $asset->id, // Use a unique ports_scan_id
            ]);
            $asset->update(['cur_scan_id' => $scan->ports_scan_id]);
            
            $port = Port::factory()->create(['scan_id' => $scan->id]);
            
            // Create alerts for each asset
            Alert::factory()->create([
                'port_id' => $port->id,
                'level' => 'High',
                'false_positive' => false,
            ]);
            Alert::factory()->create([
                'port_id' => $port->id,
                'level' => 'Medium',
                'false_positive' => false,
            ]);
            Alert::factory()->create([
                'port_id' => $port->id,
                'level' => 'Low',
                'false_positive' => false,
            ]);
        }

        $procedure = new VulnerabilitiesProcedure();
        $request = new JsonRpcRequest();

        // Count queries
        DB::enableQueryLog();
        $results = $procedure->counts($request);
        $queryCount = count(DB::getQueryLog());
        DB::disableQueryLog();

        $this->assertEquals(10, $results['high']);
        $this->assertEquals(10, $results['medium']);
        $this->assertEquals(10, $results['low']);

        // Currently it does:
        // 1 query for assets
        // 1 query for hidden alerts (done inside Asset::alerts())
        // And for each asset: 3 x (hidden alerts query + alerts query)
        // With 10 assets, it should be a lot of queries.
        // We want it to be constant.
        $this->assertLessThan(10, $queryCount, "Too many queries executed: " . $queryCount);
    }
}
