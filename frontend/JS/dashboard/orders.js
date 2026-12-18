// JS/dashboard/orders.js
// Orders page (list + report queries) and the Add Order form.

async function initOrdersPage() {
    const res = await apiFetch('/get_orders');
    const orders = await res.json();

    document.getElementById('orders-container').innerHTML = orders.map(order => `
        <div class="order-card">
            <div class="order-header">
                Order #${order.OrderID} – ${new Date(order.OrderDate).toLocaleString()}
            </div>
            <div class="order-meta">
                <span><strong>Total:</strong> ₪${parseFloat(order.TotalAmount).toFixed(2)}</span>
                <span><strong>Employee:</strong> ${escapeHtml(order.EmployeeName)}</span>
                <span><strong>Customer ID:</strong> ${order.CustomerID || 'N/A'}</span>
            </div>
            <div class="order-items">
                ${order.Items.map(item => `
                    <div class="order-item">
                        • ${escapeHtml(item.ProductName)} (${escapeHtml(item.SizeName)}) ${item.Quantity} pcs @ ₪${parseFloat(item.UnitPrice).toFixed(2)} each
                    </div>
                `).join('')}
            </div>
        </div>
    `).join('');

    const select = document.getElementById('order-query-select');
    if (select) select.onchange = runOrderQuery;

    const addButton = document.getElementById('add-order-btn');
    if (addButton) addButton.onclick = () => loadPage('add_order');
}

// Builds the endpoint for a report, asking for parameters where needed
function orderQueryEndpoint(value) {
    switch (value) {
        case 'orders_by_date_branch': {
            const date = prompt('Enter date (YYYY-MM-DD):');
            const branchId = prompt('Enter branch ID:');
            if (!date || !branchId) return null;
            return `/orders_by_date_branch?date=${encodeURIComponent(date)}&branch_id=${encodeURIComponent(branchId)}`;
        }
        case 'orders_by_employee': {
            const empId = parseInt(prompt('Enter employee ID:'), 10);
            return Number.isInteger(empId) ? `/orders_by_employee/${empId}` : null;
        }
        case 'total_sales_per_branch': {
            const date = prompt('Enter date (YYYY-MM-DD):');
            return date ? `/total_sales_per_branch?date=${encodeURIComponent(date)}` : null;
        }
        case 'avg_order_value': {
            const branch = parseInt(prompt('Enter branch ID:'), 10);
            return Number.isInteger(branch) ? `/avg_order_value/${branch}` : null;
        }
        case 'top_5_products':
        case 'orders_per_employee':
        case 'product_sales_summary':
            return `/${value}`;
        default:
            return null;
    }
}

async function runOrderQuery(e) {
    const resultDiv = document.getElementById('orders-query-result');
    resultDiv.innerHTML = '';
    const endpoint = orderQueryEndpoint(e.target.value);
    if (!endpoint) return;

    try {
        const res = await apiFetch(endpoint);
        displayOrderQueryResult(await res.json());
    } catch (err) {
        resultDiv.innerHTML = `<p style="color:red;">Error loading query: ${escapeHtml(err.message)}</p>`;
    }
}

function displayOrderQueryResult(data) {
    const resultDiv = document.getElementById('orders-query-result');
    resultDiv.innerHTML = '';

    if (!Array.isArray(data) || data.length === 0) {
        resultDiv.innerHTML = `<p style="color:red;">${escapeHtml(data?.message || 'No results found.')}</p>`;
        return;
    }

    const table = document.createElement('table');
    table.classList.add('products-table');

    const headerRow = document.createElement('tr');
    Object.keys(data[0]).forEach(key => {
        const th = document.createElement('th');
        th.textContent = key;
        headerRow.appendChild(th);
    });
    table.appendChild(headerRow);

    data.forEach(row => {
        const tr = document.createElement('tr');
        Object.values(row).forEach(val => {
            const td = document.createElement('td');
            td.textContent = val ?? '---';
            tr.appendChild(td);
        });
        table.appendChild(tr);
    });
    resultDiv.appendChild(table);
}

// Add Order page (add_order.html). The employee and branch are taken from the
// logged-in session on the server, so the form doesn't ask for them.
async function initAddOrderPage() {
    const categorySelect = document.getElementById('category-select');
    const productSelect = document.getElementById('product-select');
    const sizeSelect = document.getElementById('size-select');
    const form = document.getElementById('add-order-form');
    const msg = document.getElementById('order-message');

    const options = (items, valueKey, label, placeholder) =>
        `<option value="">${placeholder}</option>` +
        items.map(item => `<option value="${item[valueKey]}">${escapeHtml(label(item))}</option>`).join('');

    const categories = await (await apiFetch('/api/categories')).json();
    categorySelect.innerHTML = options(categories, 'CategoryID', c => c.CategoryName, '-- Select Category --');

    categorySelect.onchange = async () => {
        productSelect.innerHTML = '';
        sizeSelect.innerHTML = '';
        if (!categorySelect.value) return;
        const products = await (await apiFetch(`/api/products_by_category/${categorySelect.value}`)).json();
        productSelect.innerHTML = options(products, 'ProductID', p => p.ProductName, '-- Select Product --');
    };

    productSelect.onchange = async () => {
        sizeSelect.innerHTML = '';
        if (!productSelect.value) return;
        const sizes = await (await apiFetch(`/api/sizes_by_product/${productSelect.value}`)).json();
        sizeSelect.innerHTML = options(sizes, 'SizeID', s => `${s.SizeName} – ₪${s.Price}`, '-- Select Size --');
    };

    form.onsubmit = async (e) => {
        e.preventDefault();
        const { ok, data } = await sendJson('/api/create_order', 'POST', {
            product_id: productSelect.value,
            size_id: sizeSelect.value,
            quantity: document.getElementById('quantity-input').value,
            customer_id: document.getElementById('customer-id-input').value || null
        });
        msg.textContent = data.message || (ok ? 'Order submitted!' : 'Could not create the order');
        msg.style.color = ok ? 'green' : 'red';
        msg.style.display = 'block';
        if (ok) form.reset();
    };
}
