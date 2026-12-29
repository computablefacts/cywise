Feature: Settings pages

  Scenario Outline: Settings pages show their content
    Given I am signed in as a user of a fresh tenant
    When I visit "<uri>"
    Then the response status is 200
    And the response contains "<title>"
    And the response contains "<description>"

    Examples:
      | uri                     | title                    | description |
      | /settings/profile       | Settings                 | Manage your account avatar, name, email, and more. |
      | /settings/security      | Security                 | Update and change your current account password. |
      | /settings/notifications | Notification Preferences | Manage how you receive notifications and updates. |
      | /settings/social        | Social Media             | Connect your social media accounts and personal website. |
      | /settings/api           | API Keys                 | Manage your API Keys |
      | /settings/activity      | Activity Log             | View your account activity history and security events. |
      | /settings/subscription  | Subscriptions            | Your subscription details |
      | /settings/invoices      | Invoices                 | Your past plan invoices |
      | /settings/privacy       | Privacy Settings         | Control your privacy and what information is visible to others. |
      | /settings/deletion      | Account Deletion         | Permanently delete your account and all associated data. |
      | /settings/export        | Export Data              | Download a copy of all your data stored in our system. |
