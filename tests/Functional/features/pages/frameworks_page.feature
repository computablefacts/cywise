Feature: Frameworks page

  Scenario: Frameworks page lists available frameworks
    Given I am signed in as a user of a fresh tenant
    When I visit "/frameworks"
    Then the response status is 200
    And the response contains "Frameworks"
    And the response contains "Security frameworks and standards. Load one to make it available to CyberBuddy."
    And the response contains "Search"
    And the response contains "Provider"
    And the response contains "Framework"
    And the response contains "Version"
    And the response contains "Language"
    And the response contains "ANSSI"
    And the response contains "OWASP"
