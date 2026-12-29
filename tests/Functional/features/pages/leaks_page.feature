Feature: Leaks page

  Scenario: Empty leaks page
    Given I am signed in as a user of a fresh tenant
    When I visit "/leaks"
    Then the response status is 200
    And the response contains "Leaks"
    And the response contains "Credentials of your domains found in data leaks and infostealer logs."
    And the response contains "0 leaked credentials"
    And the response contains "Good job! No passwords to change."

  Scenario: Leaks page lists leaked credentials
    Given I am signed in as a user of a fresh tenant
    And a leak exists for "user@example.com" on "http://example.com/login"
    When I visit "/leaks"
    Then the response status is 200
    And the response contains "1 leaked credential"
    And the response contains "1 leaked or compromised"
    And the response contains "user@example.com"
    And the response contains "http://example.com/login"
    And the response contains "secret123"
    And the response contains "infostealer log"
