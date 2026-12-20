<?php

namespace Tests\Technical\Feature;

use App\Models\User;
use Illuminate\Support\Facades\Storage;
use Tests\TestCaseNoDb;

class ApiDocsTest extends TestCaseNoDb
{
    public function test_public_docs_returns_content()
    {
        Storage::fake('public');
        Storage::disk('public')->put('docs/docs.public.html', '<html>Public Docs</html>');

        $response = $this->get('/api/v2/public/docs');

        $response->assertStatus(200);
        $response->assertSee('Public Docs');
        $response->assertHeader('Content-Type', 'text/html; charset=UTF-8');
    }

    public function test_private_docs_returns_content()
    {
        Storage::fake('public');
        Storage::disk('public')->put('docs/docs.private.html', '<html>Private Docs</html>');

        $user = User::factory()->create();

        $response = $this->actingAs($user, 'api')->get('/api/v2/private/docs');

        $response->assertStatus(200);
        $response->assertSee('Private Docs');
        $response->assertHeader('Content-Type', 'text/html; charset=UTF-8');
    }

    public function test_public_docs_returns_404_when_missing()
    {
        Storage::fake('public');

        $response = $this->get('/api/v2/public/docs');

        $response->assertStatus(404);
    }
}
