Feature: Chunks page

  Scenario: Empty chunks page
    Given I am signed in as a user of a fresh tenant
    When I visit "/chunks"
    Then the response status is 200
    And the response contains "Chunks"
    And the response contains "Extracts of your documents used by CyberBuddy. Click a text to edit it."
    And the response contains "No chunk."

  Scenario: Chunks page lists chunks and filters by collection
    Given I am signed in as a user of a fresh tenant
    And a collection named "my-collection" exists
    And a file exists in the collection with name "my-document", extension "pdf" and size "2048"
    And a chunk exists in the file with text "shared chunk"
    When I visit "/chunks"
    Then the response status is 200
    And the response contains "my-collection"
    And the response contains "my-document.pdf"
    And the response contains "shared chunk"
    And the response contains "Show the text"
    When I visit "/chunks?collection=my-collection"
    Then the response status is 200
    And the response contains "Only the chunks from the"
    And the response contains "Reset filters"
