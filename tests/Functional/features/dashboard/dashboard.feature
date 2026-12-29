Feature: Dashboard

  Scenario: First visit shows the onboarding
    Given I am signed in as a user of a fresh tenant
    When I visit "/dashboard"
    Then the response status is 200
    And the response contains "Welcome to Cywise,"
    And the response contains "Monitor a domain or an IP address"
    And the response contains "Protect a server"
    And the response contains "Your dashboard activates as soon as the server reports its first data."
    And the response contains "Do you have a question related to Cyber?"
    And the response contains "Monitor a domain or an IP address…"
    And the response contains "Install an agent"
    And the response contains "Configuration"
    And the response contains "Administration"
    And the response contains "Data Management"
    And the response contains "Log out"
    And the response contains a link to "/cyberbuddy"
    And the response contains a link to "/assets"
    And the response contains a link to "/vulnerabilities"
    And the response contains a link to "/leaks"
    And the response contains a link to "/events"
    And the response contains a link to "/notes-and-memos"
    And the response contains a link to "/rules"
    And the response contains a link to "/sca"
    And the response contains a link to "/frameworks"
    And the response contains a link to "/tables"
    And the response contains a link to "/collections"
    And the response contains a link to "/documents"
    And the response contains a link to "/chunks"
    And the response contains a link to "/scheduled-tasks"
    And the response contains a link to "/prompts"
    And the response contains a link to "/actions"
    And the response contains a link to "/shares"
    And the response contains a link to "/users"
    And the response contains a link to "/roles-and-permissions"
    And the response contains a link to "/traces"
    And the response contains a link to "/documentation"
    And the response contains a link to "/changelog"
    And the response contains a link to "/notifications"
    And the response contains a link to "/settings/profile"

  Scenario: Dashboard shows the security overview once data exists
    Given I am signed in as a user of a fresh tenant
    And 3 high vulnerabilities exist for a monitored asset
    And a leak exists for "user@example.com" on "http://example.com/login"
    And the user has a server with an osquery rule
    And an osquery event exists
    When I visit "/dashboard"
    Then the response status is 200
    And the response contains "Here is the security status of your perimeter."
    And the response contains "Monitored assets"
    And the response contains "High vulnerabilities"
    And the response contains "Medium vulnerabilities"
    And the response contains "Low vulnerabilities"
    And the response contains "Top 5 vulnerabilities to fix"
    And the response contains "Top 5 events to investigate"
    And the response contains "Latest data leaks"
    And the response contains "user@example.com"

  Scenario: Sidebar shows the Metrics link when the user has a performa domain
    Given I am signed in as a user of a fresh tenant
    And the current user has a performa domain
    When I visit "/dashboard"
    Then the response status is 200
    And the response contains "Metrics"
    And the response contains a link to "metrics.example.com"
