Feature: Security Checks Automation page

  Scenario: Security checks page waits for a policy
    Given I am signed in as a user of a fresh tenant
    When I visit "/sca"
    Then the response status is 200
    And the response contains "Security Checks Automation"
    And the response contains "Configuration checks run by the agent on your servers, by security policy."
    And the response contains "New rule"
    And the response contains "Select policy..."
    And the response contains "Select framework..."
    And the response contains "Select a policy to see its checks."

  Scenario: Security checks page lists checks of a policy
    Given I am signed in as a user of a fresh tenant
    And an OSSEC rule "99004" exists in policy "cywise_ossec_test" named "Test OSSEC Policy"
    When I visit "/sca?policy=cywise_ossec_test"
    Then the response status is 200
    And the response contains "Test OSSEC Policy"
    And the response contains "Check 99004"
    When I visit "/sca-editor?check_id={{last_ossec_check_id}}"
    Then the response status is 200
    And the response contains "Edit rule"
    And the response contains "Check 99004"
    And the response contains "Save"
