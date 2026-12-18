// JS/dashboard/suppliers.js
// Suppliers page: everyone can view and search; managers can add, edit and delete.

let suppliersCache = [];
let suppliersCanEdit = false;

async function initSuppliersPage() {
    const [userRes, suppliersRes] = await Promise.all([apiFetch('/current_user'), apiFetch('/get_suppliers')]);
    const user = await userRes.json();
    suppliersCache = await suppliersRes.json();
    suppliersCanEdit = (user.RoleName || '').toLowerCase() === 'manager';

    // Show manager-only controls (the server checks the role again on every change)
    document.getElementById('add-supplier-btn').style.display = suppliersCanEdit ? '' : 'none';
    document.querySelectorAll('.manager-only').forEach(el => (el.style.display = suppliersCanEdit ? '' : 'none'));

    populateSuppliersTable(suppliersCache);

    document.getElementById('supplier-search').oninput = (e) => {
        const term = e.target.value.toLowerCase();
        document.querySelectorAll('#suppliers-table-body tr').forEach(row => {
            const text = `${row.cells[1].innerText} ${row.cells[3].innerText}`.toLowerCase();
            row.style.display = text.includes(term) ? '' : 'none';
        });
    };

    document.getElementById('add-supplier-btn').onclick = () => openSupplierModal();

    document.getElementById('supplier-form').onsubmit = async (e) => {
        e.preventDefault();
        const id = document.getElementById('supplier-id').value;
        const { ok, data } = await sendJson(
            id ? `/update_supplier/${id}` : '/add_supplier',
            id ? 'PUT' : 'POST',
            {
                name: document.getElementById('supplier-name').value,
                phone: document.getElementById('supplier-phone').value,
                email: document.getElementById('supplier-email').value
            }
        );
        if (!ok) return showSupplierMessage(data.message || 'Could not save supplier', 'error');
        showSupplierMessage(data.message);
        closeSupplierModal();
        initSuppliersPage();
    };
}

function populateSuppliersTable(suppliers) {
    document.getElementById('no-suppliers').style.display = suppliers.length === 0 ? 'block' : 'none';
    document.getElementById('suppliers-table-body').innerHTML = suppliers.map(s => `
        <tr>
            <td>${s.SupplierID}</td>
            <td>${escapeHtml(s.SupplierName)}</td>
            <td>${escapeHtml(s.Phone || '---')}</td>
            <td>${escapeHtml(s.Email || '---')}</td>
            ${suppliersCanEdit ? `
            <td>
                <button onclick="editSupplier(${s.SupplierID})">Edit</button>
                <button onclick="deleteSupplier(${s.SupplierID})">Delete</button>
            </td>` : ''}
        </tr>
    `).join('');
}

function openSupplierModal(supplier = null) {
    document.getElementById('supplier-form-title').innerText = supplier ? 'Edit Supplier' : 'Add Supplier';
    document.getElementById('supplier-id').value = supplier?.SupplierID || '';
    document.getElementById('supplier-name').value = supplier?.SupplierName || '';
    document.getElementById('supplier-phone').value = supplier?.Phone || '';
    document.getElementById('supplier-email').value = supplier?.Email || '';
    document.getElementById('supplier-form-modal').style.display = 'block';
}

function closeSupplierModal() {
    document.getElementById('supplier-form-modal').style.display = 'none';
}

function editSupplier(id) {
    openSupplierModal(suppliersCache.find(s => s.SupplierID === id));
}

async function deleteSupplier(id) {
    if (!confirm('Are you sure you want to delete this supplier?')) return;
    const { ok, data } = await sendJson(`/delete_supplier/${id}`, 'DELETE');
    if (!ok) return showSupplierMessage(`Error: ${data.message}`, 'error');
    showSupplierMessage(data.message);
    initSuppliersPage();
}

function showSupplierMessage(message, type = 'success') {
    const box = document.getElementById('supplier-message');
    if (!box) return;
    box.textContent = message;
    box.style.color = type === 'error' ? '#c0392b' : 'green';
    box.style.display = 'block';
    setTimeout(() => (box.style.display = 'none'), 4000);
}
