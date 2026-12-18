// JS/dashboard/profile.js
// Profile page: own details, username/password change, and (for managers)
// the branch employees table with add / edit / delete.

async function initProfilePage() {
    try {
        const response = await apiFetch('/profile');
        if (!response.ok) throw new Error('Failed to load profile data');
        const data = await response.json();
        renderProfile(data);
        attachProfileEventListeners();
    } catch (error) {
        console.error('Profile error:', error);
        showMessage(error.message, 'error');
    }
}

function renderProfile(data) {
    const employee = data.employee;
    document.getElementById('employee-name').textContent = employee.FullName;
    document.getElementById('employee-id').textContent = employee.EmployeeID;
    document.getElementById('branch-id').textContent = employee.BranchID;
    document.getElementById('role').textContent = employee.RoleName;

    const managerSection = document.getElementById('branch-manager-section');
    const employeesTable = document.getElementById('branch-employees-table');

    // branch_employees is only sent by the server when the user is a manager
    if (data.branch_employees) {
        managerSection.style.display = 'block';
        employeesTable.innerHTML = data.branch_employees.map(emp => `
            <tr data-employee-id="${emp.EmployeeID}">
                <td>${emp.EmployeeID}</td>
                <td>${escapeHtml(emp.FullName)}</td>
                <td>${escapeHtml(emp.Salary)}₪</td>
                <td>${escapeHtml(emp.RoleName)}</td>
                <td>${escapeHtml(emp.Username || '---')}</td>
                <td>
                    <button class="edit-btn" onclick="openEditModal(${emp.EmployeeID})"><i class="fas fa-edit"></i></button>
                    <button class="delete-btn" onclick="deleteEmployee(${emp.EmployeeID})"><i class="fas fa-trash"></i></button>
                </td>
            </tr>
        `).join('');
        setupEmployeeFilters();
    } else {
        managerSection.style.display = 'none';
    }

    document.getElementById('orders-table-body').innerHTML = data.personal_orders.map(order => `
        <tr>
            <td>${order.OrderID}</td>
            <td>${escapeHtml(order.TotalAmount)}₪</td>
            <td>${formatDate(order.OrderDate)}</td>
        </tr>
    `).join('');
}

function attachProfileEventListeners() {
    // Using .onsubmit / .onclick (not addEventListener) so re-initialising
    // the page never stacks duplicate handlers.
    const profileForm = document.getElementById('edit-profile-form');
    if (profileForm) profileForm.onsubmit = async (e) => {
        e.preventDefault();
        const newUsername = document.getElementById('new-username').value;
        const { ok, data } = await sendJson('/update_username', 'POST', { newUsername });
        if (!ok) return showMessage(`Error: ${data.message}`, 'error');
        showMessage('Username updated successfully!');
        profileForm.reset();
    };

    const passwordForm = document.getElementById('change-password-form');
    if (passwordForm) passwordForm.onsubmit = async (e) => {
        e.preventDefault();
        const { ok, data } = await sendJson('/update_password', 'POST', {
            oldPassword: document.getElementById('old-password').value,
            newPassword: document.getElementById('new-password').value,
            confirmPassword: document.getElementById('confirm-password').value
        });
        if (!ok) return showMessage(`Error: ${data.message}`, 'error');
        showMessage('Password updated successfully!');
        passwordForm.reset();
    };

    const addButton = document.getElementById('toggle-add-employee');
    if (addButton) addButton.onclick = () => loadPage('add_new_employee');
}

// Employee table: search by name + filter by role
function setupEmployeeFilters() {
    const searchInput = document.getElementById('employee-search');
    const roleFilter = document.getElementById('role-filter');
    const tableBody = document.getElementById('branch-employees-table');
    if (!searchInput || !roleFilter || !tableBody) return;

    const applyFilters = () => {
        const searchTerm = searchInput.value.toLowerCase();
        const selectedRole = roleFilter.value.toLowerCase();
        Array.from(tableBody.rows).forEach(row => {
            const name = row.cells[1].textContent.toLowerCase();
            const role = row.cells[3].textContent.toLowerCase();
            const visible = name.includes(searchTerm) && (!selectedRole || role === selectedRole);
            row.style.display = visible ? '' : 'none';
        });
    };
    searchInput.oninput = applyFilters;
    roleFilter.onchange = applyFilters;
}

function showEmployeeMessage(message, type = 'success') {
    const errorBox = document.getElementById('employee-error-message');
    const successBox = document.getElementById('employee-success-message');
    if (!errorBox || !successBox) return;
    const target = type === 'error' ? errorBox : successBox;
    (type === 'error' ? successBox : errorBox).style.display = 'none';
    target.textContent = message;
    target.style.display = 'block';
}

// Edit modal
function openEditModal(employeeId) {
    const row = document.querySelector(`tr[data-employee-id="${employeeId}"]`);
    document.querySelector('.employee-modal')?.remove();

    const username = row.cells[4].innerText === '---' ? '' : row.cells[4].innerText;
    document.body.insertAdjacentHTML('beforeend', `
        <div class="modal employee-modal">
            <h4>Edit Employee Details</h4>
            <form onsubmit="updateEmployee(event, ${employeeId})">
                <label>Full Name:</label>
                <input type="text" name="full_name" value="${escapeHtml(row.cells[1].innerText)}" required>
                <label>Salary:</label>
                <input type="number" name="salary" min="0" step="0.01" value="${parseFloat(row.cells[2].innerText)}" required>
                <label>Role:</label>
                <select name="role">
                    <option value="manager">Manager</option>
                    <option value="cashier">Cashier</option>
                    <option value="barista">Barista</option>
                    <option value="inventory clerk">Inventory Clerk</option>
                </select>
                <label>Username:</label>
                <input type="text" name="username" value="${escapeHtml(username)}" placeholder="No account yet">
                <button type="submit">Save</button>
                <button type="button" onclick="this.closest('.modal').remove()">Cancel</button>
            </form>
        </div>
    `);
    document.querySelector('.employee-modal select[name="role"]').value = row.cells[3].innerText.toLowerCase();
}

async function updateEmployee(event, employeeId) {
    event.preventDefault();
    const form = event.target;
    const fields = form.elements; // use .elements: form.role would hit the ARIA "role" property
    const { ok, data } = await sendJson(`/update_employee/${employeeId}`, 'PUT', {
        full_name: fields.full_name.value,
        salary: fields.salary.value,
        role: fields.role.value,
        username: fields.username.value
    });
    if (!ok) return showEmployeeMessage(`Error: ${data.message}`, 'error');

    form.closest('.modal').remove();
    await initProfilePage();
    showEmployeeMessage('Update successful!');
}

async function deleteEmployee(employeeId) {
    if (!confirm('Are you sure you want to delete this employee?')) return;
    const { ok, data } = await sendJson(`/delete_employee/${employeeId}`, 'DELETE');
    if (!ok) return showEmployeeMessage(`Error: ${data.message}`, 'error');

    await initProfilePage();
    showEmployeeMessage('Employee deleted successfully!');
}

// Add Employee page (add_new_employee.html)
function initAddEmployeePage() {
    const form = document.getElementById('add-employee-form');
    const cancelButton = document.getElementById('cancel-add-employee');

    if (form) form.onsubmit = async (e) => {
        e.preventDefault();
        const { ok, data } = await sendJson('/add_employee', 'POST', {
            fullName: document.getElementById('new-employee-name').value,
            salary: document.getElementById('new-employee-salary').value,
            roleId: document.getElementById('new-employee-role').value
        });
        if (!ok) return showEmployeeMessage(`Error: ${data.message}`, 'error');

        showEmployeeMessage('Employee added successfully!');
        setTimeout(() => loadPage('user_profile'), 1500);
    };

    if (cancelButton) cancelButton.onclick = () => loadPage('user_profile');
}
