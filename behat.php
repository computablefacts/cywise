<?php

use Behat\Config\Config;
use Behat\Config\Extension;
use Behat\Config\Profile;
use Behat\Config\Suite;
use Behat\PHPUnitAssertionsExtension\BehatPHPUnitAssertionsExtension;
use Tests\Functional\Contexts\LaravelContext;

return (new Config())
    ->withProfile(
        (new Profile('default'))
            ->withExtension(new Extension(BehatPHPUnitAssertionsExtension::class))
            ->withSuite(
                (new Suite('functional'))
                    ->withPaths('%paths.base%/tests/Functional/features')
                    ->withContexts(LaravelContext::class)
            )
    );
