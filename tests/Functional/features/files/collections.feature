Feature: List, update and delete collections

  Scenario: User 1 can see shared collections created by user 2 in the same tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@list"
    Then the RPC call succeeds
    And the RPC response list "result.collections" has 1 items
    And the RPC response contains:
      | result.collections.0.name | shared-docs |

  Scenario: User 1 cannot see user 2 private collection
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@list"
    Then the RPC call succeeds
    And the RPC response list "result.collections" has 0 items

  Scenario: User 1 cannot see collections from another tenant
    Given I am signed in as a tenant 2 user
    And a collection named "tenant2-docs" exists
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@list"
    Then the RPC call succeeds
    And the RPC response list "result.collections" has 0 items

  Scenario: Paginates shared collections across the tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-a" exists
    And a collection named "shared-b" exists
    And a collection named "shared-c" exists
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@list" with:
      | page      | 1 |
      | page_size | 2 |
    Then the RPC call succeeds
    And the RPC response list "result.collections" has 2 items
    And the RPC response contains:
      | result.nb_pages | 2 |

  Scenario: User 1 can update a shared collection created by user 2 in the same tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And I remember the collection id as "collection_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@update" with:
      | collection_id | {{collection_id}} |
      | priority      | 7                 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | Your collection will be updated soon! |
    And the table "cb_collections" contains a row with:
      | id       | {{collection_id}} |
      | priority | 7                 |

  Scenario: User 1 cannot update user 2 private collection
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And I remember the collection id as "collection_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@update" with:
      | collection_id | {{collection_id}} |
      | priority      | 3                 |
    Then the RPC call fails with message "The collection cannot be found."
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the table "cb_collections" contains a row with:
      | id       | {{collection_id}} |
      | priority | 0                 |

  Scenario: User 1 can delete a shared collection created by user 2 in the same tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And I remember the collection id as "collection_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@delete" with:
      | collection_id | {{collection_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | Your collection will be deleted soon! |
    And the table "cb_collections" contains a row with:
      | id         | {{collection_id}} |
      | is_deleted | true              |

  Scenario: User 1 cannot delete user 2 private collection
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And I remember the collection id as "collection_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "collections@delete" with:
      | collection_id | {{collection_id}} |
    Then the RPC call fails with message "The collection cannot be found."
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the table "cb_collections" contains a row with:
      | id         | {{collection_id}} |
      | is_deleted | false             |
