<?php

namespace Tests\Technical\Feature\AgentSquad\Assistants;

use App\AgentSquad\Assistants\TextAssistant;
use App\Models\Tenant;
use App\Models\User;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;
use Tests\Technical\Support\TestCaseWithDb;

class TextAssistantTest extends TestCaseWithDb
{
    protected User $user;
    protected Tenant $tenant;

    protected function setUp(): void
    {
        parent::setUp();

        $this->tenant = Tenant::create(['name' => 'Test Tenant']);
        $this->user = User::factory()->create([
            'tenant_id' => $this->tenant->id,
        ]);

        Auth::login($this->user);
    }

    public function test_text_assistant_returns_text_from_deepinfra()
    {
        Http::fake([
            '*' => Http::response([
                'choices' => [
                    [
                        'message' => [
                            'content' => 'Hi Junie!',
                        ],
                    ],
                ],
            ]),
        ]);

        $assistant = TextAssistant::use()
            ->withRawPrompt('Hello Junie, respond with "Hi Junie!"')
            ->withThreadId('test-thread-123');

        $result = $assistant->text();

        $this->assertNotEmpty($result);
        $this->assertStringContainsString('Hi Junie!', $result);
    }

    public function test_text_assistant_returns_empty_text_on_provider_error()
    {
        Http::fake(['*' => Http::response(['error' => ['message' => 'Rate limited, retry later']], 429)]);

        $assistant = TextAssistant::use()->withRawPrompt('Hello Junie');

        $this->assertSame('', $assistant->text());
        $this->assertEmpty($assistant->structured()->parsed);
    }

    public function test_text_assistant_structured_returns_object()
    {
        Http::fake([
            '*' => Http::response([
                'choices' => [
                    [
                        'message' => [
                            'content' => '{"answer": "Hello world!"}',
                        ],
                    ],
                ],
            ]),
        ]);

        $assistant = TextAssistant::use()
            ->withRawPrompt('Respond with only valid JSON: {"answer": "Hello world!"}');

        $result = $assistant->structured();

        $this->assertIsObject($result);
        $this->assertObjectHasProperty('parsed', $result);
        $this->assertStringContainsStringIgnoringCase('{"answer": "Hello world!"}', $result->raw);
        $this->assertEquals('Hello world!', $result->parsed['answer']);
    }
}
