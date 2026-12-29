Feature: CyberBuddy page

  Scenario: CyberBuddy page shows the chat interface
    Given I am signed in as a user of a fresh tenant
    When I visit "/cyberbuddy"
    Then the response status is 200
    And the response contains "CyberBuddy"
    And the response contains "Your AI cybersecurity assistant"
    And the response contains "Ask me anything!"
    And the response contains "Send"
    And the response contains "Recent conversations"
    And the response contains "No conversation yet."
    And the response contains "Please ensure that you do not enter any sensitive or confidential information in your requests."
    And the response contains a link to "/conversations"

  Scenario: Conversations page lists the user conversations
    Given I am signed in as a user of a fresh tenant
    And a conversation exists with description "Security review"
    When I visit "/conversations"
    Then the response status is 200
    And the response contains "Conversations"
    And the response contains "Your conversations with CyberBuddy, most recent first."
    And the response contains "New conversation"
    And the response contains "1 conversation"
    And the response contains "Security review"
    And the response contains "started a"
    And the response contains a link to "/cyberbuddy"

  Scenario: Empty conversations page
    Given I am signed in as a user of a fresh tenant
    When I visit "/conversations"
    Then the response status is 200
    And the response contains "0 conversations"
    And the response contains "No conversation yet."
