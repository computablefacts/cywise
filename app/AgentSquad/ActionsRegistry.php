<?php

namespace App\AgentSquad;

use App\AgentSquad\Actions\AbstractAction;
use App\AgentSquad\Actions\QueryKnowledgeBase;
use App\AgentSquad\Actions\QueryTables;
use App\Models\ActionSetting;
use App\Models\User;

class ActionsRegistry
{
    /**
     * Returns a map of action name => AbstractAction
     */
    public static function all(): array
    {
        // Add new actions here to make them configurable in the UI
        $classes = [
            QueryKnowledgeBase::class,
            QueryTables::class,
        ];

        $map = [];

        foreach ($classes as $cls) {
            /** @var AbstractAction $inst */
            $inst = new $cls();
            $map[$inst->name()] = $inst;
        }

        $actions = \App\Models\RemoteAction::all();

        foreach ($actions as $action) {
            $inst = new \App\AgentSquad\Actions\RemoteAction($action);
            $map[$inst->name()] = $inst;
        }
        return $map;
    }

    /**
     * Only remote actions that are global (created_by is null) or created by a user in the same tenant are loaded.
     * @return array<AbstractAction>
     */
    public static function enabledFor(User $user): array
    {
        $actions = self::all();
        $result = [];
        $tenantId = $user->tenant_id;

        // Fetch settings for user and tenant in one shot
        $settings = ActionSetting::query()
            ->where(function ($q) use ($user, $tenantId): void {
                $q->where(function ($q2) use ($tenantId): void {
                    $q2->where('scope_type', 'tenant')->where('scope_id', $tenantId);
                })->orWhere(function ($q3) use ($user): void {
                    $q3->where('scope_type', 'user')->where('scope_id', $user->id);
                });
            })
            ->get()
            ->groupBy(fn($row) => "{$row->scope_type}#{$row->action}");

        foreach ($actions as $name => $action) {

            // user override
            $userKey = 'user#' . $name;
            $enabled = true; // default

            if (isset($settings[$userKey])) {
                $enabled = (bool)($settings[$userKey][0]->enabled ?? true);
            } else {
                $tenantKey = 'tenant#' . $name;
                if (isset($settings[$tenantKey])) {
                    $enabled = (bool)($settings[$tenantKey][0]->enabled ?? true);
                }
            }
            if ($enabled) {
                $result[] = $action;
            }
        }
        return $result;
    }
}
