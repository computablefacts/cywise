Feature: Documentation page

  Scenario: Documentation page links to the guides
    Given I am signed in as a user of a fresh tenant
    When I visit "/documentation"
    Then the response status is 200
    And the response contains "Documentation"
    And the response contains "Guides to use Cywise and its API."
    And the response contains "API"
    And the response contains "Reference of the API endpoints."
    And the response contains "Data Management"
    And the response contains "User guide of the interface."
    And the response contains "Open the documentation"
    And the response contains a link to "/api/v2/private/docs"
    And the response contains a link to "computablefacts.notion.site"
