
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>CraveBite | Create Account</title>
<link rel="stylesheet"
 href="${pageContext.request.contextPath}/jsp/style.css">
</head>
<body class="auth-page">

<div class="auth-header">
    <a href="${pageContext.request.contextPath}/CallRestaurantServlet"
       class="brand">
        <span class="brand-icon">♨</span>
        <span>Crave<span>Bite</span></span>
        <small>Good Food. Good Mood.</small>
    </a>

    <a class="back-home"
       href="${pageContext.request.contextPath}/CallRestaurantServlet">
       ← Back to Home
    </a>
</div>

<main class="auth-layout">

    <section class="auth-image signup-image">
        <div class="image-caption">
            <span>FRESH • TASTY • DELICIOUS</span>
            <h1>Eat fresh.<br>Feel happy.</h1>
            <p>Discover delicious food and make every meal special.</p>
        </div>
    </section>

    <section class="auth-form-area">
        <div class="auth-card signup-card">

            <h2>Create <span>Account</span></h2>
            <p class="auth-subtitle">
                Join CraveBite and discover delicious food
            </p>

            <div class="decorative-line">✦ ━━━━━ ♨ ━━━━━ ✦</div>

            <form action="${pageContext.request.contextPath}/register"
                  method="post">

                <div class="auth-input">
                    <span>♟</span>
                    <input type="text" name="name"
                           placeholder="Full Name" required>
                </div>

                <div class="auth-input">
                    <span>✉</span>
                    <input type="email" name="email"
                           placeholder="Email Address" required>
                </div>

                <div class="auth-input">
                    <span>🔒</span>
                    <input type="password" name="password"
                           id="signupPassword"
                           placeholder="Password" required>
                    <button type="button" class="show-password"
                      onclick="togglePassword('signupPassword',this)">
                      Show
                    </button>
                </div>

                <div class="auth-input">
                    <span>☎</span>
                    <input type="tel" name="phone"
                           placeholder="Phone Number" required>
                </div>

                <div class="auth-input">
                    <span>⌖</span>
                    <input type="text" name="address"
                           placeholder="Address" required>
                </div>

                <div class="auth-input">
                    <span>♟</span>
                    <select name="role" required>
                        <option value="" disabled selected>Select Role</option>
                        <option value="customer">Customer</option>
                        <option value="admin">Admin</option>
                        <option value="deliveryAgent">Delivery Agent</option>
                    </select>
                </div>

                <button type="submit" class="auth-submit">
                    Create Account <span>→</span>
                </button>
            </form>

            <p class="auth-switch">
                Already have an account?
                <a href="${pageContext.request.contextPath}/jsp/login.jsp">
                    Login
                </a>
            </p>

            <a class="home-link"
               href="${pageContext.request.contextPath}/CallRestaurantServlet">
               ♧ Back to Home
            </a>

        </div>
    </section>

</main>

<script>
function togglePassword(id, button) {
    const field = document.getElementById(id);
    if (field.type === "password") {
        field.type = "text";
        button.textContent = "Hide";
    } else {
        field.type = "password";
        button.textContent = "Show";
    }
}
</script>

</body>
</html>
