// JS/dashboard/branches.js
// Branches page: list of all branches with a name/city search.

async function initBranchesPage() {
    try {
        const response = await apiFetch('/get_branches');
        if (!response.ok) throw new Error('Failed to load branches');
        populateBranchesTable(await response.json());

        const searchInput = document.getElementById('branch-search');
        if (searchInput) searchInput.oninput = applyBranchesFilters;
    } catch (error) {
        console.error('Branches page error:', error);
    }
}

function populateBranchesTable(branches) {
    const tableBody = document.getElementById('branches-table-body');
    const noBranches = document.getElementById('no-branches');
    if (!tableBody || !noBranches) return;

    noBranches.style.display = branches.length === 0 ? 'block' : 'none';
    tableBody.innerHTML = branches.map(branch => `
        <tr>
            <td>${branch.BranchID}</td>
            <td>${escapeHtml(branch.BranchName)}</td>
            <td>${escapeHtml(branch.City)}</td>
            <td>${escapeHtml(branch.Address)}</td>
            <td>${branch.EmployeeCount || 0}</td>
            <td>${escapeHtml(branch.ManagerName || '---')}</td>
        </tr>
    `).join('');
}

function applyBranchesFilters() {
    const term = document.getElementById('branch-search').value.toLowerCase();
    document.querySelectorAll('#branches-table-body tr').forEach(row => {
        const name = row.cells[1].textContent.toLowerCase();
        const city = row.cells[2].textContent.toLowerCase();
        row.style.display = name.includes(term) || city.includes(term) ? '' : 'none';
    });
}
