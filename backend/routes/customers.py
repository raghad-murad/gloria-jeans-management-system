# backend/routes/customers.py
"""Customer CRUD (customers.html)."""

from flask import Blueprint, jsonify, request
from mysql.connector import IntegrityError

from db import db_cursor
from decorators import login_required
from validation import error, validate_contact

customers = Blueprint('customers', __name__)


@customers.route('/get_customers')
@login_required
def get_customers():
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT c.*, COUNT(o.OrderID) AS Orders
            FROM Customers c
            LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
            GROUP BY c.CustomerID
        ''')
        return jsonify(cursor.fetchall())


@customers.route('/add_customer', methods=['POST'])
@login_required
def add_customer():
    values, message = validate_contact(request.get_json(silent=True), 'Customer', email_required=True)
    if message:
        return error(message)

    with db_cursor(commit=True) as cursor:
        try:
            cursor.execute('''
                INSERT INTO Customers (FullName, Email, Phone, JoinDate)
                VALUES (%s, %s, %s, CURDATE())
            ''', (values['name'], values['email'], values['phone']))
        except IntegrityError:
            return error('A customer with this email already exists', 409)

    return jsonify({'success': True, 'message': 'Customer added successfully'})


@customers.route('/update_customer/<int:customer_id>', methods=['PUT'])
@login_required
def update_customer(customer_id):
    values, message = validate_contact(request.get_json(silent=True), 'Customer', email_required=True)
    if message:
        return error(message)

    with db_cursor(commit=True) as cursor:
        try:
            cursor.execute('''
                UPDATE Customers SET FullName = %s, Email = %s, Phone = %s
                WHERE CustomerID = %s
            ''', (values['name'], values['email'], values['phone'], customer_id))
        except IntegrityError:
            return error('A customer with this email already exists', 409)
        if cursor.rowcount == 0:
            cursor.execute('SELECT 1 FROM Customers WHERE CustomerID = %s', (customer_id,))
            if not cursor.fetchone():
                return error('Customer not found', 404)

    return jsonify({'success': True, 'message': 'Customer updated successfully'})


@customers.route('/delete_customer/<int:customer_id>', methods=['DELETE'])
@login_required
def delete_customer(customer_id):
    with db_cursor(commit=True) as cursor:
        # Keep order history: detach the customer from past orders first
        cursor.execute('UPDATE Orders SET CustomerID = NULL WHERE CustomerID = %s', (customer_id,))
        cursor.execute('DELETE FROM Customers WHERE CustomerID = %s', (customer_id,))
        if cursor.rowcount == 0:
            return error('Customer not found', 404)

    return jsonify({'success': True, 'message': 'Customer deleted successfully'})
