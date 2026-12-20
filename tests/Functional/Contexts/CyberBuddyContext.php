<?php

namespace Tests\Functional\Contexts;

use App\Enums\AssetTypesEnum;
use App\Http\Procedures\CyberBuddyProcedure;
use App\Http\Requests\JsonRpcRequest;
use App\Models\Asset;
use App\Models\Conversation;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Behat\Step\Then;
use Behat\Step\When;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\Variables;

final class CyberBuddyContext implements Context
{
    #[Given('a conversation exists for the current user')]
    public function createConversation(): void
    {
        $conversation = Conversation::create([
            'thread_id' => Str::random(10),
            'dom' => json_encode([]),
            'format' => Conversation::FORMAT_V1,
            'created_by' => Auth::id(),
        ]);

        Variables::set('thread_id', $conversation->thread_id);
    }

    #[Given('CyberBuddy will monitor the asset :asset')]
    public function fakeMonitorAction(string $asset): void
    {
        $this->fakeCyberBuddyAction('assets@monitor', ['asset' => $asset]);
    }

    #[Given('CyberBuddy will create and monitor the asset :asset')]
    public function fakeCreateAction(string $asset): void
    {
        $this->fakeCyberBuddyAction('assets@create', ['asset' => $asset, 'watch' => true]);
    }

    #[When('I ask CyberBuddy :directive')]
    public function askCyberBuddy(string $directive): void
    {
        $procedure = new CyberBuddyProcedure();
        $request = new JsonRpcRequest([
            'thread_id' => Variables::get('thread_id'),
            'directive' => $directive,
        ]);
        $request->setUserResolver(fn () => Auth::user());
        $procedure->ask($request);
    }

    #[Then('the asset :asset is monitored')]
    public function assertAssetIsMonitored(string $asset): void
    {
        $model = Asset::where('asset', $asset)->first();

        Assert::assertNotNull($model, "The asset {$asset} should exist.");
        Assert::assertTrue((bool) $model->is_monitored, "The asset {$asset} should be monitored.");
    }

    private function fakeCyberBuddyAction(string $action, array $input): void
    {
        Http::fake([
            '*/chat/completions' => Http::sequence()
                ->push(['choices' => [['message' => ['content' => json_encode([
                    'thought' => "I will call {$action}.",
                    'action_name' => $action,
                    'action_input' => json_encode($input),
                ])]]]])
                ->push(['choices' => [['message' => ['content' => json_encode([
                    'thought' => 'The action is done, I will respond to the user.',
                    'action_name' => 'respond_to_user',
                    'action_input' => 'Done',
                ])]]]]),
        ]);
    }
}
