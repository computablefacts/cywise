<?php

namespace Tests\Functional\Contexts;

use App\Enums\OsqueryPlatformEnum;
use App\Models\User;
use App\Models\YnhOsquery;
use App\Models\YnhOsqueryRule;
use App\Models\YnhOssecCheck;
use App\Models\YnhOssecPolicy;
use App\Models\YnhServer;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Behat\Step\Then;
use Illuminate\Support\Facades\Auth;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\Variables;

final class OssecContext implements Context
{
    #[Given('a :platform server for the current user with secret :secret')]
    public function createServer(string $platform, string $secret): void
    {
        $platformEnum = match (strtolower($platform)) {
            'centos' => OsqueryPlatformEnum::CENTOS,
            'windows' => OsqueryPlatformEnum::WINDOWS,
            default => OsqueryPlatformEnum::LINUX,
        };

        YnhServer::factory()->for(Auth::user(), 'user')->create([
            'secret' => $secret,
            'platform' => $platformEnum,
        ]);
    }

    #[Given('the OSSEC checks are cleared')]
    public function clearOssecChecks(): void
    {
        YnhOssecCheck::query()->delete();
    }

    #[Given('another tenant user exists')]
    public function createAnotherTenantUser(): void
    {
        $user = User::factory()->create();

        Variables::set('other_tenant_id', $user->tenant_id);
    }

    #[Given('I remember the other tenant id as :name')]
    public function rememberOtherTenantId(string $name): void
    {
        Variables::set($name, Variables::get('other_tenant_id'));
    }

    #[Given('an OSSEC rule :uid exists in policy :policyUid named :policyName')]
    public function createOssecRule(string $uid, string $policyUid, string $policyName): void
    {
        $policyUid = (string) Variables::resolve($policyUid);
        $policyName = (string) Variables::resolve($policyName);

        $policy = YnhOssecPolicy::firstOrCreate([
            'uid' => $policyUid,
        ], [
            'name' => $policyName,
            'description' => $policyName,
            'references' => [],
            'requirements' => [],
        ]);

        $check = YnhOssecCheck::create([
            'ynh_ossec_policy_id' => $policy->id,
            'uid' => (int) $uid,
            'title' => "Check {$uid}",
            'description' => 'Check /etc/passwd.',
            'rationale' => '',
            'impact' => '',
            'remediation' => '',
            'references' => [],
            'compliance' => [],
            'requirements' => [
                'rule_name' => "Check {$uid}",
                'match_type' => 'all',
                'references' => [],
                'rules' => [[
                    'type' => 'file',
                    'files' => ['/etc/passwd'],
                    'expr' => null,
                    'negate' => false,
                ]],
            ],
            'rule' => "[Check owner and permissions for /etc/passwd] [all] []\nf:/etc/passwd;",
        ]);

        Variables::set('last_ossec_check_id', $check->id);
        Variables::set('last_ossec_policy_uid', $policyUid);
    }

    #[Given('the OSSEC result rule exists')]
    public function createOssecResultRule(): void
    {
        $rule = YnhOsqueryRule::updateOrCreate([
            'name' => 'cywise_ossec_rule_result',
        ], [
            'description' => 'OSSEC result',
            'query' => 'SELECT * FROM osquery_info WHERE 1 = 0;',
            'version' => '1.0.0',
            'interval' => 86400,
            'snapshot' => true,
            'platform' => OsqueryPlatformEnum::ALL,
            'category' => 'security_check',
            'enabled' => true,
            'attck' => null,
            'is_ioc' => false,
            'score' => 0,
            'comments' => 'OSSEC result',
            'created_by' => null,
        ]);

        Variables::set('ossec_result_rule_id', $rule->id);
    }

    #[Then('the osquery event :name exists for the server :secret with rule uid :uid and title :title and status :status and message :message')]
    public function assertOsqueryEvent(
        string $name,
        string $secret,
        string $uid,
        string $title,
        string $status,
        string $message
    ): void {
        $server = YnhServer::where('secret', $secret)->firstOrFail();
        $stored = YnhOsquery::where('ynh_server_id', $server->id)
            ->where('name', $name)
            ->first();

        Assert::assertNotNull($stored, "The osquery event {$name} should exist.");
        Assert::assertSame((int) Variables::get('ossec_result_rule_id'), $stored->ynh_osquery_rule_id);
        Assert::assertSame($uid, $stored->columns['rule_uid']);
        Assert::assertSame($title, $stored->columns['rule_title']);
        Assert::assertSame($status, $stored->columns['status']);
        Assert::assertSame($message, $stored->message());
    }
}
