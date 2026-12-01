"""
Bubble Up Food Truck Client
Group 41
Dave Owens and Joe Aldana

Updates from draft:
- Added ORDER BYs to get_all_* READ functions for streamlined output.
- Added try/except blocks to the CREATE, UPDATE, and DELETE functions for error handling.
- CUD now call the stored procedures in plsql.sql

File was provided to Claude to check for syntax/proofreading. Prompt given: "Check for syntax errors in attached file."
"""

import mysql.connector

class BubbleUpDAO:
    def __init__(self, host, user, password, database):
        # Manage the database connection
        self.db = mysql.connector.connect(
            host=host, user=user, password=password, database=database
        )

    def close(self):
        self.db.close()

    # Reset the database to its original sample data
    def reset_database(self):
        cursor = self.db.cursor()
        try:
            cursor.callproc("sp_load_bubble_up_db")
            self.db.commit()
            return True
        except mysql.connector.Error as err:
            self.db.rollback()
            print(f"Reset failed: {err}")
            return False
        finally:
            cursor.close()

    """
    Employees table
    """
    # Read all employees
    def get_all_employees(self):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT employee_id, first_name, last_name, phone_number
        FROM employees
        ORDER BY employee_id;
        """
        cursor.execute(sql)
        results = cursor.fetchall()
        cursor.close()
        return results

    # Read employee by id
    def get_employee_by_id(self, employee_id):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT employee_id, first_name, last_name, phone_number
        FROM employees
        WHERE employee_id = %s;
        """
        cursor.execute(sql, (employee_id,))
        results = cursor.fetchall()
        cursor.close()
        return results

    """
    Locations table
    """
    # Read all locations
    def get_all_locations(self):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT location_id, location_name, address
        FROM locations
        ORDER BY location_id;
        """
        cursor.execute(sql)
        results = cursor.fetchall()
        cursor.close()
        return results

    # Read location by id
    def get_location_by_id(self, location_id):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT location_id, location_name, address
        FROM locations
        WHERE location_id = %s;
        """
        cursor.execute(sql, (location_id,))
        results = cursor.fetchall()
        cursor.close()
        return results

    """
    Schedules table
    """
    # Read all schedules
    def get_all_schedules(self):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT schedules.schedule_id, locations.location_name,
            schedules.date_time_in, schedules.date_time_out
        FROM schedules
        INNER JOIN locations ON schedules.location_id = locations.location_id
        ORDER BY schedule_id;
        """
        cursor.execute(sql)
        results = cursor.fetchall()
        cursor.close()
        return results

    # Read schedule by id
    def get_schedule_by_id(self, schedule_id):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT schedules.schedule_id, locations.location_name,
            schedules.date_time_in, schedules.date_time_out
        FROM schedules
        INNER JOIN locations ON schedules.location_id = locations.location_id
        WHERE schedule_id = %s;
        """
        cursor.execute(sql, (schedule_id,))
        results = cursor.fetchall()
        cursor.close()
        return results

    """
    Sales table
    """
    # Read all sales
    def get_all_sales(self):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT sales.sale_id, employees.first_name, employees.last_name,
            locations.location_name, sales.amount, sales.date_time
        FROM sales
        INNER JOIN employees ON sales.employee_id = employees.employee_id
        INNER JOIN locations ON sales.location_id = locations.location_id
        ORDER BY sale_id;
        """
        cursor.execute(sql)
        results = cursor.fetchall()
        cursor.close()
        return results

    # Read sale by id
    def get_sale_by_id(self, sale_id):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT sales.sale_id, employees.first_name, employees.last_name,
            locations.location_name, sales.amount, sales.date_time
        FROM sales
        INNER JOIN employees ON sales.employee_id = employees.employee_id
        INNER JOIN locations ON sales.location_id = locations.location_id
        WHERE sale_id = %s;
        """
        cursor.execute(sql, (sale_id,))
        results = cursor.fetchall()
        cursor.close()
        return results

    """
    Employee_Schedules table
    """
    # Read all employee schedules
    def get_employee_schedules(self):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT employee_schedule_id, employee_id, schedule_id
        FROM employee_schedules
        ORDER BY employee_schedule_id;
        """
        cursor.execute(sql)
        results = cursor.fetchall()
        cursor.close()
        return results

    # Read employee schedule by id
    def get_employee_schedules_by_id(self, employee_schedule_id):
        cursor = self.db.cursor(dictionary=True)
        sql = """
        SELECT employee_schedule_id, employee_id, schedule_id
        FROM employee_schedules
        WHERE employee_schedule_id = %s;
        """
        cursor.execute(sql, (employee_schedule_id,))
        results = cursor.fetchall()
        cursor.close()
        return results

    # Create employee schedule
    def create_employee_schedules(self, employee_id, schedule_id):
        cursor = self.db.cursor()
        try:
            result = cursor.callproc(
                "sp_create_employee_schedule", (employee_id, schedule_id, 0)
            )
            return result[2]
        except mysql.connector.Error as err:
            self.db.rollback()
            print(f"Create failed: {err}")
            return 0
        finally:
            cursor.close()

    # Update employee schedule
    def update_employee_schedules(self, employee_schedule_id, employee_id, schedule_id):
        cursor = self.db.cursor()
        try:
            result = cursor.callproc(
                "sp_update_employee_schedule",
                (employee_schedule_id, employee_id, schedule_id, 0)
            )
            return result[3]
        except mysql.connector.Error as err:
            self.db.rollback()
            print(f"Update failed: {err}")
            return 0
        finally:
            cursor.close()

    # Delete employee schedule
    def delete_employee_schedules(self, employee_schedule_id):
        cursor = self.db.cursor()
        try:
            result = cursor.callproc(
                "sp_delete_employee_schedule", (employee_schedule_id, 0)
            )
            return result[1]
        except mysql.connector.Error as err:
            self.db.rollback()
            print(f"Delete failed: {err}")
            return 0
        finally:
            cursor.close()