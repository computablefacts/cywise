Feature: Actions page

  Scenario: Actions page lists built-in and remote actions
    Given I am signed in as a user of a fresh tenant
    When I visit "/actions"
    Then the response status is 200
    And the response contains "Actions"
    And the response contains "Actions CyberBuddy may run, for everyone or per user."
    And the response contains "New action"
    And the response contains "Actions for all"
    And the response contains "User overrides"
    And the response contains "query_knowledge_base"
    And the response contains "assets@list"
    And the response contains "remote"
    And the response contains "Save"
    And the response contains a link to "/actions-editor"

  Scenario: New action editor page shows the action form
    Given I am signed in as a user of a fresh tenant
    When I visit "/actions-editor"
    Then the response status is 200
    And the response contains "Edit action"
    And the response contains "Remote action: an HTTP endpoint CyberBuddy may call."
    And the response contains "Back to actions"
    And the response contains "Name"
    And the response contains "Description"
    And the response contains "URL"
    And the response contains "Headers (JSON)"
    And the response contains "Schema (JSON)"
    And the response contains "Payload Template (JSON)"
    And the response contains "Response Template"
    And the response contains "Examples (JSON)"
    And the response contains "Save"
