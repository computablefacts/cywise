<?php

namespace Tests\Functional\Contexts;

use App\AgentSquad\ActionsRegistry;
use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Step\Then;
use PHPUnit\Framework\Assert;

final class RemoteActionContext implements Context
{
    #[Then('the action :name is enabled for the user :email')]
    public function assertActionEnabledForUser(string $name, string $email): void
    {
        $names = $this->enabledActionNames($email);

        Assert::assertContains($name, $names);
    }

    #[Then('the action :name is not enabled for the user :email')]
    public function assertActionNotEnabledForUser(string $name, string $email): void
    {
        $names = $this->enabledActionNames($email);

        Assert::assertNotContains($name, $names);
    }

    private function enabledActionNames(string $email): array
    {
        $user = match ($email) {
            'user@tenant1.com' => tenant1User(),
            'user2@tenant1.com' => tenant1User2(),
            'user@tenant2.com' => tenant2User(),
            default => User::where('email', $email)->firstOrFail(),
        };

        $user->actAs();

        return collect(ActionsRegistry::enabledFor($user))
            ->map(fn ($action) => $action->name())
            ->all();
    }
}
