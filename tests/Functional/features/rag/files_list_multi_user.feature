Feature: List files per user

  Scenario: User 1 can see files created by user 2 in a shared collection
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And 1 files exist in the collection
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 1 items

  Scenario: User 1 can see files from all tenant users in a shared collection
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And 1 files exist in the collection
    And I am signed in as a tenant 1 user
    And 1 files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 2 items

  Scenario: User 1 cannot see user 2 private collection files
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And 1 files exist in the collection
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 0 items

  Scenario: User 1 cannot see files from a different tenant
    Given I am signed in as a tenant 2 user
    And a collection named "tenant2-docs" exists
    And 1 files exist in the collection
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 0 items
