-- Bubble Up Food Truck Database
-- Team 41: Dave Owens and Joe Aldana
-- CS340 Project Step 4

-- Updates: changed hardcoded FK values to subqueries in the sample inserts for schedules, employee_schedules and sales per TA feedback.
-- File was provided to Claude to check for syntax/proofreading. Prompt given: "Check for syntax errors in attached file."

-- Procedure to create the database.

DROP PROCEDURE IF EXISTS sp_load_bubble_up_db;
DELIMITER //

CREATE PROCEDURE sp_load_bubble_up_db()
BEGIN
    SET FOREIGN_KEY_CHECKS = 0;

    -- DROPS so the procedure can be rerun
    DROP TABLE IF EXISTS employee_schedules;
    DROP TABLE IF EXISTS sales;
    DROP TABLE IF EXISTS schedules;
    DROP TABLE IF EXISTS employees;
    DROP TABLE IF EXISTS locations;

    -- Create the tables
    CREATE TABLE locations(
        location_id INT AUTO_INCREMENT,
        location_name VARCHAR(45) NOT NULL UNIQUE,
        address VARCHAR(255) NOT NULL UNIQUE,
        PRIMARY KEY (location_id)
    );

    CREATE TABLE employees(
        employee_id INT AUTO_INCREMENT,
        first_name VARCHAR(45) NOT NULL,
        last_name VARCHAR(45) NOT NULL,
        phone_number VARCHAR(20) NOT NULL UNIQUE,
        PRIMARY KEY (employee_id)
    );

    CREATE TABLE schedules(
        schedule_id INT AUTO_INCREMENT,
        location_id INT NOT NULL,
        date_time_in DATETIME NOT NULL UNIQUE,
        date_time_out DATETIME NOT NULL UNIQUE,
        PRIMARY KEY (schedule_id),

        -- Cascades if a location id changes, but prevents deleting a
        -- location that a schedule references
        CONSTRAINT fk_schedules_location
            FOREIGN KEY (location_id)
            REFERENCES locations(location_id)
            ON UPDATE CASCADE
            ON DELETE RESTRICT,

        -- Time out must be after time in
        CONSTRAINT chk_schedule_times
            CHECK (date_time_out > date_time_in)
    );

    CREATE TABLE employee_schedules(
        employee_schedule_id INT AUTO_INCREMENT,
        employee_id INT NOT NULL,
        schedule_id INT NOT NULL,
        PRIMARY KEY (employee_schedule_id),

        -- Cascade if an employee id is changed/deleted
        CONSTRAINT fk_employee_id
            FOREIGN KEY (employee_id)
            REFERENCES employees(employee_id)
            ON UPDATE CASCADE
            ON DELETE CASCADE,

        -- Cascade if a schedule id is changed/deleted
        CONSTRAINT fk_schedule_id
            FOREIGN KEY (schedule_id)
            REFERENCES schedules(schedule_id)
            ON UPDATE CASCADE
            ON DELETE CASCADE,

        -- Prevent assigning the same employee to the same schedule twice
        CONSTRAINT uq_employee_schedule UNIQUE (employee_id, schedule_id)
    );

    CREATE TABLE sales(
        sale_id INT AUTO_INCREMENT,
        employee_id INT NOT NULL,
        location_id INT NOT NULL,
        amount DECIMAL(8,2) NOT NULL,
        date_time DATETIME NOT NULL,
        PRIMARY KEY (sale_id),

        -- Cascades if an employee id changes, but prevents deleting an
        -- employee that has sales
        CONSTRAINT fk_sales_employee
            FOREIGN KEY (employee_id)
            REFERENCES employees(employee_id)
            ON UPDATE CASCADE
            ON DELETE RESTRICT,

        -- Cascades if a location id changes, but prevents deleting a
        -- location that has sales
        CONSTRAINT fk_sales_location
            FOREIGN KEY (location_id)
            REFERENCES locations(location_id)
            ON UPDATE CASCADE
            ON DELETE RESTRICT,

        -- Sale amounts cannot be negative
        CONSTRAINT chk_sales_amount
            CHECK (amount >= 0)
    );

    -- Sample data
    INSERT INTO locations (location_name, address)
    VALUES
    ('Downtown Center', '167 Main St.'),
    ('University Campus', '421 Study Dr.'),
    ('Farmers Market', '765 Lucky Ave.');

    INSERT INTO employees (first_name, last_name, phone_number)
    VALUES
    ('James', 'Wilson', '586-0101'),
    ('Maria', 'Garcia', '247-7495'),
    ('David', 'Chen', '521-2374'),
    ('Sarah', 'Kim', '539-6287'),
    ('Michael', 'Brown', '808-2015'),
    ('Emily', 'Davis', '956-7854');

    -- Foreign keys are looked up with subqueries instead of hard-coded IDs:
    -- locations by location_name, employees by first and last name,
    -- and schedules by their (unique) date_time_in.
    INSERT INTO schedules (location_id, date_time_in, date_time_out)
    VALUES
    ((SELECT location_id FROM locations WHERE location_name = 'Downtown Center'),
        '2026-11-01 10:00:00', '2026-11-01 18:00:00'),
    ((SELECT location_id FROM locations WHERE location_name = 'University Campus'),
        '2026-11-02 11:00:00', '2026-11-02 19:00:00'),
    ((SELECT location_id FROM locations WHERE location_name = 'Farmers Market'),
        '2026-11-03 09:00:00', '2026-11-03 16:00:00'),
    ((SELECT location_id FROM locations WHERE location_name = 'Downtown Center'),
        '2026-11-04 18:00:00', '2026-11-05 02:00:00'),
    ((SELECT location_id FROM locations WHERE location_name = 'University Campus'),
        '2026-11-05 12:00:00', '2026-11-05 20:00:00');

    INSERT INTO employee_schedules (employee_id, schedule_id)
    VALUES
    ((SELECT employee_id FROM employees WHERE first_name = 'James' AND last_name = 'Wilson'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-01 10:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'Maria' AND last_name = 'Garcia'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-01 10:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'David' AND last_name = 'Chen'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-02 11:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'Sarah' AND last_name = 'Kim'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-02 11:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'Michael' AND last_name = 'Brown'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-03 09:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'Emily' AND last_name = 'Davis'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-03 09:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'James' AND last_name = 'Wilson'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-04 18:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'David' AND last_name = 'Chen'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-04 18:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'Maria' AND last_name = 'Garcia'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-05 12:00:00')),
    ((SELECT employee_id FROM employees WHERE first_name = 'Michael' AND last_name = 'Brown'),
        (SELECT schedule_id FROM schedules WHERE date_time_in = '2026-11-05 12:00:00'));

    INSERT INTO sales (employee_id, location_id, amount, date_time)
    VALUES
    ((SELECT employee_id FROM employees WHERE first_name = 'James' AND last_name = 'Wilson'),
        (SELECT location_id FROM locations WHERE location_name = 'Downtown Center'),
        24.50, '2026-11-01 12:30:00'),
    ((SELECT employee_id FROM employees WHERE first_name = 'Maria' AND last_name = 'Garcia'),
        (SELECT location_id FROM locations WHERE location_name = 'Downtown Center'),
        18.75, '2026-11-01 15:45:00'),
    ((SELECT employee_id FROM employees WHERE first_name = 'David' AND last_name = 'Chen'),
        (SELECT location_id FROM locations WHERE location_name = 'University Campus'),
        32.00, '2026-11-02 13:15:00'),
    ((SELECT employee_id FROM employees WHERE first_name = 'Michael' AND last_name = 'Brown'),
        (SELECT location_id FROM locations WHERE location_name = 'Farmers Market'),
        45.25, '2026-11-03 11:20:00'),
    ((SELECT employee_id FROM employees WHERE first_name = 'James' AND last_name = 'Wilson'),
        (SELECT location_id FROM locations WHERE location_name = 'Downtown Center'),
        27.50, '2026-11-04 23:30:00');

    SET FOREIGN_KEY_CHECKS = 1;
END //

DELIMITER ;

-- Build the database
CALL sp_load_bubble_up_db();