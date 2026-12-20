Feature: Smoke test

  Scenario: Laravel boots and uses the test database
    When I read the database name
    Then the database name is "tw_testdb"

  Scenario: The database starts in its seeded state
    Then the admin user "qa@computablefacts.com" exists

  Scenario: A change is visible inside its scenario
    When I create a temporary tenant "Smoke Tenant"
    Then the tenant "Smoke Tenant" exists

  Scenario: A change is rolled back between scenarios
    Then the tenant "Smoke Tenant" does not exist
