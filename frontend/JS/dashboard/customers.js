// JS/dashboard/customers.js
// Customers page: list, search, add / edit (modal) and delete.

let customersCache = [];

async function initCustomersPage() {
    const response = await apiFetch('/get_customers');
    customersCache = await response.json();
    populateCustomersTable(customersCache);

    document.getElementById('customer-search').oninput = () => {
        const term = document.getElementById('customer-search').value.toLowerCase();
        document.querySelectorAll('#customers-table-body tr').forEach(row => {
            row.style.display = row.cells[1].innerText.toLowerCase().includes(term) ? '' : 'none';
        });
    };

    document.getElementById('add-customer-btn').onclick = () => openCustomerModal();

    // .onsubmit (not addEventListener) so saving twice never sends two requests
    document.getElementById('customer-form').onsubmit = async (e) => {
        e.preventDefault();
        const id = document.getElementById('customer-id').value;
        const body = {
            name: document.getElementById('customer-name').value,
            email: document.getElementById('customer-email').value,
            phone: document.getElementById('customer-phone').value
        };
        const { ok, data } = await sendJson(
            id ? `/update_customer/${id}` : '/add_customer',
            id ? 'PUT' : 'POST',
            body
        );
        if (!ok) return showCustomerMessage(data.message || 'Could not save customer', 'error');

        showCustomerMessage(data.message || 'Saved!');
        closeCustomerModal();
        initCustomersPage();
    };
}

function populateCustomersTable(customers) {
    const tbody = document.getElementById('customers-table-body');
    const empty = document.getElementById('no-customers');
    if (empty) empty.style.display = customers.length === 0 ? 'block' : 'none';

    tbody.innerHTML = customers.map(c => `
        <tr>
            <td>${c.CustomerID}</td>
            <td>${escapeHtml(c.FullName)}</td>
            <td>${escapeHtml(c.Email || '')}</td>
            <td>${escapeHtml(c.Phone || '')}</td>
            <td>${formatDate(c.JoinDate)}</td>
            <td>${c.Orders || 0}</td>
            <td>
                <button onclick="editCustomer(${c.CustomerID})">Edit</button>
                <button onclick="deleteCustomer(${c.CustomerID})">Delete</button>
            </td>
        </tr>
    `).join('');
}

function openCustomerModal(customer = null) {
    document.getElementById('form-title').innerText = customer ? 'Edit Customer' : 'Add Customer';
    document.getElementById('customer-id').value = customer?.CustomerID || '';
    document.getElementById('customer-name').value = customer?.FullName || '';
    document.getElementById('customer-email').value = customer?.Email || '';
    document.getElementById('customer-phone').value = customer?.Phone || '';
    document.getElementById('customer-form-modal').style.display = 'block';
}

function closeCustomerModal() {
    document.getElementById('customer-form-modal').style.display = 'none';
}

// Look the customer up by ID instead of passing names through onclick strings
// (names like O'Neil used to break the button)
function editCustomer(id) {
    openCustomerModal(customersCache.find(c => c.CustomerID === id));
}

async function deleteCustomer(id) {
    if (!confirm('Are you sure you want to delete this customer?')) return;
    const { ok, data } = await sendJson(`/delete_customer/${id}`, 'DELETE');
    if (!ok) return showCustomerMessage(`Error: ${data.message || 'Failed to delete customer'}`, 'error');
    showCustomerMessage(data.message || 'Customer deleted successfully');
    initCustomersPage();
}

function showCustomerMessage(message, type = 'success') {
    const box = document.getElementById('customer-message');
    if (!box) return;
    box.textContent = message;
    box.style.color = type === 'error' ? '#c0392b' : 'green';
    box.style.display = 'block';
    setTimeout(() => (box.style.display = 'none'), 4000);
}
