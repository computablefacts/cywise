<?php

namespace Tests\Technical\Unit\Console\Commands;

use Illuminate\Support\Facades\Storage;
use Tests\Technical\Support\TestCaseNoDb;

class DocsCommandTest extends TestCaseNoDb
{
    public function test_it_writes_to_public_disk()
    {
        Storage::fake('public');
        Storage::fake('local');

        // On s'assure que le disque par défaut n'est PAS public pour le test
        config(['filesystems.default' => 'local']);

        $this->artisan('cywise:docs', [
            'route' => 'v2.private.rpc.endpoint',
            '--path' => 'docs/',
            '--name' => 'docs.private.html'
        ])->assertExitCode(0);

        // Vérifie qu'il a écrit sur 'public' et non 'local'
        Storage::disk('public')->assertExists('docs/docs.private.html');
        Storage::disk('local')->assertMissing('docs/docs.private.html');
    }
}
