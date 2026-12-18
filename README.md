# Gloria Jeans Management System

A web-based management system for a chain of Gloria Jean's coffee branches. Staff sign in to track branches, products and stock, customers, suppliers and orders. Branch managers also manage the employees in their branch.

The project started as a **database design** course project. The focus is a normalized MySQL schema (with triggers, views, a stored procedure and an audit log), with a Flask REST API and a vanilla JavaScript dashboard on top.

![Dashboard](docs/screenshots/dashboard.png)

> **Disclaimer:** This is an academic project built for a university database course. It is not affiliated with, endorsed by, or connected to Gloria Jean's Coffees. The name and logo are used for educational purposes only.

## Features

- **Authentication**: employees sign up with their employee ID and branch number, then log in. Passwords are hashed with `werkzeug.security`, and sessions are server-side.
- **Role-based access**: every API route requires a login. Managers can add, edit and delete employees in their own branch and can manage suppliers.
- **Dashboard**: totals for the whole chain, plus live numbers for the user's own branch and for today.
- **Products**: the full menu with sizes and availability per branch, search, and ready-made queries (available in my branch, hot/cold drinks, foods, unavailable items, count by category).
- **Customers**: add, edit, delete and search, with input validation.
- **Suppliers**: everyone can view and search. Managers can add, edit and delete.
- **Orders**: order history with line items, a form to create new orders, and reports (sales per branch, top 5 products, orders per employee, average order value, and more).
- **Profile**: change your username and password, and see your own order history.

## Tech stack

| Layer    | Technology |
|----------|------------|
| Database | MySQL 8 (also tested on MariaDB 10.11) |
| Backend  | Python, Flask (blueprints), mysql-connector-python, python-dotenv |
| Frontend | HTML, CSS, vanilla JavaScript (single-page dashboard using `fetch`) |

## Database design

The schema is in [`database/database_schema.sql`](database/database_schema.sql), and the sample data is in [`database/sample_data.sql`](database/sample_data.sql).

**Tables:** `Roles`, `Branches`, `Employees`, `Users`, `Categories`, `Products`, `Sizes`, `Product_Size_Price`, `Suppliers`, `Inventory`, `Transactions`, `Customers`, `Orders`, `Order_Items`, `AuditLog`

Highlights:
- `Product_Size_Price` is a many-to-many table between products and sizes, with a price for each pair.
- `Order_Items` has a composite primary key `(OrderID, ProductID, SizeID)`. It references `Product_Size_Price`, so an order can only contain a size that exists for that product.
- **Trigger** `update_inventory_on_transaction` updates stock automatically when a sale or a supply is recorded in `Transactions`.
- **Audit triggers** on `Products`, `Inventory` and `Orders` write every insert, update and delete to `AuditLog`.
- **Views:** `CurrentInventory` and `SalesSummary`.
- **Stored procedure:** `CreateUser`.
- `Branches.ManagerID` and `Employees.BranchID` reference each other. The circular foreign key is added after both tables exist.

## Project structure

```
├── backend/
│   ├── app.py            # Flask app, error handler, page routes
│   ├── db.py             # MySQL connection (reads .env)
│   ├── decorators.py     # login_required, manager_required
│   ├── security.py       # password hashing
│   ├── validation.py     # input validation helpers
│   └── routes/           # one blueprint per area
│       ├── auth.py  employees.py  customers.py  products.py
│       └── orders.py  branches.py  stats.py  suppliers.py
├── database/
│   ├── database_schema.sql
│   └── sample_data.sql
├── frontend/
│   ├── *.html            # splash, sign in/up, dashboard shell + page fragments
│   ├── CSS/  img/  video/
│   └── JS/
│       ├── signin_signup_main.js
│       └── dashboard/    # utils, main (router) + one file per page
├── .env.example
└── requirements.txt
```

## Getting started

**Requirements:** Python 3.10 or newer, and MySQL 8 (or MariaDB).

1. **Clone the repository**
   ```bash
   git clone https://github.com/raghad-murad/gloria-jeans-management-system.git
   cd gloria-jeans-management-system
   ```

2. **Create the database.** The schema file drops and recreates `Gloria_Jeans_Management_System_db`.
   ```bash
   mysql -u root -p < database/database_schema.sql
   mysql -u root -p Gloria_Jeans_Management_System_db < database/sample_data.sql
   ```

3. **Install the Python packages**
   ```bash
   python -m venv venv
   source venv/bin/activate        # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```

4. **Configure the environment.** Copy `.env.example` to `.env`, then fill in your MySQL password and a random `SECRET_KEY`:
   ```bash
   cp .env.example .env
   python -c "import secrets; print(secrets.token_hex(32))"   # paste the output as SECRET_KEY
   ```

5. **Run the app**
   ```bash
   python backend/app.py
   ```
   Open http://127.0.0.1:5500.

### Demo accounts

All sample users have the password `password123`.

| Username      | Role    | Branch |
|---------------|---------|--------|
| `ahmadali`    | Manager | 1 – Ramallah, Al-Tira |
| `laylahassan` | Cashier | 1 – Ramallah, Al-Tira |
| `saranaser`   | Manager | 2 – Al-Bireh, Ammar Tower |

## Screenshots

| Splash | Sign in |
|---|---|
| ![Splash](docs/screenshots/splash.png) | ![Sign in](docs/screenshots/login.png) |

| Products | Orders |
|---|---|
| ![Products](docs/screenshots/products.png) | ![Orders](docs/screenshots/orders.png) |

| Suppliers | Profile |
|---|---|
| ![Suppliers](docs/screenshots/suppliers.png) | ![Profile](docs/screenshots/profile.png) |

## Security notes

- Credentials and the Flask secret key are loaded from `.env`, which is git-ignored.
- Every API route is protected with `@login_required`. Write actions on employees and suppliers also use `@manager_required`.
- The user's branch is always read from the server session and never from request parameters.
- All SQL queries are parameterized.
- Unexpected errors are logged on the server. The browser only receives a generic message.
- Passwords are stored as salted `scrypt` hashes. Old SHA-256 hashes, for example from the `CreateUser` procedure, still work and are upgraded the first time that user logs in.

## Author

**Raghad Bouzia**
