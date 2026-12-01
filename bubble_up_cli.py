"""
Bubble Up Food Truck Client
Group 41
Dave Owens and Joe Aldana
CS340 Project Step 4

Updates: CUD on employee_schedules now run through stored procedures.
Also shows error cases (duplicate creates, invalid IDs, and missing rows.)

File was provided to Claude to check for syntax/proofreading. Prompt given: "Check for syntax errors in attached file."
Also prompted the AI to help format the output in a readable manner. "Can you arrange this code's output into a readable output?"
"""

from bubble_up_dao import BubbleUpDAO

# ---- Connection settings (change to your own credentials) ----
HOST = "localhost"
USER = "root"
PASSWORD = ""
DATABASE = "cs340_owensk"

# A pair that does NOT already exist in the sample data,
# used to test CREATE (the table has a UNIQUE (employee_id, schedule_id) rule)
NEW_EMPLOYEE_ID = 4
NEW_SCHEDULE_ID = 5

# A pair that DOES already exist in the sample data, used to test a duplicate
EXISTING_EMPLOYEE_ID = 1
EXISTING_SCHEDULE_ID = 1

# The values the new row will be changed to, used to test UPDATE
UPDATED_EMPLOYEE_ID = 6
UPDATED_SCHEDULE_ID = 4

# An ID that does not exist, to show a lookup with no match
MISSING_ID = 999


def show(title, rows):
    """Print a heading and each returned row on its own line."""
    print(f"\n=== {title} ===")
    if not rows:
        print("(no rows returned)")
        return
    if isinstance(rows, dict):
        rows = [rows]
    for row in rows:
        print(row)


def main():
    dao = BubbleUpDAO(HOST, USER, PASSWORD, DATABASE)

    try:
        # ---------------- RESET: start from the original sample data ----------------
        print("=== RESET database via sp_load_bubble_up_db ===")
        print(f"Reset successful: {dao.reset_database()}")

        # ---------------- READ: employees ----------------
        show("READ all employees", dao.get_all_employees())
        show("READ employee by id = 1", dao.get_employee_by_id(1))
        show(f"READ employee by id = {MISSING_ID} (no match)",
             dao.get_employee_by_id(MISSING_ID))

        # ---------------- READ: locations ----------------
        show("READ all locations", dao.get_all_locations())
        show("READ location by id = 1", dao.get_location_by_id(1))
        show(f"READ location by id = {MISSING_ID} (no match)",
             dao.get_location_by_id(MISSING_ID))

        # ---------------- READ: schedules ----------------
        show("READ all schedules", dao.get_all_schedules())
        show("READ schedule by id = 1", dao.get_schedule_by_id(1))
        show(f"READ schedule by id = {MISSING_ID} (no match)",
             dao.get_schedule_by_id(MISSING_ID))

        # ---------------- READ: sales ----------------
        show("READ all sales", dao.get_all_sales())
        show("READ sale by id = 1", dao.get_sale_by_id(1))
        show(f"READ sale by id = {MISSING_ID} (no match)",
             dao.get_sale_by_id(MISSING_ID))

        # ---------------- READ: employee_schedules ----------------
        show("READ all employee_schedules", dao.get_employee_schedules())
        show("READ employee_schedule by id = 1",
             dao.get_employee_schedules_by_id(1))
        show(f"READ employee_schedule by id = {MISSING_ID} (no match)",
             dao.get_employee_schedules_by_id(MISSING_ID))

        # ---------------- CREATE: employee_schedules ----------------
        print(f"\n=== CREATE employee_schedule via sp_create_employee_schedule "
              f"(employee_id={NEW_EMPLOYEE_ID}, schedule_id={NEW_SCHEDULE_ID}) ===")
        new_id = dao.create_employee_schedules(NEW_EMPLOYEE_ID, NEW_SCHEDULE_ID)
        print(f"New employee_schedule_id: {new_id}")
        show(f"READ new employee_schedule by id = {new_id} (after CREATE)",
             dao.get_employee_schedules_by_id(new_id))

        print(f"\n=== CREATE duplicate (employee_id={EXISTING_EMPLOYEE_ID}, "
              f"schedule_id={EXISTING_SCHEDULE_ID}) - should fail ===")
        result = dao.create_employee_schedules(
            EXISTING_EMPLOYEE_ID, EXISTING_SCHEDULE_ID)
        print(f"Returned: {result}")

        print(f"\n=== CREATE with invalid employee_id={MISSING_ID} - should fail ===")
        result = dao.create_employee_schedules(MISSING_ID, NEW_SCHEDULE_ID)
        print(f"Returned: {result}")

        # ---------------- UPDATE: employee_schedules ----------------
        print(f"\n=== UPDATE employee_schedule id = {new_id} via "
              f"sp_update_employee_schedule to (employee_id={UPDATED_EMPLOYEE_ID}, "
              f"schedule_id={UPDATED_SCHEDULE_ID}) ===")
        updated = dao.update_employee_schedules(
            new_id, UPDATED_EMPLOYEE_ID, UPDATED_SCHEDULE_ID)
        print(f"Rows updated: {updated}")
        show(f"READ employee_schedule by id = {new_id} (after UPDATE)",
             dao.get_employee_schedules_by_id(new_id))

        print(f"\n=== UPDATE missing employee_schedule id = {MISSING_ID} "
              f"- no row to update ===")
        updated = dao.update_employee_schedules(
            MISSING_ID, UPDATED_EMPLOYEE_ID, UPDATED_SCHEDULE_ID)
        print(f"Rows updated: {updated}")

        # ---------------- DELETE: employee_schedules ----------------
        print(f"\n=== DELETE employee_schedule id = {new_id} via "
              f"sp_delete_employee_schedule ===")
        deleted = dao.delete_employee_schedules(new_id)
        print(f"Rows deleted: {deleted}")
        show(f"READ employee_schedule by id = {new_id} (after DELETE)",
             dao.get_employee_schedules_by_id(new_id))

        print(f"\n=== DELETE missing employee_schedule id = {MISSING_ID} "
              f"- no row to delete ===")
        deleted = dao.delete_employee_schedules(MISSING_ID)
        print(f"Rows deleted: {deleted}")

        show("READ all employee_schedules (after all changes)",
             dao.get_employee_schedules())

    finally:
        dao.close()


if __name__ == "__main__":
    main()