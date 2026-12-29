Feature: Notifications page

  Scenario: Empty notifications page
    Given I am signed in as a user of a fresh tenant
    When I visit "/notifications"
    Then the response status is 200
    And the response contains "Notifications"
    And the response contains "View your current notifications"
    And the response contains "No notifications"

  Scenario: Notifications page lists unread notifications
    Given I am signed in as a user of a fresh tenant
    And a notification exists with title "New alert" and body "Something happened"
    When I visit "/notifications"
    Then the response status is 200
    And the response contains "New alert"
    And the response contains "Something happened"
    And the response contains "Mark as read"
