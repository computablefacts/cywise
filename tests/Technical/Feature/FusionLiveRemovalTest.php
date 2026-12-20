<?php

use App\Models\RemoteAction;
use App\Models\User;
use Database\Seeders\CywiseSeeder;
use Illuminate\Support\Facades\Schema;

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

test('fusionlive columns are removed from users table', function () {
    expect(Schema::hasColumn('users', 'fusionlive_username'))->toBeFalse();
    expect(Schema::hasColumn('users', 'fusionlive_password'))->toBeFalse();
});

test('fusionlive attributes are removed from user model', function () {
    $user = new User();

    expect($user->getFillable())->not->toContain('fusionlive_username');
    expect($user->getFillable())->not->toContain('fusionlive_password');
    expect(method_exists($user, 'fusionlivePassword'))->toBeFalse();
});

test('seeder removes fusionlive remote actions', function () {
    RemoteAction::create([
        'name' => 'fusionlive@workspaces',
        'description' => 'FusionLive workspaces',
        'url' => '/api/v2/private/endpoint',
        'schema' => [],
        'headers' => [],
        'payload_template' => [],
        'examples' => [],
    ]);

    expect(RemoteAction::where('name', 'like', 'fusionlive@%')->count())->toBe(1);

    $method = new ReflectionMethod(CywiseSeeder::class, 'setupCyberBuddy');
    $method->invoke(new CywiseSeeder());

    expect(RemoteAction::where('name', 'like', 'fusionlive@%')->count())->toBe(0);
});

test('seeder whitelist has no fusionlive entries', function () {
    $seeder = file_get_contents(database_path('seeders/CywiseSeeder.php'));

    expect($seeder)->not->toContain("'fusionlive@documents'");
    expect($seeder)->not->toContain("'fusionlive@groups'");
    expect($seeder)->not->toContain("'fusionlive@users'");
    expect($seeder)->not->toContain("'fusionlive@workspaces'");
});
