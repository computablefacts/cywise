<?php

namespace Tests\Functional\Contexts;

use Behat\Behat\Context\Context;
use Behat\Step\DataTable;
use Behat\Step\DocString;
use Behat\Step\Then;
use Behat\Step\When;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\ValueParser;
use Tests\Functional\Support\Variables;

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

    #[Then('the RPC call fails')]
    public function assertCallFails(): void
    {
        Assert::assertArrayHasKey('error', $this->response);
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

    #[Then('the RPC response contains the JSON fragment:')]
    public function assertResponseFragment(DocString $fragment): void
    {
        $expected = json_decode((string) Variables::resolve($fragment->getContent()), true);

        Assert::assertIsArray($expected, 'The expected fragment must be valid JSON.');
        Assert::assertTrue(
            $this->containsFragment($this->response, $expected),
            'The RPC response does not contain the expected fragment.'
        );
    }

    #[Then('the RPC response does not contain the JSON fragment:')]
    public function assertResponseDoesNotContainFragment(DocString $fragment): void
    {
        $expected = json_decode((string) Variables::resolve($fragment->getContent()), true);

        Assert::assertIsArray($expected, 'The expected fragment must be valid JSON.');
        Assert::assertFalse(
            $this->containsFragment($this->response, $expected),
            'The RPC response contains the unexpected fragment.'
        );
    }

    #[Then('the RPC response contains the JSON fragments:')]
    public function assertResponseFragments(DocString $fragments): void
    {
        $expected = json_decode((string) Variables::resolve($fragments->getContent()), true);

        Assert::assertIsArray($expected, 'The expected fragments must be valid JSON.');

        foreach ($expected as $fragment) {
            Assert::assertTrue(
                $this->containsFragment($this->response, $fragment),
                'The RPC response does not contain an expected fragment.'
            );
        }
    }

    #[Then('the RPC response error data contains:')]
    public function assertErrorDataContains(DataTable $values): void
    {
        $data = $this->response['error']['data'] ?? [];

        Assert::assertIsArray($data);

        foreach ($values->asMap() as $key => $value) {
            Assert::assertArrayHasKey($key, $data);
            Assert::assertEquals(ValueParser::parse($value), $data[$key]);
        }
    }

    #[Then('I store the RPC response value :path as :name')]
    public function storeResponseValue(string $path, string $name): void
    {
        Variables::set($name, data_get($this->response, $path));
    }

    #[Then('the RPC response list :path has :count items')]
    public function assertResponseListCount(string $path, string $count): void
    {
        $value = data_get($this->response, $path);

        Assert::assertIsArray($value);
        Assert::assertCount((int) $count, $value);
    }

    #[Then('the RPC response list :path has :key values:')]
    public function assertResponseListValues(string $path, string $key, DocString $values): void
    {
        $list = data_get($this->response, $path);

        Assert::assertIsArray($list);

        $actual = array_map(fn ($item) => data_get($item, $key), $list);
        $expected = json_decode((string) Variables::resolve($values->getContent()), true);

        Assert::assertIsArray($expected);
        Assert::assertSame($expected, $actual);
    }

    #[Then('the RPC response value :path has keys:')]
    public function assertResponseValueHasKeys(string $path, DataTable $keys): void
    {
        $value = data_get($this->response, $path);

        Assert::assertIsArray($value);

        $expected = array_map(fn (array $row) => $row[0], $keys->asLists());
        $actual = array_keys($value);

        sort($expected);
        sort($actual);

        Assert::assertSame($expected, $actual);
    }

    #[Then('the RPC response value :path contains :text')]
    public function assertResponseValueContains(string $path, string $text): void
    {
        Assert::assertStringContainsString($text, (string) data_get($this->response, $path));
    }

    #[Then('the RPC response value :path ends with :text')]
    public function assertResponseValueEndsWith(string $path, string $text): void
    {
        Assert::assertStringEndsWith($text, (string) data_get($this->response, $path));
    }

    #[Then('the RPC response has the structure:')]
    public function assertResponseStructure(DocString $structure): void
    {
        $expected = json_decode((string) Variables::resolve($structure->getContent()), true);

        Assert::assertIsArray($expected, 'The expected structure must be valid JSON.');
        $this->assertStructure($expected, $this->response);
    }

    private function containsFragment(mixed $actual, mixed $fragment): bool
    {
        if ($this->matchesFragment($actual, $fragment)) {
            return true;
        }

        if (! is_array($actual)) {
            return false;
        }

        foreach ($actual as $value) {
            if ($this->containsFragment($value, $fragment)) {
                return true;
            }
        }

        return false;
    }

    private function matchesFragment(mixed $actual, mixed $fragment): bool
    {
        if (! is_array($fragment)) {
            return $actual == $fragment;
        }

        if (! is_array($actual)) {
            return false;
        }

        if (array_is_list($fragment)) {
            return $actual == $fragment;
        }

        foreach ($fragment as $key => $value) {
            if (! array_key_exists($key, $actual)) {
                return false;
            }

            if (! $this->matchesFragment($actual[$key], $value)) {
                return false;
            }
        }

        return true;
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
