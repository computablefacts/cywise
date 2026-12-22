<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Remove the AI provider errors that were stored as translations.
 *
 * Translations are a cache: a valid row removed by mistake is translated again on the next display.
 */
return new class extends Migration
{
    private const array ERROR_PATTERNS = [
        '%rate limit%',
        '%retry later%',
        '%try again%',
        '%api key%',
        '%balance%',
        '%payment method%',
        '%maximum context length%',
        '%internal server error%',
        '%service unavailable%',
        '%timed out%',
    ];

    public function up(): void
    {
        foreach (self::ERROR_PATTERNS as $pattern) {
            DB::table('translations')->where('translated_text', 'like', $pattern)->delete();
        }

        // The same text for several sources is likely an error message with an unknown wording
        DB::table('translations')
            ->select('translated_text')
            ->groupBy('translated_text')
            ->havingRaw('COUNT(DISTINCT source_text_hash) > 1')
            ->pluck('translated_text')
            ->each(fn (string $text) => DB::table('translations')->where('translated_text', $text)->delete());
    }

    public function down(): void
    {
        // The removed rows are errors: there is nothing to restore
    }
};
