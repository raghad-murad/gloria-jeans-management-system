// JS/dashboard/main.js
// Dashboard shell: sidebar navigation, page loader and logout.
// Loaded last, after the page scripts it calls.

const PAGE_INITIALIZERS = {
    home: initHomePage,
    user_profile: initProfilePage,
    add_new_employee: initAddEmployeePage,
    branches: initBranchesPage,
    customers: initCustomersPage,
    suppliers: initSuppliersPage,
    products: initProductsPage,
    orders: initOrdersPage,
    add_order: initAddOrderPage
};

// Fetch a page's HTML fragment, put it in .content and run its initializer
async function loadPage(page) {
    const contentContainer = document.querySelector('.content');
    try {
        const response = await fetch(`/${page}`);
        if (!response.ok) throw new Error(`HTTP error! status: ${response.status}`);
        contentContainer.innerHTML = await response.text();
        await PAGE_INITIALIZERS[page]?.();
    } catch (error) {
        console.error('Page load error:', error);
        contentContainer.innerHTML = `
            <div class="error-message">
                <h3>Error Loading Content</h3>
                <p>${escapeHtml(error.message)}</p>
            </div>
        `;
    }
}

document.addEventListener('DOMContentLoaded', () => {
    // Sidebar links
    document.querySelectorAll('.nav-links a:not([href="#logout"])').forEach(link => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            const page = link.getAttribute('href').substring(1);
            document.querySelectorAll('.nav-links li').forEach(li => li.classList.remove('active'));
            link.closest('li').classList.add('active');
            loadPage(page);
        });
    });

    // Logout
    document.querySelector('a[href="#logout"]')?.addEventListener('click', async (e) => {
        e.preventDefault();
        try {
            await fetch('/logout');
        } finally {
            localStorage.clear();
            window.location.href = '/';
        }
    });

    loadPage('home');
});
