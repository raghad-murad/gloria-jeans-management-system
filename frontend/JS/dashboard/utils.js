// JS/dashboard/utils.js
// Shared helpers used by every dashboard page.

// Escape text before putting it inside innerHTML (prevents broken markup / XSS)
function escapeHtml(value) {
    return String(value ?? '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}

// fetch() wrapper: if the session has expired (401) send the user back to the login page
async function apiFetch(url, options = {}) {
    const response = await fetch(url, options);
    if (response.status === 401) {
        localStorage.clear();
        window.location.href = 'signin_signup.html';
        throw new Error('Session expired, please log in again');
    }
    return response;
}

// Send JSON and return { ok, data } where data is the parsed JSON body
async function sendJson(url, method, body) {
    const response = await apiFetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: body === undefined ? undefined : JSON.stringify(body)
    });
    const data = await response.json().catch(() => ({}));
    return { ok: response.ok, data };
}

// Show a success / error message in the profile page boxes for a few seconds
function showMessage(message, type = 'success', duration = 3000) {
    const errorMessage = document.getElementById('profile-error-message');
    const successMessage = document.getElementById('profile-success-message');
    if (!errorMessage || !successMessage) return;

    const target = type === 'error' ? errorMessage : successMessage;
    const other = type === 'error' ? successMessage : errorMessage;
    target.textContent = message;
    target.style.display = 'block';
    other.style.display = 'none';

    setTimeout(() => {
        errorMessage.style.display = 'none';
        successMessage.style.display = 'none';
    }, duration);
}

// Format a date coming from the API (Flask sends RFC 1123 strings)
function formatDate(value) {
    return value ? new Date(value).toLocaleDateString() : '---';
}
