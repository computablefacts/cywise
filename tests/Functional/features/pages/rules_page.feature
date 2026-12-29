Feature: Security rules page

  Scenario: Security rules page lists rules and opens the editor
    Given I am signed in as a user of a fresh tenant
    And an existing osquery rule for the current user
    When I visit "/rules"
    Then the response status is 200
    And the response contains "Security Rules"
    And the response contains "Osquery rules run by the agent on your servers to detect suspicious activity."
    And the response contains "New rule"
    And the response contains "{{existing_rule_display_name}}"
    And the response contains a link to "/rules-editor"
    When I visit "/rules-editor?rule_id={{existing_rule_id}}"
    Then the response status is 200
    And the response contains "Edit rule"
    And the response contains "Cancel"
    And the response contains "Save"
    And the response contains "Indicators of Compromise"
    And the response contains "{{existing_rule_display_name}}"
