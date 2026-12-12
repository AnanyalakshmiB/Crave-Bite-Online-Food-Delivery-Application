<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="com.tap.model.Cart,com.tap.model.CartItem,com.tap.model.User"%>
<%@ page import="java.util.Map"%>

<%
    User loggedUser = (User) session.getAttribute("user");
    Cart cart = (Cart) session.getAttribute("cart");
    int cartQty = (cart != null) ? cart.getTotalQuantity() : 0;
    String errorParam = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Checkout | CraveBite</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/jsp/style.css?v=5">

</head>
<body id="top">

    <!-- UPDATED VERSION: Unified CraveBite Navbar -->
    <header class="navbar">
        <a href="${pageContext.request.contextPath}/CallRestaurantServlet" class="logo" aria-label="CraveBite home">
            <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <defs>
                    <linearGradient id="cbChkGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                        <stop offset="0%" stop-color="#ffb347"/>
                        <stop offset="100%" stop-color="#ff6b1a"/>
                    </linearGradient>
                </defs>
                <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.16)" stroke="url(#cbChkGrad)" stroke-width="1.8"/>
                <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbChkGrad)" stroke-width="2" stroke-linecap="round"/>
                <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbChkGrad)" stroke-width="2" stroke-linejoin="round"/>
                <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbChkGrad)" stroke-width="1.9" stroke-linecap="round"/>
            </svg>
            <span>Crave<em>Bite</em></span>
        </a>

        <nav aria-label="Main navigation">
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet">Home</a>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants">Restaurants</a>
            <% if (loggedUser != null) { %>
                <a href="${pageContext.request.contextPath}/orderHistory">My Orders</a>
                <a href="${pageContext.request.contextPath}/profile">Profile</a>
            <% } else { %>
                <a href="#profilePopup">Profile</a>
            <% } %>
            <a href="${pageContext.request.contextPath}/jsp/cart.jsp">
                Cart<% if (cartQty > 0) { %> <span class="nav-cart-pill"><%= cartQty %></span><% } %>
            </a>
            <% if (loggedUser != null) { %>
                <a href="${pageContext.request.contextPath}/logout" class="logout-nav-btn">Logout</a>
            <% } else { %>
                <a href="${pageContext.request.contextPath}/jsp/login.jsp">Login</a>
                <a href="${pageContext.request.contextPath}/jsp/signup.jsp" class="signup-btn">Sign Up</a>
            <% } %>
        </nav>
    </header>

    <div class="checkout-header">
        <h1>Checkout</h1>
        <p>Complete your delivery details and confirm your CraveBite order</p>
        <% if ("payment".equals(errorParam)) { %>
            <div class="alert-banner alert-error" style="max-width:520px;margin:16px auto 0;">
                Please select a payment method before placing your order.
            </div>
        <% } %>
    </div>

    <main class="checkout-container">
        <!-- LEFT SIDE: CUSTOMER DETAILS + PAYMENT -->
        <section class="checkout-card">
            <h2>Delivery Details</h2>
            <p class="checkout-subtitle">Enter your details for delivery</p>

            <form id="checkoutForm" class="checkout-form"
                  action="${pageContext.request.contextPath}/checkout" method="post">
                <div class="form-group">
                    <label for="customerName">Full Name</label>
                    <input type="text" id="customerName" name="customerName"
                           value="<%= loggedUser != null && loggedUser.getName() != null ? loggedUser.getName() : "" %>"
                           placeholder="Enter your full name" required>
                </div>

                <div class="form-group">
                    <label for="phone">Mobile Number</label>
                    <input type="tel" id="phone" name="phone"
                           value="<%= loggedUser != null && loggedUser.getPhone() != null ? loggedUser.getPhone() : "" %>"
                           placeholder="Enter your mobile number" required>
                </div>

                <div class="form-group">
                    <label for="address">Delivery Address</label>
                    <textarea id="address" name="address"
                              placeholder="House number, street, area" required><%= loggedUser != null && loggedUser.getAddress() != null ? loggedUser.getAddress() : "" %></textarea>
                </div>

                <div class="checkout-row">
                    <div class="form-group">
                        <label for="city">City</label>
                        <input type="text" id="city" name="city" placeholder="Your city" required>
                    </div>
                    <div class="form-group">
                        <label for="pincode">Pincode</label>
                        <input type="text" id="pincode" name="pincode" inputmode="numeric" placeholder="6-digit pincode" required>
                    </div>
                </div>

                <div class="form-group">
                    <label for="instructions">Delivery Instructions (Optional)</label>
                    <textarea id="instructions" name="instructions" placeholder="Any instructions for the delivery partner"></textarea>
                </div>

                <h3 class="checkout-section-title">Choose Payment Method</h3>

                <div class="payment-options">
                    <label class="payment-option">
                        <input type="radio" name="paymentMethod" value="UPI" required>
                        <span><strong>UPI</strong>
                        <br><small>Google Pay, PhonePe, Paytm</small></br></span>
                    </label>
                    <label class="payment-option">
                        <input type="radio" name="paymentMethod" value="credit_card">
                        <span><strong>Card / Net Banking</strong><br><small>Pay online using your credit/debit card</small></br></span>
                    </label>
                    <label class="payment-option">
                        <input type="radio" name="paymentMethod" value="cash_on_delivery">
                        <span><strong>Cash on Delivery</strong><br><small>
                        Pay when your order arrives hot</small></br>
                        </span>
                    </label>
                </div>
            </form>
        </section>

        <!-- RIGHT SIDE: ORDER + BILL -->
        <aside class="checkout-card checkout-order-card">

            <h2>Your Order</h2>
            <p class="checkout-subtitle">Order summary</p>

            <% if (cart != null && !cart.getItems().isEmpty()) { %>
                <% for (CartItem cartItem : cart.getItems().values()) {
                    String chkImg = cartItem.getImagePath() != null ? cartItem.getImagePath() : "";
                    String resolvedChkImg = (chkImg.startsWith("http://") || chkImg.startsWith("https://") || chkImg.startsWith("/"))
                            ? chkImg
                            : request.getContextPath() + "/" + chkImg;
                %>
                <div class="checkout-item">
                    <img src="<%= resolvedChkImg %>" alt="<%= cartItem.getItemName() %>">
                    <div class="checkout-item-info">
                        <h3><%= cartItem.getItemName() %></h3>
                        <p>Qty: <%= cartItem.getQuantity() %> × ₹<%= cartItem.getPrice() %></p>
                    </div>
                    <div class="checkout-item-price">
                        ₹<%= cartItem.getItemTotal() %>
                    </div>
                </div>
                <% } %>
            <% } %>

            <h3 class="checkout-bill-title">Bill Details</h3>

            <div class="checkout-bill-row">
                <span>Item Total</span>
                <span>₹<%= cart != null ? cart.getTotalPrice() : 0 %></span>
            </div>

            <div class="checkout-bill-row">
                <span>Delivery Fee</span>
                <span>₹30</span>
            </div>

            <div class="checkout-bill-row">
                <span>Platform Fee</span>
                <span>₹5</span>
            </div>

            <hr class="checkout-bill-divider">

            <div class="checkout-grand-total">
                <span>Total to Pay</span>
                <strong>₹<%= cart != null ? cart.getTotalPrice() + 35 : 0 %></strong>
            </div>

            <button type="submit" form="checkoutForm" class="place-order-btn">
                Place Order &rarr;
            </button>

            <p class="checkout-note">Please review your address, items and payment method before placing the order.</p>

            <a href="${pageContext.request.contextPath}/jsp/cart.jsp" class="checkout-back-link">&larr; Back to Cart</a>

        </aside>

    </main>

    <footer class="footer">
        <p>&copy; 2026 CraveBite &middot; Good Mood, Good Food. All Rights Reserved.</p>
    </footer>

    <!-- PURE CSS PROFILE POPUP (:target) -->
    <div id="profilePopup" class="popup-overlay" role="dialog" aria-modal="true" aria-labelledby="profilePopupTitle">
        <a href="#top" class="popup-backdrop" aria-label="Close popup"></a>
        <div class="popup-box">
            <a href="#top" class="close-btn" aria-label="Close">&times;</a>
            <div class="popup-badge-icon" aria-hidden="true">&#128100;</div>
            <span class="popup-kicker">CRAVEBITE ACCOUNT</span>
            <h2 id="profilePopupTitle">Manage Your CraveBite Profile</h2>
            <p>Sign in to edit your profile, change your password, view past orders, and enjoy express checkout.</p>
            <div class="popup-actions">
                <a href="${pageContext.request.contextPath}/jsp/login.jsp" class="explore-btn">Login Now &rarr;</a>
                <a href="${pageContext.request.contextPath}/jsp/signup.jsp" class="popup-secondary-btn">Sign Up </a>
            </div>
            <small>Good Mood, Good Food. Secure &amp; Fast.</small>
        </div>
    </div>

</body>

</html>
