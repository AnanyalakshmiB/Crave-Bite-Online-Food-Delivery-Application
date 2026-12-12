<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="com.tap.model.Cart,com.tap.model.CartItem,com.tap.model.User" %>
<%@ page import="java.util.Map" %>
<%
    // ADDED VERSION: Track session user, cart count, and newly added item confirmation
    User loggedUser = (User) session.getAttribute("user");
    Cart cart = (Cart) session.getAttribute("cart");
    int cartQty = (cart != null) ? cart.getTotalQuantity() : 0;

    Boolean addedSuccessObj = (Boolean) request.getAttribute("addedSuccess");
    boolean addedSuccess = addedSuccessObj != null && addedSuccessObj;
    Integer lastAddedMenuId = (Integer) request.getAttribute("lastAddedMenuId");
    String lastAddedItemName = (String) request.getAttribute("lastAddedItemName");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Cart | CraveBite</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/jsp/style.css?v=3">
</head>

<body id="top">

    <!-- UPDATED VERSION: Unified CraveBite Navbar -->
    <nav class="navbar">
        <a href="<%= request.getContextPath() %>/CallRestaurantServlet" class="logo" aria-label="CraveBite home">
            <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <defs>
                    <linearGradient id="cbCartGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                        <stop offset="0%" stop-color="#ffb347"/>
                        <stop offset="100%" stop-color="#ff6b1a"/>
                    </linearGradient>
                </defs>
                <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.16)" stroke="url(#cbCartGrad)" stroke-width="1.8"/>
                <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbCartGrad)" stroke-width="2" stroke-linecap="round"/>
                <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbCartGrad)" stroke-width="2" stroke-linejoin="round"/>
                <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbCartGrad)" stroke-width="1.9" stroke-linecap="round"/>
            </svg>
            <span>Crave<em>Bite</em></span>
        </a>

        <div class="nav-links">
            <a href="<%= request.getContextPath() %>/CallRestaurantServlet">Home</a>
            <a href="<%= request.getContextPath() %>/CallRestaurantServlet#restaurants">Restaurants</a>
            <% if (loggedUser != null) { %>
                <a href="<%= request.getContextPath() %>/orderHistory">My Orders</a>
                <a href="<%= request.getContextPath() %>/profile">Profile</a>
            <% } else { %>
                <a href="#profilePopup">Profile</a>
            <% } %>
            <a href="<%= request.getContextPath() %>/jsp/cart.jsp" class="active">
                Cart<% if (cartQty > 0) { %> <span class="nav-cart-pill"><%= cartQty %></span><% } %>
            </a>
            <% if (loggedUser != null) { %>
                <a href="<%= request.getContextPath() %>/logout" class="logout-nav-btn">Logout</a>
            <% } else { %>
                <a href="<%= request.getContextPath() %>/jsp/login.jsp">Login</a>
                <a href="<%= request.getContextPath() %>/jsp/signup.jsp" class="signup-btn">Sign Up</a>
            <% } %>
        </div>
    </nav>

    <!-- Cart Header -->
    <div class="cart-header">
        <h1>My Cart</h1>
        <p>Good Mood, Good Food — review your delicious choices before checkout</p>
    </div>

    <!-- ADDED VERSION: Success Banner when an item is added to cart -->
    <% if (addedSuccess) { %>
        <div class="cart-added-banner" role="status">
            <span class="banner-check">&#10003;</span>
            <span>
                <strong><%= lastAddedItemName != null ? lastAddedItemName : "Item" %></strong>
                was successfully added to your CraveBite cart!
            </span>
        </div>
    <% } %>

    <!-- Main Cart Layout -->
    <div class="cart-container">

        <% if (cart != null && !cart.getItems().isEmpty()) { %>

            <!-- LEFT SIDE : CART ITEMS -->
            <div class="cart-items-section">

                <h2>Your Items</h2>

                <%
                    for (CartItem cartItem : cart.getItems().values()) {
                        String cImg = cartItem.getImagePath() != null ? cartItem.getImagePath() : "";
                        String resolvedCartImg = (cImg.startsWith("http://") || cImg.startsWith("https://") || cImg.startsWith("/"))
                                ? cImg
                                : request.getContextPath() + "/" + cImg;
                        boolean isJustAdded = addedSuccess && lastAddedMenuId != null
                                && lastAddedMenuId.intValue() == cartItem.getMenuId();
                %>

                    <!-- Cart Item -->
                    <div class="cart-item <%= isJustAdded ? "just-added" : "" %>">

                        <img src="<%= resolvedCartImg %>"
                             alt="<%= cartItem.getItemName() %>">

                        <div class="cart-item-info">

                            <div class="item-title-row">
                                <h3><%= cartItem.getItemName() %></h3>
                                <% if (isJustAdded) { %>
                                    <span class="just-added-pill">&#10003; Added to Cart</span>
                                <% } %>
                            </div>

                            <div class="item-price">
                                ₹<%= cartItem.getPrice() %>
                            </div>

                            <p>
                                Item Total:
                                ₹<%= cartItem.getItemTotal() %>
                            </p>

                        </div>

                        <div class="cart-item-actions">

                            <!-- Quantity Control -->
                            <div class="quantity-control">

                                <!-- Decrease Quantity -->
                                <form action="<%= request.getContextPath() %>/CallCartServlet"
                                      method="post"
                                      class="quantity-form">

                                    <input type="hidden" name="menuId"
                                           value="<%= cartItem.getMenuId() %>">

                                    <input type="hidden" name="restaurantId"
                                           value="<%= cartItem.getRestaurantId() %>">

                                    <input type="hidden" name="quantity"
                                           value="-1">

                                    <input type="hidden" name="action"
                                           value="update">

                                    <button type="submit">−</button>

                                </form>

                                <span><%= cartItem.getQuantity() %></span>

                                <!-- Increase Quantity -->
                                <form action="<%= request.getContextPath() %>/CallCartServlet"
                                      method="post"
                                      class="quantity-form">

                                    <input type="hidden" name="menuId"
                                           value="<%= cartItem.getMenuId() %>">

                                    <input type="hidden" name="restaurantId"
                                           value="<%= cartItem.getRestaurantId() %>">

                                    <input type="hidden" name="quantity"
                                           value="1">

                                    <input type="hidden" name="action"
                                           value="update">

                                    <button type="submit">+</button>

                                </form>

                            </div>

                            <!-- Remove Item -->
                            <form action="<%= request.getContextPath() %>/CallCartServlet"
                                  method="post">

                                <input type="hidden" name="menuId"
                                       value="<%= cartItem.getMenuId() %>">

                                <input type="hidden" name="restaurantId"
                                       value="<%= cartItem.getRestaurantId() %>">

                                <input type="hidden" name="action"
                                       value="delete">

                                <button type="submit" class="remove-btn">
                                    Remove
                                </button>

                            </form>

                        </div>

                    </div>

                <%
                    }
                %>

                <!-- Add More Items -->
                <a href="<%= request.getContextPath() %>/menuServlet?restaurantId=<%= session.getAttribute("restaurantId") %>"
                   class="add-more-btn <%= addedSuccess ? "added-state-link" : "" %>">
                    <%= addedSuccess ? "&#10003; Item Added &middot; + Add More Items" : "+ Add More Items" %>
                </a>

            </div>

            <!-- RIGHT SIDE : BILL DETAILS -->
            <div class="bill-card">

                <h2>Bill Details</h2>

                <div class="bill-row">
                    <span>Different Dishes</span>
                    <span><%= cart.getTotalItems() %></span>
                </div>

                <div class="bill-row">
                    <span>Total Quantity</span>
                    <span><%= cart.getTotalQuantity() %></span>
                </div>

                <div class="bill-row">
                    <span>Item Total</span>
                    <span>₹<%= cart.getTotalPrice() %></span>
                </div>

                <div class="bill-row">
                    <span>Delivery Fee</span>
                    <span>₹30</span>
                </div>

                <div class="bill-row">
                    <span>Platform Fee</span>
                    <span>₹5</span>
                </div>

                <hr class="bill-divider">

                <div class="bill-total">
                    <span>Cart Total</span>
                    <span>₹<%= cart.getTotalPrice() + 35 %></span>
                </div>

                <!-- UPDATED VERSION: Button highlights emerald-green when item was successfully added -->
                <a href="<%= request.getContextPath() %>/jsp/checkout.jsp"
                   class="payment-btn <%= addedSuccess ? "added-highlight" : "" %>">
                    <%= addedSuccess ? "&#10003; Added! Proceed to Checkout &rarr;" : "Proceed to Checkout &rarr;" %>
                </a>

                <p class="payment-note">
                    Secure checkout · Good Mood, Good Food!
                </p>

            </div>

        <% } else { %>

            <!-- EMPTY CART POPUP CARD -->
            <div class="empty-cart">
                <div class="popup-badge-icon" aria-hidden="true">&#127829;</div>
                <h2>Oops! Your cart is hungry!</h2>
                <p>Looks like you haven't added anything delicious yet.</p>
                <h3>Let's fix that!</h3>
                <p>Explore CraveBite kitchens, discover your favourite dishes and add some happiness to your cart.</p>
                <a href="<%= request.getContextPath() %>/CallRestaurantServlet"
                   class="explore-btn">
                    Explore Restaurants &rarr;
                </a>
                <small>Good Mood, Good Food. &#10084;&#65039;</small>
            </div>

        <% } %>

    </div>

    <!-- Footer -->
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
                <a href="<%= request.getContextPath() %>/jsp/login.jsp" class="explore-btn">Login Now &rarr;</a>
                <a href="<%= request.getContextPath() %>/jsp/signup.jsp" class="popup-secondary-btn">Sign Up with OTP</a>
            </div>
            <small>Good Mood, Good Food. Secure &amp; Fast.</small>
        </div>
    </div>

</body>
</html>
