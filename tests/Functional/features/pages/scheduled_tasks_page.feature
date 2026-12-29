Feature: Scheduled Tasks page

  Scenario: Empty scheduled tasks page
    Given I am signed in as a user of a fresh tenant
    When I visit "/scheduled-tasks"
    Then the response status is 200
    And the response contains "Scheduled Tasks"
    And the response contains "Recurring and one-off tasks run on your behalf."
    And the response contains "None."

  Scenario: Scheduled tasks page lists tasks
    Given I am signed in as a user of a fresh tenant
    And a scheduled task exists named "Daily backup"
    When I visit "/scheduled-tasks"
    Then the response status is 200
    And the response contains "Daily backup"
    And the response contains "Enabled"
    And the response contains "Name"
    And the response contains "Schedule"
    And the response contains "Trigger"
    And the response contains "Task"
    And the response contains "Created By"
    And the response contains "Test task"
