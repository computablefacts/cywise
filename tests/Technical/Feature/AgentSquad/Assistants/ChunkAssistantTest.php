<?php

namespace Tests\Technical\Feature\AgentSquad\Assistants;

use App\AgentSquad\Assistants\ChunkAssistant;
use App\Enums\LanguageEnum;
use App\Models\Tenant;
use App\Models\User;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Tests\Technical\Support\TestCaseWithDb;

class ChunkAssistantTest extends TestCaseWithDb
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

    public function test_chunk_assistant_embedding_returns_array_of_floats()
    {
        Http::fake([
            '*/embeddings' => Http::response([
                'data' => [
                    [
                        'embedding' => array_fill(0, 1024, 0.1),
                    ],
                ],
            ]),
        ]);

        $assistant = ChunkAssistant::use()
            ->withChunk('Ceci est un test pour les embeddings.');

        $embedding = $assistant->embedding();

        $this->assertIsArray($embedding);
        $this->assertNotEmpty($embedding);
        $this->assertCount(1024, $embedding);

        foreach ($embedding as $f) {
            $this->assertIsFloat($f);
        }
    }

    public function test_chunk_assistant_translate_returns_translated_text()
    {
        Http::fake([
            '*/chat/completions' => Http::response([
                'choices' => [
                    [
                        'message' => [
                            'content' => 'Bonjour monde',
                        ],
                    ],
                ],
            ]),
        ]);

        $assistant = ChunkAssistant::use()
            ->withChunk('Hello world')
            ->withLang(LanguageEnum::ENGLISH);

        $translated = $assistant->translate();

        $this->assertIsString($translated);
        $this->assertNotEmpty($translated);
        $this->assertTrue(
            Str::contains(Str::lower($translated), 'bonjour monde') ||
            Str::contains(Str::lower($translated), 'bonjour le monde'),
            'Translated text should contain either "Bonjour monde" or "Bonjour le monde"'
        );
    }

    public function test_chunk_assistant_hypothetical_questions_returns_array()
    {
        Http::fake([
            '*/chat/completions' => Http::response([
                'choices' => [
                    [
                        'message' => [
                            'content' => "Quelle est la capitale de la France ?\nEst-ce que Paris est une belle ville ?",
                        ],
                    ],
                ],
            ]),
            '*/embeddings' => Http::response([
                'data' => [
                    [
                        'embedding' => array_fill(0, 1024, 0.1),
                    ],
                ],
            ]),
        ]);

        $assistant = ChunkAssistant::use()
            ->withChunk('La capitale de la France est Paris. C\'est une ville magnifique.')
            ->withLang(LanguageEnum::FRENCH);

        $questions = $assistant->hypotheticalQuestions();

        $this->assertIsArray($questions);
        $this->assertNotEmpty($questions);

        foreach ($questions as $q) {

            $this->assertArrayHasKey('question', $q);
            $this->assertArrayHasKey('language', $q);
            $this->assertArrayHasKey('embedding', $q);
            $this->assertCount(1024, $q['embedding']);

            foreach ($q['embedding'] as $f) {
                $this->assertIsFloat($f);
            }
        }
    }
}
