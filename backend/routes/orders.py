# backend/routes/orders.py
"""Orders list, order lookups and creating a new order."""

from flask import Blueprint, jsonify, request, session

from db import db_cursor
from decorators import login_required
from validation import error

orders = Blueprint('orders', __name__)


@orders.route('/get_orders')
@login_required
def get_orders():
    """All orders (newest first) with their line items."""
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT o.OrderID, o.OrderDate, o.TotalAmount, o.CustomerID,
                   e.FullName AS EmployeeName
            FROM Orders o
            JOIN Employees e ON o.EmployeeID = e.EmployeeID
            ORDER BY o.OrderDate DESC
        ''')
        order_list = cursor.fetchall()

        # Fetch every order's items in one query, then group them by OrderID
        cursor.execute('''
            SELECT oi.OrderID, p.ProductName, s.SizeName, oi.Quantity,
                   (oi.Subtotal / oi.Quantity) AS UnitPrice
            FROM Order_Items oi
            JOIN Products p ON oi.ProductID = p.ProductID
            JOIN Sizes s ON oi.SizeID = s.SizeID
        ''')
        items_by_order = {}
        for item in cursor.fetchall():
            items_by_order.setdefault(item.pop('OrderID'), []).append(item)

    for order in order_list:
        order['Items'] = items_by_order.get(order['OrderID'], [])
    return jsonify(order_list)


@orders.route('/orders_by_date_branch')
@login_required
def orders_by_date_branch():
    date = request.args.get('date')
    branch_id = request.args.get('branch_id')
    if not date or not branch_id:
        return error('date and branch_id are required')
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT o.OrderID, o.OrderDate, o.TotalAmount, b.BranchName
            FROM Orders o
            JOIN Branches b ON o.BranchID = b.BranchID
            WHERE DATE(o.OrderDate) = %s AND o.BranchID = %s
        ''', (date, branch_id))
        return jsonify(cursor.fetchall())


@orders.route('/orders_by_employee/<int:employee_id>')
@login_required
def orders_by_employee(employee_id):
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT OrderID, OrderDate, TotalAmount
            FROM Orders
            WHERE EmployeeID = %s
            ORDER BY OrderDate DESC
        ''', (employee_id,))
        return jsonify(cursor.fetchall())


@orders.route('/api/create_order', methods=['POST'])
@login_required
def create_order():
    """
    Create a one-item order. The employee and branch come from the session,
    not from the request, so nobody can record orders under someone else.
    """
    data = request.get_json(silent=True) or {}
    try:
        product_id = int(data.get('product_id'))
        size_id = int(data.get('size_id'))
        qty = int(data.get('quantity'))
    except (TypeError, ValueError):
        return error('Please choose a product, a size and a quantity')
    if qty < 1:
        return error('Quantity must be at least 1')

    customer_id = data.get('customer_id') or None
    if customer_id is not None:
        try:
            customer_id = int(customer_id)
        except (TypeError, ValueError):
            return error('Customer ID must be a number')

    with db_cursor(commit=True) as cursor:
        cursor.execute('SELECT Price FROM Product_Size_Price WHERE ProductID = %s AND SizeID = %s',
                       (product_id, size_id))
        price_row = cursor.fetchone()
        if not price_row:
            return error('This size is not available for the selected product')

        if customer_id is not None:
            cursor.execute('SELECT 1 FROM Customers WHERE CustomerID = %s', (customer_id,))
            if not cursor.fetchone():
                return error('Customer not found', 404)

        subtotal = price_row['Price'] * qty
        cursor.execute('''
            INSERT INTO Orders (TotalAmount, EmployeeID, BranchID, CustomerID)
            VALUES (%s, %s, %s, %s)
        ''', (subtotal, session['employee_id'], session['branch_id'], customer_id))
        order_id = cursor.lastrowid

        cursor.execute('''
            INSERT INTO Order_Items (OrderID, ProductID, SizeID, Quantity, Subtotal)
            VALUES (%s, %s, %s, %s, %s)
        ''', (order_id, product_id, size_id, qty, subtotal))

    return jsonify({'success': True, 'message': f'Order #{order_id} created successfully!'})
