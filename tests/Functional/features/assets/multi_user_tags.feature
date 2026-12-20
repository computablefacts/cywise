Feature: Multi-user asset tags

  Scenario: List tags depends on user
    Given I am signed in as a tenant 1 user
    And the asset "www.example.com" exists
    And the asset "www.example.com" has the tags "tag1,tag2"
    And I am signed in as a tenant 2 user
    And the asset "www.example2.com" exists
    And the asset "www.example2.com" has the tags "tag3,tag4,tag5"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@listTags"
    Then the RPC call succeeds
    And the RPC response contains:
      | result.tags | ["tag1","tag2"] |
    When I am signed in as a tenant 2 user
    And I call the RPC procedure "assets@listTags"
    Then the RPC call succeeds
    And the RPC response contains:
      | result.tags | ["tag3","tag4","tag5"] |
