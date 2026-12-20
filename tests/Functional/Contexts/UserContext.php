<?php

namespace Tests\Functional\Contexts;

use Behat\Behat\Context\Context;
use Behat\Hook\AfterScenario;
use Behat\Step\Given;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Config;

final class UserContext implements Context
{
    #[Given('I am signed in as a tenant 1 user')]
    public function signInAsTenant1User(): void
    {
        tenant1User()->actAs();
    }

    #[Given('I am signed in as a second tenant 1 user')]
    public function signInAsTenant1User2(): void
    {
        tenant1User2()->actAs();
    }

    #[Given('I am signed in as a tenant 2 user')]
    public function signInAsTenant2User(): void
    {
        tenant2User()->actAs();
    }

    #[Given('I am signed in as a Cywise admin')]
    public function signInAsCywiseAdmin(): void
    {
        tenant1User()->actAs();
        becomeCywiseAdmin();
    }

    #[AfterScenario]
    public function signOut(): void
    {
        Auth::forgetGuards();
        Config::set('towerify.admin.email', env('ADMIN_EMAIL'));
    }
}
