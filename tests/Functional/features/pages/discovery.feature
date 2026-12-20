Feature: Discovery

  Scenario: Discovery calls the API when the cache is empty
    Given a trial exists for domain "example.com"
    And the vulnerability scanner expects a discovery for "example.com" returning subdomains "www.example.com"
    When I post "/cyber-check/discovery" with:
      | hash | {{trial_hash}} |
    Then the response status is 200
    And the response JSON is '["www.example.com"]'
    And the cache contains discovery results '["www.example.com"]' for domain "example.com"
    And the external service expectations are met

  Scenario: Discovery uses the cache when valid
    Given a trial exists for domain "example.com"
    And the cache has discovery results '["cached.example.com"]' for domain "example.com"
    And the vulnerability scanner expects no discovery for "example.com"
    When I post "/cyber-check/discovery" with:
      | hash | {{trial_hash}} |
    Then the response status is 200
    And the response JSON is '["cached.example.com"]'
    And the external service expectations are met

  Scenario: Discovery does not overwrite user selections
    Given a trial exists for domain "example.com" with subdomains '["user.selected.com"]'
    And the vulnerability scanner expects a discovery for "example.com" returning subdomains "discovered.com"
    When I post "/cyber-check/discovery" with:
      | hash | {{trial_hash}} |
    Then the response status is 200
    And the trial has subdomains '["user.selected.com"]'
    And the external service expectations are met

  Scenario: Discovery uses the correct root domain for complex TLDs
    Given a trial exists for domain "sub.example.co.uk"
    And the vulnerability scanner expects a discovery for "sub.example.co.uk" returning subdomains "www.example.co.uk"
    When I post "/cyber-check/discovery" with:
      | hash | {{trial_hash}} |
    Then the response status is 200
    And the cache contains discovery results '["www.example.co.uk"]' for domain "example.co.uk"
    And the cache does not have discovery results for domain "co.uk"
    And the external service expectations are met
