Feature: Roles and permissions page

  Scenario: Roles and permissions page lists the permissions
    Given I am signed in as a user of a fresh tenant
    When I visit "/roles-and-permissions"
    Then the response status is 200
    And the response contains "Roles &amp; Permissions"
    And the response contains "Permissions granted to each role."
    And the response contains "Permission"
    And the response contains "call.*"
    And the response contains "view.iframes.*"
