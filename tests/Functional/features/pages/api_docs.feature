Feature: API docs

  Scenario: Public docs returns content
    Given the public storage is fake
    And the public storage has the file "docs/docs.public.html" with content "<html>Public Docs</html>"
    When I visit "/api/v2/public/docs"
    Then the response status is 200
    And the response contains "Public Docs"
    And the response content type is "text/html; charset=UTF-8"

  Scenario: Private docs returns content
    Given the public storage is fake
    And the public storage has the file "docs/docs.private.html" with content "<html>Private Docs</html>"
    And I am signed in as a user of a fresh tenant
    When I visit "/api/v2/private/docs"
    Then the response status is 200
    And the response contains "Private Docs"
    And the response content type is "text/html; charset=UTF-8"

  Scenario: Public docs returns 404 when missing
    Given the public storage is fake
    When I visit "/api/v2/public/docs"
    Then the response status is 404
