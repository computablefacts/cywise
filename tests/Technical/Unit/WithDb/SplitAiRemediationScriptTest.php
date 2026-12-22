<?php

namespace Tests\Technical\Unit\WithDb;

use App\Models\Alert;
use Tests\Technical\Support\TestCaseWithDb;

class SplitAiRemediationScriptTest extends TestCaseWithDb
{
    private const string MIGRATION = 'migrations/2026_12_22_130100_split_ai_remediation_script.php';
    private const string SCRIPT = "#!/bin/bash\n```\ncode\n```\necho done";
    private const string HEADER = "\n\n---\n\n### Script de Remédiation (BASH)\n\n> Warning.\n\n";

    public function test_it_moves_the_script_to_its_own_column(): void
    {
        $recipe = "Intro.\n\n### Solution\nSee Script de Remédiation (BASH).";
        $alert = $this->createAlert($recipe.self::HEADER."```bash\n".self::SCRIPT."\n```");

        $this->migrate($alert);

        $this->assertSame($recipe, $alert->ai_remediation);
        $this->assertSame(self::SCRIPT, $alert->ai_remediation_script);
    }

    public function test_it_removes_the_code_block_added_by_the_ai(): void
    {
        $alert = $this->createAlert('Recipe'.self::HEADER."```bash\n```bash\n".self::SCRIPT."\n```\n```");

        $this->migrate($alert);

        $this->assertSame(self::SCRIPT, $alert->ai_remediation_script);
    }

    public function test_it_keeps_a_recipe_without_script(): void
    {
        $alert = $this->createAlert('Recipe');

        $this->migrate($alert);

        $this->assertSame('Recipe', $alert->ai_remediation);
        $this->assertNull($alert->ai_remediation_script);
    }

    public function test_it_keeps_the_alert_date(): void
    {
        $alert = $this->createAlert('Recipe'.self::HEADER."```bash\n".self::SCRIPT."\n```");
        $updatedAt = $alert->updated_at;

        $this->travel(1)->day();
        $this->migrate($alert);

        $this->assertEquals($updatedAt, $alert->updated_at);
    }

    private function createAlert(string $content): Alert
    {
        tenant1User()->actAs();

        return Alert::factory()->create(['ai_remediation' => $content])->refresh();
    }

    private function migrate(Alert $alert): void
    {
        (require database_path(self::MIGRATION))->up();
        $alert->refresh();
    }
}
