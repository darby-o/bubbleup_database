-- Bubble Up Food Truck Database
-- Team 41: Dave Owens and Joe Aldana
-- CS340 Project Step 4

-- File was provided to Claude to check for syntax/proofreading. Prompt given: "Check for syntax errors in attached file."

-- Updates: CREATE, UPDATE and DELETE for the employee_schedules intersection table.

-- CREATE: assign an employee to a schedule
DROP PROCEDURE IF EXISTS sp_create_employee_schedule;
DELIMITER //

CREATE PROCEDURE sp_create_employee_schedule(
	IN p_employee_id INT,
    IN p_schedule_id INT, 
    OUT p_employee_schedule_id INT
)
BEGIN
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
		ROLLBACK;
        RESIGNAL;
	END;
    
    START TRANSACTION;
    
    INSERT INTO employee_schedules (employee_id, schedule_id)
    VALUES (p_employee_id, p_schedule_id);
    
    SET p_employee_schedule_id = LAST_INSERT_ID();
    
    COMMIT;
END //
DELIMITER ;


-- UPDATE: change which employee and schedule an assignment links
DROP PROCEDURE IF EXISTS sp_update_employee_schedule;
DELIMITER //
CREATE PROCEDURE sp_update_employee_schedule(
    IN p_employee_schedule_id INT,
    IN p_employee_id INT,
    IN p_schedule_id INT,
    OUT p_rows_affected INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE employee_schedules
    SET employee_id = p_employee_id, schedule_id = p_schedule_id
    WHERE employee_schedule_id = p_employee_schedule_id;

    SET p_rows_affected = ROW_COUNT();

    COMMIT;
END //
DELIMITER ;


-- DELETE: remove an employee's assignment to a schedule
DROP PROCEDURE IF EXISTS sp_delete_employee_schedule;
DELIMITER //
CREATE PROCEDURE sp_delete_employee_schedule(
    IN p_employee_schedule_id INT,
    OUT p_rows_affected INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM employee_schedules
    WHERE employee_schedule_id = p_employee_schedule_id;

    SET p_rows_affected = ROW_COUNT();

    COMMIT;
END //
DELIMITER ;