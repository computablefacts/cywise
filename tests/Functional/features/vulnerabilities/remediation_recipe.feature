Feature: Remediation recipe

  Scenario: Download the complete script
    Given I am signed in as a tenant 1 user
    And a monitored asset has an alert with the recipe "Update nginx" and the script:
      """
      #!/bin/bash
      cat > notes.md <<'X'
      ```
      code
      ```
      X
      echo "done"
      """
    Then the downloaded remediation script is:
      """
      #!/bin/bash
      cat > notes.md <<'X'
      ```
      code
      ```
      X
      echo "done"
      """

  Scenario: Script wrapped in a code block by the AI
    Given I am signed in as a tenant 1 user
    And the AI service answers:
      """
      ```bash
      #!/bin/bash
      echo "done"
      ```
      """
    When a scan finds the vulnerability "Outdated nginx" on a monitored asset
    Then the downloaded remediation script is:
      """
      #!/bin/bash
      echo "done"
      """

  Scenario: Display the complete recipe
    Given I am signed in as a tenant 1 user
    And a monitored asset has an alert with the recipe "Port 22 is open. See Script de remédiation (BASH) # Restrict it." and the script:
      """
      #!/bin/bash
      echo "done"
      """
    When I visit "/recipe/{{alert_id}}"
    Then the response status is 200
    And the response contains "Port 22 is open. See Script de remédiation (BASH) # Restrict it."
    And the response contains "Download remediation script"
    And the response does not contain "#!/bin/bash"

  Scenario: Alert without script
    Given I am signed in as a tenant 1 user
    And a monitored asset has an alert with the recipe "Update nginx" and no script
    When I visit "/vulnerabilities"
    Then the response contains "/recipe/{{alert_id}}"
    And the response contains "Remediation recipe"
    And the response does not contain "Remediation script"
    When I visit "/recipe/{{alert_id}}"
    Then the response contains "Update nginx"
    And the response does not contain "Download remediation script"

  Scenario: Alert created before the migration
    Given I am signed in as a tenant 1 user
    And a monitored asset has an alert created before the migration with the recipe "Update nginx" and the script:
      """
      #!/bin/bash
      echo "done"
      """
    When the existing recipes are migrated
    And I visit "/recipe/{{alert_id}}"
    Then the response contains "Update nginx"
    And the response does not contain "#!/bin/bash"
    And the downloaded remediation script is:
      """
      #!/bin/bash
      echo "done"
      """
