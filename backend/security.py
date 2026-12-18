# backend/security.py
"""Password hashing with werkzeug.security (salted, slow hash)."""

import hashlib
import hmac
import re

from werkzeug.security import check_password_hash, generate_password_hash

_LEGACY_SHA256 = re.compile(r'^[0-9a-f]{64}$')


def hash_password(password):
    return generate_password_hash(password)


def verify_password(stored_hash, password):
    """
    Return (is_valid, needs_rehash).

    Accounts created before the switch (or via the CreateUser stored procedure)
    still hold a plain SHA-256 hex digest. Those are accepted once and flagged
    so the caller can upgrade them to a werkzeug hash.
    """
    if _LEGACY_SHA256.match(stored_hash or ''):
        legacy = hashlib.sha256(password.encode()).hexdigest()
        return hmac.compare_digest(legacy, stored_hash), True
    return check_password_hash(stored_hash, password), False
