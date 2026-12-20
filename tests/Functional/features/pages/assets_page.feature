Feature: Assets page

  Scenario: Asset rows render with tags and vulnerabilities
    Given I am signed in as a user of a fresh tenant
    And the asset "example-list.com" is monitored with vulnerabilities "" and tags ""
    And the asset "www.example-list.com" is monitored with vulnerabilities "high" and tags "prod,web"
    And the asset "api.example-list.com" is monitored with vulnerabilities "medium,medium" and tags ""
    And the asset "blog.example-list.com" is monitored with vulnerabilities "" and tags ""
    And the asset "dev.example-list.com" is unmonitored with vulnerabilities "" and tags ""
    When I visit "/assets"
    Then the response status is 200
    And the response row for asset "www.example-list.com" contains "www.example-list.com"
    And the response row for asset "www.example-list.com" contains "prod"
    And the response row for asset "www.example-list.com" contains "web"
    And the response row for asset "www.example-list.com" matches ">\s*1\s*</span>"
    And the response contains the texts in order:
      | www.example-list.com |
      | api.example-list.com |
      | blog.example-list.com |
      | dev.example-list.com |

  Scenario: Asset panel is loaded on demand
    Given I am signed in as a user of a fresh tenant
    And the asset "www.panel-test.com" is monitored with vulnerabilities "high" and tags "prod,web"
    And I remember the asset id of "www.panel-test.com" as "asset_id"
    When I visit "/assets"
    Then the response status is 200
    And the response contains "www.panel-test.com"
    And the response does not contain "stop-monitoring-{{asset_id}}"
    And the response does not contain "share-asset-{{asset_id}}"
    When I visit "/assets/{{asset_id}}/panel"
    Then the response status is 200
    And the response contains "www.panel-test.com"
    And the response contains "prod"
    And the response contains "web"
    And the response contains "stop-monitoring-{{asset_id}}"
    And the response contains "restart-scan-{{asset_id}}"
    And the response contains "share-asset-{{asset_id}}"

  Scenario: Asset panel of another tenant is not found
    Given I am signed in as a user of a fresh tenant
    And the asset "www.panel-test.com" is monitored with vulnerabilities "high" and tags "prod"
    And I remember the asset id of "www.panel-test.com" as "asset_id"
    And I am signed in as a user of another fresh tenant
    When I visit "/assets/{{asset_id}}/panel"
    Then the response status is 404
