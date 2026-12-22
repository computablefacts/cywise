Feature: Translate alerts

  Scenario: AI error during a translation
    Given I am signed in as a tenant 1 user
    And 1 low vulnerabilities with title "Outdated nginx" exist for a monitored asset
    And the AI service fails with "Rate limited, retry later"
    When I visit "/vulnerabilities"
    Then the response status is 200
    And the response contains "Outdated nginx"
    And the response does not contain "Rate limited, retry later"

  Scenario: Translation resumes after an error
    Given I am signed in as a tenant 1 user
    And 1 low vulnerabilities with title "Outdated nginx" exist for a monitored asset
    And the AI service fails with "Rate limited, retry later"
    And I visit "/vulnerabilities"
    And the AI service answers "Version de nginx obsolète"
    When I visit "/vulnerabilities"
    Then the response status is 200
    And the response contains "Version de nginx obsolète"
    And the response does not contain "Rate limited, retry later"

  Scenario: Erroneous translation already stored
    Given I am signed in as a tenant 1 user
    And 1 low vulnerabilities with title "Outdated nginx" exist for a monitored asset
    And the stored translation of "Outdated nginx" is "Rate limited, retry later"
    And the AI service answers "Version de nginx obsolète"
    When the erroneous translations are purged
    And I visit "/vulnerabilities"
    Then the response status is 200
    And the response contains "Version de nginx obsolète"
    And the response does not contain "Rate limited, retry later"
