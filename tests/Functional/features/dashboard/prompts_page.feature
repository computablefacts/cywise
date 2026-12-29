Feature: Prompts page

  Scenario: Prompts page lists the default prompts
    Given I am signed in as a user of a fresh tenant
    When I visit "/prompts"
    Then the response status is 200
    And the response contains "Prompts"
    And the response contains "Templates of the instructions sent to the AI. Click a template to edit it."
    And the response contains "Name"
    And the response contains "Length"
    And the response contains "Created At"
    And the response contains "Created By"
    And the response contains "default_answer_question"
    And the response contains "default_orchestrator"
    And the response contains "Show the text"
    And the response contains "Delete"
