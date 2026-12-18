# backend/routes/stats.py
"""Dashboard numbers and sales reports."""

from flask import Blueprint, jsonify, request, session

from db import db_cursor
from decorators import login_required
from validation import error

stats = Blueprint('stats', __name__)


@stats.route('/general_stats')
@login_required
def general_stats():
    """Totals across the whole chain."""
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT
                (SELECT COUNT(*) FROM Branches)  AS total_branches,
                (SELECT COUNT(*) FROM Employees) AS total_employees,
                (SELECT COUNT(*) FROM Customers) AS total_customers,
                (SELECT COUNT(*) FROM Suppliers) AS total_suppliers
        ''')
        return jsonify(cursor.fetchone())


@stats.route('/branch_stats')
@login_required
def branch_stats():
    """Employees, orders and sales for the logged-in user's branch."""
    branch_id = session['branch_id']
    with db_cursor() as cursor:
        cursor.execute('SELECT COUNT(*) AS employees FROM Employees WHERE BranchID = %s', (branch_id,))
        employees = cursor.fetchone()['employees']
        cursor.execute('''
            SELECT COUNT(*) AS orders, COALESCE(SUM(TotalAmount), 0) AS sales
            FROM Orders WHERE BranchID = %s
        ''', (branch_id,))
        orders = cursor.fetchone()
    return jsonify({'employees': employees, 'orders': orders['orders'], 'sales': orders['sales']})


@stats.route('/today_stats')
@login_required
def today_stats():
    """Today's sales and order count for the logged-in user's branch."""
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT COALESCE(SUM(TotalAmount), 0) AS sales, COUNT(*) AS orders
            FROM Orders
            WHERE BranchID = %s AND DATE(OrderDate) = CURDATE()
        ''', (session['branch_id'],))
        return jsonify(cursor.fetchone())


@stats.route('/total_sales_per_branch')
@login_required
def total_sales_per_branch():
    date = request.args.get('date')
    if not date:
        return error('date is required')
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT b.BranchName, SUM(o.TotalAmount) AS TotalSales
            FROM Orders o
            JOIN Branches b ON o.BranchID = b.BranchID
            WHERE DATE(o.OrderDate) = %s
            GROUP BY b.BranchName
        ''', (date,))
        return jsonify(cursor.fetchall())


@stats.route('/top_5_products')
@login_required
def top_5_products():
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT p.ProductName, SUM(oi.Quantity) AS TotalSold
            FROM Order_Items oi
            JOIN Products p ON oi.ProductID = p.ProductID
            GROUP BY oi.ProductID
            ORDER BY TotalSold DESC
            LIMIT 5
        ''')
        return jsonify(cursor.fetchall())


@stats.route('/orders_per_employee')
@login_required
def orders_per_employee():
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT e.FullName, COUNT(o.OrderID) AS OrderCount
            FROM Orders o
            JOIN Employees e ON o.EmployeeID = e.EmployeeID
            GROUP BY o.EmployeeID
        ''')
        return jsonify(cursor.fetchall())


@stats.route('/product_sales_summary')
@login_required
def product_sales_summary():
    with db_cursor() as cursor:
        cursor.execute('''
            SELECT p.ProductName, SUM(oi.Quantity) AS TotalQty, SUM(oi.Subtotal) AS TotalRevenue
            FROM Order_Items oi
            JOIN Products p ON oi.ProductID = p.ProductID
            GROUP BY oi.ProductID
            ORDER BY TotalRevenue DESC
        ''')
        return jsonify(cursor.fetchall())


@stats.route('/avg_order_value/<int:branch_id>')
@login_required
def avg_order_value(branch_id):
    with db_cursor() as cursor:
        cursor.execute('SELECT AVG(TotalAmount) AS AvgOrderValue FROM Orders WHERE BranchID = %s',
                       (branch_id,))
        # Wrapped in a list so the frontend can render it like the other reports
        return jsonify([cursor.fetchone()])
