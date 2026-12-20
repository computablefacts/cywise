<?php

namespace Tests\Functional\Contexts;

use App\Models\Alert;
use App\Models\Asset;
use App\Models\Port;
use App\Models\Scan;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Illuminate\Support\Facades\Storage;
use Tests\Functional\Support\Variables;

final class ReportContext implements Context
{
    #[Given('the files S3 storage is fake')]
    public function fakeFilesStorage(): void
    {
        Storage::fake('files-s3');
    }

    #[Given('a monitored asset has a completed vulnerabilities scan with a high alert')]
    public function createVulnerabilitiesScan(): void
    {
        $asset = Asset::factory()->monitored()->create();
        $scan = Scan::factory()->for($asset)->vulnsScanEnded()->create();
        $asset->cur_scan_id = $scan->ports_scan_id;
        $asset->save();
        $asset->refresh();

        $port = Port::factory()->for($scan)->create();
        Alert::factory()->for($port)->assetMonitored()->levelHigh()->create();
    }

    #[Given('a monitored asset has a completed ports scan with a port')]
    public function createPortsScan(): void
    {
        $asset = Asset::factory()->monitored()->create();
        $scan = Scan::factory()->for($asset)->portsScanEnded()->create();
        $asset->cur_scan_id = $scan->ports_scan_id;
        $asset->save();
        $asset->refresh();

        Port::factory()->for($scan)->create();
    }

    #[Given('a monitored asset :asset has a high alert with an AI remediation')]
    public function createAlertWithAiRemediation(string $assetName): void
    {
        $alert = $this->createAlert($assetName, [
            'vulnerability' => 'Exposed admin.php panel',
            'remediation' => 'Restrict access to the admin panel.',
            'ai_remediation' => 'Add authentication and IP allowlisting before exposing admin.php.',
        ]);

        Variables::set('alert_id', $alert->id);
    }

    #[Given('a monitored asset :asset has a high alert for an uploads directory')]
    public function createUploadsAlert(string $assetName): void
    {
        $this->createAlert($assetName, [
            'vulnerability' => 'Exposed uploads directory',
            'remediation' => 'Disable directory listing.',
            'ai_remediation' => 'Block direct listing of /uploads and serve files through controlled routes.',
        ]);
    }

    private function createAlert(string $assetName, array $attributes): Alert
    {
        $asset = Asset::factory()->monitored()->create(['asset' => $assetName]);
        $scan = Scan::factory()->for($asset)->vulnsScanEnded()->create();
        $asset->cur_scan_id = $scan->ports_scan_id;
        $asset->save();
        $asset->refresh();

        $port = Port::factory()->for($scan)->https()->create();

        return Alert::factory()->for($port)->levelHigh()->create($attributes);
    }
}
