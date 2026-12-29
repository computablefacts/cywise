Feature: Users page

  Scenario: Users page lists team members and opens the invitation page
    Given I am signed in as a user of a fresh tenant
    And a teammate "teammate@example.com" named "Teammate One" exists
    When I visit "/users"
    Then the response status is 200
    And the response contains "Users"
    And the response contains "Members of your team, their roles and audit reports."
    And the response contains "Invite a user"
    And the response contains "Name"
    And the response contains "Username"
    And the response contains "Email"
    And the response contains "Audit Report"
    And the response contains "Send audit report"
    And the response contains "Teammate One"
    And the response contains "teammate@example.com"
    And the response contains "registered"
    And the response contains a link to "/user-invitation"
    When I visit "/user-invitation"
    Then the response status is 200
    And the response contains "Send an invitation"
    And the response contains "Enter the email address of the person invited to join your team below."
    And the response contains "Email"
    And the response contains "Send"
