<?php

namespace Tests\Functional\Support;

final class Variables
{
    private static array $values = [];

    public static function set(string $name, mixed $value): void
    {
        self::$values[$name] = $value;
    }

    public static function get(string $name): mixed
    {
        return self::$values[$name] ?? null;
    }

    public static function clear(): void
    {
        self::$values = [];
    }

    public static function resolve(mixed $value): mixed
    {
        if (! is_string($value)) {
            return $value;
        }

        if (preg_match('/^\{\{([a-zA-Z0-9_]+)\}\}$/', $value, $matches) === 1) {
            return self::get($matches[1]);
        }

        return preg_replace_callback(
            '/\{\{([a-zA-Z0-9_]+)\}\}/',
            fn (array $matches) => (string) self::get($matches[1]),
            $value
        );
    }
}
