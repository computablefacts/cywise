<?php

namespace Tests\Technical\Unit\WithDb;

use App\Models\Translation;
use Tests\Technical\Support\TestCaseWithDb;

class PurgeErroneousTranslationsTest extends TestCaseWithDb
{
    private const string MIGRATION = 'migrations/2026_12_22_120000_purge_erroneous_translations.php';

    public function test_it_removes_only_erroneous_translations(): void
    {
        $this->createTranslation('Hello', 'Bonjour');
        $this->createTranslation('Weak cipher', 'Rate limited, retry later');
        $this->createTranslation('Open port', 'Unknown provider failure');
        $this->createTranslation('Exposed file', 'Unknown provider failure');

        (require database_path(self::MIGRATION))->up();

        $this->assertSame(['Bonjour'], Translation::pluck('translated_text')->all());
    }

    private function createTranslation(string $source, string $text): void
    {
        Translation::create([
            'from_lang' => 'en',
            'to_lang' => 'fr',
            'source_text_hash' => md5($source),
            'source_text' => $source,
            'translated_text' => $text,
        ]);
    }
}
