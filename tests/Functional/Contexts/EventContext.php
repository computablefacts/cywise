<?php

namespace Tests\Functional\Contexts;

use App\Models\YnhOsquery;
use App\Models\YnhOsqueryRule;
use App\Models\YnhServer;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Auth;
use Tests\Functional\Support\Variables;

final class EventContext implements Context
{
    #[Given('the user has a server with an osquery rule')]
    public function createServerAndRule(): void
    {
        $server = YnhServer::factory()->create(['created_by' => Auth::id()]);
        $rule = YnhOsqueryRule::factory()->create([
            'enabled' => true,
            'score' => 50,
        ]);

        Variables::set('osquery_server_id', $server->id);
        Variables::set('osquery_rule_id', $rule->id);
    }

    #[Given('an osquery event exists')]
    public function createOsqueryEvent(): void
    {
        $event = YnhOsquery::factory()->create([
            'ynh_server_id' => Variables::get('osquery_server_id'),
            'ynh_osquery_rule_id' => Variables::get('osquery_rule_id'),
            'calendar_time' => Carbon::now(),
            'dismissed' => false,
        ]);

        Variables::set('event_id', $event->id);
    }

    #[Given('a dismissed osquery event exists')]
    public function createDismissedOsqueryEvent(): void
    {
        $rule = YnhOsqueryRule::factory()->create([
            'enabled' => true,
            'score' => 50,
        ]);

        $event = YnhOsquery::factory()->create([
            'ynh_server_id' => Variables::get('osquery_server_id'),
            'ynh_osquery_rule_id' => $rule->id,
            'name' => 'dismissed_event',
            'calendar_time' => Carbon::now(),
            'dismissed' => true,
        ]);

        Variables::set('dismissed_event_id', $event->id);
    }

    #[Given('a one-day time window')]
    public function createTimeWindow(): void
    {
        Variables::set('window_start', Carbon::now()->subDays(1)->toDateTimeString());
        Variables::set('window_end', Carbon::now()->addDays(1)->toDateTimeString());
    }
}
