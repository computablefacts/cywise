Feature: List vulnerabilities

  Scenario: Lists vulnerabilities for monitored assets
    Given I am signed in as a tenant 1 user
    And 3 high vulnerabilities exist for a monitored asset
    And 2 medium vulnerabilities exist for a monitored asset
    And 1 low vulnerabilities exist for a monitored asset
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"high": null, "medium": null, "low": null}}
      """
    And the RPC response list "result.high" has 3 items
    And the RPC response list "result.medium" has 2 items
    And the RPC response list "result.low" has 1 items

  Scenario: Lists vulnerabilities for unmonitored assets
    Given I am signed in as a tenant 1 user
    And 5 high vulnerabilities exist for an unmonitored asset
    And 1 medium vulnerabilities exist for an unmonitored asset
    And 3 low vulnerabilities exist for an unmonitored asset
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response list "result.high" has 5 items
    And the RPC response list "result.medium" has 1 items
    And the RPC response list "result.low" has 3 items

  Scenario Outline: Lists vulnerabilities only for one level
    Given I am signed in as a tenant 1 user
    And 3 high vulnerabilities exist for a monitored asset
    And 2 medium vulnerabilities exist for a monitored asset
    And 1 low vulnerabilities exist for a monitored asset
    When I call the RPC procedure "vulnerabilities@list" with:
      | level | <level> |
    Then the RPC call succeeds
    And the RPC response list "result.high" has <high> items
    And the RPC response list "result.medium" has <medium> items
    And the RPC response list "result.low" has <low> items

    Examples:
      | level  | high | medium | low |
      | high   | 3    | 0      | 0   |
      | medium | 0    | 2      | 0   |
      | low    | 0    | 0      | 1   |

  Scenario: Lists vulnerabilities for one particular asset
    Given I am signed in as a tenant 1 user
    And 3 high vulnerabilities exist for a monitored asset
    And 2 medium vulnerabilities exist for a monitored asset
    And the monitored asset "example.com" exists
    And 1 low vulnerabilities exist for the asset "example.com"
    And I remember the asset id of "example.com" as "asset_id"
    When I call the RPC procedure "vulnerabilities@list" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"high": null, "medium": null, "low": null}}
      """
    And the RPC response list "result.high" has 0 items
    And the RPC response list "result.medium" has 0 items
    And the RPC response list "result.low" has 1 items

  Scenario: Critical vulnerabilities are grouped with high vulnerabilities
    Given I am signed in as a tenant 1 user
    And 3 critical vulnerabilities exist for a monitored asset
    And 2 high vulnerabilities exist for a monitored asset
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"high": null, "medium": null, "low": null}}
      """
    And the RPC response list "result.high" has 5 items
    And the RPC response list "result.medium" has 0 items
    And the RPC response list "result.low" has 0 items

  Scenario: Hides vulnerabilities by uid
    Given I am signed in as a tenant 1 user
    And 3 medium vulnerabilities exist for a monitored asset
    And the first vulnerability is hidden by uid
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"high": null, "medium": null, "low": null}}
      """
    And the RPC response list "result.high" has 0 items
    And the RPC response list "result.medium" has 2 items
    And the RPC response list "result.low" has 0 items

  Scenario: Hides vulnerabilities by type
    Given I am signed in as a tenant 1 user
    And 3 medium vulnerabilities with type "some_type" exist for a monitored asset
    And 2 medium vulnerabilities with type "other_type" exist for a monitored asset
    And the vulnerabilities with type "some_type" are hidden
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"high": null, "medium": null, "low": null}}
      """
    And the RPC response list "result.high" has 0 items
    And the RPC response list "result.medium" has 2 items
    And the RPC response list "result.low" has 0 items

  Scenario: Hides vulnerabilities by title
    Given I am signed in as a tenant 1 user
    And 3 medium vulnerabilities with title "some_title" exist for a monitored asset
    And 2 medium vulnerabilities with title "other_title" exist for a monitored asset
    And the vulnerabilities with title "some_title" are hidden
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"high": null, "medium": null, "low": null}}
      """
    And the RPC response list "result.high" has 0 items
    And the RPC response list "result.medium" has 2 items
    And the RPC response list "result.low" has 0 items
