Feature: Group assets

  Scenario: Creates a group from asset tags
    Given I am signed in as a tenant 1 user
    And the asset "www.example.com" exists
    And the asset "www.example.com" has the tag "tag1"
    When I call the RPC procedure "assets@group" with:
      | tags | ["tag1"] |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"group": {"hash": null, "tags": null}}}
      """
    And the RPC response contains:
      | result.group.tags | ["tag1"] |

  Scenario: Tags should exist
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@group" with:
      | tags | ["tag1"] |
    Then the RPC call fails with message "Invalid params"
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "error": {"code": null, "data": null, "message": null}}
      """
    And the RPC response error data contains:
      | tags.0 | ["The selected tags.0 is invalid."] |

  Scenario: Deletes a group with one tag from its hash
    Given I am signed in as a tenant 1 user
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@degroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | The group single_hash_1 has been disbanded! |

  Scenario: Deletes a group with two tags from its hash
    Given I am signed in as a tenant 1 user
    And the group "myHash_45zef84erg" contains the tags "tag1,tag2"
    When I call the RPC procedure "assets@degroup" with:
      | group | myHash_45zef84erg |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"msg": null}}
      """
    And the RPC response contains:
      | result.msg | The group myHash_45zef84erg has been disbanded! |

  Scenario: Lists no groups when none exist
    Given I am signed in as a tenant 1 user
    When I call the RPC procedure "assets@listGroups"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"groups": []}}
      """
    And the RPC response contains:
      | result.groups | [] |

  Scenario: Lists a single group with one tag
    Given I am signed in as a tenant 1 user
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@listGroups"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"groups": [{"created_by_email": null, "hash": null, "tags": null}]}}
      """
    And the RPC response contains:
      | result.groups.0.created_by_email | user@tenant1.com |
      | result.groups.0.hash             | single_hash_1    |
      | result.groups.0.tags             | ["tag1"]         |

  Scenario: Lists groups with multiple tags aggregated by hash
    Given I am signed in as a tenant 1 user
    And the group "multi_hash_99" contains the tags "tag1,tag2"
    When I call the RPC procedure "assets@listGroups"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"groups": [{"created_by_email": null, "hash": null, "tags": null}]}}
      """
    And the RPC response contains:
      | result.groups.0.created_by_email | user@tenant1.com |
      | result.groups.0.hash             | multi_hash_99    |
      | result.groups.0.tags             | ["tag1","tag2"]  |

  Scenario: Lists 2 groups
    Given I am signed in as a tenant 1 user
    And the group "hash_for_tag1_tag2" contains the tags "tag1,tag2"
    And the group "hash_for_tag1_only" contains the tags "tag1"
    When I call the RPC procedure "assets@listGroups"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"groups": [{"created_by_email": null, "hash": null, "tags": null}, {"created_by_email": null, "hash": null, "tags": null}]}}
      """
    And the RPC response contains the JSON fragments:
      """
      [
        {"created_by_email": "user@tenant1.com", "hash": "hash_for_tag1_tag2", "tags": ["tag1", "tag2"]},
        {"created_by_email": "user@tenant1.com", "hash": "hash_for_tag1_only", "tags": ["tag1"]}
      ]
      """

  Scenario: Avoids tag duplication in the tags array
    Given I am signed in as a tenant 1 user
    And the group "user1@tenant2.com" contains 2 copies of the tag "tag1"
    When I call the RPC procedure "assets@listGroups"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"groups": [{"created_by_email": null, "hash": null, "tags": null}]}}
      """
    And the RPC response contains the JSON fragment:
      """
      {"created_by_email": "user@tenant1.com", "hash": "user1@tenant2.com", "tags": ["tag1"]}
      """

  Scenario: Avoids tag duplication in the tags array with more complex cases
    Given I am signed in as a tenant 1 user
    And the group "user1@tenant2.com" contains 3 copies of the tag "tag1"
    And the group "user1@tenant2.com" contains 2 copies of the tag "tag2"
    When I call the RPC procedure "assets@listGroups"
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"groups": [{"created_by_email": null, "hash": null, "tags": null}]}}
      """
    And the RPC response contains the JSON fragment:
      """
      {"created_by_email": "user@tenant1.com", "hash": "user1@tenant2.com", "tags": ["tag1", "tag2"]}
      """

  Scenario: Returns one group information
    Given I am signed in as a tenant 1 user
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@getGroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"group": {"hash": null, "tags": null}}}
      """
    And the RPC response contains:
      | result.group.hash | single_hash_1 |
      | result.group.tags | ["tag1"]      |

  Scenario: Returns one asset in one group
    Given I am signed in as a tenant 1 user
    And the monitored asset "prod.mydomain.com" has the tag "tag1"
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@assetsInGroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"assets": [{"asset": null, "is_monitored": null, "status": null, "tags": null, "tld": null, "type": null, "uid": null}]}}
      """
    And the RPC response contains the JSON fragment:
      """
      {"asset": "prod.mydomain.com", "tld": "mydomain.com", "type": "DNS"}
      """

  Scenario: Returns two assets in one group
    Given I am signed in as a tenant 1 user
    And the monitored asset "prod.mydomain.com" has the tag "tag1"
    And the monitored asset "staging.mydomain.com" has the tag "tag1"
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@assetsInGroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"assets": [{"asset": null, "is_monitored": null, "status": null, "tags": null, "tld": null, "type": null, "uid": null}, {"asset": null, "is_monitored": null, "status": null, "tags": null, "tld": null, "type": null, "uid": null}]}}
      """
    And the RPC response contains the JSON fragments:
      """
      [
        {"asset": "prod.mydomain.com", "tld": "mydomain.com", "type": "DNS"},
        {"asset": "staging.mydomain.com", "tld": "mydomain.com", "type": "DNS"}
      ]
      """

  Scenario: Returns only assets in the group
    Given I am signed in as a tenant 1 user
    And 7 monitored assets have the tag "tag1"
    And 5 monitored assets have the tag "tag2"
    And 3 monitored assets have the tags "tag1,tag2"
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@assetsInGroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"assets": null}}
      """
    And the RPC response list "result.assets" has 10 items

  Scenario: Returns assets in a group with 2 tags
    Given I am signed in as a tenant 1 user
    And 7 monitored assets have the tag "tag1"
    And 5 monitored assets have the tag "tag2"
    And 3 monitored assets have the tags "tag1,tag2"
    And the group "single_hash_1" contains the tags "tag1,tag2"
    When I call the RPC procedure "assets@assetsInGroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"assets": null}}
      """
    And the RPC response list "result.assets" has 15 items

  Scenario: Returns vulnerabilities for assets in a group
    Given I am signed in as a tenant 1 user
    And 2 monitored assets have 3 high vulnerabilities and the tag "tag1"
    And the group "single_hash_1" contains the tags "tag1"
    When I call the RPC procedure "assets@vulnerabilitiesInGroup" with:
      | group | single_hash_1 |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"vulnerabilities": null}}
      """
    And the RPC response list "result.vulnerabilities" has 6 items

  Scenario: Avoids vulnerabilities duplication when sharing the same tag twice
    Given I am signed in as a tenant 1 user
    And 2 monitored assets have 3 high vulnerabilities and the tag "tag1"
    And the group "user1@tenant2.com" contains 2 copies of the tag "tag1"
    When I call the RPC procedure "assets@vulnerabilitiesInGroup" with:
      | group | user1@tenant2.com |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"vulnerabilities": null}}
      """
    And the RPC response list "result.vulnerabilities" has 6 items
