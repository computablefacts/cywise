Feature: Collections page

  Scenario: Empty collections page
    Given I am signed in as a user of a fresh tenant
    When I visit "/collections"
    Then the response status is 200
    And the response contains "Collections"
    And the response contains "Groups of documents used by CyberBuddy. Click a priority to edit it."
    And the response contains "No collection."

  Scenario: Collections page lists collections
    Given I am signed in as a user of a fresh tenant
    And a collection named "shared-docs" exists
    And 2 files exist in the collection
    When I visit "/collections"
    Then the response status is 200
    And the response contains "shared-docs"
    And the response contains "Number of Documents"
    And the response contains "Number of Chunks"
    And the response contains "Number of Vectors"
    And the response contains "Created At"
    And the response contains "Created By"
    And the response contains a link to "/documents"
    And the response contains a link to "/chunks"
