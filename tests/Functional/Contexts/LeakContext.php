<?php

namespace Tests\Functional\Contexts;

use App\Models\Leak;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Auth;

final class LeakContext implements Context
{
    #[Given('a leak exists for :email on :website')]
    public function createLeak(string $email, string $website): void
    {
        Leak::create([
            'email' => $email,
            'website' => $website,
            'password' => 'secret123',
            'created_by' => Auth::id(),
            'leak_date' => Carbon::now(),
            'created_at' => Carbon::now(),
        ]);
    }
}
