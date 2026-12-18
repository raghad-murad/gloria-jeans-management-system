// Wait for the DOM to be fully loaded before executing scripts
document.addEventListener('DOMContentLoaded', function () {
    
    // Function to toggle between Sign In and Sign Up sections
    window.toggleSections = function () {
        const leftSection = document.getElementById('left-section');
        const rightSection = document.getElementById('right-section');

        // Toggle visibility of sign-in and sign-up content in the left section
        const signinContent = document.getElementById('signin-content');
        const signupContent = document.getElementById('signup-content');
        signinContent.classList.toggle('hidden');
        signupContent.classList.toggle('hidden');

        // Toggle visibility of sign-in and sign-up forms in the right section
        const signinForm = document.getElementById('signin-form');
        const signupForm = document.getElementById('signup-form');
        signinForm.classList.toggle('hidden');
        signupForm.classList.toggle('hidden');
    }

    // Handle Sign In form submission
    document.getElementById('loginForm').addEventListener('submit', async (e) => {
        e.preventDefault(); // Prevent default form submission behavior

        const errorMessage = document.getElementById('login-error-message');
        errorMessage.style.display = 'none'; // Hide any previous error messages

        // Get input values from the login form
        const username = document.getElementById('username').value;
        const password = document.getElementById('password').value;

        try {
            // Send POST request to /login endpoint
            const response = await fetch('/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    username: username,
                    password: password
                })
            });

            const data = await response.json();

            if (data.success) {
                // Store session data in localStorage
                localStorage.setItem('employee_id', data.employee_id);
                localStorage.setItem('branch_id', data.branch_id);
            
                // Redirect user to dashboard upon successful login
                window.location.href = 'dashboard.html';
            } else {
                // Show error message returned from server
                errorMessage.textContent = data.message;
                errorMessage.style.display = 'block';
            }
        } catch (error) {
            // Handle network or server errors
            errorMessage.textContent = 'Server connection failed';
            errorMessage.style.display = 'block';
        }
    });

    // Handle Sign Up form submission
    document.getElementById('registerForm').addEventListener('submit', function(e) {
        e.preventDefault(); // Prevent default form submission

        // Collect user input from registration form
        const employeeId = document.getElementById('employeeId').value;
        const username = document.getElementById('signup-username').value;
        const password = document.getElementById('signup-password').value;
        const confirmPassword = document.getElementById('confirmPassword').value; 
        const branch = document.getElementById('branch').value; 

        // Log collected data for debugging
        console.log("Register Data:");
        console.log("Employee ID:", employeeId);
        console.log("Username:", username);
        console.log("Password:", password);
        console.log("Confirm Password:", confirmPassword); 
        console.log("Branch:", branch); 

        // Prepare JSON data to send to the server
        const registerData = JSON.stringify({
            employeeId,
            username,
            password,
            confirmPassword, 
            branch           
        });

        console.log("Sent JSON (Register):", registerData);

        // Send POST request to /register endpoint
        fetch('/register', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: registerData
        })
        .then(response => {
            if (!response.ok) {
                throw new Error('Network response was not ok');
            }
            return response.json();
        })
        .then(data => {
            if (data.success) {
                // Show success message and toggle back to sign-in after delay
                const successDiv = document.getElementById('signin-success-message');
                if (successDiv) {
                    successDiv.textContent = data.message;
                    successDiv.style.display = 'block';
                } else {
                    alert(data.message);
                }
                setTimeout(() => {
                    toggleSections(); // Switch back to sign-in view
                }, 5000);
            } else {
                // Show error message if registration fails
                const errorDiv = document.getElementById('signin-error-message');
                if (errorDiv) {
                    errorDiv.textContent = data.message;
                    errorDiv.style.display = 'block';
                } else {
                    alert(data.message);
                }
            }
        })
        .catch(error => {
            // Handle unexpected errors during registration
            console.error('Registration Error:', error);
            alert('An unexpected error occurred. Please try again.');
        });
    });
});

// Add event listeners to password toggle icons
document.querySelectorAll('.password-toggle').forEach(icon => {
    icon.addEventListener('click', (e) => {
        // Toggle password field type between 'password' and 'text'
        const input = e.target.previousElementSibling;
        input.type = input.type === 'password' ? 'text' : 'password';
        
        // Toggle eye icon class for visual feedback
        e.target.classList.toggle('fa-eye-slash');
    });
});