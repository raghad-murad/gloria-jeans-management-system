# backend/validation.py
"""Small input-validation helpers for customer and supplier forms."""

import re

from flask import jsonify

EMAIL_RE = re.compile(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
PHONE_RE = re.compile(r'^\+?[0-9][0-9\s-]{5,14}$')


def clean(value):
    """Trim strings; turn None into an empty string."""
    return (value or '').strip() if isinstance(value, str) or value is None else str(value).strip()


def validate_contact(data, name_label, email_required):
    """
    Validate name / email / phone fields from a JSON body.

    Returns (cleaned_values, error_message). error_message is None when valid.
    """
    if not isinstance(data, dict):
        return None, 'Invalid request body'

    name = clean(data.get('name'))
    email = clean(data.get('email'))
    phone = clean(data.get('phone'))

    if not name:
        return None, f'{name_label} name is required'
    if len(name) > 100:
        return None, f'{name_label} name is too long (max 100 characters)'
    if email_required and not email:
        return None, 'Email is required'
    if email and (len(email) > 100 or not EMAIL_RE.match(email)):
        return None, 'Please enter a valid email address'
    if phone and (len(phone) > 15 or not PHONE_RE.match(phone)):
        return None, 'Please enter a valid phone number (digits, spaces, dashes, optional +)'

    return {'name': name, 'email': email or None, 'phone': phone or None}, None


def error(message, status=400):
    """Build a consistent JSON error body (both keys, since the frontend reads either)."""
    return jsonify({'success': False, 'error': message, 'message': message}), status
