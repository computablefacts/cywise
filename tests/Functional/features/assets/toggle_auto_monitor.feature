Feature: Toggle automatic monitoring of new subdomains

  Scenario: Toggle automatic monitoring of new subdomains
    Given I am signed in as a tenant 1 user
    And the asset "example.com" exists
    And the asset "example.com" has automatic monitoring of new subdomains enabled
    And I remember the asset id of "example.com" as "asset_id"
    When I call the RPC procedure "assets@toggleAutoMonitorNewSubdomains" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | New subdomains discovered for asset example.com will not be automatically monitored. |
    And the table "am_assets" contains a row with:
      | asset                       | example.com |
      | auto_monitor_new_subdomains | false       |
    When I call the RPC procedure "assets@toggleAutoMonitorNewSubdomains" with:
      | asset_id     | {{asset_id}} |
      | auto_monitor | true         |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.msg | New subdomains discovered for asset example.com will be automatically monitored. |
    And the table "am_assets" contains a row with:
      | asset                       | example.com |
      | auto_monitor_new_subdomains | true        |
