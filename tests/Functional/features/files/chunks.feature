Feature: List, update and delete chunks

  Scenario: User 1 can see shared chunks created by user 2 in the same tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And the collection has a file
    And a chunk exists in the file with text "shared chunk"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@list"
    Then the RPC call succeeds
    And the RPC response list "result.chunks" has 1 items
    And the RPC response contains:
      | result.chunks.0.text | shared chunk |

  Scenario: User 1 cannot see user 2 private collection chunks
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And the collection has a file
    And a chunk exists in the file with text "private chunk"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@list"
    Then the RPC call succeeds
    And the RPC response list "result.chunks" has 0 items

  Scenario: User 1 cannot see chunks from another tenant
    Given I am signed in as a tenant 2 user
    And a collection named "tenant2-docs" exists
    And the collection has a file
    And a chunk exists in the file with text "tenant2 chunk"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@list"
    Then the RPC call succeeds
    And the RPC response list "result.chunks" has 0 items

  Scenario: Paginates shared chunks across the tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And the collection has a file
    And a chunk exists in the file with page 1 and text "chunk a"
    And a chunk exists in the file with page 2 and text "chunk b"
    And a chunk exists in the file with page 3 and text "chunk c"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@list" with:
      | page      | 1 |
      | page_size | 2 |
    Then the RPC call succeeds
    And the RPC response list "result.chunks" has 2 items
    And the RPC response contains:
      | result.nb_pages | 2 |

  Scenario: User 1 can update a shared chunk created by user 2 in the same tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And the collection has a file
    And a chunk exists in the file with text "old text"
    And I remember the last chunk id as "chunk_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@update" with:
      | chunk_id | {{chunk_id}} |
      | value    | updated text |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | Your chunk will be updated soon! |
    And the table "cb_chunks" contains a row with:
      | id   | {{chunk_id}} |
      | text | updated text |

  Scenario: User 1 cannot update user 2 private collection chunk
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And the collection has a file
    And a chunk exists in the file with text "private chunk"
    And I remember the last chunk id as "chunk_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@update" with:
      | chunk_id | {{chunk_id}}   |
      | value    | blocked update |
    Then the RPC call fails with message "The chunk cannot be found."
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the table "cb_chunks" contains a row with:
      | id   | {{chunk_id}}  |
      | text | private chunk |

  Scenario: User 1 can delete a shared chunk created by user 2 in the same tenant
    Given I am signed in as a second tenant 1 user
    And a collection named "shared-docs" exists
    And the collection has a file
    And a chunk exists in the file with text "shared chunk"
    And I remember the last chunk id as "chunk_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@delete" with:
      | chunk_id | {{chunk_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | Your chunk will be deleted soon! |
    And the table "cb_chunks" contains a row with:
      | id         | {{chunk_id}} |
      | is_deleted | true         |

  Scenario: User 1 cannot delete user 2 private collection chunk
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And the collection has a file
    And a chunk exists in the file with text "private chunk"
    And I remember the last chunk id as "chunk_id"
    And I am signed in as a tenant 1 user
    When I call the RPC procedure "chunks@delete" with:
      | chunk_id | {{chunk_id}} |
    Then the RPC call fails with message "The chunk cannot be found."
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the table "cb_chunks" contains a row with:
      | id         | {{chunk_id}} |
      | is_deleted | false        |
