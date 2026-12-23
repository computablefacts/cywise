Feature: Registration

  Scenario: Register with the name of a deleted account
    Given a deleted account named "Jean Dupont"
    When a visitor registers with the name "Jean Dupont" and the email "new@example.com"
    Then the account "new@example.com" exists
    And the visitor is redirected to the dashboard

  Scenario: Register with the name of an active account
    Given an active account named "Jean Dupont"
    When a visitor registers with the name "Jean Dupont" and the email "new@example.com"
    Then the account "new@example.com" exists
    And the visitor is redirected to the dashboard

  Scenario: Register with a name that is too long
    When a visitor registers with a name of 192 characters and the email "new@example.com"
    Then the page displays a validation error on the name
    And the account "new@example.com" does not exist
