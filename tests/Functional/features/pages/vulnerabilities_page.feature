Feature: Vulnerabilities page

  Scenario: Empty vulnerabilities page
    Given I am signed in as a user of a fresh tenant
    When I visit "/vulnerabilities"
    Then the response status is 200
    And the response contains "Vulnerabilities"
    And the response contains "Weaknesses found on your exposed assets, most critical first."
    And the response contains "High vulnerabilities"
    And the response contains "Medium vulnerabilities"
    And the response contains "Low vulnerabilities"
    And the response contains "0 vulnerabilities"
    And the response contains "Good job! No vulnerabilities to fix."

  Scenario: Vulnerabilities page lists alerts and filters by level
    Given I am signed in as a user of a fresh tenant
    And 3 high vulnerabilities exist for a monitored asset
    And 2 medium vulnerabilities exist for a monitored asset
    And 1 low vulnerabilities exist for a monitored asset
    When I visit "/vulnerabilities"
    Then the response status is 200
    And the response contains "6 vulnerabilities"
    And the response contains "Severity high"
    And the response contains "Severity medium"
    And the response contains "Severity low"
    When I visit "/vulnerabilities?level=high"
    Then the response status is 200
    And the response contains "3 vulnerabilities"
    And the response contains "Severity high"
    And the response does not contain "Severity medium"
    And the response does not contain "Severity low"

  Scenario: Vulnerabilities page shows the filtered empty state
    Given I am signed in as a user of a fresh tenant
    When I visit "/vulnerabilities?level=high"
    Then the response status is 200
    And the response contains "No vulnerability matches these filters."
