// JS/dashboard/home.js
// Home page: chain-wide totals + the logged-in user's branch stats.

let homeRefreshTimer = null;

function updateHomeUI(data) {
    const set = (id, value) => {
        const el = document.getElementById(id);
        if (el) el.textContent = value;
    };

    if (data.general) {
        set('total-branches', data.general.total_branches);
        set('total-employees', data.general.total_employees);
        set('total-customers', data.general.total_customers);
        set('total-suppliers', data.general.total_suppliers);
    }
    if (data.branch) {
        set('branch-employees', data.branch.employees);
        set('branch-orders', data.branch.orders);
        set('branch-sales', data.branch.sales);
    }
    if (data.today) {
        set('today-sales', data.today.sales);
        set('today-orders', data.today.orders);
    }
    if (data.employee) {
        set('branch-id', data.employee.BranchID);
    }
}

async function initHomePage() {
    try {
        // The branch comes from the server session, so no branch_id is sent
        const [employee, general, branch, today] = await Promise.all(
            ['/current_user', '/general_stats', '/branch_stats', '/today_stats'].map(async url => {
                const res = await apiFetch(url);
                if (!res.ok) throw new Error(`Failed to load ${url}`);
                return res.json();
            })
        );
        updateHomeUI({ general, branch, today, employee });
    } catch (error) {
        console.error('Home page error:', error);
    }

    // Auto-refresh branch numbers every 5 minutes (only one timer at a time)
    clearInterval(homeRefreshTimer);
    homeRefreshTimer = setInterval(async () => {
        if (!document.getElementById('branch-sales')) {
            clearInterval(homeRefreshTimer); // user left the home page
            return;
        }
        try {
            const [branch, today] = await Promise.all([
                apiFetch('/branch_stats').then(r => r.json()),
                apiFetch('/today_stats').then(r => r.json())
            ]);
            updateHomeUI({ branch, today });
        } catch (error) {
            console.log('Auto-refresh error:', error);
        }
    }, 300000);
}
