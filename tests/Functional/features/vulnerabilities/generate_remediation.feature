Feature: Generate remediation recipes

  Scenario: Recipe adapted to the vulnerability
    Given I am signed in as a tenant 1 user
    And the AI service answers "### Solution : mettre nginx à jour"
    When a scan finds the vulnerability "Outdated nginx" on a monitored asset
    Then the AI service received a remediation request about "Outdated nginx"
    When I visit "/recipe/{{alert_id}}"
    Then the response status is 200
    And the response contains "Solution : mettre nginx à jour"

  Scenario: AI error during the generation
    Given I am signed in as a tenant 1 user
    And the AI service fails with "Rate limited, retry later"
    When a scan finds the vulnerability "Outdated nginx" on a monitored asset
    And I visit "/recipe/{{alert_id}}"
    Then the response status is 200
    And the response contains "pas pu être générée"
    And the response does not contain "Rate limited, retry later"
    And the response does not contain "Download remediation script"
