# backend/routes/suppliers.py
"""Supplier management (suppliers.html). Everyone can view; managers can edit."""

from flask import Blueprint, jsonify, request
from mysql.connector import IntegrityError

from db import db_cursor
from decorators import login_required, manager_required
from validation import error, validate_contact

suppliers = Blueprint('suppliers', __name__)


@suppliers.route('/get_suppliers')
@login_required
def get_suppliers():
    with db_cursor() as cursor:
        cursor.execute('SELECT SupplierID, SupplierName, Phone, Email FROM Suppliers ORDER BY SupplierName')
        return jsonify(cursor.fetchall())


@suppliers.route('/add_supplier', methods=['POST'])
@manager_required
def add_supplier():
    values, message = validate_contact(request.get_json(silent=True), 'Supplier', email_required=False)
    if message:
        return error(message)
    with db_cursor(commit=True) as cursor:
        try:
            cursor.execute('INSERT INTO Suppliers (SupplierName, Phone, Email) VALUES (%s, %s, %s)',
                           (values['name'], values['phone'], values['email']))
        except IntegrityError:
            return error('A supplier with this email already exists', 409)
    return jsonify({'success': True, 'message': 'Supplier added successfully'})


@suppliers.route('/update_supplier/<int:supplier_id>', methods=['PUT'])
@manager_required
def update_supplier(supplier_id):
    values, message = validate_contact(request.get_json(silent=True), 'Supplier', email_required=False)
    if message:
        return error(message)
    with db_cursor(commit=True) as cursor:
        cursor.execute('SELECT 1 FROM Suppliers WHERE SupplierID = %s', (supplier_id,))
        if not cursor.fetchone():
            return error('Supplier not found', 404)
        try:
            cursor.execute('''
                UPDATE Suppliers SET SupplierName = %s, Phone = %s, Email = %s
                WHERE SupplierID = %s
            ''', (values['name'], values['phone'], values['email'], supplier_id))
        except IntegrityError:
            return error('A supplier with this email already exists', 409)
    return jsonify({'success': True, 'message': 'Supplier updated successfully'})


@suppliers.route('/delete_supplier/<int:supplier_id>', methods=['DELETE'])
@manager_required
def delete_supplier(supplier_id):
    with db_cursor(commit=True) as cursor:
        cursor.execute('DELETE FROM Suppliers WHERE SupplierID = %s', (supplier_id,))
        if cursor.rowcount == 0:
            return error('Supplier not found', 404)
    return jsonify({'success': True, 'message': 'Supplier deleted successfully'})
