<?php

namespace Tests\Functional\Contexts;

use App\Enums\AssetTypesEnum;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\AssetTag;
use App\Models\Port;
use App\Models\Scan;
use App\Models\Tenant;
use App\Models\Trial;
use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Step\DataTable;
use Behat\Step\DocString;
use Behat\Step\Given;
use Behat\Step\Then;
use Behat\Step\When;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\ValueParser;
use Tests\Functional\Support\Variables;

final class PageContext implements Context
{
    private int $status = 0;

    private string $content = '';

    private array $headers = [];

    private mixed $json = null;

    #[Given('I am signed in as a user of a fresh tenant')]
    public function signInAsFreshTenantUser(): void
    {
        $tenant = Tenant::create(['name' => 'Tenant '.Str::random(6)]);
        $user = User::factory()->create(['tenant_id' => $tenant->id]);
        $user->actAs();
    }

    #[Given('I am signed in as a user of another fresh tenant')]
    public function signInAsAnotherFreshTenantUser(): void
    {
        $this->signInAsFreshTenantUser();
    }

    #[Given('the asset :name is :monitored with vulnerabilities :levels and tags :tags')]
    public function createAsset(string $name, string $monitored, string $levels, string $tags): void
    {
        $asset = Asset::factory()->create([
            'asset' => $name,
            'type' => AssetTypesEnum::DNS,
            'is_monitored' => $monitored === 'monitored',
        ]);
        $scan = Scan::factory()->create([
            'asset_id' => $asset->id,
            'ports_scan_id' => 40000 + $asset->id,
        ]);
        $asset->update(['cur_scan_id' => $scan->ports_scan_id]);
        $port = Port::factory()->create(['scan_id' => $scan->id]);

        foreach ($this->splitList($levels) as $level) {
            Alert::factory()->create(['port_id' => $port->id, 'level' => ucfirst($level)]);
        }

        foreach ($this->splitList($tags) as $tag) {
            AssetTag::factory()->create(['asset_id' => $asset->id, 'tag' => $tag]);
        }
    }

    #[Given('the public storage is fake')]
    public function fakePublicStorage(): void
    {
        Storage::fake('public');
    }

    #[Given('the public storage has the file :path with content :content')]
    public function putPublicFile(string $path, string $content): void
    {
        Storage::disk('public')->put($path, $content);
    }

    #[Given('a trial exists for domain :domain')]
    public function createTrial(string $domain): void
    {
        $hash = Str::random(128);
        Trial::create(['hash' => $hash, 'domain' => $domain]);
        Variables::set('trial_hash', $hash);
    }

    #[Given('a trial exists for domain :domain with subdomains :subdomains')]
    public function createTrialWithSubdomains(string $domain, string $subdomains): void
    {
        $hash = Str::random(128);
        Trial::create([
            'hash' => $hash,
            'domain' => $domain,
            'subdomains' => json_decode($subdomains, true),
        ]);
        Variables::set('trial_hash', $hash);
    }

    #[Given('the cache has discovery results :subdomains for domain :domain')]
    public function putDiscoveryCache(string $subdomains, string $domain): void
    {
        Cache::put("cybercheck:discovery:{$domain}", json_decode($subdomains, true), now()->addDay());
    }

    #[When('I visit :uri')]
    public function visit(string $uri): void
    {
        $this->handle(Request::create((string) Variables::resolve($uri), 'GET'));
    }

    #[When('I post :uri with:')]
    public function post(string $uri, DataTable $params): void
    {
        $payload = [];

        foreach ($params->asMap() as $key => $value) {
            $payload[$key] = ValueParser::parse($value);
        }

        $this->handle(Request::create((string) Variables::resolve($uri), 'POST', $payload));
    }

    #[When('I request JSON :uri')]
    public function requestJson(string $uri): void
    {
        $request = Request::create(
            (string) Variables::resolve($uri),
            'GET',
            [],
            [],
            [],
            ['HTTP_ACCEPT' => 'application/json']
        );

        $this->handle($request);
    }

    #[When('I post JSON :uri with body:')]
    public function postJson(string $uri, DocString $body): void
    {
        $request = Request::create(
            (string) Variables::resolve($uri),
            'POST',
            [],
            [],
            [],
            ['CONTENT_TYPE' => 'application/json', 'HTTP_ACCEPT' => 'application/json'],
            (string) Variables::resolve($body->getContent())
        );

        $this->handle($request);
    }

    #[Then('the response status is :status')]
    public function assertStatus(string $status): void
    {
        Assert::assertSame((int) $status, $this->status, substr($this->content, 0, 4000));
    }

    #[Then('the response contains :text')]
    public function assertContains(string $text): void
    {
        Assert::assertStringContainsString((string) Variables::resolve($text), $this->content);
    }

    #[Then('the response does not contain :text')]
    public function assertDoesNotContain(string $text): void
    {
        Assert::assertStringNotContainsString((string) Variables::resolve($text), $this->content);
    }

    #[Then('the response content type is :type')]
    public function assertContentType(string $type): void
    {
        $contentType = $this->headers['content-type'][0] ?? null;

        Assert::assertSame(strtolower($type), strtolower((string) $contentType));
    }

    #[Then('the response contains a link to :path')]
    public function assertContainsLinkTo(string $path): void
    {
        $path = (string) Variables::resolve($path);
        $pattern = '/href="[^"]*'.preg_quote($path, '/').'[^"]*"/';

        Assert::assertMatchesRegularExpression($pattern, $this->content);
    }

    #[Then('the response contains the texts in order:')]
    public function assertContainsInOrder(DataTable $values): void
    {
        $position = 0;

        foreach ($values->asLists() as $row) {
            $value = $row[0];
            $found = strpos($this->content, $value, $position);

            Assert::assertNotFalse($found, "{$value} is missing or out of order.");
            $position = $found + strlen($value);
        }
    }

    #[Then('the response row for asset :name contains :text')]
    public function assertAssetRowContains(string $name, string $text): void
    {
        Assert::assertStringContainsString((string) Variables::resolve($text), $this->assetRow($name));
    }

    #[Then('the response row for asset :name matches :pattern')]
    public function assertAssetRowMatches(string $name, string $pattern): void
    {
        Assert::assertMatchesRegularExpression('~'.$pattern.'~', $this->assetRow($name));
    }

    #[Then('the response JSON is :json')]
    public function assertJson(string $json): void
    {
        Assert::assertEquals(json_decode($json, true), $this->json);
    }

    #[Then('the response JSON contains:')]
    public function assertJsonContains(DataTable $values): void
    {
        foreach ($values->asMap() as $path => $value) {
            Assert::assertEquals(
                ValueParser::parse($value),
                data_get($this->json, $path),
                "Unexpected value at {$path}."
            );
        }
    }

    #[Then('the response JSON list :path has :count items')]
    public function assertJsonListCount(string $path, string $count): void
    {
        $list = data_get($this->json, $path);

        Assert::assertIsArray($list);
        Assert::assertCount((int) $count, $list);
    }

    #[Then('the response JSON value :path matches :pattern')]
    public function assertJsonValueMatches(string $path, string $pattern): void
    {
        Assert::assertMatchesRegularExpression('~'.$pattern.'~', (string) data_get($this->json, $path));
    }

    #[Then('the response JSON value :path has keys:')]
    public function assertJsonValueHasKeys(string $path, DataTable $keys): void
    {
        $value = data_get($this->json, $path);

        Assert::assertIsArray($value);

        $expected = array_map(fn (array $row) => $row[0], $keys->asLists());
        $actual = array_keys($value);

        sort($expected);
        sort($actual);

        Assert::assertSame($expected, $actual);
    }

    #[Then('the response JSON has the structure:')]
    public function assertJsonStructure(DocString $structure): void
    {
        $expected = json_decode((string) Variables::resolve($structure->getContent()), true);

        Assert::assertIsArray($expected, 'The expected structure must be valid JSON.');
        $this->assertStructure($expected, $this->json);
    }

    #[Then('the cache contains discovery results :subdomains for domain :domain')]
    public function assertDiscoveryCache(string $subdomains, string $domain): void
    {
        $key = "cybercheck:discovery:{$domain}";

        Assert::assertTrue(Cache::has($key));
        Assert::assertEquals(json_decode($subdomains, true), Cache::get($key));
    }

    #[Then('the cache does not have discovery results for domain :domain')]
    public function assertNoDiscoveryCache(string $domain): void
    {
        Assert::assertFalse(Cache::has("cybercheck:discovery:{$domain}"));
    }

    #[Then('the trial has subdomains :subdomains')]
    public function assertTrialSubdomains(string $subdomains): void
    {
        $trial = Trial::where('hash', Variables::get('trial_hash'))->firstOrFail();

        Assert::assertEquals(json_decode($subdomains, true), $trial->subdomains);
    }

    private function assertStructure(array $structure, mixed $actual, string $path = 'root'): void
    {
        Assert::assertIsArray($actual, "Expected an array at {$path}.");

        if ($structure === []) {
            Assert::assertSame([], $actual, "Expected an empty array at {$path}.");
            return;
        }

        if (array_is_list($structure) && count($structure) === 1 && is_array($structure[0])) {
            foreach ($actual as $index => $item) {
                $this->assertStructure($structure[0], $item, "{$path}.{$index}");
            }
            return;
        }

        $expectedKeys = array_keys($structure);
        sort($expectedKeys);

        $actualKeys = array_keys($actual);
        sort($actualKeys);

        Assert::assertSame($expectedKeys, $actualKeys, "Unexpected keys at {$path}.");

        foreach ($structure as $key => $value) {
            if (is_array($value)) {
                $this->assertStructure($value, $actual[$key], "{$path}.{$key}");
            }
        }
    }

    private function handle(Request $request): void
    {
        $response = LaravelContext::app()->handle($request);

        $this->status = $response->getStatusCode();
        $this->content = (string) $response->getContent();
        $this->headers = $response->headers->all();
        $this->json = json_decode($this->content, true);
    }

    private function assetRow(string $name): string
    {
        $asset = Asset::where('asset', $name)->firstOrFail();
        $needle = '<li id="aid-'.$asset->id.'"';
        $start = strpos($this->content, $needle);

        Assert::assertNotFalse($start, "Row for {$name} not found.");

        $end = strpos($this->content, '</li>', $start);

        Assert::assertNotFalse($end, "Row for {$name} has no end.");

        return substr($this->content, $start, $end - $start);
    }

    private function splitList(string $values): array
    {
        return array_values(array_filter(array_map('trim', explode(',', $values))));
    }
}
