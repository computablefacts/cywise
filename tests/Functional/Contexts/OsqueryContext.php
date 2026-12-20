<?php

namespace Tests\Functional\Contexts;

use App\Models\YnhOsqueryRule;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Tests\Functional\Support\Variables;

final class OsqueryContext implements Context
{
    #[Given('an existing osquery rule for the current user')]
    public function createExistingRule(): void
    {
        $rule = YnhOsqueryRule::factory()->create();

        Variables::set('existing_rule_id', $rule->id);
        Variables::set('existing_rule_display_name', $rule->displayName());
    }
}
