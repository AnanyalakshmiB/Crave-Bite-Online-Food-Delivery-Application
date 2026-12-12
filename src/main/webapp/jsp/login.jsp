
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>CraveBite | Login</title>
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

    <section class="auth-image login-image">
        <div class="image-caption">
            <span>MADE WITH LOVE</span>
            <h1>Good food.<br>Great moments.</h1>
            <p>Your favourite meals are just one login away.</p>
        </div>
    </section>

    <section class="auth-form-area">
        <div class="auth-card login-card">

            <div class="decorative-line">✦ ━━━━━ ♨ ━━━━━ ✦</div>

            <h2>Welcome <span>Back!</span></h2>
            <p class="auth-subtitle">
                Login to enjoy your favourite food
            </p>

            <form action="${pageContext.request.contextPath}/login"
                  method="post">

                <div class="auth-input">
                    <span>✉</span>
                    <input type="email" name="email"
                           placeholder="Enter your email" required>
                </div>

                <div class="auth-input">
                    <span>🔒</span>
                    <input type="password" name="password"
                           id="loginPassword"
                           placeholder="Enter your password" required>
                    <button type="button" class="show-password"
                      onclick="togglePassword('loginPassword',this)">
                      Show
                    </button>
                </div>

                <button type="submit" class="auth-submit">
                    Login <span>→</span>
                </button>
            </form>

            <div class="auth-or"><span>OR</span></div>

            <p class="auth-switch">
                Don't have an account?
                <a href="${pageContext.request.contextPath}/jsp/signup.jsp">
                    Sign Up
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
