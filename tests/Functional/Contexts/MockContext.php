<?php

namespace Tests\Functional\Contexts;

use App\Helpers\VulnerabilityScannerApiUtilsFacade;
use Behat\Behat\Context\Context;
use Behat\Hook\AfterScenario;
use Behat\Step\DocString;
use Behat\Step\Given;
use Behat\Step\Then;
use Behat\Step\When;
use Illuminate\Http\Client\Factory as HttpFactory;
use Illuminate\Support\Facades\Facade;
use Illuminate\Support\Facades\Http;
use Mockery;

final class MockContext implements Context
{
    #[Given('the HTTP service :url returns:')]
    public function fakeHttpService(string $url, DocString $body): void
    {
        Http::fake([$url => Http::response(json_decode($body->getContent(), true), 200)]);
    }

    #[Given('the HTTP service :url returns the sequence:')]
    public function fakeHttpServiceSequence(string $url, DocString $bodies): void
    {
        $sequence = Http::sequence();

        foreach (json_decode($bodies->getContent(), true) as $body) {
            $sequence->push($body);
        }

        Http::fake([$url => $sequence]);
    }

    #[Given('the HTTP service :url returns status :status with:')]
    public function fakeHttpServiceWithStatus(string $url, string $status, DocString $body): void
    {
        Http::fake([$url => Http::response(json_decode($body->getContent(), true), (int) $status)]);
    }

    #[Given('the vulnerability scanner expects a discovery for :domain returning subdomains :subdomains')]
    public function expectDiscovery(string $domain, string $subdomains): void
    {
        $list = array_values(array_filter(array_map('trim', explode(',', $subdomains))));

        VulnerabilityScannerApiUtilsFacade::shouldReceive('discover_public')
            ->once()
            ->with($domain)
            ->andReturn(['subdomains' => $list]);
    }

    #[Given('the vulnerability scanner expects no discovery for :domain')]
    public function expectNoDiscovery(string $domain): void
    {
        VulnerabilityScannerApiUtilsFacade::shouldReceive('discover_public')->never();
    }

    #[Given('the vulnerability scanner expects a ports scan for :asset returning task :taskId')]
    public function expectPortsScan(string $asset, string $taskId): void
    {
        VulnerabilityScannerApiUtilsFacade::shouldReceive('task_nmap_public')
            ->once()
            ->with($asset)
            ->andReturn(['task_id' => $taskId]);
    }

    #[Given('the vulnerability scanner expects no ports scan')]
    public function expectNoPortsScan(): void
    {
        VulnerabilityScannerApiUtilsFacade::shouldReceive('task_nmap_public')->never();
    }

    #[When('I call the HTTP service :url')]
    public function callHttpService(string $url): void
    {
        Http::get($url);
    }

    #[Then('the external service expectations are met')]
    public function assertExpectationsMet(): void
    {
        $this->verifyExpectations();
    }

    #[Then('the HTTP service received :count requests')]
    public function assertHttpRequestCount(string $count): void
    {
        Http::assertSentCount((int) $count);
    }

    #[Then('the HTTP service received no request')]
    public function assertNoHttpRequest(): void
    {
        Http::assertNothingSent();
    }

    #[AfterScenario]
    public function resetMocks(): void
    {
        try {
            $this->verifyExpectations();
        } finally {
            $this->clearMocks();
        }
    }

    private function verifyExpectations(): void
    {
        $container = Mockery::getContainer();

        if ($container !== null) {
            $container->mockery_verify();
        }
    }

    private function clearMocks(): void
    {
        Mockery::close();
        Facade::clearResolvedInstances();

        $app = LaravelContext::app();
        $app->forgetInstance('am_api_utils');
        $app->forgetInstance(HttpFactory::class);
    }
}
