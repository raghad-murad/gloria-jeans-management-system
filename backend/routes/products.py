# backend/routes/products.py
"""Product listings and the product queries on products.html / add_order."""

from flask import Blueprint, jsonify

from db import db_cursor
from decorators import login_required

products = Blueprint('products', __name__)


def _fetch_all(sql, params=()):
    with db_cursor() as cursor:
        cursor.execute(sql, params)
        return jsonify(cursor.fetchall())


@products.route('/get_products')
@login_required
def get_products():
    return _fetch_all('''
        SELECT
            p.ProductID,
            p.ProductName,
            c.CategoryName AS Category,
            p.Type,
            p.Status AS Available,
            GROUP_CONCAT(DISTINCT s.SizeName ORDER BY s.SizeName) AS Sizes,
            b.BranchName
        FROM Products p
        JOIN Categories c ON p.CategoryID = c.CategoryID
        LEFT JOIN Product_Size_Price ps ON p.ProductID = ps.ProductID
        LEFT JOIN Sizes s ON ps.SizeID = s.SizeID
        LEFT JOIN Inventory i ON p.ProductID = i.ProductID
        LEFT JOIN Branches b ON i.BranchID = b.BranchID
        GROUP BY p.ProductID, b.BranchName
    ''')


@products.route('/products_available_in_branch/<int:branch_id>')
@login_required
def products_available_in_branch(branch_id):
    return _fetch_all('''
        SELECT DISTINCT
            p.ProductID, p.ProductName, c.CategoryName, p.Type, s.SizeName, i.Quantity
        FROM Inventory i
        JOIN Products p ON i.ProductID = p.ProductID
        JOIN Categories c ON p.CategoryID = c.CategoryID
        JOIN Sizes s ON i.SizeID = s.SizeID
        WHERE i.BranchID = %s AND i.Quantity > 0 AND p.Status = 'Available'
    ''', (branch_id,))


@products.route('/drinks_by_type')
@login_required
def drinks_by_type():
    return _fetch_all('''
        SELECT p.ProductName, p.Type, c.CategoryName, p.Status
        FROM Products p
        JOIN Categories c ON p.CategoryID = c.CategoryID
        WHERE p.Type IN ('Hot', 'Cold')
        ORDER BY c.CategoryName, p.Type, p.ProductName
    ''')


@products.route('/available_foods')
@login_required
def available_foods():
    return _fetch_all('''
        SELECT DISTINCT p.ProductID, p.ProductName, c.CategoryName, p.Status
        FROM Products p
        JOIN Categories c ON p.CategoryID = c.CategoryID
        WHERE p.Type NOT IN ('Hot', 'Cold') AND p.Status = 'Available'
    ''')


@products.route('/unavailable_products')
@login_required
def unavailable_products():
    return _fetch_all('''
        SELECT p.ProductID, p.ProductName, c.CategoryName, p.Status
        FROM Products p
        JOIN Categories c ON p.CategoryID = c.CategoryID
        WHERE p.Status = 'Unavailable'
    ''')


@products.route('/count_products_by_category')
@login_required
def count_products_by_category():
    return _fetch_all('''
        SELECT c.CategoryName, COUNT(p.ProductID) AS ProductCount
        FROM Categories c
        LEFT JOIN Products p ON c.CategoryID = p.CategoryID
        GROUP BY c.CategoryID
    ''')


# Dropdown data for the "Add Order" form

@products.route('/api/categories')
@login_required
def get_categories():
    return _fetch_all('SELECT CategoryID, CategoryName FROM Categories')


@products.route('/api/products_by_category/<int:cat_id>')
@login_required
def get_products_by_category(cat_id):
    return _fetch_all('''
        SELECT ProductID, ProductName FROM Products
        WHERE CategoryID = %s AND Status = 'Available'
    ''', (cat_id,))


@products.route('/api/sizes_by_product/<int:product_id>')
@login_required
def get_sizes_by_product(product_id):
    return _fetch_all('''
        SELECT s.SizeID, s.SizeName, ps.Price
        FROM Product_Size_Price ps
        JOIN Sizes s ON ps.SizeID = s.SizeID
        WHERE ps.ProductID = %s
    ''', (product_id,))
