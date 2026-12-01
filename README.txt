# Bubble Up Food Truck Database

CS340 Introduction to Databases
Team 41: Dave Owens and Joe Aldana

## Project Overview

Bubble Up is a fictional family-owned food truck that serves boba tea and Asian-American food. The business operates at rotating locations and needs a way to manage employee schedules and track sales.

Our project uses a MySQL database and a Python Data Access Object (DAO) to store and retrieve information about employees, locations, schedules, employee assignments, and sales.

## Database Tables

The database contains five tables:

- locations: Stores the names and addresses of operating locations.
- employees: Stores employee names and phone numbers.
- schedules: Stores operating dates, times, and assigned locations.
- employee_schedules: Connects employees to schedules through a many-to-many relationship.
- sales: Records transactions, including the employee, location, amount, and date/time.

## Project Files

- ddl.sql: Defines and calls sp_load_bubble_up_db(), which recreates the database tables, constraints, relationships, and sample data.
- plsql.sql: Defines the stored procedures for creating, updating, and deleting employee schedule assignments.
- dml.sql: Documents the SQL queries used to retrieve and modify database records.
- CLI_OUT.txt: Captured command-line output demonstrating the required operations.
- bubble_up_dao.py: Contains the Python DAO class responsible for executing SQL queries.
- bubble_up_cli.py: Runs and demonstrates the DAO methods.

## Requirements

- Python 3
- MySQL Server
- MySQL Connector/Python (mysql-connector-python)

## Database Setup

1. Start MySQL Server and connect using a MySQL client.
2. Create and select a database for the project. We recommend using cs340_owensk:

   CREATE DATABASE IF NOT EXISTS cs340_owensk;
   USE cs340_owensk;

3. Execute ddl.sql to create the tables and insert sample data. For example, in the MySQL command-line client, while connected to cs340_owensk:

   SOURCE /full/path/to/ddl.sql;

   Replace the example path with the actual location of the file. If your MySQL client does not support SOURCE, open and execute the SQL file using that client's import/run feature.
4. Execute plsql.sql in the same database to install the CREATE, UPDATE, and DELETE stored procedures:

   SOURCE /full/path/to/plsql.sql;

5. Confirm that all five tables were created:

   SHOW TABLES;

   You should see locations, employees, schedules, employee_schedules, and sales.

   SHOW PROCEDURE STATUS WHERE Db = DATABASE();

   Confirm that sp_load_bubble_up_db, sp_create_employee_schedule, sp_update_employee_schedule, and sp_delete_employee_schedule are installed. The MySQL account must have permission to create and execute routines and recreate the project tables.

   WARNING: Running ddl.sql or calling sp_load_bubble_up_db() deletes existing project table data and restores the original sample data. Use a dedicated project database.

## Python Environment and Dependency Installation

Open a terminal in the project directory. A Python virtual environment is recommended to keep project dependencies separate.

Windows (PowerShell):

   py -m venv .venv
   .\.venv\Scripts\Activate.ps1
   python -m pip install mysql-connector-python

Windows (Command Prompt):

   py -m venv .venv
   .venv\Scripts\activate.bat
   python -m pip install mysql-connector-python

macOS / Linux:

   python3 -m venv .venv
   source .venv/bin/activate
   python -m pip install mysql-connector-python

If you are not using a virtual environment on Windows, you can try:

   py -m pip install mysql-connector-python

## Connection Settings

Before running the application, open bubble_up_cli.py and locate the database connection configuration passed to the BubbleUpDAO class. Set the host, user, password, and database name to match your local MySQL installation. If you used the recommended database name above, the database setting should be cs340_owensk.

The connection is established by the DAO; the CLI driver calls its methods. Do not add SQL queries directly to the CLI file.

The DAO constructor in bubble_up_dao.py accepts host, user, password, and database. The CLI script must pass these four settings when creating BubbleUpDAO. Confirm the values in the final bubble_up_cli.py before running the demonstration.

## Running the Python Application

1. Confirm MySQL Server is running and both ddl.sql and plsql.sql have been imported.
2. Confirm the connection settings described above match your MySQL installation.
3. From the project directory, with the virtual environment activated (if used), run bubble_up_cli.py:

   python bubble_up_cli.py

   On Windows without a virtual environment, you can alternatively run:

   py bubble_up_cli.py

The application automatically executes its demonstration methods when launched. No additional commands or user input are required. The driver automatically resets the database at startup, deleting existing project table data.

## Expected Output

When bubble_up_cli.py is executed, it automatically demonstrates the database operations.

The demonstration performs the following operations:

- Retrieve and display records from the five database tables: locations, employees, schedules, employee_schedules, and sales.
- Demonstrate retrieving individual records by their IDs.
- Demonstrate creating a new employee schedule assignment.
- Demonstrate updating an existing employee schedule assignment.
- Demonstrate deleting an employee schedule assignment.
- Demonstrate rejection of duplicate assignments and invalid employee IDs.
- Demonstrate that updating or deleting a nonexistent assignment returns zero affected rows.
- RESET the database at startup, restoring the original schema and sample data. The captured output begins with “Reset successful: True”.

The captured CLI_OUT.txt confirms successful RESET, creation of assignment ID 11, rejection of duplicate and invalid foreign key inserts (errors 1062 and 1452), successful update and deletion of one row each, and zero affected rows for nonexistent assignments. The final READ returns the original ten assignments. The application uses the sample data imported from ddl.sql. Successful execution should demonstrate that the Python application can communicate with the MySQL database and perform the required operations.

## Supported Database Operations

The Python DAO supports the following operations:

- Retrieving all records from each of the five tables.
- Retrieving individual records by ID.
- Creating employee-to-schedule assignments.
- Updating employee-to-schedule assignments.
- Deleting employee-to-schedule assignments.
- Resetting the database using reset_database(), which calls sp_load_bubble_up_db() and returns True on success or False on a MySQL error.

CREATE, UPDATE, and DELETE use cursor.callproc() to execute the stored procedures in plsql.sql. CREATE returns the new assignment ID, while UPDATE and DELETE return the number of affected rows. READ operations continue to use SQL SELECT statements in the DAO.

The database also enforces primary keys, foreign keys, and a composite UNIQUE constraint to prevent duplicate employee/schedule assignments.

The DAO orders its get-all results by record ID and uses exception handling and transaction rollback for failed CREATE, UPDATE, and DELETE operations.

## Acknowledgements and AI Usage

The project code and database design were developed by the team, with AI assistance disclosed below.

Claude (Anthropic): Used for syntax checking and proofreading SQL and Python files and for formatting CLI output. Documented prompts:
- "Check for syntax errors in attached file."
- "Can you arrange this code's output into a readable output?"

ChatGPT (OpenAI): Used to assist with database design discussions, SQL and Python review, README revisions.
