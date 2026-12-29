Feature: List files

  Scenario: Lists files for the current user
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 2 files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"page": null, "page_size": null, "nb_pages": null, "collection": null, "files": null}}
      """
    And the RPC response list "result.files" has 2 items
    And the RPC response contains:
      | result.page       | 1    |
      | result.page_size  | 25   |
      | result.collection | null |

  Scenario: Returns an empty list when no files exist
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 0 items
    And the RPC response contains:
      | result.nb_pages | 0 |

  Scenario: Paginates files with the page parameter
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 5 files exist in the collection
    When I call the RPC procedure "files@list" with:
      | page      | 1 |
      | page_size | 3 |
    Then the RPC call succeeds
    And the RPC response list "result.files" has 3 items
    And the RPC response contains:
      | result.page | 1 |
    When I call the RPC procedure "files@list" with:
      | page      | 2 |
      | page_size | 3 |
    Then the RPC call succeeds
    And the RPC response list "result.files" has 2 items
    And the RPC response contains:
      | result.page | 2 |

  Scenario: Respects the page_size parameter
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 4 files exist in the collection
    When I call the RPC procedure "files@list" with:
      | page_size | 2 |
    Then the RPC call succeeds
    And the RPC response list "result.files" has 2 items
    And the RPC response contains:
      | result.page_size | 2 |
      | result.nb_pages  | 2 |

  Scenario: Filters files by collection name
    Given I am signed in as a tenant 1 user
    And a collection named "collection-a" exists
    And 2 files exist in the collection
    And a collection named "collection-b" exists
    And 1 files exist in the collection
    When I call the RPC procedure "files@list" with:
      | collection | collection-a |
    Then the RPC call succeeds
    And the RPC response list "result.files" has 2 items
    And the RPC response contains:
      | result.collection | collection-a |

  Scenario: Does not list deleted files
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 1 files exist in the collection
    And 1 deleted files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 1 items

  Scenario: Does not list files from deleted collections
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 1 files exist in the collection
    And a deleted collection exists
    And 1 files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 1 items

  Scenario: Does not show files from another user private collection
    Given I am signed in as a second tenant 1 user
    And a private collection exists for the current user
    And 1 files exist in the collection
    And I am signed in as a tenant 1 user
    And a collection exists
    And 1 files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 1 items

  Scenario: Shows files from the current user own private collection
    Given I am signed in as a tenant 1 user
    And a private collection exists for the current user
    And 2 files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response list "result.files" has 2 items

  Scenario: Marks embedded files as processed
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 1 embedded files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response contains:
      | result.files.0.status | processed |

  Scenario: Marks non-embedded files as processing
    Given I am signed in as a tenant 1 user
    And a collection exists
    And 1 files exist in the collection
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response contains:
      | result.files.0.status | processing |

  Scenario: Returns correct file fields
    Given I am signed in as a tenant 1 user
    And a collection named "my-collection" exists
    And a file exists in the collection with name "my-document", extension "pdf" and size "2048"
    When I call the RPC procedure "files@list"
    Then the RPC call succeeds
    And the RPC response value "result.files.0" has keys:
      | id |
      | name_normalized |
      | collection |
      | filename |
      | created_at |
      | created_by |
      | size |
      | nb_chunks |
      | nb_vectors |
      | nb_not_vectors |
      | status |
      | download_url |
    And the RPC response contains:
      | result.files.0.name_normalized | my-document    |
      | result.files.0.collection      | my-collection  |
      | result.files.0.filename        | my-document.pdf |
      | result.files.0.size            | 2048           |
