Feature: Inventory page

  Scenario: Empty inventory page shows the onboarding message
    Given I am signed in as a user of a fresh tenant
    When I visit "/assets"
    Then the response status is 200
    And the response contains "No asset yet. Add a domain or an IP address from the top bar."

  Scenario: Inventory page filters assets by status
    Given I am signed in as a user of a fresh tenant
    And the asset "www.example.com" exists
    And the asset "dev.example.com" exists
    And I remember the asset id of "www.example.com" as "asset_id"
    When I call the RPC procedure "assets@monitor" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    When I visit "/assets?status=monitored"
    Then the response status is 200
    And the response contains "www.example.com"
    And the response does not contain "dev.example.com"
    When I visit "/assets?status=monitorable"
    Then the response status is 200
    And the response contains "dev.example.com"
    And the response does not contain "www.example.com"

  Scenario: Inventory page shows the agents tab
    Given I am signed in as a user of a fresh tenant
    When I visit "/assets?tab=agents"
    Then the response status is 200
    And the response contains "Assets"
    And the response contains "Agents"
