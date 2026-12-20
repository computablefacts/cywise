Feature: Contexts and step library

  Scenario: A signed-in user calls an RPC procedure
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@create" with:
      | asset | www.example.com |
      | watch | false           |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.asset.asset | www.example.com |
      | result.asset.type  | DNS             |
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"asset": {"asset": null, "is_monitored": null, "status": null, "tags": null, "tld": null, "type": null, "uid": null}}}
      """

  Scenario: The database context checks rows
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@create" with:
      | asset | www.example.com |
      | watch | false           |
    Then the table "am_assets" contains a row with:
      | asset        | www.example.com |
      | is_monitored | false           |
    And the table "am_assets" contains 1 row
    And the table "am_assets" does not contain a row with:
      | asset | missing.example.com |

  Scenario: The mock context mocks the vulnerability scanner
    Given I am signed in as a tenant 1 user
    And the vulnerability scanner expects a discovery for "example.com" returning subdomains "www1.example.com,www2.example.com"
    When I call the RPC procedure "assets@discover" with:
      | domain | example.com |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.subdomains | ["www1.example.com","www2.example.com"] |
    And the external service expectations are met

  Scenario: The mock context mocks an HTTP service
    Given the HTTP service "https://example.com/api" returns:
      """
      {"ok": true}
      """
    When I call the HTTP service "https://example.com/api"
    Then the HTTP service received 1 requests

  Scenario: Mocks are reset between scenarios
    Then the HTTP service received no request
