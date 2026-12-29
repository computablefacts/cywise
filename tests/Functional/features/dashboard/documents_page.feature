Feature: Documents page

  Scenario: Empty documents page
    Given I am signed in as a user of a fresh tenant
    When I visit "/documents"
    Then the response status is 200
    And the response contains "Documents"
    And the response contains "Files imported into your collections and searchable by CyberBuddy."
    And the response contains "Import your documents !"
    And the response contains "Authorized file formats: PDF, DOC, DOCX, TXT, JSON, JSONL, MP3, WAV, and WEBM."
    And the response contains "No document."

  Scenario: Documents page lists files and filters by collection
    Given I am signed in as a user of a fresh tenant
    And a collection named "my-collection" exists
    And a file exists in the collection with name "my-document", extension "pdf" and size "2048"
    When I visit "/documents"
    Then the response status is 200
    And the response contains "my-collection"
    And the response contains "my-document.pdf"
    And the response contains "processing"
    When I visit "/documents?collection=my-collection"
    Then the response status is 200
    And the response contains "Only the documents from the"
    And the response contains "collection are displayed."
    And the response contains "Reset filters"
