Feature: Events page

  Scenario: Empty events page
    Given I am signed in as a user of a fresh tenant
    When I visit "/events"
    Then the response status is 200
    And the response contains "Events"
    And the response contains "Activity and indicators of compromise reported by the agent on your servers over the last 2 days."
    And the response contains "All servers"
    And the response contains "All rules"
    And the response contains "Show hidden events"
    And the response contains "Filter"
    And the response contains "0 events"
    And the response contains "Good job! No indicators of compromise (IoCs) to investigate."

  Scenario: Events page lists events and filters by level
    Given I am signed in as a user of a fresh tenant
    And the user has a server with an osquery rule
    And an osquery event exists
    When I visit "/events"
    Then the response status is 200
    And the response contains "1 event"
    And the response contains "Severity medium"
    When I visit "/events?level=medium"
    Then the response status is 200
    And the response contains "1 event"
    And the response contains "Severity medium"

  Scenario: Events page shows dismissed events on demand
    Given I am signed in as a user of a fresh tenant
    And the user has a server with an osquery rule
    And an osquery event exists
    And a dismissed osquery event exists
    When I visit "/events"
    Then the response status is 200
    And the response contains "1 event"
    When I visit "/events?include_dismissed=1"
    Then the response status is 200
    And the response contains "2 events"
