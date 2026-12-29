Feature: Users audit reports

  Scenario: Toggle gets audit report for self
    Given a user "user@example.com" named "User One" exists with audit report disabled
    And I am signed in as "user@example.com"
    When I call the RPC procedure "users@toggleGetsAuditReport"
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The user User One will get a weekly audit report. |
    And the table "users" contains a row with:
      | email             | user@example.com |
      | gets_audit_report | true             |

  Scenario: Toggle gets audit report with explicit false
    Given a user "user@example.com" named "User One" exists with audit report enabled
    And I am signed in as "user@example.com"
    When I call the RPC procedure "users@toggleGetsAuditReport" with:
      | gets_audit_report | false |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The user User One will get no audit report. |
    And the table "users" contains a row with:
      | email             | user@example.com |
      | gets_audit_report | false            |

  Scenario: Toggle gets audit report by user id
    Given a user "admin@example.com" named "Admin" exists with audit report enabled
    And a user "target@example.com" named "Target" exists with audit report disabled in the same tenant as "admin@example.com"
    And I am signed in as "admin@example.com"
    And I remember the user id of "target@example.com" as "target_id"
    When I call the RPC procedure "users@toggleGetsAuditReport" with:
      | user_id           | {{target_id}} |
      | gets_audit_report | true          |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The user Target will get a weekly audit report. |
    And the table "users" contains a row with:
      | id                | {{target_id}} |
      | gets_audit_report | true          |

  Scenario: Toggle gets audit report by email
    Given a user "admin@example.com" named "Admin" exists with audit report enabled
    And a user "target@example.com" named "Target" exists with audit report enabled in the same tenant as "admin@example.com"
    And I am signed in as "admin@example.com"
    When I call the RPC procedure "users@toggleGetsAuditReport" with:
      | email             | target@example.com |
      | gets_audit_report | false              |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The user Target will get no audit report. |
    And the table "users" contains a row with:
      | email             | target@example.com |
      | gets_audit_report | false              |

  Scenario: Toggle gets audit report respects tenant isolation
    Given a user "user1@example.com" named "User One" exists with audit report enabled
    And a user "user2@example.com" named "User Two" exists with audit report enabled in another tenant
    And I am signed in as "user1@example.com"
    And I remember the user id of "user2@example.com" as "user2_id"
    When I call the RPC procedure "users@toggleGetsAuditReport" with:
      | user_id | {{user2_id}} |
    Then the RPC call fails

  Scenario: Send audit report to self
    Given a user "user@example.com" named "User One" exists with audit report enabled
    And I am signed in as "user@example.com"
    And events are faked
    When I call the RPC procedure "users@sendAuditReport"
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The email report has been sent to the user User One. |
    And the audit report event was dispatched for the user "user@example.com"

  Scenario: Send audit report by user id
    Given a user "admin@example.com" named "Admin" exists with audit report enabled
    And a user "target@example.com" named "Target" exists with audit report enabled in the same tenant as "admin@example.com"
    And I am signed in as "admin@example.com"
    And I remember the user id of "target@example.com" as "target_id"
    And events are faked
    When I call the RPC procedure "users@sendAuditReport" with:
      | user_id | {{target_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The email report has been sent to the user Target. |
    And the audit report event was dispatched for the user "target@example.com"

  Scenario: Send audit report by email
    Given a user "admin@example.com" named "Admin" exists with audit report enabled
    And a user "target@example.com" named "Target" exists with audit report enabled in the same tenant as "admin@example.com"
    And I am signed in as "admin@example.com"
    And events are faked
    When I call the RPC procedure "users@sendAuditReport" with:
      | email | target@example.com |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The email report has been sent to the user Target. |
    And the audit report event was dispatched for the user "target@example.com"
