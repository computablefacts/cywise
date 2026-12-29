Feature: Shares page

  Scenario: Empty shares page
    Given I am signed in as a user of a fresh tenant
    When I visit "/shares"
    Then the response status is 200
    And the response contains "Shares"
    And the response contains "Assets shared with other teams, grouped by tags."
    And the response contains "None."

  Scenario: Shares page lists shared groups
    Given I am signed in as a user of a fresh tenant
    And the monitored asset "prod.mydomain.com" has the tag "tag1"
    And the group "single_hash_1" contains the tags "tag1"
    When I visit "/shares"
    Then the response status is 200
    And the response contains "single_hash_1"
    And the response contains "tag1"
    And the response contains "Shared to"
    And the response contains "Tags"
    And the response contains "Number of Assets"
    And the response contains "Number of Vulnerabilities"
    And the response contains "Shared by"
    And the response contains "Delete"
