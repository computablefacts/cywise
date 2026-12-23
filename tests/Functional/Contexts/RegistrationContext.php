<?php

namespace Tests\Functional\Contexts;

use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Behat\Step\Then;
use Behat\Step\When;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Livewire\Livewire;
use PHPUnit\Framework\Assert;

final class RegistrationContext implements Context
{
    private const string PASSWORD = 'Passw0rdPassw0rd';

    private array $component = [];

    #[Given('an active account named :name')]
    public function createAccount(string $name): User
    {
        $user = User::create(['name' => $name, 'email' => 'old@example.com', 'password' => self::PASSWORD]);

        // The creation of a user also signs this user in
        Auth::forgetGuards();

        return $user;
    }

    #[Given('a deleted account named :name')]
    public function createDeletedAccount(string $name): void
    {
        $this->createAccount($name)->delete();
    }

    #[When('a visitor registers with the name :name and the email :email')]
    public function register(string $name, string $email): void
    {
        $request = Request::create(Livewire::getUpdateUri(), 'POST', [], [], [], [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_X_LIVEWIRE' => 'true',
        ], json_encode(['components' => [[
            'snapshot' => $this->formSnapshot(),
            'updates' => [
                'name' => $name,
                'email' => $email,
                'password' => self::PASSWORD,
                'password_confirmation' => self::PASSWORD,
            ],
            'calls' => [['path' => '', 'method' => 'register', 'params' => []]],
        ]]]));
        $response = LaravelContext::app()->handle($request);

        Assert::assertSame(200, $response->getStatusCode(), (string) $response->exception?->getMessage());
        $this->component = json_decode($response->getContent(), true)['components'][0];
    }

    #[When('a visitor registers with a name of :length characters and the email :email')]
    public function registerWithLongName(string $length, string $email): void
    {
        $this->register(str_repeat('a', (int) $length), $email);
    }

    #[Then('the account :email exists')]
    public function assertAccountExists(string $email): void
    {
        Assert::assertTrue(User::where('email', $email)->exists());
    }

    #[Then('the account :email does not exist')]
    public function assertAccountDoesNotExist(string $email): void
    {
        Assert::assertFalse(User::where('email', $email)->exists());
    }

    #[Then('the visitor is redirected to the dashboard')]
    public function assertRedirectedToDashboard(): void
    {
        Assert::assertStringEndsWith('/dashboard', $this->component['effects']['redirect'] ?? '');
    }

    #[Then('the page displays a validation error on the name')]
    public function assertNameError(): void
    {
        $snapshot = json_decode($this->component['snapshot'], true);

        Assert::assertSame(['name'], array_keys($snapshot['memo']['errors']));
    }

    // Read the form from the real page: Livewire::test('auth.register') loads the page of the devdojo/auth package
    private function formSnapshot(): string
    {
        $page = LaravelContext::app()->handle(Request::create('/auth/register', 'GET'))->getContent();
        preg_match_all('/wire:snapshot="([^"]+)"/', $page, $matches);

        foreach ($matches[1] as $match) {
            $snapshot = html_entity_decode($match, ENT_QUOTES);

            if (str_contains($snapshot, 'password_confirmation')) {
                return $snapshot;
            }
        }

        Assert::fail('The registration form is missing.');
    }
}
