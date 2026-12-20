Feature: Get an asset

  Scenario: Get an asset after creation
    Given I am signed in as a tenant 1 user
    And the monitored asset "www.example.com" exists
    When I call the RPC procedure "assets@get" with:
      | asset | www.example.com |
    Then the RPC call succeeds
    And the RPC response has the structure:
      """
      {"id": null, "jsonrpc": null, "result": {"asset": null, "hiddenAlerts": [], "modifications": [{"asset_id": null, "asset_name": null, "timestamp": null, "user": null}], "ports": [], "tags": [], "timeline": {"nb_vulns_scans_completed": null, "nb_vulns_scans_running": null, "next_scan": null, "nmap": {"id": null, "start": null, "end": null}, "sentinel": {"id": null, "start": null, "end": null}}, "vulnerabilities": []}}
      """
    And the RPC response contains:
      | result.asset | www.example.com |
      | result.hiddenAlerts | [] |
      | result.modifications.0.asset_name | www.example.com |
      | result.modifications.0.user | user@tenant1.com |
      | result.ports | [] |
      | result.tags | [] |
      | result.timeline.nb_vulns_scans_completed | 0 |
      | result.timeline.nb_vulns_scans_running | 0 |
      | result.timeline.nmap.id | null |
      | result.timeline.nmap.start | null |
      | result.timeline.nmap.end | null |
      | result.timeline.sentinel.id | null |
      | result.timeline.sentinel.start | null |
      | result.timeline.sentinel.end | null |
      | result.vulnerabilities | [] |

  Scenario: Get an asset after a scan trigger
    Given the time is frozen
    And I am signed in as a tenant 1 user
    And the monitored asset "www.example.com" exists
    And the vulnerability scanner expects a ports scan for "www.example.com" returning task "6409ae68ed42e11e31e5f19d"
    When I trigger the asset scan
    And I call the RPC procedure "assets@get" with:
      | asset | www.example.com |
    Then the RPC call succeeds
    And the RPC response contains:
      | result.asset | www.example.com |
      | result.hiddenAlerts | [] |
      | result.ports | [] |
      | result.tags | [] |
      | result.timeline.nb_vulns_scans_completed | 0 |
      | result.timeline.nb_vulns_scans_running | 1 |
      | result.timeline.nmap.id | 6409ae68ed42e11e31e5f19d |
      | result.timeline.nmap.start | {{now}} |
      | result.timeline.nmap.end | null |
      | result.timeline.sentinel.id | null |
      | result.timeline.sentinel.start | null |
      | result.timeline.sentinel.end | null |
      | result.vulnerabilities | [] |
