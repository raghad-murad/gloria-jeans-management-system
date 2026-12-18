# backend/routes/employees.py
"""Profile page data and branch-manager employee management."""

from flask import Blueprint, jsonify, request, session
from mysql.connector import IntegrityError

from db import db_cursor
from decorators import is_manager, login_required, manager_required
from validation import clean, error

employees = Blueprint('employees', __name__)


def _employee_in_my_branch(cursor, employee_id):
    """True if the target employee works in the logged-in manager's branch."""
    cursor.execute('SELECT BranchID FROM Employees WHERE EmployeeID = %s', (employee_id,))
    row = cursor.fetchone()
    return row is not None and row['BranchID'] == session['branch_id']


@employees.route('/profile')
@login_required
def get_profile():
    """
    Current user's details, their own orders, and (for managers)
    every employee in the same branch.
    """
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT e.*, r.RoleName
            FROM Employees e
            JOIN Roles r ON e.RoleID = r.RoleID
            WHERE e.EmployeeID = %s
        ''', (session['employee_id'],))
        employee = cursor.fetchone()

        cursor.execute('''
            SELECT OrderID, TotalAmount, OrderDate
            FROM Orders
            WHERE EmployeeID = %s
            ORDER BY OrderDate DESC
        ''', (session['employee_id'],))
        personal_orders = cursor.fetchall()

        branch_employees = None
        if is_manager(session['employee_id']):
            cursor.execute('''
                SELECT e.EmployeeID, e.FullName, e.Salary, r.RoleName, u.Username
                FROM Employees e
                JOIN Roles r ON e.RoleID = r.RoleID
                LEFT JOIN Users u ON e.EmployeeID = u.EmployeeID
                WHERE e.BranchID = %s
            ''', (employee['BranchID'],))
            branch_employees = cursor.fetchall()

    return jsonify({
        'employee': employee,
        'personal_orders': personal_orders,
        'branch_employees': branch_employees
    })


@employees.route('/add_employee', methods=['POST'])
@manager_required
def add_employee():
    """Add an employee to the manager's own branch."""
    data = request.get_json(silent=True) or {}
    full_name = clean(data.get('fullName'))
    salary = data.get('salary')
    role_id = data.get('roleId')

    if not full_name or salary in (None, '') or role_id in (None, ''):
        return error('Missing required fields')
    try:
        salary = float(salary)
        role_id = int(role_id)
    except (TypeError, ValueError):
        return error('Salary and role must be numbers')
    if salary < 0:
        return error('Salary cannot be negative')

    with db_cursor(commit=True) as cursor:
        cursor.execute('SELECT 1 FROM Roles WHERE RoleID = %s', (role_id,))
        if not cursor.fetchone():
            return error('Unknown role')

        cursor.execute('''
            INSERT INTO Employees (FullName, HireDate, Salary, BranchID, RoleID)
            VALUES (%s, CURDATE(), %s, %s, %s)
        ''', (full_name, salary, session['branch_id'], role_id))

    return jsonify({'success': True, 'message': 'Employee added successfully'})


@employees.route('/update_employee/<int:employee_id>', methods=['PUT'])
@manager_required
def update_employee(employee_id):
    """Edit name, salary, role and username of an employee in the manager's branch."""
    data = request.get_json(silent=True) or {}
    full_name = clean(data.get('full_name'))
    role = clean(data.get('role'))
    try:
        salary = float(data.get('salary'))
    except (TypeError, ValueError):
        return error('Salary must be a number')
    if not full_name or not role:
        return error('Missing required fields')

    with db_cursor(commit=True) as cursor:
        if not _employee_in_my_branch(cursor, employee_id):
            return error('Employee not found in your branch', 404)

        cursor.execute('SELECT RoleID FROM Roles WHERE RoleName = %s', (role,))
        role_row = cursor.fetchone()
        if not role_row:
            return error('Unknown role')

        cursor.execute('''
            UPDATE Employees SET FullName = %s, Salary = %s, RoleID = %s
            WHERE EmployeeID = %s
        ''', (full_name, salary, role_row['RoleID'], employee_id))

        username = clean(data.get('username'))
        if username and username != '---':
            try:
                cursor.execute('UPDATE Users SET Username = %s WHERE EmployeeID = %s',
                               (username, employee_id))
            except IntegrityError:
                return error('This username is already taken', 409)

    return jsonify({'success': True, 'message': 'Update successful'})


@employees.route('/delete_employee/<int:employee_id>', methods=['DELETE'])
@manager_required
def delete_employee(employee_id):
    """Delete an employee (and their orders/login). Managers can't delete themselves."""
    if employee_id == session['employee_id']:
        return error('You cannot delete your own account')

    with db_cursor(commit=True) as cursor:
        if not _employee_in_my_branch(cursor, employee_id):
            return error('Employee not found in your branch', 404)

        # Delete child rows first because of foreign keys
        cursor.execute('''
            DELETE FROM Order_Items
            WHERE OrderID IN (SELECT OrderID FROM Orders WHERE EmployeeID = %s)
        ''', (employee_id,))
        cursor.execute('DELETE FROM Orders WHERE EmployeeID = %s', (employee_id,))
        cursor.execute('DELETE FROM Users WHERE EmployeeID = %s', (employee_id,))
        cursor.execute('DELETE FROM Employees WHERE EmployeeID = %s', (employee_id,))

    return jsonify({'success': True, 'message': 'Employee deleted successfully'})
