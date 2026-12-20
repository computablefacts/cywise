<?php

namespace Tests\Functional\Contexts;

use App\Models\Tenant;
use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Hook\AfterScenario;
use Behat\Hook\BeforeScenario;
use Behat\Step\Then;
use Behat\Step\When;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Foundation\Application;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\Variables;

final class LaravelContext implements Context
{
    private static ?Application $app = null;

    private string $databaseName = '';

    public function __construct()
    {
        self::boot();
    }

    public static function app(): Application
    {
        self::boot();

        return self::$app;
    }

    private static function boot(): void
    {
        if (self::$app !== null) {
            return;
        }

        putenv('APP_ENV=testing');
        $_ENV['APP_ENV'] = 'testing';
        $_SERVER['APP_ENV'] = 'testing';

        /** @var Application $app */
        $app = require dirname(__DIR__, 3).'/bootstrap/app.php';
        $app->make(Kernel::class)->bootstrap();

        self::$app = $app;

        require_once dirname(__DIR__, 2).'/Helpers/AsUsersHelpers.php';
        require_once dirname(__DIR__, 2).'/Helpers/AssetsProcedureHelpers.php';

        self::ensureDatabaseIsSeeded();
    }

    private static function ensureDatabaseIsSeeded(): void
    {
        $adminEmail = config('towerify.admin.email');

        if (Schema::hasTable('users') && User::where('email', $adminEmail)->exists()) {
            return;
        }

        Artisan::call('migrate', ['--force' => true]);
        Artisan::call('db:seed', ['--class' => 'CywiseSeeder', '--force' => true]);
    }

    public static function callRpc(string $procedure, array $params = []): array
    {
        $payload = [
            'jsonrpc' => '2.0',
            'method' => $procedure,
            'params' => $params,
            'id' => 1,
        ];

        $request = Request::create(
            '/api/v2/private/endpoint',
            'POST',
            [],
            [],
            [],
            [
                'CONTENT_TYPE' => 'application/json',
                'HTTP_ACCEPT' => 'application/json',
            ],
            json_encode($payload)
        );

        $response = self::app()->handle($request);

        return json_decode($response->getContent(), true) ?? [];
    }

    #[BeforeScenario]
    public function beginTransaction(): void
    {
        DB::beginTransaction();
    }

    #[AfterScenario]
    public function rollbackTransaction(): void
    {
        Carbon::setTestNow();
        Variables::clear();
        Cache::flush();
        Storage::forgetDisk('public');

        while (DB::transactionLevel() > 0) {
            DB::rollBack();
        }
    }

    #[When('I read the database name')]
    public function readDatabaseName(): void
    {
        $this->databaseName = DB::connection()->getDatabaseName();
    }

    #[Then('the database name is :name')]
    public function assertDatabaseName(string $name): void
    {
        Assert::assertSame($name, $this->databaseName);
    }

    #[Then('the admin user :email exists')]
    public function assertAdminUserExists(string $email): void
    {
        Assert::assertTrue(User::where('email', $email)->exists());
    }

    #[When('I create a temporary tenant :name')]
    public function createTemporaryTenant(string $name): void
    {
        Tenant::create(['name' => $name]);
    }

    #[Then('the tenant :name exists')]
    public function assertTenantExists(string $name): void
    {
        Assert::assertTrue(Tenant::where('name', $name)->exists());
    }

    #[Then('the tenant :name does not exist')]
    public function assertTenantDoesNotExist(string $name): void
    {
        Assert::assertFalse(Tenant::where('name', $name)->exists());
    }
}
