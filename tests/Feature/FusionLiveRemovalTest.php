<?php

use App\Models\User;

test('fusionlive procedure is not available', function () {
    $user = User::factory()->create();
    $this->actingAs($user);

    $response = $this->postJson('/api/v2/private/endpoint', [
        'jsonrpc' => '2.0',
        'method' => 'fusionlive@workspaces',
        'params' => [],
        'id' => 1,
    ]);

    $response->assertStatus(200);
    $response->assertJsonPath('error.code', -32601);
    $response->assertJsonPath('error.message', 'Method not found');
});

test('fusionlive files are removed', function () {
    expect(app_path('Http/Procedures/FusionLiveProcedure.php'))->not->toBeFile();
    expect(app_path('Http/Procedures/FusionLiveXmlElement.php'))->not->toBeFile();
    expect(file_get_contents(base_path('routes/api.php')))->not->toContain('FusionLiveProcedure');
});
