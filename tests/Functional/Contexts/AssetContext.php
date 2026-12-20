<?php

namespace Tests\Functional\Contexts;

use App\Jobs\TriggerScan;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\AssetTag;
use App\Models\AssetTagHash;
use App\Models\Port;
use App\Models\Scan;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Behat\Step\When;
use Illuminate\Support\Carbon;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\Variables;

final class AssetContext implements Context
{
    #[Given('the asset :asset exists')]
    public function createAsset(string $asset): void
    {
        $this->createAssetThroughRpc($asset, false);
    }

    #[Given('the monitored asset :asset exists')]
    public function createMonitoredAsset(string $asset): void
    {
        $this->createAssetThroughRpc($asset, true);
    }

    #[Given('the unmonitored asset :asset exists')]
    public function createUnmonitoredAsset(string $asset): void
    {
        $this->createAssetThroughRpc($asset, false);
    }

    #[Given('the monitored asset :asset has the tag :tag')]
    public function createMonitoredAssetWithTag(string $asset, string $tag): void
    {
        $this->createAssetThroughRpc($asset, true);
        $this->tagAsset($asset, $tag);
    }

    #[Given('the monitored asset :asset has the tags :tags')]
    public function createMonitoredAssetWithTags(string $asset, string $tags): void
    {
        $this->createAssetThroughRpc($asset, true);
        $this->tagAssetWithTags($asset, $tags);
    }

    #[Given('the asset :asset has the tag :tag')]
    public function tagAsset(string $asset, string $tag): void
    {
        $response = LaravelContext::callRpc('assets@tag', [
            'asset_id' => $this->assetId($asset),
            'tag' => $tag,
        ]);

        Assert::assertArrayNotHasKey('error', $response, json_encode($response));
    }

    #[Given('the asset :asset has the tags :tags')]
    public function tagAssetWithTags(string $asset, string $tags): void
    {
        foreach ($this->splitList($tags) as $tag) {
            $this->tagAsset($asset, $tag);
        }
    }

    #[Given('I remember the asset id of :asset as :name')]
    public function rememberAssetId(string $asset, string $name): void
    {
        Variables::set($name, $this->assetId($asset));
    }

    #[Given('I remember the tag id of :tag for asset :asset as :name')]
    public function rememberTagId(string $tag, string $asset, string $name): void
    {
        $tagId = AssetTag::where('asset_id', $this->assetId($asset))
            ->where('tag', $tag)
            ->value('id');

        Variables::set($name, (int) $tagId);
    }

    #[Given('the asset :asset has automatic monitoring of new subdomains enabled')]
    public function enableAutoMonitor(string $asset): void
    {
        $model = Asset::where('asset', $asset)->firstOrFail();
        $model->auto_monitor_new_subdomains = true;
        $model->save();
    }

    #[Given('the tag :tag exists')]
    public function createTag(string $tag): void
    {
        if (! AssetTag::where('tag', $tag)->exists()) {
            AssetTag::factory()->create(['tag' => $tag]);
        }
    }

    #[Given('the group :hash contains the tags :tags')]
    public function createGroup(string $hash, string $tags): void
    {
        foreach ($this->splitList($tags) as $tag) {
            $this->createTag($tag);
            AssetTagHash::create([
                'hash' => $hash,
                'tag' => $tag,
            ]);
        }
    }

    #[Given('the group :hash contains :count copies of the tag :tag')]
    public function createGroupTagCopies(string $hash, string $count, string $tag): void
    {
        $this->createTag($tag);

        for ($i = 0; $i < (int) $count; $i++) {
            AssetTagHash::create([
                'hash' => $hash,
                'tag' => $tag,
            ]);
        }
    }

    #[Given(':count monitored assets have the tag :tag')]
    public function createMonitoredAssetsWithTag(string $count, string $tag): void
    {
        for ($i = 0; $i < (int) $count; $i++) {
            $asset = Asset::factory()->monitored()->create();
            AssetTag::factory(['tag' => $tag])->for($asset)->create();
        }
    }

    #[Given(':count monitored assets have the tags :tags')]
    public function createMonitoredAssetsWithTags(string $count, string $tags): void
    {
        for ($i = 0; $i < (int) $count; $i++) {
            $asset = Asset::factory()->monitored()->create();

            foreach ($this->splitList($tags) as $tag) {
                AssetTag::factory(['tag' => $tag])->for($asset)->create();
            }
        }
    }

    #[Given(':assetCount monitored assets have :alertCount high vulnerabilities and the tag :tag')]
    public function createMonitoredAssetsWithVulnerabilities(string $assetCount, string $alertCount, string $tag): void
    {
        for ($i = 0; $i < (int) $assetCount; $i++) {
            $asset = Asset::factory()->monitored()->create();
            AssetTag::factory(['tag' => $tag])->for($asset)->create();

            $scan = Scan::factory()->for($asset)->vulnsScanEnded()->create();
            $port = Port::factory()->for($scan)->create();

            for ($j = 0; $j < (int) $alertCount; $j++) {
                Alert::factory()->for($port)->levelHigh()->create();
            }
        }
    }

    #[Given('the time is frozen')]
    public function freezeTime(): void
    {
        Carbon::setTestNow(Carbon::now()->startOfSecond());
        Variables::set('now', Carbon::now()->toJSON());
    }

    #[When('I trigger the asset scan')]
    public function triggerAssetScan(): void
    {
        app()->call([new TriggerScan, 'handle']);
    }

    private function createAssetThroughRpc(string $asset, bool $watch): void
    {
        $response = LaravelContext::callRpc('assets@create', [
            'asset' => $asset,
            'watch' => $watch,
        ]);

        Assert::assertArrayNotHasKey('error', $response, json_encode($response));
    }

    private function assetId(string $asset): int
    {
        return (int) Asset::where('asset', $asset)->firstOrFail()->id;
    }

    private function splitList(string $values): array
    {
        return array_values(array_filter(array_map('trim', explode(',', $values))));
    }
}
