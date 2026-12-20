Feature: Discover assets

  Scenario: Discover subdomains for a domain
    Given I am signed in as a tenant 1 user
    And the vulnerability scanner expects a discovery for "example.com" returning subdomains "www1.example.com,www1.example.com,www2.example.com"
    When I call the RPC procedure "assets@discover" with:
      | domain | example.com |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.subdomains | ["www1.example.com","www1.example.com","www2.example.com"] |
    And the external service expectations are met
