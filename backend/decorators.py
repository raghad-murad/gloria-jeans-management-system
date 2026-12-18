# backend/decorators.py
"""Access-control decorators shared by all blueprints."""

from functools import wraps

from flask import jsonify, session

from db import db_cursor


def login_required(view):
    """Return 401 unless an employee is logged in (employee_id in the session)."""
    @wraps(view)
    def wrapper(*args, **kwargs):
        if 'employee_id' not in session:
            return jsonify({
                'success': False,
                'error': 'Unauthorized',
                'message': 'Please log in first'
            }), 401
        return view(*args, **kwargs)
    return wrapper


def is_manager(employee_id):
    """Single source of truth for the manager check: the role name is 'Manager'."""
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT r.RoleName
            FROM Employees e
            JOIN Roles r ON e.RoleID = r.RoleID
            WHERE e.EmployeeID = %s
        ''', (employee_id,))
        row = cursor.fetchone()
    return bool(row) and row['RoleName'].lower() == 'manager'


def manager_required(view):
    """Require a logged-in employee whose role is Manager, otherwise 401/403."""
    @wraps(view)
    @login_required
    def wrapper(*args, **kwargs):
        if not is_manager(session['employee_id']):
            return jsonify({
                'success': False,
                'error': 'Permission denied',
                'message': 'Only branch managers can do this'
            }), 403
        return view(*args, **kwargs)
    return wrapper
