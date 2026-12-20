<?php

namespace Tests\Functional\Contexts;

use Behat\Behat\Context\Context;
use Behat\Step\DataTable;
use Behat\Step\Then;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Assert;
use Tests\Functional\Support\ValueParser;

final class DatabaseContext implements Context
{
    #[Then('the table :table contains a row with:')]
    public function assertTableContainsRow(string $table, DataTable $values): void
    {
        $where = $this->toWhere($values);

        Assert::assertTrue(
            DB::table($table)->where($where)->exists(),
            "The table {$table} does not contain a matching row."
        );
    }

    #[Then('the table :table contains a row created by the current user with:')]
    public function assertTableContainsRowCreatedByCurrentUser(string $table, DataTable $values): void
    {
        $where = ['created_by' => Auth::id()] + $this->toWhere($values);

        Assert::assertTrue(
            DB::table($table)->where($where)->exists(),
            "The table {$table} does not contain a matching row."
        );
    }

    #[Then('the table :table does not contain a row with:')]
    public function assertTableDoesNotContainRow(string $table, DataTable $values): void
    {
        $where = $this->toWhere($values);

        Assert::assertFalse(
            DB::table($table)->where($where)->exists(),
            "The table {$table} contains a matching row."
        );
    }

    #[Then('the table :table contains :count row')]
    #[Then('the table :table contains :count rows')]
    public function assertTableRowCount(string $table, string $count): void
    {
        Assert::assertSame((int) $count, DB::table($table)->count());
    }

    private function toWhere(DataTable $values): array
    {
        $where = [];

        foreach ($values->asMap() as $column => $value) {
            $where[$column] = ValueParser::parse($value);
        }

        return $where;
    }
}
