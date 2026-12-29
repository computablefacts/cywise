Feature: Scheduled tasks

  Scenario: Create a run once task
    Given I am signed in as a user of a fresh tenant
    And the HTTP service "*" returns:
      """
      {"choices":[{"message":{"content":"NO"}}]}
      """
    When I call the RPC procedure "scheduled-tasks@create" with:
      | cron     | 0 0 * * * |
      | task     | Test task |
      | run_once | true      |
    Then the RPC call succeeds
    And the table "cb_scheduled_tasks" contains a row created by the current user with:
      | task     | Test task |
      | cron     | 0 0 * * * |
      | run_once | true      |

  Scenario: Create a regular task defaults to false
    Given I am signed in as a user of a fresh tenant
    And the HTTP service "*" returns:
      """
      {"choices":[{"message":{"content":"NO"}}]}
      """
    When I call the RPC procedure "scheduled-tasks@create" with:
      | cron | 0 0 * * *         |
      | task | Test task regular |
    Then the RPC call succeeds
    And the table "cb_scheduled_tasks" contains a row created by the current user with:
      | task     | Test task regular |
      | cron     | 0 0 * * *         |
      | run_once | false             |

  Scenario: Create a task with a natural language schedule
    Given I am signed in as a user of a fresh tenant
    And the HTTP service "*" returns the sequence:
      """
      [
        {"choices":[{"message":{"content":"NO"}}]},
        {"choices":[{"message":{"content":"Task Summary"}}]}
      ]
      """
    When I call the RPC procedure "scheduled-tasks@create" with:
      | schedule | +10 minutes    |
      | task     | Check the logs |
    Then the RPC call succeeds
    And the table "cb_scheduled_tasks" contains a row created by the current user with:
      | task     | Check the logs |
      | cron     | * * * * *      |
      | run_once | true           |
