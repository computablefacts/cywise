<?php

namespace Tests\Technical\Unit;

use App\Events\GenerateAiRemediation;
use App\Listeners\GenerateAiRemediationListener;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\Port;
use App\Models\Prompt;
use App\Models\Scan;
use App\Models\YnhOsquery;
use App\Models\YnhServer;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\Technical\Support\TestCaseWithDb;

class GenerateAiRemediationListenerTest extends TestCaseWithDb
{
    public function test_ai_remediation_prompt_includes_asset_operating_system(): void
    {
        $this->actingAs(tenant1User());

        $ip = '10.10.10.42';
        $capturedPrompt = null;

        $server = YnhServer::factory()->create([
            'ip_address' => $ip,
        ]);

        YnhOsquery::factory()->create([
            'ynh_server_id' => $server->id,
            'columns' => [
                'arch' => 'x86_64',
                'codename' => 'bullseye',
                'major' => 11,
                'minor' => 0,
                'patch' => 0,
                'platform' => 'debian',
            ],
        ]);

        $asset = Asset::factory()->monitored()->create([
            'asset' => $ip,
        ]);
        $scan = Scan::factory()->for($asset)->create();
        $port = Port::factory()->for($scan)->create([
            'ip' => $ip,
            'service' => 'nginx',
        ]);
        $alert = Alert::factory()->create([
            'port_id' => $port->id,
            'type' => 'generic_alert',
            'title' => 'Test vulnerability',
            'vulnerability' => 'A test vulnerability',
            'remediation' => 'Apply the test fix',
            'cve_id' => null,
        ]);

        Http::fake(function ($request) use (&$capturedPrompt) {
            $capturedPrompt = $request->data()['messages'][0]['content'] ?? null;

            return Http::response([
                'choices' => [
                    [
                        'message' => [
                            'content' => 'AI remediation response',
                        ],
                    ],
                ],
            ], 200);
        });

        $listener = new GenerateAiRemediationListener();
        $method = new \ReflectionMethod($listener, 'generateAiRemediation');
        $method->setAccessible(true);

        $result = $method->invoke($listener, $port, $alert, 'explanation');

        $this->assertSame('AI remediation response', $result['content']);
        $this->assertStringContainsString('<operating_system>debian bullseye 11.0.0</operating_system>', $capturedPrompt);
        $this->assertStringContainsString('<title>Test vulnerability</title>', $capturedPrompt);
    }

    public function test_it_uses_the_prompts_of_the_asset_owner_without_signed_in_user(): void
    {
        $this->assertOwnerPromptIsUsed(fn () => Auth::forgetUser());
    }

    public function test_it_ignores_the_user_left_by_the_previous_job(): void
    {
        $this->assertOwnerPromptIsUsed(fn () => tenant2User()->actAs());
    }

    #[DataProvider('scriptAnswers')]
    public function test_it_stores_the_script_apart_from_the_recipe(string $answer, ?string $script): void
    {
        tenant1User()->actAs();

        $asset = Asset::factory()->monitored()->create();
        $scan = Scan::factory()->for($asset)->create();
        $port = Port::factory()->for($scan)->create(['product' => 'nginx']);
        $alert = Alert::factory()->create([
            'port_id' => $port->id,
            'type' => 'generic_alert',
            'level' => 'Low',
        ]);

        Http::fake(['*' => Http::sequence()
            ->push(['choices' => [['message' => ['content' => 'Recipe']]]])
            ->push(['choices' => [['message' => ['content' => $answer]]]])]);

        (new GenerateAiRemediationListener())->handle(new GenerateAiRemediation($scan, $port, $alert));

        $alert->refresh();

        $this->assertSame('Recipe', $alert->ai_remediation);
        $this->assertSame($script, $alert->ai_remediation_script);
    }

    public static function scriptAnswers(): array
    {
        $script = "#!/bin/bash\necho done";

        return [
            'raw script' => [$script, $script],
            'script in a code block' => ["```bash\n{$script}\n```", $script],
            'script with an inner code block' => ["{$script}\n```\ncode\n```\nexit", "{$script}\n```\ncode\n```\nexit"],
            'no script' => ['<NO_SCRIPT>', null],
            'no answer' => ['', null],
        ];
    }

    private function assertOwnerPromptIsUsed(callable $setWorkerUser): void
    {
        $owner = tenant1User();
        $owner->actAs();

        $asset = Asset::factory()->monitored()->create(['created_by' => $owner->id]);
        $scan = Scan::factory()->for($asset)->create();
        $port = Port::factory()->for($scan)->create(['product' => 'nginx']);
        $alert = Alert::factory()->create([
            'port_id' => $port->id,
            'type' => 'generic_alert',
            'level' => 'Low',
        ]);

        Prompt::where('created_by', $owner->id)
            ->where('name', 'general_prompt')
            ->update(['template' => 'Owner prompt about {title}']);

        Http::fake(['*' => Http::response(['choices' => [['message' => ['content' => 'Recipe']]]])]);

        $setWorkerUser();

        (new GenerateAiRemediationListener())->handle(new GenerateAiRemediation($scan, $port, $alert));

        Http::assertSent(fn (Request $request) => $request->data()['messages'][0]['content'] === "Owner prompt about {$alert->title}");
        $this->assertStringContainsString('Recipe', $alert->refresh()->ai_remediation);
    }
}
