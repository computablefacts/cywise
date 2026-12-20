Feature: Remote actions

  Scenario: Admin can create a remote action
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "remoteactions@create" with:
      | name              | admin_remote_action              |
      | description       | Action created by admin          |
      | url               | https://example.com/hook         |
      | headers           | {"Authorization":"Bearer token"} |
      | schema            | {"type":"object"}                |
      | payload_template  | {"hello":"world"}                |
      | response_template | ok                               |
      | examples          | []                               |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"action": {"id": null, "created_by": null, "name": null, "description": null, "url": null, "headers": null, "schema": null, "payload_template": null, "response_template": null, "examples": null, "created_at": null, "updated_at": null}}}
      """
    And the table "cb_remote_actions" contains a row with:
      | name       | admin_remote_action |
      | created_by | null                |

  Scenario: Tenant user can create a remote action
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "remoteactions@create" with:
      | name        | tenant_remote_action          |
      | description | Action created by tenant user |
      | url         | https://example.com/hook      |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.action.name | tenant_remote_action |
    And the table "cb_remote_actions" contains a row created by the current user with:
      | name | tenant_remote_action |

  Scenario: Admin can delete admin-created and tenant-created remote actions
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "remoteactions@create" with:
      | name        | admin_action_to_delete |
      | description | To be deleted by admin |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "admin_action_id"
    Given I am signed in as a second tenant 1 user
    When I call the RPC procedure "remoteactions@create" with:
      | name        | tenant_action_to_delete |
      | description | To be deleted by admin  |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "tenant_action_id"
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "remoteactions@delete" with:
      | action_id | {{admin_action_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the table "cb_remote_actions" does not contain a row with:
      | id | {{admin_action_id}} |
    When I call the RPC procedure "remoteactions@delete" with:
      | action_id | {{tenant_action_id}} |
    Then the RPC call succeeds
    And the table "cb_remote_actions" does not contain a row with:
      | id | {{tenant_action_id}} |

  Scenario: Tenant user can delete own tenant actions but not admin-created or other-tenant actions
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "remoteactions@create" with:
      | name        | admin_action_protected |
      | description | Admin created          |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "admin_action_id"
    Given I am no longer a Cywise admin
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t1_action_one |
      | description | T1 user1      |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "t1_action_one_id"
    Given I am signed in as a second tenant 1 user
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t1_action_two |
      | description | T1 user2      |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "t1_action_two_id"
    Given I am signed in as a tenant 2 user
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t2_action |
      | description | T2 user   |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "t2_action_id"
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "remoteactions@delete" with:
      | action_id | {{t1_action_one_id}} |
    Then the RPC call succeeds
    And the table "cb_remote_actions" does not contain a row with:
      | id | {{t1_action_one_id}} |
    When I call the RPC procedure "remoteactions@delete" with:
      | action_id | {{t1_action_two_id}} |
    Then the RPC call succeeds
    And the table "cb_remote_actions" does not contain a row with:
      | id | {{t1_action_two_id}} |
    When I call the RPC procedure "remoteactions@delete" with:
      | action_id | {{admin_action_id}} |
    Then the RPC call succeeds
    And the table "cb_remote_actions" contains a row with:
      | id | {{admin_action_id}} |
    When I call the RPC procedure "remoteactions@delete" with:
      | action_id | {{t2_action_id}} |
    Then the RPC call succeeds
    And the table "cb_remote_actions" contains a row with:
      | id | {{t2_action_id}} |

  Scenario: Active at tenant level, all tenant users see the remote action
    Given I am signed in as a tenant 1 user
    And I remember the current user tenant id as "tenant_id"
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t1_global_action |
      | description | Action visible pour le tenant 1 |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    And I store the RPC response value "result.action.id" as "action_id"
    When I call the RPC procedure "remoteactions@saveSettings" with:
      | scope_type | tenant |
      | scope_id   | {{tenant_id}} |
      | actions    | ["t1_global_action"] |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the action "t1_global_action" is enabled for the user "user@tenant1.com"
    And the action "t1_global_action" is enabled for the user "user2@tenant1.com"
    And the action "t1_global_action" is not enabled for the user "user@tenant2.com"

  Scenario: Active at tenant level but disabled for a user
    Given I am signed in as a tenant 1 user
    And I remember the current user tenant id as "tenant_id"
    And I remember the second tenant 1 user id as "user2_id"
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t1_partially_disabled_action |
      | description | Action activée tenant mais off pour un user |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    When I call the RPC procedure "remoteactions@saveSettings" with:
      | scope_type | tenant |
      | scope_id   | {{tenant_id}} |
      | actions    | ["t1_partially_disabled_action"] |
    Then the RPC call succeeds
    When I call the RPC procedure "remoteactions@saveSettings" with:
      | scope_type | user |
      | scope_id   | {{user2_id}} |
      | actions    | [] |
    Then the RPC call succeeds
    And the action "t1_partially_disabled_action" is enabled for the user "user@tenant1.com"
    And the action "t1_partially_disabled_action" is not enabled for the user "user2@tenant1.com"

  Scenario: Disabled at tenant level, no tenant user sees the remote action
    Given I am signed in as a tenant 1 user
    And I remember the current user tenant id as "tenant_id"
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t1_disabled_action |
      | description | Action à désactiver pour le tenant 1 |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    When I call the RPC procedure "remoteactions@saveSettings" with:
      | scope_type | tenant |
      | scope_id   | {{tenant_id}} |
      | actions    | [] |
    Then the RPC call succeeds
    And the action "t1_disabled_action" is not enabled for the user "user@tenant1.com"
    And the action "t1_disabled_action" is not enabled for the user "user2@tenant1.com"

  Scenario: Disabled at tenant level but enabled for a user
    Given I am signed in as a tenant 1 user
    And I remember the current user tenant id as "tenant_id"
    And I remember the second tenant 1 user id as "user2_id"
    When I call the RPC procedure "remoteactions@create" with:
      | name        | t1_user_enabled_action |
      | description | Action désactivée pour le tenant mais activée pour un utilisateur |
      | url         | https://example.com/hook |
    Then the RPC call succeeds
    When I call the RPC procedure "remoteactions@saveSettings" with:
      | scope_type | tenant |
      | scope_id   | {{tenant_id}} |
      | actions    | [] |
    Then the RPC call succeeds
    When I call the RPC procedure "remoteactions@saveSettings" with:
      | scope_type | user |
      | scope_id   | {{user2_id}} |
      | actions    | ["t1_user_enabled_action"] |
    Then the RPC call succeeds
    And the action "t1_user_enabled_action" is not enabled for the user "user@tenant1.com"
    And the action "t1_user_enabled_action" is enabled for the user "user2@tenant1.com"
