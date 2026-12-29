<?php

use Behat\Config\Config;
use Behat\Config\Extension;
use Behat\Config\Profile;
use Behat\Config\Suite;
use Behat\PHPUnitAssertionsExtension\BehatPHPUnitAssertionsExtension;
use Tests\Functional\Contexts\AiContext;
use Tests\Functional\Contexts\AssetContext;
use Tests\Functional\Contexts\CyberBuddyContext;
use Tests\Functional\Contexts\DashboardContext;
use Tests\Functional\Contexts\DatabaseContext;
use Tests\Functional\Contexts\EventContext;
use Tests\Functional\Contexts\FileContext;
use Tests\Functional\Contexts\LaravelContext;
use Tests\Functional\Contexts\LeakContext;
use Tests\Functional\Contexts\MockContext;
use Tests\Functional\Contexts\OsqueryContext;
use Tests\Functional\Contexts\OssecContext;
use Tests\Functional\Contexts\PageContext;
use Tests\Functional\Contexts\RecipeContext;
use Tests\Functional\Contexts\RegistrationContext;
use Tests\Functional\Contexts\RemoteActionContext;
use Tests\Functional\Contexts\ReportContext;
use Tests\Functional\Contexts\RpcContext;
use Tests\Functional\Contexts\UserContext;
use Tests\Functional\Contexts\VulnerabilityContext;

return (new Config())
    ->withProfile(
        (new Profile('default'))
            ->withExtension(new Extension(BehatPHPUnitAssertionsExtension::class))
            ->withSuite(
                (new Suite('functional'))
                    ->withPaths('%paths.base%/tests/Functional/features')
                    ->withContexts(
                        LaravelContext::class,
                        UserContext::class,
                        AssetContext::class,
                        VulnerabilityContext::class,
                        EventContext::class,
                        FileContext::class,
                        LeakContext::class,
                        CyberBuddyContext::class,
                        DashboardContext::class,
                        OsqueryContext::class,
                        OssecContext::class,
                        PageContext::class,
                        RecipeContext::class,
                        RegistrationContext::class,
                        RemoteActionContext::class,
                        ReportContext::class,
                        RpcContext::class,
                        MockContext::class,
                        AiContext::class,
                        DatabaseContext::class,
                    )
            )
    );
