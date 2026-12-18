// JS/dashboard/products.js
// Products page: full product list, search, and the predefined product queries.

const PRODUCT_QUERIES = {
    available_in_branch: () => `/products_available_in_branch/${localStorage.getItem('branch_id')}`,
    drinks_by_type: () => '/drinks_by_type',
    available_foods: () => '/available_foods',
    unavailable_products: () => '/unavailable_products',
    count_by_category: () => '/count_products_by_category'
};

async function initProductsPage() {
    const response = await apiFetch('/get_products');
    populateProductsTable(await response.json());

    document.getElementById('search-by-name').oninput = applyProductFilters;
    document.getElementById('search-by-id').oninput = applyProductFilters;

    document.getElementById('product-query-selector').onchange = async (e) => {
        const selected = e.target.value;
        const endpoint = PRODUCT_QUERIES[selected]?.();
        if (!endpoint) return;

        try {
            const res = await apiFetch(endpoint);
            const data = await res.json();
            if (!Array.isArray(data)) {
                alert(data.message || 'Failed to fetch data');
                return;
            }
            if (selected === 'count_by_category') populateCategoryCountTable(data);
            else populateProductsTable(data);
        } catch (err) {
            console.error('Error in query selector:', err);
        }
    };
}

// Works for /get_products and for the query results (which use slightly different column names)
function populateProductsTable(products) {
    const tbody = document.getElementById('products-table-body');
    const emptyMessage = document.getElementById('no-products');
    emptyMessage.style.display = products.length === 0 ? 'block' : 'none';

    tbody.innerHTML = products.map(p => {
        const status = p.Available ?? p.Status ?? 'Available';
        const isAvailable = status === 'Available';
        return `
            <tr>
                <td>${escapeHtml(p.ProductID ?? '---')}</td>
                <td>${escapeHtml(p.ProductName)}</td>
                <td>${escapeHtml(p.Category ?? p.CategoryName ?? '---')}</td>
                <td>${escapeHtml(p.Sizes ?? p.SizeName ?? '---')}</td>
                <td class="${isAvailable ? 'availability-yes' : 'availability-no'}">
                    ${isAvailable ? 'Available' : 'Unavailable'}
                </td>
                <td>${escapeHtml(p.BranchName ?? '---')}</td>
            </tr>
        `;
    }).join('');
}

function applyProductFilters() {
    const name = document.getElementById('search-by-name').value.toLowerCase();
    const id = document.getElementById('search-by-id').value.toLowerCase();
    document.querySelectorAll('#products-table-body tr').forEach(row => {
        const matchesName = row.cells[1].textContent.toLowerCase().includes(name);
        const matchesId = row.cells[0].textContent.toLowerCase().includes(id);
        row.style.display = matchesName && matchesId ? '' : 'none';
    });
}

function populateCategoryCountTable(data) {
    const section = document.getElementById('category-count-section');
    const tbody = document.getElementById('category-count-body');
    section.style.display = data.length === 0 ? 'none' : 'block';
    tbody.innerHTML = data.map(row => `
        <tr>
            <td>${escapeHtml(row.CategoryName)}</td>
            <td>${row.ProductCount}</td>
        </tr>
    `).join('');
}
