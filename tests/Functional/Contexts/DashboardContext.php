<?php

namespace Tests\Functional\Contexts;

use App\Models\AppTrace;
use App\Models\Conversation;
use App\Models\ScheduledTask;
use App\Models\TimelineItem;
use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Wave\Changelog;

final class DashboardContext implements Context
{
    #[Given('a note exists with subject :subject and body :body')]
    public function createNote(string $subject, string $body): void
    {
        TimelineItem::createItem(Auth::id(), 'note', Carbon::now(), 0, [
            'body' => $body,
            'subject' => $subject,
            'scopes' => json_encode(['CyberBuddy']),
        ]);
    }

    #[Given('a trace exists with verb :verb and endpoint :endpoint')]
    public function createTrace(string $verb, string $endpoint): void
    {
        AppTrace::create([
            'verb' => $verb,
            'endpoint' => $endpoint,
            'procedure' => 'assets@list',
            'method' => 'list',
            'duration_in_ms' => 42,
            'failed' => false,
            'user_id' => Auth::id(),
        ]);
    }

    #[Given('a scheduled task exists named :name')]
    public function createScheduledTask(string $name): void
    {
        ScheduledTask::create([
            'name' => $name,
            'cron' => '0 0 * * *',
            'trigger' => '',
            'task' => 'Test task',
            'enabled' => true,
            'run_once' => false,
            'created_by' => Auth::id(),
        ]);
    }

    #[Given('a teammate :email named :name exists')]
    public function createTeammate(string $email, string $name): void
    {
        User::factory()->create([
            'email' => $email,
            'name' => $name,
            'tenant_id' => Auth::user()->tenant_id,
        ]);
    }

    #[Given('a conversation exists with description :description')]
    public function createConversation(string $description): void
    {
        Conversation::create([
            'thread_id' => Str::random(10),
            'dom' => json_encode([['role' => 'user', 'content' => 'Hello']]),
            'autosaved' => true,
            'created_by' => Auth::id(),
            'format' => Conversation::FORMAT_V1,
            'description' => $description,
        ]);
    }

    #[Given('a notification exists with title :title and body :body')]
    public function createNotification(string $title, string $body): void
    {
        $user = Auth::user();
        $now = Carbon::now();

        DB::table('notifications')->insert([
            'id' => (string) Str::uuid(),
            'type' => 'App\\Notifications\\Notification',
            'notifiable_type' => $user->getMorphClass(),
            'notifiable_id' => $user->id,
            'data' => json_encode([
                'icon' => '/cywise/img/cywise.png',
                'link' => '/dashboard',
                'user' => ['name' => $user->name],
                'body' => $body,
                'title' => $title,
            ]),
            'read_at' => null,
            'created_at' => $now,
            'updated_at' => $now,
        ]);
    }

    #[Given('a changelog exists with title :title and body :body')]
    public function createChangelog(string $title, string $body): void
    {
        $changelog = Changelog::create([
            'title' => $title,
            'description' => $title,
            'body' => $body,
        ]);

        \Tests\Functional\Support\Variables::set('changelog_id', $changelog->id);
    }

    #[Given('the current user has a performa domain')]
    public function setPerformaDomain(): void
    {
        $user = Auth::user();
        $user->performa_domain = 'metrics.example.com';
        $user->save();
    }
}
