Feature: Osquery rules

  Scenario: Creates an osquery rule with minimal fields
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "osquery@create" with:
      | name        | minimal_rule |
      | category    | general      |
      | description | A minimal osquery rule. |
      | interval    | 1800         |
      | is_ioc      | false        |
      | score       | 0            |
      | platform    | windows      |
      | query       | SELECT * FROM system_info; |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"rule": {"id": null, "created_by": null, "name": null, "description": null, "comments": null, "category": null, "platform": null, "interval": null, "is_ioc": null, "score": null, "query": null, "enabled": null, "snapshot": null, "attck": null, "version": null, "created_at": null, "updated_at": null}}}
      """
    And the RPC response contains:
      | result.rule.name        | minimal_rule |
      | result.rule.category    | general      |
      | result.rule.description | A minimal osquery rule. |
      | result.rule.interval    | 1800         |
      | result.rule.is_ioc      | false        |
      | result.rule.score       | 0            |
      | result.rule.platform    | windows      |
      | result.rule.query       | SELECT * FROM system_info; |

  Scenario: Changes rule name for non Cywise admin
    Given I am signed in as a tenant 1 user
    And I remember the current user tenant id as "tenant_id"
    When I call the RPC procedure "osquery@create" with:
      | name        | standard_user_rule |
      | category    | general            |
      | description | A osquery rule created by a standard user. |
      | interval    | 3600               |
      | is_ioc      | false              |
      | score       | 0                  |
      | platform    | linux              |
      | query       | SELECT * FROM system_info; |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.rule.name | {{tenant_id}}_cywise_standard_user_rule |

  Scenario: Fails to create osquery rule without required fields
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name | invalid_rule |
    Then the RPC call fails with code -32602
    And the RPC call fails with message "Invalid params"
    And the RPC response error data contains:
      | category    | ["The category field is required."] |
      | description | ["The description field is required."] |
      | interval    | ["The interval field is required."] |
      | is_ioc      | ["The is ioc field is required."] |
      | platform    | ["The platform field is required."] |
      | query       | ["The query field is required."] |
      | score       | ["The score field is required."] |

  Scenario: Creates an ioc rule with a score
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name        | ioc_rule |
      | category    | ioc      |
      | description | An ioc osquery rule. |
      | interval    | 1800     |
      | is_ioc      | true     |
      | score       | 10       |
      | platform    | windows  |
      | query       | SELECT * FROM system_info; |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.rule.score  | 10   |
      | result.rule.is_ioc | true |

  Scenario: Fails when an ioc rule has a 0 score
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name        | ioc_rule |
      | category    | ioc      |
      | description | An ioc osquery rule. |
      | interval    | 1800     |
      | is_ioc      | true     |
      | score       | 0        |
      | platform    | windows  |
      | query       | SELECT * FROM system_info; |
    Then the RPC call fails with code 0
    And the RPC call fails with message "The score must be greater than 0 but no greater than 100 if the rule is an indicator of compromise."

  Scenario: Fails when a not ioc rule has a score different from 0
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name        | ioc_rule |
      | category    | ioc      |
      | description | An ioc osquery rule. |
      | interval    | 1800     |
      | is_ioc      | false    |
      | score       | 10       |
      | platform    | windows  |
      | query       | SELECT * FROM system_info; |
    Then the RPC call fails with code 0
    And the RPC call fails with message "The score must be 0 if the rule is not an indicator of compromise."

  Scenario: Updates an existing rule
    Given I am signed in as a tenant 1 user
    And an existing osquery rule for the current user
    When I call the RPC procedure "osquery@create" with:
      | name        | {{existing_rule_display_name}} |
      | category    | general |
      | description | A osquery rule created by a standard user. |
      | interval    | 3600    |
      | is_ioc      | false   |
      | score       | 0       |
      | platform    | linux   |
      | query       | SELECT * FROM system_info; |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.rule.id          | {{existing_rule_id}} |
      | result.rule.category    | general |
      | result.rule.description | A osquery rule created by a standard user. |
      | result.rule.interval    | 3600    |
      | result.rule.is_ioc      | false   |
      | result.rule.score       | 0       |
      | result.rule.platform    | linux   |
      | result.rule.query       | SELECT * FROM system_info; |

  Scenario: Admin can delete a rule created by a tenant user
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name        | t1_rule_delete_me |
      | category    | general           |
      | description | Tenant1 user rule |
      | interval    | 1200              |
      | is_ioc      | false             |
      | score       | 0                 |
      | platform    | linux             |
      | query       | SELECT 1;         |
    Then the RPC call succeeds
    And I store the RPC response value "result.rule.id" as "rule_id"
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "osquery@delete" with:
      | rule_id | {{rule_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The rule has been removed! |
    And the table "ynh_osquery_rules" does not contain a row with:
      | id | {{rule_id}} |

  Scenario: Admin can create and then delete its own rule
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "osquery@create" with:
      | name        | admin_owned_rule |
      | category    | general          |
      | description | Admin rule       |
      | interval    | 900              |
      | is_ioc      | false            |
      | score       | 0                |
      | platform    | windows          |
      | query       | SELECT * FROM system_info; |
    Then the RPC call succeeds
    And I store the RPC response value "result.rule.id" as "rule_id"
    And the table "ynh_osquery_rules" contains a row with:
      | id         | {{rule_id}} |
      | created_by | null        |
    When I call the RPC procedure "osquery@delete" with:
      | rule_id | {{rule_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The rule has been removed! |
    And the table "ynh_osquery_rules" does not contain a row with:
      | id | {{rule_id}} |

  Scenario: A user can update and delete rules from their tenant but not admin-created ones
    Given I am signed in as a Cywise admin
    When I call the RPC procedure "osquery@create" with:
      | name        | shared_rule |
      | category    | general     |
      | description | Admin created rule |
      | interval    | 600         |
      | is_ioc      | false       |
      | score       | 0           |
      | platform    | linux       |
      | query       | SELECT * FROM processes; |
    Then the RPC call succeeds
    And I store the RPC response value "result.rule.id" as "admin_rule_id"
    Given I am no longer a Cywise admin
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name        | tenant_rule |
      | category    | general     |
      | description | Created by user1 |
      | interval    | 700         |
      | is_ioc      | false       |
      | score       | 0           |
      | platform    | linux       |
      | query       | SELECT 2;   |
    Then the RPC call succeeds
    And I store the RPC response value "result.rule.id" as "tenant_rule_id"
    Given I am signed in as a second tenant 1 user
    When I call the RPC procedure "osquery@create" with:
      | name        | tenant_rule |
      | category    | general     |
      | description | Updated by user2 |
      | interval    | 701         |
      | is_ioc      | false       |
      | score       | 0           |
      | platform    | linux       |
      | query       | SELECT 3;   |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.rule.id          | {{tenant_rule_id}} |
      | result.rule.description | Updated by user2 |
      | result.rule.interval    | 701         |
    When I call the RPC procedure "osquery@delete" with:
      | rule_id | {{tenant_rule_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The rule has been removed! |
    And the table "ynh_osquery_rules" does not contain a row with:
      | id | {{tenant_rule_id}} |
    When I call the RPC procedure "osquery@delete" with:
      | rule_id | {{admin_rule_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The rule has been removed! |
    And the table "ynh_osquery_rules" contains a row with:
      | id | {{admin_rule_id}} |
