<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User,com.tap.model.Cart" %>

<%
    User user = (User) request.getAttribute("user");

    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    String profileSuccess = (String) request.getAttribute("profileSuccess");
    String profileError = (String) request.getAttribute("profileError");
    String passwordSuccess = (String) request.getAttribute("passwordSuccess");
    String passwordError = (String) request.getAttribute("passwordError");

    Cart sessionCart = (Cart) session.getAttribute("cart");
    int cartCount = (sessionCart != null) ? sessionCart.getTotalQuantity() : 0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile | CraveBite</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/jsp/profile.css?v=3">
</head>

<body>

<!-- ADDED VERSION: Unified CraveBite Navbar -->
<header class="navbar">
    <a href="${pageContext.request.contextPath}/CallRestaurantServlet" class="brand-logo" aria-label="CraveBite home">
        <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
            <defs>
                <linearGradient id="cbProfGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                    <stop offset="0%" stop-color="#ffb347"/>
                    <stop offset="100%" stop-color="#ff6b1a"/>
                </linearGradient>
            </defs>
            <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.14)" stroke="url(#cbProfGrad)" stroke-width="1.8"/>
            <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbProfGrad)" stroke-width="2" stroke-linecap="round"/>
            <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbProfGrad)" stroke-width="2" stroke-linejoin="round"/>
            <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbProfGrad)" stroke-width="1.9" stroke-linecap="round"/>
        </svg>
        <span class="brand-wordmark">Crave<span>Bite</span></span>
    </a>

    <nav class="nav-menu" aria-label="Main navigation">
        <a href="${pageContext.request.contextPath}/CallRestaurantServlet">Home</a>
        <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants">Restaurants</a>
        <a href="${pageContext.request.contextPath}/orderHistory">My Orders</a>
        <a href="${pageContext.request.contextPath}/profile" class="active">Profile</a>
        <a href="${pageContext.request.contextPath}/jsp/cart.jsp">
            Cart<% if (cartCount > 0) { %> <span class="nav-cart-pill"><%= cartCount %></span><% } %>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="logout-nav-btn">Logout</a>
    </nav>
</header>

<div class="profile-container">

    <a class="back-link" href="${pageContext.request.contextPath}/CallRestaurantServlet">
        &larr; Back to CraveBite Home
    </a>

    <!-- UPDATED VERSION: Hero Profile Summary Card -->
    <section class="profile-card summary-card">
        <div class="profile-header">
            <div class="avatar">
                <%= (user.getName() != null && !user.getName().isEmpty())
                        ? user.getName().substring(0, 1).toUpperCase()
                        : "U" %>
            </div>
            <div class="header-text">
                <span class="role-badge"><%= user.getRole() != null ? user.getRole().toUpperCase() : "CUSTOMER" %></span>
                <h1><%= user.getName() %></h1>
                <p><%= user.getEmail() %> &middot; <%= user.getPhone() %></p>
            </div>
            <div class="header-actions">
                <a class="action-btn secondary" href="${pageContext.request.contextPath}/orderHistory">
                    My Order History
                </a>
                <a class="action-btn danger" href="${pageContext.request.contextPath}/logout">
                    Logout
                </a>
            </div>
        </div>
    </section>

    <!-- ADDED VERSION: Two-column Edit Profile & Change Password Dashboard -->
    <div class="profile-grid">

        <!-- Edit Profile Details Card -->
        <section class="profile-card">
            <div class="card-heading">
                <h2>Edit Profile Details</h2>
                <p>Keep your name, contact info, and delivery address up to date.</p>
            </div>

            <% if (profileSuccess != null) { %>
                <div class="alert-banner alert-success"><%= profileSuccess %></div>
            <% } %>
            <% if (profileError != null) { %>
                <div class="alert-banner alert-error"><%= profileError %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/profile" method="post" class="profile-form">
                <input type="hidden" name="action" value="updateProfile">

                <div class="field-group">
                    <label for="profName">Full Name</label>
                    <input type="text" id="profName" name="name"
                           value="<%= user.getName() != null ? user.getName() : "" %>" required>
                </div>

                <div class="field-group">
                    <label for="profEmail">Email Address</label>
                    <input type="email" id="profEmail" name="email"
                           value="<%= user.getEmail() != null ? user.getEmail() : "" %>" required>
                </div>

                <div class="field-group">
                    <label for="profPhone">Phone Number</label>
                    <input type="tel" id="profPhone" name="phone"
                           value="<%= user.getPhone() != null ? user.getPhone() : "" %>" required>
                </div>

                <div class="field-group">
                    <label for="profAddress">Delivery Address</label>
                    <input type="text" id="profAddress" name="address"
                           value="<%= user.getAddress() != null ? user.getAddress() : "" %>" required>
                </div>

                <button type="submit" class="primary-submit-btn">Save Profile Changes</button>
            </form>
        </section>

        <!-- Secure Change Password Card -->
        <section class="profile-card">
            <div class="card-heading">
                <h2>Change Password</h2>
                <p>Verify your current password and choose a strong new password.</p>
            </div>

            <% if (passwordSuccess != null) { %>
                <div class="alert-banner alert-success"><%= passwordSuccess %></div>
            <% } %>
            <% if (passwordError != null) { %>
                <div class="alert-banner alert-error"><%= passwordError %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/profile" method="post" class="profile-form">
                <input type="hidden" name="action" value="changePassword">

                <div class="field-group">
                    <label for="currentPassword">Current Password</label>
                    <input type="password" id="currentPassword" name="currentPassword"
                           placeholder="Enter current password" required>
                </div>

                <div class="field-group">
                    <label for="newPassword">New Password</label>
                    <input type="password" id="newPassword" name="newPassword"
                           minlength="6" placeholder="Minimum 6 characters" required>
                </div>

                <div class="field-group">
                    <label for="confirmPassword">Confirm New Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword"
                           minlength="6" placeholder="Re-enter new password" required>
                </div>

                <button type="submit" class="primary-submit-btn">Update Password Securely</button>
            </form>

            <div class="security-footer">
                <p>Ready to switch accounts or finish your session?</p>
                <a class="logout-outline-btn" href="${pageContext.request.contextPath}/logout">Log Out of CraveBite</a>
            </div>
        </section>

    </div>

    <div class="bottom-cta-wrap">
        <a class="home-button" href="${pageContext.request.contextPath}/CallRestaurantServlet">
            Continue Exploring Restaurants &rarr;
        </a>
    </div>

</div>

</body>
</html>
