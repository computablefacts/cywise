Feature: Tables page

  Scenario: Tables page shows the table list
    Given I am signed in as a user of a fresh tenant
    When I visit "/tables"
    Then the response status is 200
    And the response contains "Tables"
    And the response contains "Data imported from your files and queryable in SQL."
    And the response contains "New table"
    And the response contains "Table"
    And the response contains "Number of Rows"
    And the response contains "Number of Columns"
    And the response contains "Description"
    And the response contains "Last Update"
    And the response contains "Status"
    And the response contains "Action"
    And the response contains "Loading..."
    And the response contains a link to "/table"

  Scenario: New table page shows the wizard steps
    Given I am signed in as a user of a fresh tenant
    When I visit "/table"
    Then the response status is 200
    And the response contains "New table"
    And the response contains "Import files or write a SQL query to create a table."
    And the response contains "Back to tables list"
    And the response contains "Type"
    And the response contains "Source"
    And the response contains "Files"
    And the response contains "Columns"
    And the response contains "Query"
    And the response contains "Done"
    And the response contains "Physical"
    And the response contains "Virtual"
