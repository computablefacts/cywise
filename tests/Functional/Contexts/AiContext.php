<?php

namespace Tests\Functional\Contexts;

use App\Enums\LanguageEnum;
use App\Events\EndVulnsScan;
use App\Models\Alert;
use App\Models\Asset;
use App\Models\Port;
use App\Models\Scan;
use App\Models\Translation;
use App\Models\User;
use Behat\Behat\Context\Context;
use Behat\Step\DocString;
use Behat\Step\Given;
use Behat\Step\Then;
use Behat\Step\When;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Tests\Functional\Support\Variables;

final class AiContext implements Context
{
    private const string AI_URL = '*/chat/completions';
    private const string PURGE_MIGRATION = 'migrations/2026_12_22_120000_purge_erroneous_translations.php';

    private bool $isFaked = false;

    private int $status = 200;

    private array $body = [];

    #[Given('the AI service answers :text')]
    public function answerWith(string $text): void
    {
        $this->fakeAi(200, ['choices' => [['message' => ['content' => $text]]]]);
    }

    #[Given('the AI service answers:')]
    public function answerWithBlock(DocString $text): void
    {
        $this->answerWith($text->getContent());
    }

    #[Given('the AI service fails with :message')]
    public function failWith(string $message): void
    {
        $this->fakeAi(429, ['error' => ['message' => $message]]);
    }

    #[Given('the stored translation of :source is :text')]
    public function storeTranslation(string $source, string $text): void
    {
        Translation::create([
            'from_lang' => LanguageEnum::ENGLISH->value,
            'to_lang' => LanguageEnum::FRENCH->value,
            'source_text_hash' => md5($source),
            'source_text' => $source,
            'translated_text' => $text,
        ]);
    }

    #[When('a scan finds the vulnerability :title on a monitored asset')]
    public function findVulnerability(string $title): void
    {
        /** @var User $user */
        $user = Auth::user();
        $asset = Asset::factory()->monitored()->create();
        $scan = Scan::factory()->for($asset)->vulnsScanStarted()->create();
        $port = Port::factory()->for($scan)->create();
        $connection = Config::get('queue.default');

        Config::set('queue.default', 'database');

        EndVulnsScan::dispatch(Carbon::now(), $scan, $this->scanResult($title));
        $this->runWorker('medium');
        $this->runWorker('low');

        Config::set('queue.default', $connection);
        $user->actAs();

        Variables::set('alert_id', Alert::where('port_id', $port->id)->firstOrFail()->id);
    }

    #[When('the erroneous translations are purged')]
    public function purgeTranslations(): void
    {
        (require database_path(self::PURGE_MIGRATION))->up();
    }

    #[Then('the AI service received a remediation request about :title')]
    public function assertRemediationRequest(string $title): void
    {
        Http::assertSent(fn (Request $request) => Str::contains(
            $request->data()['messages'][0]['content'] ?? '',
            "<title>{$title}</title>"
        ));
    }

    // The first matching stub wins: register it once, then change what it returns.
    private function fakeAi(int $status, array $body): void
    {
        $this->status = $status;
        $this->body = $body;

        if ($this->isFaked) {
            return;
        }

        Http::fake([self::AI_URL => fn () => Http::response($this->body, $this->status)]);
        $this->isFaked = true;
    }

    // Each queue has its own worker process: no user is signed in when it starts.
    private function runWorker(string $queue): void
    {
        Auth::forgetUser();
        Artisan::call('queue:work', ['--queue' => $queue, '--stop-when-empty' => true, '--sleep' => 0]);
    }

    private function scanResult(string $title): array
    {
        return [
            'current_task' => 'alerter',
            'current_task_status' => 'DONE',
            'service' => 'http',
            'product' => 'nginx',
            'ssl' => false,
            'data' => [[
                'alerts' => [[
                    'type' => 'outdated_software',
                    'title' => $title,
                    'vulnerability' => 'The nginx version is outdated.',
                    'remediation' => 'Update nginx.',
                    'level' => 'Low',
                    'uid' => Str::uuid()->toString(),
                ]],
            ]],
        ];
    }
}
