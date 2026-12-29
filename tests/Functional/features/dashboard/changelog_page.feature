Feature: Changelog page

  Scenario: Changelog page lists entries and shows the detail page
    Given I am signed in as a user of a fresh tenant
    And a changelog exists with title "Release 1.0" and body "New features"
    When I visit "/changelog"
    Then the response status is 200
    And the response contains "Changelog"
    And the response contains "Latest updates and enhancements"
    And the response contains "Release 1.0"
    And the response contains "New features"
    When I visit "/changelog/{{changelog_id}}"
    Then the response status is 200
    And the response contains "Release 1.0"
    And the response contains "View Full Changelog"
    And the response contains "Posted on"
