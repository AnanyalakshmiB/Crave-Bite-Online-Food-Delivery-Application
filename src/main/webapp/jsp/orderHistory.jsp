<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.tap.model.Orders" %>
<%@ page import="com.tap.model.OrderItem" %>
<%@ page import="com.tap.model.Menu" %>
<%@ page import="com.tap.model.Cart" %>

<%
    List<Orders> orders =
        (List<Orders>) request.getAttribute("orders");

    Map<Integer, List<OrderItem>> itemsByOrder =
        (Map<Integer, List<OrderItem>>) request.getAttribute("itemsByOrder");

    Map<Integer, Menu> menuById =
        (Map<Integer, Menu>) request.getAttribute("menuById");

    Cart sessionCart = (Cart) session.getAttribute("cart");
    int cartQty = (sessionCart != null) ? sessionCart.getTotalQuantity() : 0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>My Order History | CraveBite</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="${pageContext.request.contextPath}/jsp/style.css?v=3">
</head>

<body>

<!-- UPDATED VERSION: Unified CraveBite Navbar on Order History -->
<header class="navbar">
    <a href="<%= request.getContextPath() %>/CallRestaurantServlet" class="logo" aria-label="CraveBite home">
        <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
            <defs>
                <linearGradient id="cbOrdGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                    <stop offset="0%" stop-color="#ffb347"/>
                    <stop offset="100%" stop-color="#ff6b1a"/>
                </linearGradient>
            </defs>
            <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.16)" stroke="url(#cbOrdGrad)" stroke-width="1.8"/>
            <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbOrdGrad)" stroke-width="2" stroke-linecap="round"/>
            <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbOrdGrad)" stroke-width="2" stroke-linejoin="round"/>
            <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbOrdGrad)" stroke-width="1.9" stroke-linecap="round"/>
        </svg>
        <span>Crave<em>Bite</em></span>
    </a>

    <nav aria-label="Main navigation">
        <a href="<%= request.getContextPath() %>/CallRestaurantServlet">Home</a>
        <a href="<%= request.getContextPath() %>/CallRestaurantServlet#restaurants">Restaurants</a>
        <a href="<%= request.getContextPath() %>/orderHistory" class="active">My Orders</a>
        <a href="<%= request.getContextPath() %>/profile">Profile</a>
        <a href="<%= request.getContextPath() %>/jsp/cart.jsp">
            Cart<% if (cartQty > 0) { %> <span class="nav-cart-pill"><%= cartQty %></span><% } %>
        </a>
        <a href="<%= request.getContextPath() %>/logout" class="logout-nav-btn">Logout</a>
    </nav>
</header>

<div class="orders-container">

    <div class="orders-heading">
        <span class="small-title">ORDER HISTORY</span>
        <h1>My Orders</h1>
        <p>Good Mood, Good Food — review your previous CraveBite orders.</p>
    </div>

    <% if (orders == null || orders.isEmpty()) { %>

        <div class="empty-orders">
            <h2>No orders yet!</h2>
            <p>Your previous CraveBite orders will appear here after you place an order.</p>
            <a class="explore-btn"
               href="<%= request.getContextPath() %>/CallRestaurantServlet">
                Explore Restaurants &rarr;
            </a>
        </div>

    <% } else { %>

        <% for (Orders order : orders) { %>

            <div class="order-card">

                <div class="order-top">
                    <div>
                        <div class="order-number">Order #<%= order.getOrderID() %></div>
                        <div class="order-date">
                            <%= order.getOrderDate() != null ? order.getOrderDate() : "Date unavailable" %>
                        </div>
                    </div>

                    <div class="order-status-pill">
                        <%= order.getStatus() %>
                    </div>
                </div>

                <%
                    List<OrderItem> orderItems =
                        itemsByOrder != null ? itemsByOrder.get(order.getOrderID()) : null;
                %>

                <% if (orderItems != null && !orderItems.isEmpty()) { %>

                    <% for (OrderItem item : orderItems) {
                        Menu menu = menuById != null ? menuById.get(item.getMenuID()) : null;
                        String imagePath = menu != null ? menu.getImagePath() : "";
                        boolean isExternalImage = imagePath != null &&
                            (imagePath.startsWith("http://") || imagePath.startsWith("https://") || imagePath.startsWith("/"));
                    %>

                        <div class="food-item">

                            <% if (menu != null && imagePath != null && !imagePath.trim().isEmpty()) { %>
                                <img class="food-image"
                                     src="<%= isExternalImage ? imagePath : request.getContextPath() + "/" + imagePath %>"
                                     alt="<%= menu.getItemName() %>">
                            <% } else { %>
                                <div class="food-image"></div>
                            <% } %>

                            <div class="food-details">
                                <h3><%= menu != null ? menu.getItemName() : "Food item" %></h3>
                                <p>Quantity: <%= item.getQuantity() %></p>
                            </div>

                            <div class="order-item-price">
                                ₹<%= item.getItemTotal() %>
                            </div>

                        </div>

                    <% } %>

                <% } else { %>
                    <p style="color:#a89d93;font-size:13px;">No item details available for this order.</p>
                <% } %>

                <div class="order-bottom">
                    <div class="order-payment">
                        Payment: <strong><%= order.getPaymentMethod() %></strong>
                    </div>
                    <div class="order-total">
                        Total: ₹<%= order.getTotalAmount() %>
                    </div>
                </div>

            </div>

        <% } %>

    <% } %>

</div>

<footer class="footer">
    <p>&copy; 2026 CraveBite &middot; Good Mood, Good Food. All Rights Reserved.</p>
</footer>

</body>
</html>
