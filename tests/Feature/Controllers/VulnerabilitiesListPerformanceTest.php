<?php

namespace Tests\Feature\Controllers;

use App\Models\Alert;
use App\Models\Asset;
use App\Models\Port;
use App\Models\Scan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCaseWithDb;

class VulnerabilitiesListPerformanceTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_vulnerabilities_performance_under_load()
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        // Create 100 assets
        $assets = Asset::factory()->count(100)->create(['is_monitored' => true]);
        foreach ($assets as $asset) {
            $scan = Scan::factory()->create(['asset_id' => $asset->id]);
            $port = Port::factory()->create(['scan_id' => $scan->id]);
            
            // Create 10 alerts per asset = 1000 total
            for ($i = 0; $i < 10; $i++) {
                Alert::factory()->create([
                    'port_id' => $port->id,
                    'level' => $i % 3 === 0 ? 'High' : ($i % 3 === 1 ? 'Medium' : 'Low'),
                    'vulnerability' => "Vulnerability $i",
                    'title' => "Title $i",
                    'uid' => "uid-$asset->id-$i"
                ]);
            }
        }

        DB::flushQueryLog();
        DB::enableQueryLog();

        $startTime = microtime(true);
        // The URL for vulnerabilities list is /vulnerabilities (Laravel Folio)
        $response = $this->get('/vulnerabilities');
        $endTime = microtime(true);

        $queries = DB::getQueryLog();
        $queryCount = count($queries);
        DB::disableQueryLog();

        $durationMs = ($endTime - $startTime) * 1000;

        // Print queries for debugging if failed
        if ($durationMs > 3000 || $queryCount > 50) {
            foreach ($queries as $query) {
                fwrite(STDERR, $query['query'] . "\n");
            }
        }

        $response->assertStatus(200);

        // We want the query count to be stable and low. 
        // 50 queries is the limit set in the issue.
        $this->assertLessThanOrEqual(50, $queryCount, "Vulnerabilities list generated $queryCount queries, which is more than 50.");
        
        // Response time should be acceptable
        $this->assertLessThan(3000, $durationMs, "Vulnerabilities list response time ($durationMs ms) is too slow.");
    }
}
