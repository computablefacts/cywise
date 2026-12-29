Feature: Traces page

  Scenario: Empty traces page
    Given I am signed in as a user of a fresh tenant
    When I visit "/traces"
    Then the response status is 200
    And the response contains "Traces"
    And the response contains "Latest HTTP and JSON-RPC calls, with their duration and status."
    And the response contains "None."

  Scenario: Traces page lists HTTP and JSON-RPC calls
    Given I am signed in as a user of a fresh tenant
    And a trace exists with verb "GET" and endpoint "/api/v2/private/endpoint"
    When I visit "/traces"
    Then the response status is 200
    And the response contains "Activity"
    And the response contains "Timestamp"
    And the response contains "Successes"
    And the response contains "Failures"
    And the response contains "GET"
    And the response contains "/api/v2/private/endpoint"
    And the response contains "assets@list"
    And the response contains "list"
    And the response contains "42"
    And the response contains "success"
