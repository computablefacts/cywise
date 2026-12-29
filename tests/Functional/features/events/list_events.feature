Feature: List and dismiss events

  Scenario: Excludes dismissed events by default
    Given I am signed in as a tenant 1 user
    And the user has a server with an osquery rule
    And an osquery event exists
    And a dismissed osquery event exists
    And a one-day time window
    When I call the RPC procedure "events@list" with:
      | min_score | 0 |
      | window    | ["{{window_start}}","{{window_end}}"] |
    Then the RPC call succeeds
    And the RPC response list "result.events" has 1 items
    And the RPC response contains the JSON fragment:
      """
      {"id": {{event_id}}}
      """
    And the RPC response does not contain the JSON fragment:
      """
      {"id": {{dismissed_event_id}}}
      """

  Scenario: Includes dismissed events when include_dismissed is true
    Given I am signed in as a tenant 1 user
    And the user has a server with an osquery rule
    And an osquery event exists
    And a dismissed osquery event exists
    And a one-day time window
    When I call the RPC procedure "events@list" with:
      | min_score         | 0    |
      | include_dismissed | true |
      | window            | ["{{window_start}}","{{window_end}}"] |
    Then the RPC call succeeds
    And the RPC response list "result.events" has 2 items
    And the RPC response contains the JSON fragments:
      """
      [{"id": {{event_id}}}, {"id": {{dismissed_event_id}}}]
      """

  Scenario: Marks an event as not dismissed
    Given I am signed in as a tenant 1 user
    And the user has a server with an osquery rule
    And a dismissed osquery event exists
    When I call the RPC procedure "events@undismiss" with:
      | event_id | {{dismissed_event_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The event has been undismissed! |
    And the table "ynh_osquery" contains a row with:
      | id        | {{dismissed_event_id}} |
      | dismissed | false                 |

  Scenario: Marks an event as dismissed
    Given I am signed in as a tenant 1 user
    And the user has a server with an osquery rule
    And an osquery event exists
    When I call the RPC procedure "events@dismiss" with:
      | event_id | {{event_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | The event has been dismissed! |
    And the table "ynh_osquery" contains a row with:
      | id        | {{event_id}} |
      | dismissed | true         |
