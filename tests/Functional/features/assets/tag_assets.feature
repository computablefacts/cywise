Feature: Tag assets

  Scenario Outline: Create an asset and add a tag
    Given I am signed in as a tenant 1 user
    And the asset "<asset>" exists
    And I remember the asset id of "<asset>" as "asset_id"
    When I call the RPC procedure "assets@tag" with:
      | asset_id | {{asset_id}} |
      | tag      | tag1        |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"tag": {"asset_id": null, "created_at": null, "created_by": null, "id": null, "tag": null, "updated_at": null}}}
      """
    And the RPC response contains:
      | result.tag.asset_id | {{asset_id}} |
      | result.tag.tag      | tag1         |

    Examples:
      | asset                                   |
      | www.example.com                         |
      | 93.184.215.14                           |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1     |
      | 157.54.9.25/28                          |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1/122 |

  Scenario Outline: Remove a tag
    Given I am signed in as a tenant 1 user
    And the asset "<asset>" exists
    And the asset "<asset>" has the tag "tag1"
    And I remember the asset id of "<asset>" as "asset_id"
    And I remember the tag id of "tag1" for asset "<asset>" as "tag_id"
    When I call the RPC procedure "assets@untag" with:
      | asset_id | {{asset_id}} |
      | tag_id   | {{tag_id}}   |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | The tag tag1 has been removed. |

    Examples:
      | asset                                   |
      | www.example.com                         |
      | 93.184.215.14                           |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1     |
      | 157.54.9.25/28                          |
      | 2001:bc8:701:1b:b283:feff:fed3:ebf1/122 |

  Scenario: Cannot remove a non-existent tag
    Given I am signed in as a tenant 1 user
    And the asset "www.example.com" exists
    And I remember the asset id of "www.example.com" as "asset_id"
    When I call the RPC procedure "assets@untag" with:
      | asset_id | {{asset_id}} |
      | tag_id   | 99999        |
    Then the RPC call fails with message "Invalid params"
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the RPC response contains:
      | error.data.tag_id.0 | The selected tag id is invalid. |

  Scenario: List tags
    Given I am signed in as a tenant 1 user
    And the asset "www.example.com" exists
    And the asset "www.example.com" has the tags "tag1,tag2"
    When I call the RPC procedure "assets@listTags"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"tags": null}}
      """
    And the RPC response contains:
      | result.tags | ["tag1","tag2"] |
