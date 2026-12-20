<?php

namespace Tests\Functional\Contexts;

use App\Events\SendAuditReport;
use App\Models\Tenant;
use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Hook\AfterScenario;
use Behat\Step\Given;
use Behat\Step\Then;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Facade;
use Tests\Functional\Support\Variables;

final class UserContext implements Context
{
    private ?object $originalEventDispatcher = null;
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

    #[Given('I am no longer a Cywise admin')]
    public function demoteFromCywiseAdmin(): void
    {
        Config::set('towerify.admin.email', 'admin@cywise.local');
    }

    #[Given('I remember the current user tenant id as :name')]
    public function rememberTenantId(string $name): void
    {
        Variables::set($name, Auth::user()->tenant_id);
    }

    #[Given('I remember the second tenant 1 user id as :name')]
    public function rememberSecondTenant1UserId(string $name): void
    {
        Variables::set($name, tenant1User2()->id);
    }

    #[Given('I am signed in as :email')]
    public function signInAsEmail(string $email): void
    {
        User::where('email', $email)->firstOrFail()->actAs();
    }

    #[Given('a user :email named :name exists with audit report :enabled')]
    public function createUser(string $email, string $name, string $enabled): void
    {
        User::factory()->create([
            'email' => $email,
            'name' => $name,
            'gets_audit_report' => $enabled === 'enabled',
        ]);
    }

    #[Given('a user :email named :name exists with audit report :enabled in the same tenant as :otherEmail')]
    public function createUserInSameTenant(string $email, string $name, string $enabled, string $otherEmail): void
    {
        $other = User::where('email', $otherEmail)->firstOrFail();

        User::factory()->create([
            'email' => $email,
            'name' => $name,
            'gets_audit_report' => $enabled === 'enabled',
            'tenant_id' => $other->tenant_id,
        ]);
    }

    #[Given('a user :email named :name exists with audit report :enabled in another tenant')]
    public function createUserInAnotherTenant(string $email, string $name, string $enabled): void
    {
        $tenant = Tenant::create(['name' => 'Tenant '.$name]);

        User::factory()->create([
            'email' => $email,
            'name' => $name,
            'gets_audit_report' => $enabled === 'enabled',
            'tenant_id' => $tenant->id,
        ]);
    }

    #[Given('I remember the user id of :email as :name')]
    public function rememberUserId(string $email, string $name): void
    {
        Variables::set($name, User::where('email', $email)->firstOrFail()->id);
    }

    #[Given('events are faked')]
    public function fakeEvents(): void
    {
        $this->originalEventDispatcher = app('events');
        Event::fake();
    }

    #[Then('the audit report event was dispatched for the user :email')]
    public function assertAuditReportDispatched(string $email): void
    {
        $user = User::where('email', $email)->firstOrFail();

        Event::assertDispatched(SendAuditReport::class, fn ($event) => $event->user->id === $user->id);
    }

    #[AfterScenario]
    public function signOut(): void
    {
        if ($this->originalEventDispatcher !== null) {
            app()->instance('events', $this->originalEventDispatcher);
            Facade::clearResolvedInstance('events');
            Model::setEventDispatcher($this->originalEventDispatcher);
            $this->originalEventDispatcher = null;
        }

        Auth::forgetGuards();
        Config::set('towerify.admin.email', env('ADMIN_EMAIL'));
    }
}
