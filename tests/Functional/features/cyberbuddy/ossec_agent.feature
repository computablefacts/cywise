Feature: OSSEC agent

  Scenario: The Linux agent can fetch exactly one Unix OSSEC rule by uid
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a linux server for the current user with secret "agent-secret"
    And an OSSEC rule "50004" exists in policy "cywise_ossec_unix" named "Cywise OSSEC Rules for Unix"
    When I request JSON "/ossec-agent/agent-secret/rules/50004"
    Then the response status is 200
    And the response JSON has the structure:
      """
      {"uid": null, "policy_uid": null, "title": null, "revision": null, "requirements": {"rule_name": null, "match_type": null, "references": null, "rules": null, "cywise_link": null}}
      """
    And the response JSON contains:
      | uid | 50004 |
      | policy_uid | cywise_ossec_unix |
      | title | Check 50004 |
      | requirements.rule_name | Check 50004 |
    And the response JSON value "revision" matches "^[a-f0-9]{64}$"

  Scenario: The Linux agent can fetch every rule from an OSSEC policy
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a linux server for the current user with secret "agent-secret"
    And an OSSEC rule "50005" exists in policy "cywise_ossec_unix" named "Cywise OSSEC Rules for Unix"
    And an OSSEC rule "50004" exists in policy "cywise_ossec_unix" named "Cywise OSSEC Rules for Unix"
    When I request JSON "/ossec-agent/agent-secret/policies/cywise_ossec_unix/rules"
    Then the response status is 200
    And the response JSON has the structure:
      """
      {"uid": null, "name": null, "revision": null, "rules": [{"uid": null, "policy_uid": null, "title": null, "revision": null, "requirements": null}]}
      """
    And the response JSON list "rules" has 2 items
    And the response JSON contains:
      | uid | cywise_ossec_unix |
      | name | Cywise OSSEC Rules for Unix |
      | rules.0.uid | 50004 |
      | rules.1.uid | 50005 |
      | rules.0.policy_uid | cywise_ossec_unix |
      | rules.1.policy_uid | cywise_ossec_unix |
    And the response JSON value "revision" matches "^[a-f0-9]{64}$"

  Scenario: The agent can fetch another OSSEC policy compatible with its platform
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a centos server for the current user with secret "centos-agent-secret"
    And an OSSEC rule "60004" exists in policy "cywise_ossec_centos" named "Cywise OSSEC Rules for CentOS"
    When I request JSON "/ossec-agent/centos-agent-secret/policies/cywise_ossec_centos/rules"
    Then the response status is 200
    And the response JSON contains:
      | uid | cywise_ossec_centos |
      | rules.0.uid | 60004 |

  Scenario: The agent only exposes tenant policies belonging to its server
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And I remember the current user tenant id as "tenant_id"
    And a linux server for the current user with secret "tenant-agent-secret"
    And another tenant user exists
    And I remember the other tenant id as "other_tenant_id"
    And an OSSEC rule "70001" exists in policy "cywise_{{tenant_id}}_linux" named "Own Linux rules"
    And an OSSEC rule "70002" exists in policy "cywise_{{other_tenant_id}}_linux" named "Other tenant Linux rules"
    When I request JSON "/ossec-agent/tenant-agent-secret/policies/cywise_{{tenant_id}}_linux/rules"
    Then the response status is 200
    And the response JSON contains:
      | rules.0.uid | 70001 |
    When I request JSON "/ossec-agent/tenant-agent-secret/policies/cywise_{{other_tenant_id}}_linux/rules"
    Then the response status is 404
    And the response JSON contains:
      | message | Unknown OSSEC policy. |

  Scenario: The OSSEC agent endpoint rejects an unknown server secret
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And an OSSEC rule "50004" exists in policy "cywise_ossec_unix" named "Cywise OSSEC Rules for Unix"
    When I request JSON "/ossec-agent/unknown/rules/50004"
    Then the response status is 404
    And the response JSON contains:
      | message | Unknown server. |

  Scenario: The OSSEC agent endpoint only exposes rules from the Unix policy
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a linux server for the current user with secret "agent-secret"
    And an OSSEC rule "50004" exists in policy "other_policy" named "Other policy"
    When I request JSON "/ossec-agent/agent-secret/rules/50004"
    Then the response status is 404
    And the response JSON contains:
      | message | Unknown Unix OSSEC rule. |

  Scenario: The Unix OSSEC endpoint rejects a Windows server
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a windows server for the current user with secret "windows-agent-secret"
    And an OSSEC rule "50004" exists in policy "cywise_ossec_unix" named "Cywise OSSEC Rules for Unix"
    When I request JSON "/ossec-agent/windows-agent-secret/rules/50004"
    Then the response status is 422

  Scenario: The OSSEC policy endpoint rejects a policy incompatible with the server
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a windows server for the current user with secret "windows-agent-secret"
    And an OSSEC rule "50004" exists in policy "cywise_ossec_unix" named "Cywise OSSEC Rules for Unix"
    When I request JSON "/ossec-agent/windows-agent-secret/policies/cywise_ossec_unix/rules"
    Then the response status is 422
    And the response JSON contains:
      | message | The server is not compatible with this OSSEC policy. |

  Scenario: An OSSEC result is ingested through the existing osquery JSON pipeline
    Given I am signed in as a user of a fresh tenant
    And the OSSEC checks are cleared
    And a linux server for the current user with secret "agent-secret"
    And the OSSEC result rule exists
    When I post JSON "/logalert/agent-secret" with body:
      """
      {"name":"Monitor Cywise OSSEC Results","file":"/var/log/cywise/ossec-results.log","date":"2026-07-23T04:44:12Z","hostname":"agent-linux","lines":["{\"row\":0,\"name\":\"cywise_ossec_rule_result\",\"hostIdentifier\":\"agent-linux\",\"calendarTime\":\"Thu Jul 23 04:44:12 2026 UTC\",\"unixTime\":1784781852,\"epoch\":0,\"counter\":0,\"numerics\":0,\"action\":\"snapshot\",\"columns\":{\"policy_uid\":\"cywise_ossec_unix\",\"rule_uid\":\"50004\",\"rule_title\":\"Check ownership and permissions for /etc/passwd\",\"status\":\"passed\",\"duration_ms\":\"183\",\"error\":\"[]\",\"text\":\"OSSEC rule Check ownership and permissions for /etc/passwd passed: the server is compliant.\"}}"]}
      """
    Then the response status is 200
    And the response JSON contains:
      | status | success |
    And the osquery event "cywise_ossec_rule_result" exists for the server "agent-secret" with rule uid "50004" and title "Check ownership and permissions for /etc/passwd" and status "passed" and message "OSSEC rule Check ownership and permissions for /etc/passwd passed: the server is compliant."
