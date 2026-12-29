Feature: List leaks

  Scenario: Leaks list can be filtered by asset name
    Given I am signed in as a tenant 1 user
    And the asset "example.com" exists
    And the asset "other.org" exists
    And a leak exists for "user@example.com" on "http://example.com/login"
    And a leak exists for "admin@other.org" on "https://other.org"
    When I call the RPC procedure "leaks@list" with:
      | asset | example.com |
    Then the RPC call succeeds
    And the RPC response list "result.leaks" has 1 items
    And the RPC response contains the JSON fragment:
      """
      {"email": "user@example.com"}
      """
    When I call the RPC procedure "leaks@list" with:
      | asset | other.org |
    Then the RPC call succeeds
    And the RPC response list "result.leaks" has 1 items
    And the RPC response contains the JSON fragment:
      """
      {"email": "admin@other.org"}
      """

  Scenario: Leaks list can be filtered by asset_id
    Given I am signed in as a tenant 1 user
    And the asset "example.com" exists
    And I remember the asset id of "example.com" as "asset_id"
    And a leak exists for "user@example.com" on "http://example.com/login"
    When I call the RPC procedure "leaks@list" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response list "result.leaks" has 1 items
    And the RPC response contains the JSON fragment:
      """
      {"email": "user@example.com"}
      """
