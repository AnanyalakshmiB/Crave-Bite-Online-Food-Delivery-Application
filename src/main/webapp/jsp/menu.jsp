<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.List,com.tap.model.Menu,com.tap.model.Restaurants,com.tap.model.User,com.tap.model.Cart,com.tap.model.CartItem"%>
<%
    // ADDED VERSION: Session state for unified CraveBite navigation and Added-to-Cart button highlighting
    User loggedUser = (User) session.getAttribute("user");
    Cart sessionCart = (Cart) session.getAttribute("cart");
    int cartQty = (sessionCart != null) ? sessionCart.getTotalQuantity() : 0;
    Restaurants restaurant = (Restaurants) request.getAttribute("restaurant");
%>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CraveBite | <%= restaurant != null ? restaurant.getName() + " Menu" : "Restaurant Menu" %></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/jsp/style.css?v=3">
</head>

<body id="top">

    <!-- UPDATED VERSION: Unified CraveBite Navbar -->
    <header class="navbar">
        <a href="${pageContext.request.contextPath}/CallRestaurantServlet" class="logo" aria-label="CraveBite home">
            <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <defs>
                    <linearGradient id="cbMenuGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                        <stop offset="0%" stop-color="#ffb347"/>
                        <stop offset="100%" stop-color="#ff6b1a"/>
                    </linearGradient>
                </defs>
                <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.16)" stroke="url(#cbMenuGrad)" stroke-width="1.8"/>
                <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbMenuGrad)" stroke-width="2" stroke-linecap="round"/>
                <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbMenuGrad)" stroke-width="2" stroke-linejoin="round"/>
                <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbMenuGrad)" stroke-width="1.9" stroke-linecap="round"/>
            </svg>
            <span>Crave<em>Bite</em></span>
        </a>

        <nav aria-label="Main navigation">
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet">Home</a>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants" class="active">Restaurants</a>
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

    <!-- UPDATED VERSION: Restaurant Info + Menu Header -->
    <section class="menu-header">
        <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants" class="back-link">&larr; Back to Restaurants</a>
        <span class="small-title">CRAVEBITE KITCHEN MENU</span>
        <% if (restaurant != null) { %>
            <h1><%= restaurant.getName() %></h1>
            <p class="menu-sub-meta">
                <span><%= restaurant.getCuisineType() %></span> &middot;
                <span class="menu-rating-chip">&#9733; <%= restaurant.getRating() %></span> &middot;
                <span>&#128338; <%= restaurant.getDeliveryTime() %></span> &middot;
                <span>&#128205; <%= restaurant.getAddress() %></span>
            </p>
        <% } else { %>
            <h1>Explore the Menu</h1>
            <p>Good Mood, Good Food — choose your favourite dish and enjoy!</p>
        <% } %>

        <div class="menu-search-wrap">
            <input type="search" id="menuSearch" placeholder="Search dishes in this menu..." aria-label="Search menu items">
        </div>
    </section>

    <!-- MENU ITEMS -->
    <main class="menu-container">

        <div class="menu-grid" id="menuGrid">

            <%
                List<Menu> menus = (List<Menu>) request.getAttribute("getMenu");

                if (menus != null && !menus.isEmpty()) {
                    for (Menu menu : menus) {
                        if (menu.isAvailable()) {
                            String mImg = menu.getImagePath() != null ? menu.getImagePath() : "";
                            String resolvedMenuImg = (mImg.startsWith("http://") || mImg.startsWith("https://") || mImg.startsWith("/"))
                                    ? mImg
                                    : request.getContextPath() + "/" + mImg;

                            // ADDED VERSION: Check if this item is already in the cart to style its button
                            CartItem inCartItem = (sessionCart != null && sessionCart.getItems() != null)
                                    ? sessionCart.getItems().get(menu.getMenuID())
                                    : null;
                            boolean isInCart = inCartItem != null;
            %>

            <div class="menu-card <%= isInCart ? "card-in-cart" : "" %>" data-item-name="<%= menu.getItemName() %>">

                <div class="menu-img-wrap">
                    <img src="<%= resolvedMenuImg %>"
                         alt="<%= menu.getItemName() %>">
                </div>

                <div class="menu-details">

                    <h3><%= menu.getItemName() %></h3>

                    <p><%= menu.getDescription() %></p>

                    <div class="menu-bottom">

                        <span class="price">
                            ₹<%= menu.getPrice() %>
                        </span>

                        <form action="${pageContext.request.contextPath}/CallCartServlet" method="post" class="add-cart-form">

                            <input type="hidden" name="menuId"
                                   value="<%= menu.getMenuID() %>">

                            <input type="hidden" name="quantity"
                                   value="1">

                            <input type="hidden" name="restaurantId"
                                   value="<%= menu.getRestaurantID() %>">

                            <input type="hidden" name="action"
                                   value="add">

                            <!-- UPDATED VERSION: Button changes color & appearance when item is added to cart -->
                            <button type="submit"
                                class="add-btn <%= isInCart ? "added-btn" : "" %>"
                                data-restaurant-id="<%= menu.getRestaurantID() %>"
                                data-item-name="<%= menu.getItemName() %>"
                                data-price="<%= menu.getPrice() %>"
                                data-image-path="<%= menu.getImagePath() %>">
                                <%= isInCart ? "&#10003; Added (" + inCartItem.getQuantity() + ") &middot; Add +1" : "+ Add to Cart" %>
                            </button>

                        </form>

                    </div>

                </div>

            </div>

            <%
                        }
                    }
                } else {
            %>
                <p class="menu-message">No menu items available for this restaurant right now.</p>
            <%
                }
            %>

        </div>

        <div class="menu-message" id="emptyMenuSearch" hidden>No dishes matched your search.</div>

    </main>

    <!-- FOOTER -->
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
                <a href="${pageContext.request.contextPath}/jsp/signup.jsp" class="popup-secondary-btn">Sign Up with OTP</a>
            </div>
            <small>Good Mood, Good Food. Secure &amp; Fast.</small>
        </div>
    </div>

    <!-- ADDED VERSION: Minimal JS for instant dish search and instant Add-to-Cart button green visual feedback -->
    <script>
        (function () {
            var search = document.getElementById("menuSearch");
            var cards = Array.prototype.slice.call(document.querySelectorAll(".menu-card"));
            var msg = document.getElementById("emptyMenuSearch");
            if (search && cards.length) {
                search.addEventListener("input", function () {
                    var q = (search.value || "").trim().toLowerCase();
                    var visible = 0;
                    cards.forEach(function (card) {
                        var name = (card.getAttribute("data-item-name") || "").toLowerCase();
                        var show = !q || name.indexOf(q) !== -1;
                        card.style.display = show ? "" : "none";
                        if (show) visible++;
                    });
                    if (msg) msg.hidden = visible > 0;
                });
            }

            document.querySelectorAll(".add-cart-form").forEach(function (form) {
                form.addEventListener("submit", function () {
                    var btn = form.querySelector(".add-btn");
                    if (btn) {
                        btn.classList.add("added-btn");
                        btn.innerHTML = "&#10003; Added to Cart!";
                    }
                });
            });
        })();
    </script>

</body>

</html>
