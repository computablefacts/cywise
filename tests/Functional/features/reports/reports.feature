Feature: Reports

  Scenario: Creates a vulnerabilities report
    Given I am signed in as a tenant 1 user
    And the files S3 storage is fake
    And a monitored asset has a completed vulnerabilities scan with a high alert
    When I call the RPC procedure "reporting@create" with:
      | report | vulnerabilities |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"report": null}}
      """
    And the RPC response value "result.report" contains "/files/download/vulns-report-"

  Scenario: Creates a ports report
    Given I am signed in as a tenant 1 user
    And the files S3 storage is fake
    And a monitored asset has a completed ports scan with a port
    When I call the RPC procedure "reporting@create" with:
      | report | ports |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"report": null}}
      """
    And the RPC response value "result.report" contains "/files/download/ports-report-"

  Scenario: Creates an assets report
    Given I am signed in as a tenant 1 user
    And the files S3 storage is fake
    And the monitored asset "www.example.com" exists
    When I call the RPC procedure "reporting@create" with:
      | report | assets |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"report": null}}
      """
    And the RPC response value "result.report" contains "/files/download/assets-report-"

  Scenario: Creates a remediation report from an alert id
    Given I am signed in as a tenant 1 user
    And the files S3 storage is fake
    And a monitored asset "example.com" has a high alert with an AI remediation
    When I call the RPC procedure "reporting@create" with:
      | report   | remediation |
      | alert_id | {{alert_id}} |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"report": null}}
      """
    And the RPC response value "result.report" contains "/files/download/remediation-report-"
    And the RPC response value "result.report" ends with ".docx"

  Scenario: Creates a remediation report from vulnerability and asset names
    Given I am signed in as a tenant 1 user
    And the files S3 storage is fake
    And a monitored asset "server.example.com" has a high alert for an uploads directory
    When I call the RPC procedure "reporting@create" with:
      | report             | remediation       |
      | vulnerability_name | uploads           |
      | asset_name         | server.example.com |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"report": null}}
      """
    And the RPC response value "result.report" contains "/files/download/remediation-report-"
    And the RPC response value "result.report" ends with ".docx"

  Scenario: Creates a remediation report without the script
    Given I am signed in as a tenant 1 user
    And the files S3 storage is fake
    And a monitored asset has an alert with the recipe "Update nginx to the latest version" and the script:
      """
      #!/bin/bash
      echo "done"
      """
    When I call the RPC procedure "reporting@create" with:
      | report   | remediation |
      | alert_id | {{alert_id}} |
    Then the RPC call succeeds
    And the remediation report contains "Update nginx to the latest version"
    And the remediation report does not contain "/bin/bash"
