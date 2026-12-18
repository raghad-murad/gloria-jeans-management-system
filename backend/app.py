# backend/app.py
"""Entry point: creates the Flask app, registers blueprints and serves the frontend."""

import logging
import os
from pathlib import Path

from dotenv import load_dotenv

# Load DB credentials and SECRET_KEY from the .env file in the project root
BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / '.env')

from flask import Flask, jsonify, request, send_from_directory  # noqa: E402
from werkzeug.exceptions import HTTPException  # noqa: E402

from routes.auth import auth  # noqa: E402
from routes.branches import branches  # noqa: E402
from routes.customers import customers  # noqa: E402
from routes.employees import employees  # noqa: E402
from routes.orders import orders  # noqa: E402
from routes.products import products  # noqa: E402
from routes.stats import stats  # noqa: E402
from routes.suppliers import suppliers  # noqa: E402

FRONTEND_DIR = BASE_DIR / 'frontend'

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(levelname)s %(message)s')

app = Flask(__name__, static_folder=None)
app.secret_key = os.getenv('SECRET_KEY')
if not app.secret_key:
    raise RuntimeError('SECRET_KEY is missing. Copy .env.example to .env and set it.')

app.config.update(
    SESSION_COOKIE_HTTPONLY=True,
    SESSION_COOKIE_SAMESITE='Lax',
)

for blueprint in (auth, employees, customers, products, orders, branches, stats, suppliers):
    app.register_blueprint(blueprint)


@app.errorhandler(Exception)
def handle_unexpected_error(e):
    """Log the real error on the server, send only a generic message to the browser."""
    if isinstance(e, HTTPException):
        return e
    app.logger.exception('Unhandled error on %s %s', request.method, request.path)
    message = 'Something went wrong on the server. Please try again.'
    return jsonify({'success': False, 'error': message, 'message': message}), 500


# Pages. Each one is an HTML fragment loaded into the dashboard by the frontend.
PAGES = {
    '/': 'splash_screen.html',
    '/home': 'home.html',
    '/branches': 'branches.html',
    '/products': 'products.html',
    '/customers': 'customers.html',
    '/suppliers': 'suppliers.html',
    '/orders': 'orders.html',
    '/user_profile': 'user_profile.html',
    '/add_order': 'add_order.html',
    '/add_new_employee': 'add_new_employee.html',
}


def _page_view(filename):
    def view():
        return send_from_directory(FRONTEND_DIR, filename)
    return view


for url, filename in PAGES.items():
    app.add_url_rule(url, endpoint=f'page_{filename}', view_func=_page_view(filename))


@app.route('/<path:path>')
def static_files(path):
    """Everything else in frontend/ (CSS, JS, images, video, other pages)."""
    return send_from_directory(FRONTEND_DIR, path)


if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5500, debug=os.getenv('FLASK_DEBUG') == '1')
