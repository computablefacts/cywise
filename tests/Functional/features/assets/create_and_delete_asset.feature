Feature: Create and delete assets

  Scenario Outline: Create and delete a valid asset
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@create" with:
      | asset | <asset> |
      | watch | false   |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"asset": {"asset": null, "is_monitored": null, "status": null, "tags": [], "tld": null, "type": null, "uid": null}}}
      """
    And the RPC response contains:
      | result.asset.asset        | <asset> |
      | result.asset.is_monitored | false   |
      | result.asset.status       | invalid |
      | result.asset.tags         | []      |
      | result.asset.tld          | <tld>   |
      | result.asset.type         | <type>  |
    And the table "am_assets" contains a row created by the current user with:
      | asset        | <asset> |
      | tld          | <tld>   |
      | type         | <type>  |
      | discovery_id | null    |
      | prev_scan_id | null    |
      | cur_scan_id  | null    |
      | next_scan_id | null    |
      | is_monitored | false   |
    And I store the RPC response value "result.asset.uid" as "asset_id"
    When I call the RPC procedure "assets@delete" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | <asset> has been removed. |
    And the table "am_assets" does not contain a row with:
      | asset | <asset> |
      | tld   | <tld>   |
      | type  | <type>  |

    Examples:
      | asset                                   | tld         | type  |
      | www.example.com                         | example.com | DNS   |
      | 93.184.215.14                           | null        | IP    |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1     | null        | IP    |
      | 157.54.9.25/28                          | null        | RANGE |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1/122 | null        | RANGE |

  Scenario Outline: Invalid assets are not created
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@create" with:
      | asset | <asset> |
      | watch | false   |
    Then the RPC call fails with message "Invalid asset : <asset>"
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """

    Examples:
      | asset          |
      | 169.254.0.0/24 |
      | FE80::/120     |
      | invalid_asset  |
      | www+example+com |
      | 18.25.36.999   |
      | 127.0.0.1      |
      | ::1            |
      | 1.2.3.4/36     |

  Scenario: Cannot delete an unknown asset id
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@delete" with:
      | asset_id | 12345 |
    Then the RPC call fails with message "Invalid params"
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the RPC response contains:
      | error.data.asset_id.0 | The selected asset id is invalid. |

  Scenario Outline: Can delete a monitored asset
    Given I am signed in as a tenant 1 user
    And the monitored asset "<asset>" exists
    And I remember the asset id of "<asset>" as "asset_id"
    When I call the RPC procedure "assets@delete" with:
      | asset_id | {{asset_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | <asset> has been removed. |

    Examples:
      | asset                                   |
      | www.example.com                         |
      | 93.184.215.14                           |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1     |
      | 157.54.9.25/28                          |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1/122 |
