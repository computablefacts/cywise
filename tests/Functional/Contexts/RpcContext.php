<?php

namespace Tests\Functional\Contexts;

use Behat\Behat\Context\Context;
use Behat\Step\DataTable;
use Behat\Step\DocString;
use Behat\Step\Then;
use Behat\Step\When;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\ValueParser;

final class RpcContext implements Context
{
    private array $response = [];

    #[When('I call the RPC procedure :procedure')]
    public function callProcedure(string $procedure): void
    {
        $this->response = LaravelContext::callRpc($procedure);
    }

    #[When('I call the RPC procedure :procedure with:')]
    public function callProcedureWithParams(string $procedure, DataTable $params): void
    {
        $payload = [];

        foreach ($params->asMap() as $key => $value) {
            $payload[$key] = ValueParser::parse($value);
        }

        $this->response = LaravelContext::callRpc($procedure, $payload);
    }

    #[Then('the RPC call succeeds')]
    public function assertCallSucceeds(): void
    {
        Assert::assertArrayNotHasKey(
            'error',
            $this->response,
            'The RPC call returned an error: '.json_encode($this->response['error'] ?? null)
        );
        Assert::assertArrayHasKey('result', $this->response);
    }

    #[Then('the RPC call fails with code :code')]
    public function assertCallFailsWithCode(string $code): void
    {
        Assert::assertArrayHasKey('error', $this->response);
        Assert::assertSame((int) $code, $this->response['error']['code'] ?? null);
    }

    #[Then('the RPC call fails with message :message')]
    public function assertCallFailsWithMessage(string $message): void
    {
        Assert::assertArrayHasKey('error', $this->response);
        Assert::assertSame($message, $this->response['error']['message'] ?? null);
    }

    #[Then('the RPC response contains:')]
    public function assertResponseContains(DataTable $fragments): void
    {
        foreach ($fragments->asMap() as $path => $expected) {
            $actual = data_get($this->response, $path);
            Assert::assertEquals(ValueParser::parse($expected), $actual, "Unexpected value at {$path}.");
        }
    }

    #[Then('the RPC response has the structure:')]
    public function assertResponseStructure(DocString $structure): void
    {
        $expected = json_decode($structure->getContent(), true);

        Assert::assertIsArray($expected, 'The expected structure must be valid JSON.');
        $this->assertStructure($expected, $this->response);
    }

    private function assertStructure(array $structure, mixed $actual, string $path = 'root'): void
    {
        Assert::assertIsArray($actual, "Expected an array at {$path}.");

        if ($structure === []) {
            Assert::assertSame([], $actual, "Expected an empty array at {$path}.");
            return;
        }

        $expectedKeys = array_keys($structure);
        sort($expectedKeys);

        $actualKeys = array_keys($actual);
        sort($actualKeys);

        Assert::assertSame($expectedKeys, $actualKeys, "Unexpected keys at {$path}.");

        foreach ($structure as $key => $value) {
            if (is_array($value)) {
                $this->assertStructure($value, $actual[$key], "{$path}.{$key}");
            }
        }
    }
}
