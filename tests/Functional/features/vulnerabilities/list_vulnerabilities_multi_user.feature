Feature: List vulnerabilities per user

  Scenario: Lists vulnerabilities for current user only
    Given I am signed in as a tenant 1 user
    And 3 high vulnerabilities exist for a monitored asset
    And I am signed in as a tenant 2 user
    And 1 medium vulnerabilities exist for a monitored asset
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response list "result.high" has 3 items
    And the RPC response list "result.medium" has 0 items
    And the RPC response list "result.low" has 0 items

  Scenario: Lists vulnerabilities without duplicates
    Given I am signed in as a tenant 1 user
    And 3 high vulnerabilities with uid "dup-123" exist for a monitored asset
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response list "result.high" has 1 items
    And the RPC response list "result.high" has "uid" values:
      """
      ["dup-123"]
      """
    Given 2 high vulnerabilities with uid "dup-456" exist for a monitored asset
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response list "result.high" has 2 items
    And the RPC response list "result.high" has "uid" values:
      """
      ["dup-123","dup-456"]
      """
    Given 1 high vulnerabilities with uid "nodup" exist for a monitored asset
    When I call the RPC procedure "vulnerabilities@list"
    Then the RPC call succeeds
    And the RPC response list "result.high" has 3 items
    And the RPC response list "result.high" has "uid" values:
      """
      ["dup-123","dup-456","nodup"]
      """
