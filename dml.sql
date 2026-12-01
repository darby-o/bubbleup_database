-- Bubble Up Food Truck: Data Manipulation Queries
-- Team 41: Dave Owens and Jow Aldana
-- CS340 Project Step 4

-- Placeholder convention: variables prefixed with @ (e.g. @employee_id)
-- represent values supplied by the Python application tier at run time.
-- In the Python code, these same values are passed as %s values.

-- Updates: change SQL to PL/SQL for CUD for employee_schedule intersection table

-- File was provided to Claude to check for syntax/proofreading. Prompt given: "Check for syntax errors in attached file."

-- Employees Table
-- Read all employees
SELECT employee_id, first_name, last_name, phone_number
FROM employees
ORDER BY employee_id;

-- Read one employee by ID
SELECT employee_id, first_name, last_name, phone_number
FROM employees
WHERE employee_id = @employee_id;


-- Locations Table
-- Read all locations
SELECT location_id, location_name, address
FROM locations
ORDER BY location_id;

-- Read one location by ID
SELECT location_id, location_name, address
FROM locations
WHERE location_id = @location_id;


-- Schedules Table
-- Read all schedules, with their location names
SELECT schedules.schedule_id, locations.location_name,
       schedules.date_time_in, schedules.date_time_out
FROM schedules
INNER JOIN locations ON schedules.location_id = locations.location_id
ORDER BY schedule_id;

-- Read a schedule with its location name by id
SELECT schedules.schedule_id, locations.location_name,
       schedules.date_time_in, schedules.date_time_out
FROM schedules
INNER JOIN locations ON schedules.location_id = locations.location_id
WHERE schedule_id = @schedule_id;


-- Sales Table
-- Read all sales, with their employee names and location names
SELECT sales.sale_id, employees.first_name, employees.last_name,
       locations.location_name, sales.amount, sales.date_time
FROM sales
INNER JOIN employees ON sales.employee_id = employees.employee_id
INNER JOIN locations ON sales.location_id = locations.location_id
ORDER BY sale_id;

-- Read a sale with its employee name and location name by id
SELECT sales.sale_id, employees.first_name, employees.last_name,
       locations.location_name, sales.amount, sales.date_time
FROM sales
INNER JOIN employees ON sales.employee_id = employees.employee_id
INNER JOIN locations ON sales.location_id = locations.location_id
WHERE sale_id = @sale_id;


-- Employee Schedules Table
-- Read all employee schedules
SELECT employee_schedule_id, employee_id, schedule_id
FROM employee_schedules
ORDER BY employee_schedule_id;

-- Read one employee schedule by ID
SELECT employee_schedule_id, employee_id, schedule_id
FROM employee_schedules
WHERE employee_schedule_id = @employee_schedule_id;

-- Create an employee schedule (assign an employee to a schedule)
CALL sp_create_employee_schedule(@employee_id, @schedule_id, @new_employee_schedule_id);
SELECT @new_employee_schedule_id;

-- Update an employee schedule
CALL sp_update_employee_schedule(@employee_schedule_id, @employee_id, @schedule_id, @rows_affected);
SELECT @rows_affected;

-- Delete an employee schedule
CALL sp_delete_employee_schedule(@employee_schedule_id, @rows_affected);
SELECT @rows_affected;