Feature: Monitor and unmonitor assets

  Scenario Outline: The monitoring begins
    Given I am signed in as a tenant 1 user
    And the unmonitored asset "<asset>" exists
    And I remember the asset id of "<asset>" as "asset_id"
    When I call the RPC procedure "assets@monitor" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"asset": {"asset": null, "is_monitored": null, "status": null, "tags": [], "tld": null, "type": null, "uid": null}}}
      """
    And the RPC response contains:
      | result.asset.asset        | <asset> |
      | result.asset.is_monitored | true    |
      | result.asset.status       | valid   |
    And the table "am_assets" contains a row with:
      | asset        | <asset> |
      | is_monitored | true    |

    Examples:
      | asset                                   |
      | www.example.com                         |
      | 93.184.215.14                           |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1     |
      | 157.54.9.25/28                          |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1/122 |

  Scenario: Cannot start monitoring for an unknown asset id
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@monitor" with:
      | asset_id | 12345 |
    Then the RPC call fails with message "Invalid params"
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the RPC response contains:
      | error.data.asset_id.0 | The selected asset id is invalid. |

  Scenario Outline: The monitoring stops
    Given I am signed in as a tenant 1 user
    And the monitored asset "<asset>" exists
    And I remember the asset id of "<asset>" as "asset_id"
    When I call the RPC procedure "assets@unmonitor" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"asset": {"asset": null, "is_monitored": null, "status": null, "tags": [], "tld": null, "type": null, "uid": null}}}
      """
    And the RPC response contains:
      | result.asset.asset        | <asset> |
      | result.asset.is_monitored | false   |
      | result.asset.status       | invalid |
    And the table "am_assets" contains a row with:
      | asset        | <asset> |
      | is_monitored | false   |

    Examples:
      | asset                                   |
      | www.example.com                         |
      | 93.184.215.14                           |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1     |
      | 157.54.9.25/28                          |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1/122 |

  Scenario: Cannot unmonitor an unknown asset id
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@unmonitor" with:
      | asset_id | 12345 |
    Then the RPC call fails with message "Invalid params"
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the RPC response contains:
      | error.data.asset_id.0 | The selected asset id is invalid. |
