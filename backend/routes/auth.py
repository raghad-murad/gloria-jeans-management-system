# backend/routes/auth.py
"""Sign-in / sign-up, logout and the current user's own account settings."""

from flask import Blueprint, jsonify, request, session
from mysql.connector import IntegrityError

from db import db_cursor
from decorators import login_required
from security import hash_password, verify_password
from validation import clean, error

auth = Blueprint('auth', __name__)


@auth.route('/register', methods=['POST'])
def register():
    """Create a login for an existing employee (signin_signup.html)."""
    data = request.get_json(silent=True) or {}
    employee_id = clean(data.get('employeeId'))
    username = clean(data.get('username'))
    password = data.get('password') or ''
    confirm_password = data.get('confirmPassword') or ''
    branch = clean(data.get('branch'))

    if not all([employee_id, username, password, confirm_password, branch]):
        return error('Please fill in all fields')
    if password != confirm_password:
        return error('Passwords do not match')

    with db_cursor(commit=True) as cursor:
        # 1. The employee must exist
        cursor.execute('SELECT * FROM Employees WHERE EmployeeID = %s', (employee_id,))
        employee = cursor.fetchone()
        if not employee:
            return error('This employee does not exist in the database')

        # 2. One account per employee
        cursor.execute('SELECT 1 FROM Users WHERE EmployeeID = %s', (employee_id,))
        if cursor.fetchone():
            return error('This employee already has an account')

        # 3. The branch entered must match the employee's branch
        if branch != str(employee['BranchID']):
            return error('The branch number you entered is incorrect')

        try:
            cursor.execute(
                'INSERT INTO Users (Username, PasswordHash, EmployeeID) VALUES (%s, %s, %s)',
                (username, hash_password(password), employee_id)
            )
        except IntegrityError:
            return error('This username is already taken', 409)

    return jsonify({'success': True, 'message': 'Account created successfully'})


@auth.route('/login', methods=['POST'])
def login():
    """Check credentials and start a session."""
    data = request.get_json(silent=True) or {}
    username = clean(data.get('username'))
    password = data.get('password') or ''

    if not username or not password:
        return error('Please enter both username and password')

    with db_cursor(commit=True) as cursor:
        cursor.execute('''
            SELECT u.UserID, u.PasswordHash, e.EmployeeID, e.BranchID
            FROM Users u
            JOIN Employees e ON u.EmployeeID = e.EmployeeID
            WHERE u.Username = %s
        ''', (username,))
        user = cursor.fetchone()

        # Same message for unknown user and wrong password (don't reveal which usernames exist)
        valid, needs_rehash = verify_password(user['PasswordHash'], password) if user else (False, False)
        if not valid:
            return error('Incorrect username or password', 401)

        # Upgrade old SHA-256 hashes to werkzeug hashes on successful login
        if needs_rehash:
            cursor.execute('UPDATE Users SET PasswordHash = %s WHERE UserID = %s',
                           (hash_password(password), user['UserID']))

    session.clear()
    session['employee_id'] = user['EmployeeID']
    session['branch_id'] = user['BranchID']

    return jsonify({
        'success': True,
        'message': 'Login successful',
        'employee_id': user['EmployeeID'],
        'branch_id': user['BranchID']
    })


@auth.route('/logout')
def logout():
    session.clear()
    return jsonify({'success': True, 'message': 'Logged out successfully'})


@auth.route('/current_user')
@login_required
def get_current_user():
    """Details of the logged-in employee, with branch and role names."""
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT e.*, b.BranchName, r.RoleName
            FROM Employees e
            JOIN Branches b ON e.BranchID = b.BranchID
            JOIN Roles r ON e.RoleID = r.RoleID
            WHERE e.EmployeeID = %s
        ''', (session['employee_id'],))
        return jsonify(cursor.fetchone())


@auth.route('/update_username', methods=['POST'])
@login_required
def update_username():
    data = request.get_json(silent=True) or {}
    new_username = clean(data.get('newUsername'))
    if not new_username:
        return error('Please provide a new username')
    if len(new_username) > 50:
        return error('Username is too long (max 50 characters)')

    with db_cursor(commit=True) as cursor:
        try:
            cursor.execute('UPDATE Users SET Username = %s WHERE EmployeeID = %s',
                           (new_username, session['employee_id']))
        except IntegrityError:
            return error('This username is already taken', 409)

    return jsonify({'success': True, 'message': 'Username updated successfully'})


@auth.route('/update_password', methods=['POST'])
@login_required
def update_password():
    data = request.get_json(silent=True) or {}
    old_password = data.get('oldPassword') or ''
    new_password = data.get('newPassword') or ''
    confirm_password = data.get('confirmPassword') or ''

    if not old_password or not new_password or not confirm_password:
        return error('Please fill all fields')
    if new_password != confirm_password:
        return error('Passwords do not match')

    with db_cursor(commit=True) as cursor:
        cursor.execute('SELECT PasswordHash FROM Users WHERE EmployeeID = %s',
                       (session['employee_id'],))
        user = cursor.fetchone()
        valid, _ = verify_password(user['PasswordHash'], old_password) if user else (False, False)
        if not valid:
            return error('Incorrect old password')

        cursor.execute('UPDATE Users SET PasswordHash = %s WHERE EmployeeID = %s',
                       (hash_password(new_password), session['employee_id']))

    return jsonify({'success': True, 'message': 'Password updated successfully'})
