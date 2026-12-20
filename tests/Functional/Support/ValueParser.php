<?php

namespace Tests\Functional\Support;

final class ValueParser
{
    public static function parse(?string $value): mixed
    {
        $value = Variables::resolve($value);

        if (! is_string($value) || trim($value) === '') {
            return $value;
        }

        $trimmed = trim($value);
        $decoded = json_decode($trimmed, true);

        if (json_last_error() === JSON_ERROR_NONE && (
            $trimmed === 'null'
            || $trimmed === 'true'
            || $trimmed === 'false'
            || is_numeric($trimmed)
            || str_starts_with($trimmed, '[')
            || str_starts_with($trimmed, '{')
            || str_starts_with($trimmed, '"')
        )) {
            return $decoded;
        }

        return $value;
    }
}
