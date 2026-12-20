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
use Illuminate\Support\Str;
use Illuminate\View\Component;
use Tests\TestCaseWithDb;

class AssetsListTest extends TestCaseWithDb
{
    use RefreshDatabase;

    public function test_asset_rows_render_without_components()
    {
        $user = User::factory()->create(['tenant_id' => Tenant::create(['name' => 'Tenant A'])->id]);
        $this->actingAs($user);

        // example-list.com and its subdomains: www (1 high), api (2 medium), blog (none), dev (unmonitored)
        $this->asset('example-list.com', true, [], []);
        $www = $this->asset('www.example-list.com', true, ['High'], ['prod', 'web']);
        $this->asset('api.example-list.com', true, ['Medium', 'Medium'], []);
        $this->asset('blog.example-list.com', true, [], []);
        $this->asset('dev.example-list.com', false, [], []);

        $html = '';
        $nbComponents = $this->countComponents(function () use (&$html) {
            $html = $this->get('/assets')->assertOk()->getContent();
        });

        // Each row shows the name, the tags and the number of vulnerabilities of the asset
        $row = Str::between($html, "<li id=\"aid-{$www->id}\"", '</li>');
        $this->assertStringContainsString('www.example-list.com', $row);
        $this->assertStringContainsString('prod', $row);
        $this->assertStringContainsString('web', $row);
        $this->assertMatchesRegularExpression('/>\s*1\s*<\/span>/', $row);

        // Subdomains stay sorted by vulnerabilities, then by name
        $this->assertSeeInOrderIn($html, ['www.example-list.com', 'api.example-list.com', 'blog.example-list.com', 'dev.example-list.com']);

        // Rows do not use Blade components: 10 more rows render the same number of components
        foreach (range(1, 10) as $i) {
            $this->asset("host{$i}.example-list.com", true, ['High', 'Low'], ['prod', 'web', 'legacy']);
        }
        $nbComponentsWithMoreRows = $this->countComponents(fn() => $this->get('/assets')->assertOk());
        $this->assertEquals($nbComponents, $nbComponentsWithMoreRows);
    }

    private function assertSeeInOrderIn(string $html, array $values): void
    {
        $position = 0;
        foreach ($values as $value) {
            $found = strpos($html, $value, $position);
            $this->assertNotFalse($found, "'{$value}' is missing or out of order.");
            $position = $found + strlen($value);
        }
    }

    // Number of Blade components (x-ui.*, icons, …) resolved while running $fn
    private function countComponents(callable $fn): int
    {
        $count = 0;
        $resolver = function (string $component, array $data) use (&$count, &$resolver) {
            $count++;
            Component::forgetComponentsResolver();
            try {
                return $component::resolve($data);
            } finally {
                Component::resolveComponentsUsing($resolver);
            }
        };
        Component::resolveComponentsUsing($resolver);
        try {
            $fn();
        } finally {
            Component::forgetComponentsResolver();
        }
        return $count;
    }

    private function asset(string $name, bool $isMonitored, array $levels, array $tags): Asset
    {
        $asset = Asset::factory()->create(['asset' => $name, 'type' => AssetTypesEnum::DNS, 'is_monitored' => $isMonitored]);
        $scan = Scan::factory()->create(['asset_id' => $asset->id, 'ports_scan_id' => 40000 + $asset->id]);
        $asset->update(['cur_scan_id' => $scan->ports_scan_id]);
        $port = Port::factory()->create(['scan_id' => $scan->id]);

        foreach ($levels as $level) {
            Alert::factory()->create(['port_id' => $port->id, 'level' => $level]);
        }
        foreach ($tags as $tag) {
            AssetTag::factory()->create(['asset_id' => $asset->id, 'tag' => $tag]);
        }
        return $asset;
    }
}
