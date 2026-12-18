# backend/routes/branches.py
"""Branch information (branches.html)."""

from flask import Blueprint, jsonify

from db import db_cursor
from decorators import login_required
from validation import error

branches = Blueprint('branches', __name__)


@branches.route('/get_branches')
@login_required
def get_branches():
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT
                b.BranchID, b.BranchName, b.City, b.Address,
                COUNT(e.EmployeeID) AS EmployeeCount,
                m.FullName AS ManagerName
            FROM Branches b
            LEFT JOIN Employees e ON b.BranchID = e.BranchID
            LEFT JOIN Employees m ON b.ManagerID = m.EmployeeID
            GROUP BY b.BranchID
        ''')
        return jsonify(cursor.fetchall())


@branches.route('/get_managers')
@login_required
def get_managers():
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT e.EmployeeID, e.FullName
            FROM Employees e
            JOIN Roles r ON e.RoleID = r.RoleID
            WHERE r.RoleName = 'Manager'
        ''')
        return jsonify(cursor.fetchall())


@branches.route('/get_branch/<int:branch_id>')
@login_required
def get_branch(branch_id):
    with db_cursor() as cursor:
        cursor.execute('SELECT * FROM Branches WHERE BranchID = %s', (branch_id,))
        branch = cursor.fetchone()
    if not branch:
        return error('Branch not found', 404)
    return jsonify(branch)
