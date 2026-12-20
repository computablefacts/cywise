<?php

namespace Tests\Technical\Feature\Controllers;

use App\Enums\AssetTypesEnum;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\AssetTag;
use App\Models\Port;
use App\Models\Scan;
use App\Models\Tenant;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCaseWithDb;

class AssetsPanelTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_asset_panel_is_loaded_on_demand()
    {
        $user = User::factory()->create(['tenant_id' => Tenant::create(['name' => 'Tenant A'])->id]);
        $this->actingAs($user);
        $asset = $this->monitoredAssetWithTags('www.panel-test.com', ['prod', 'web']);

        // The list shows the row, but not the panel (no actions)
        $this->get('/assets')
            ->assertOk()
            ->assertSee('www.panel-test.com')
            ->assertDontSee("stop-monitoring-{$asset->id}", false)
            ->assertDontSee("share-asset-{$asset->id}", false);

        // The panel shows the name, the tags and the actions
        $this->get(route('assets.panel', ['asset' => $asset->id]))
            ->assertOk()
            ->assertSee('www.panel-test.com')
            ->assertSee('prod')
            ->assertSee('web')
            ->assertSee("stop-monitoring-{$asset->id}", false)
            ->assertSee("restart-scan-{$asset->id}", false)
            ->assertSee("share-asset-{$asset->id}", false);
    }

    public function test_asset_panel_of_another_tenant_is_not_found()
    {
        $owner = User::factory()->create(['tenant_id' => Tenant::create(['name' => 'Tenant A'])->id]);
        $this->actingAs($owner);
        $asset = $this->monitoredAssetWithTags('www.panel-test.com', ['prod']);

        $stranger = User::factory()->create(['tenant_id' => Tenant::create(['name' => 'Tenant B'])->id]);
        $this->actingAs($stranger);

        $this->get(route('assets.panel', ['asset' => $asset->id]))
            ->assertNotFound();
    }

    private function monitoredAssetWithTags(string $name, array $tags): Asset
    {
        $asset = Asset::factory()->create(['asset' => $name, 'type' => AssetTypesEnum::DNS, 'is_monitored' => true]);
        $scan = Scan::factory()->create(['asset_id' => $asset->id, 'ports_scan_id' => 30000 + $asset->id]);
        $asset->update(['cur_scan_id' => $scan->ports_scan_id]);
        $port = Port::factory()->create(['scan_id' => $scan->id]);
        Alert::factory()->create(['port_id' => $port->id, 'level' => 'High']);

        foreach ($tags as $tag) {
            AssetTag::factory()->create(['asset_id' => $asset->id, 'tag' => $tag]);
        }
        return $asset;
    }
}
