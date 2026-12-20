Feature: CyberBuddy

  Scenario: CyberBuddy monitors an existing asset
    Given I am signed in as a user of a fresh tenant
    And the unmonitored asset "existing.com" exists
    And a conversation exists for the current user
    And CyberBuddy will monitor the asset "existing.com"
    When I ask CyberBuddy "surveille existing.com"
    Then the asset "existing.com" is monitored

  Scenario: CyberBuddy creates and monitors a non-existing asset
    Given I am signed in as a user of a fresh tenant
    And the table "am_assets" does not contain a row with:
      | asset | new-asset.com |
    And a conversation exists for the current user
    And CyberBuddy will create and monitor the asset "new-asset.com"
    When I ask CyberBuddy "surveille new-asset.com"
    Then the asset "new-asset.com" is monitored
