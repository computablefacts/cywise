<?php

use App\Models\User;
use Illuminate\Support\Facades\Http;

uses(Tests\Technical\Support\TestCaseWithDb::class);

beforeEach(fn () => Http::fake());

function createUserNamed(string $name, string $email): User
{
    return User::create(['name' => $name, 'email' => $email, 'password' => 'secret']);
}

test('a new user does not get the username of a deleted user', function (): void {
    createUserNamed('Jean Dupont', 'old@example.com')->delete();

    expect(createUserNamed('Jean Dupont', 'new@example.com')->username)->toBe('jeandupont1');
});

test('a new user gets the first free username', function (): void {
    createUserNamed('Jean Dupont', 'first@example.com');
    createUserNamed('Jean Dupont', 'second@example.com')->delete();

    expect(createUserNamed('Jean Dupont', 'third@example.com')->username)->toBe('jeandupont2');
});

test('a user with a name of maximum length gets a username that fits the column', function (): void {
    $name = str_repeat('a', 191);
    createUserNamed($name, 'old@example.com');

    expect(createUserNamed($name, 'new@example.com')->exists)->toBeTrue();
});

test('getOrCreate does not reuse the username of a deleted user', function (): void {
    User::getOrCreate('pierre@example.com')->delete();

    expect(User::getOrCreate('pierre@example.org')->username)->toBe('pierre1');
});

test('getOrCreate gets the first free username', function (): void {
    User::getOrCreate('pierre@example.com');
    User::getOrCreate('pierre@example.org');

    expect(User::getOrCreate('pierre@example.net')->username)->toBe('pierre2');
});
