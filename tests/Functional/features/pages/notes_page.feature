Feature: Notes page

  Scenario: Empty notes page
    Given I am signed in as a user of a fresh tenant
    When I visit "/notes-and-memos"
    Then the response status is 200
    And the response contains "Notes &amp; Memos"
    And the response contains "Notes shared with CyberBuddy and the SOC operator, most recent first."
    And the response contains "Add a note... (press Enter to submit)"
    And the response contains "Note générale"
    And the response contains "Note dédiée à l"
    And the response contains "opérateur SOC"
    And the response contains "0 notes"
    And the response contains "No note yet."

  Scenario: Notes page lists notes
    Given I am signed in as a user of a fresh tenant
    And a note exists with subject "Security reminder" and body "Change the passwords"
    When I visit "/notes-and-memos"
    Then the response status is 200
    And the response contains "1 note"
    And the response contains "Security reminder"
    And the response contains "Change the passwords"
    And the response contains "General"
