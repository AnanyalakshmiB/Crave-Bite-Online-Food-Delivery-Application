
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.util.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="com.tap.model.Restaurants" %>
<%@ page import="com.tap.model.Menu" %>
<%@ page import="com.tap.model.User" %>

<%!
    public String esc(Object value) {
        if (value == null) return "";
        return value.toString()
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }

    public String imageUrl(String path, String ctx) {
        if (path == null || path.trim().isEmpty()) {
            return ctx + "/images/restaurant-default.jpg";
        }

        if (path.startsWith("http://")
                || path.startsWith("https://")
                || path.startsWith(ctx)) {
            return path;
        }

        return ctx + "/" + path;
    }
%>

<%
    User admin = (User) session.getAttribute("user");

    if (admin == null || admin.getRole() == null
            || !"admin".equalsIgnoreCase(admin.getRole())) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    String ctx = request.getContextPath();

    String pageMode = (String) request.getAttribute("pageMode");
    if (pageMode == null) pageMode = "dashboard";

    Restaurants selected =
        (Restaurants) request.getAttribute("restaurant");

    List<Restaurants> restaurants =
        (List<Restaurants>) request.getAttribute("allRestaurants");

    List<Menu> restaurantMenus =
        (List<Menu>) request.getAttribute("restaurantMenus");

    Menu selectedMenu =
        (Menu) request.getAttribute("selectedMenu");

    Map<String,Object> analyticsSummary =
        (Map<String,Object>) request.getAttribute("analyticsSummary");

    List<Map<String,Object>> dailyRevenue =
        (List<Map<String,Object>>) request.getAttribute("dailyRevenue");

    List<Map<String,Object>> topItems =
        (List<Map<String,Object>>) request.getAttribute("topItems");

    List<Map<String,Object>> orderStatuses =
        (List<Map<String,Object>>) request.getAttribute("orderStatuses");

    String fromDate = (String) request.getAttribute("fromDate");
    String toDate = (String) request.getAttribute("toDate");

    if (fromDate == null) fromDate = "";
    if (toDate == null) toDate = "";

    String message = (String) session.getAttribute("adminMessage");
    String error = (String) session.getAttribute("adminError");

    session.removeAttribute("adminMessage");
    session.removeAttribute("adminError");

    int total = restaurants == null ? 0 : restaurants.size();
    int active = 0;

    if (restaurants != null) {
        for (Restaurants r : restaurants) {
            if (r.isActive()) active++;
        }
    }

    DecimalFormat money = new DecimalFormat("#,##0.00");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>CraveBite | Admin Dashboard</title>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
:root {
    --bg-main: #171717;
    --bg-card: #242424;
    --bg-soft: #2e2e2e;
    --bg-deep: #111111;

    --accent: #ffad24;
    --accent-light: #ffd27a;
    --accent-dark: #e58b16;

    --text-main: #f5f5f5;
    --text-muted: #bdbdbd;

    --border: #3a3a3a;
    --green: #65d69b;
    --red: #ff8585;
    --blue: #83c9f2;

    --shadow: 0 12px 30px rgba(0,0,0,.28);
}

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: 'Segoe UI', Arial, sans-serif;
}

html {
    scroll-behavior: smooth;
}

body {
    min-height: 100vh;
    background:
        radial-gradient(ellipse at 15% 0%, rgba(255,173,36,.07), transparent 35%),
        radial-gradient(ellipse at 95% 30%, rgba(255,173,36,.035), transparent 30%),
        var(--bg-main);
    color: var(--text-main);
}

/* NAVBAR */

.navbar {
    min-height: 76px;
    padding: 12px 6%;
    background: rgba(17,17,17,.96);
    border-bottom: 1px solid rgba(255,173,36,.17);
    display: flex;
    align-items: center;
    justify-content: space-between;
    position: sticky;
    top: 0;
    z-index: 1000;
    backdrop-filter: blur(14px);
    box-shadow: 0 5px 20px rgba(0,0,0,.25);
}

.logo {
    color: var(--accent);
    font-size: 25px;
    font-weight: 900;
    letter-spacing: 2px;
    text-shadow: 0 0 16px rgba(255,173,36,.15);
}

.nav-right {
    display: flex;
    align-items: center;
    gap: 22px;
    color: var(--text-muted);
    font-size: 14px;
    font-weight: 600;
}

.logout {
    text-decoration: none;
    background: linear-gradient(135deg,var(--accent-light),var(--accent-dark));
    color: #21180b;
    padding: 10px 21px;
    border-radius: 8px;
    font-weight: 800;
    transition: .25s;
}

.logout:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 18px rgba(255,173,36,.25);
}

/* MAIN */

.container {
    max-width: 1380px;
    margin: auto;
    padding: 42px 35px 75px;
    animation: fadeUp .5s ease;
}

.top-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 20px;
    margin-bottom: 30px;
}

h1 {
    font-size: 30px;
    font-weight: 850;
    color: var(--text-main);
    letter-spacing: -.5px;
}

.subtitle {
    color: var(--text-muted);
    margin-top: 9px;
    font-size: 14px;
    line-height: 1.7;
}

.section-title {
    font-size: 23px;
    color: var(--accent);
    margin: 38px 0 22px;
    font-weight: 800;
}

/* BUTTONS */

.btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    padding: 10px 17px;
    border: 1px solid transparent;
    border-radius: 8px;
    cursor: pointer;
    text-decoration: none;
    font-size: 13px;
    font-weight: 750;
    transition: .25s ease;
}

.btn:hover {
    transform: translateY(-2px);
    filter: brightness(1.1);
}

.add-btn {
    background: linear-gradient(135deg,#ffd27a,#ffad24);
    color: #21180b;
    box-shadow: 0 5px 14px rgba(255,173,36,.12);
}

.view-btn {
    background: rgba(94,174,220,.13);
    border-color: rgba(94,174,220,.23);
    color: #91d5fa;
}

.edit-btn {
    background: rgba(255,173,36,.12);
    border-color: rgba(255,173,36,.24);
    color: var(--accent-light);
}

.deactivate-btn {
    background: rgba(255,110,110,.12);
    border-color: rgba(255,110,110,.22);
    color: #ff9999;
}

.activate-btn {
    background: rgba(80,205,140,.12);
    border-color: rgba(80,205,140,.22);
    color: #76e3aa;
}

.back-btn {
    background: #333;
    border-color: #494949;
    color: #eee;
}

/* SUMMARY */

.summary {
    display: grid;
    grid-template-columns: repeat(3,minmax(0,1fr));
    gap: 22px;
    margin-bottom: 38px;
}

.summary-card {
    position: relative;
    overflow: hidden;
    padding: 25px 27px;
    background: linear-gradient(145deg,#292929,#222);
    border: 1px solid var(--border);
    border-radius: 14px;
    box-shadow: var(--shadow);
    transition: .3s;
}

.summary-card::after {
    content: "";
    position: absolute;
    width: 110px;
    height: 110px;
    border-radius: 50%;
    right: -35px;
    top: -45px;
    background: rgba(255,173,36,.07);
}

.summary-card:hover {
    transform: translateY(-5px);
    border-color: rgba(255,173,36,.4);
}

.summary-card p {
    color: var(--text-muted);
    font-size: 14px;
    font-weight: 600;
}

.summary-card h2 {
    color: var(--accent);
    margin-top: 13px;
    font-size: 32px;
    font-weight: 850;
}

/* RESTAURANT CARDS */

.restaurant-grid {
    display: grid;
    grid-template-columns: repeat(3,minmax(0,1fr));
    gap: 25px;
}

.restaurant-card {
    background: linear-gradient(145deg,#292929,#222);
    border: 1px solid var(--border);
    border-radius: 15px;
    overflow: hidden;
    box-shadow: 0 9px 25px rgba(0,0,0,.2);
    transition: .3s ease;
}

.restaurant-card:hover {
    transform: translateY(-6px);
    border-color: rgba(255,173,36,.4);
    box-shadow: 0 17px 35px rgba(0,0,0,.35);
}

.restaurant-card img {
    display: block;
    width: 100%;
    height: 190px;
    object-fit: cover;
    object-position: center;
    background: #333;
    transition: transform .45s ease;
}

.restaurant-card:hover img {
    transform: scale(1.035);
}

.card-content {
    padding: 21px;
}

.card-content h3 {
    color: var(--accent-light);
    font-size: 20px;
    margin-bottom: 12px;
    font-weight: 800;
}

.info {
    color: #c2c2c2;
    font-size: 13px;
    line-height: 1.9;
    overflow-wrap: anywhere;
}

.info div {
    margin-bottom: 2px;
}

.status {
    display: inline-flex;
    align-items: center;
    padding: 7px 13px;
    background: rgba(80,205,140,.12);
    border: 1px solid rgba(80,205,140,.2);
    color: #76e3aa;
    border-radius: 30px;
    font-size: 11px;
    font-weight: 800;
    margin-top: 13px;
}

.status.inactive {
    background: rgba(255,110,110,.11);
    border-color: rgba(255,110,110,.2);
    color: #ff9999;
}

.actions {
    display: flex;
    gap: 9px;
    flex-wrap: wrap;
    margin-top: 19px;
}

.actions form {
    display: inline;
}

/* PANELS */

.panel {
    background: linear-gradient(145deg,#292929,#222);
    border: 1px solid var(--border);
    padding: 28px;
    border-radius: 15px;
    margin-bottom: 26px;
    box-shadow: var(--shadow);
}

.panel h2 {
    color: var(--accent);
    margin-bottom: 21px;
    font-size: 22px;
    font-weight: 800;
}

.form-panel {
    max-width: 780px;
    margin: 10px auto 30px;
}

/* FORMS */

.field {
    margin-bottom: 20px;
}

.field label {
    display: block;
    color: #e5e5e5;
    font-size: 13px;
    font-weight: 700;
    margin-bottom: 9px;
}

.field input,
.field textarea {
    width: 100%;
    padding: 13px 15px;
    background: #191919;
    border: 1px solid #454545;
    border-radius: 8px;
    color: #f5f5f5;
    outline: none;
    font-size: 14px;
    transition: .25s;
}

.field input:focus,
.field textarea:focus {
    border-color: var(--accent);
    box-shadow: 0 0 0 3px rgba(255,173,36,.12);
    background: #202020;
}

.field input::placeholder,
.field textarea::placeholder {
    color: #858585;
}

.field textarea {
    resize: vertical;
    min-height: 90px;
}

.field input[type="date"] {
    color-scheme: dark;
}

.form-actions {
    display: flex;
    gap: 12px;
    flex-wrap: wrap;
    margin-top: 23px;
}

/* DETAILS */

.details {
    max-width: 900px;
    margin: 15px auto 40px;
    background: linear-gradient(145deg,#292929,#222);
    border: 1px solid var(--border);
    border-radius: 17px;
    padding: 32px 38px;
    box-shadow: var(--shadow);
}

.details h2 {
    color: var(--accent);
    font-size: 27px;
    font-weight: 850;
    text-align: center;
}

.details img {
    display: block;
    width: 100%;
    max-width: 520px;
    height: 270px;
    object-fit: cover;
    object-position: center;
    border-radius: 13px;
    margin: 23px auto 28px;
    background: #333;
    box-shadow: 0 10px 25px rgba(0,0,0,.3);
}

.detail-row {
    padding: 15px 8px;
    border-bottom: 1px solid rgba(255,255,255,.08);
    color: #c7c7c7;
    font-size: 14px;
    line-height: 1.7;
    overflow-wrap: anywhere;
}

.detail-row strong {
    color: var(--accent);
    margin-right: 6px;
}

/* ALERTS */

.alert {
    padding: 15px 19px;
    margin-bottom: 23px;
    border-radius: 9px;
    font-size: 14px;
    font-weight: 650;
}

.success {
    background: rgba(80,205,140,.12);
    color: #80e3b2;
    border: 1px solid rgba(80,205,140,.25);
}

.error {
    background: rgba(255,110,110,.12);
    color: #ffaaaa;
    border: 1px solid rgba(255,110,110,.25);
}

/* EMPTY STATE */

.empty {
    padding: 55px 25px;
    text-align: center;
    color: var(--text-muted);
    background: #222;
    border: 1px dashed #555;
    border-radius: 14px;
    grid-column: 1/-1;
}

.empty h3 {
    color: var(--accent);
    margin-bottom: 11px;
    font-size: 20px;
}

/* ANALYTICS */

.analytics-heading {
    margin: 52px 0 23px;
    padding-top: 25px;
    border-top: 1px solid var(--border);
}

.analytics-heading h1 {
    color: var(--accent);
}

.analytics-filter {
    display: flex;
    align-items: end;
    gap: 17px;
    flex-wrap: wrap;
    background: #242424;
    border: 1px solid var(--border);
    border-radius: 13px;
    padding: 22px;
    margin: 24px 0;
}

.analytics-filter .field {
    margin: 0;
}

.analytics-filter input {
    width: 205px;
}

.chart-wrap {
    position: relative;
    width: 100%;
    height: 340px;
    margin-top: 10px;
}

/* TABLE */

.analytics-table {
    width: 100%;
    border-collapse: collapse;
    color: #d0d0d0;
    font-size: 14px;
    overflow: hidden;
    border-radius: 9px;
}

.analytics-table th {
    text-align: left;
    padding: 16px;
    color: var(--accent-light);
    background: #333;
    font-weight: 800;
}

.analytics-table td {
    padding: 16px;
    border-bottom: 1px solid rgba(255,255,255,.07);
}

.analytics-table tr:hover td {
    background: rgba(255,173,36,.055);
}

.analytics-table tr:last-child td {
    border-bottom: none;
}

/* SCROLLBAR */

::-webkit-scrollbar {
    width: 9px;
}

::-webkit-scrollbar-track {
    background: #111;
}

::-webkit-scrollbar-thumb {
    background: #555;
    border-radius: 20px;
}

::-webkit-scrollbar-thumb:hover {
    background: var(--accent);
}

/* ANIMATION */

@keyframes fadeUp {
    from {
        opacity: 0;
        transform: translateY(15px);
    }
    to {
        opacity: 1;
        transform: translateY(0);
    }
}

.container {
    animation: fadeUp .5s ease both;
}

/* RESPONSIVE */

@media(max-width:1050px) {
    .restaurant-grid {
        grid-template-columns: repeat(2,minmax(0,1fr));
    }
}

@media(max-width:700px) {
    .restaurant-grid,
    .summary {
        grid-template-columns: 1fr;
    }

    .top-heading {
        flex-direction: column;
        align-items: flex-start;
    }

    .navbar {
        padding: 12px 17px;
        min-height: 68px;
    }

    .logo {
        font-size: 20px;
    }

    .nav-right {
        gap: 9px;
        font-size: 11px;
    }

    .logout {
        padding: 9px 12px;
    }

    .container {
        padding: 27px 15px 50px;
    }

    h1 {
        font-size: 25px;
    }

    .details {
        padding: 22px 19px;
    }

    .details img {
        height: 220px;
    }

    .panel {
        padding: 21px 17px;
    }

    .analytics-filter {
        align-items: stretch;
    }

    .analytics-filter .field,
    .analytics-filter input {
        width: 100%;
    }

    .chart-wrap {
        height: 270px;
    }

    .analytics-table {
        font-size: 12px;
    }

    .analytics-table th,
    .analytics-table td {
        padding: 11px 8px;
    }
}
</style>
</head>

<body>

<header class="navbar">
    <div class="logo">CRAVEBITE</div>

    <div class="nav-right">
        Welcome, <%=esc(admin.getName())%>
        <a class="logout" href="<%=ctx%>/LogoutServlet">Logout</a>
    </div>
</header>

<main class="container">

<% if (message != null) { %>
    <div class="alert success"><%=esc(message)%></div>
<% } %>

<% if (error != null) { %>
    <div class="alert error"><%=esc(error)%></div>
<% } %>

<!-- DASHBOARD -->

<% if (pageMode.equals("dashboard")) { %>

    <div class="top-heading">
        <div>
            <h1>Super Admin Dashboard</h1>
            <p class="subtitle">Manage all CraveBite restaurants from one place.</p>
        </div>

        <a class="btn add-btn"
           href="<%=ctx%>/AdminServlet?action=addRestaurant">
            + Add Restaurant
        </a>
    </div>

    <div class="summary">
        <div class="summary-card">
            <p>Total Restaurants</p>
            <h2><%=total%></h2>
        </div>

        <div class="summary-card">
            <p>Active Restaurants</p>
            <h2><%=active%></h2>
        </div>

        <div class="summary-card">
            <p>Inactive Restaurants</p>
            <h2><%=total-active%></h2>
        </div>
    </div>

    <h2 class="section-title">Restaurant Management</h2>

    <div class="restaurant-grid">

    <% if (restaurants != null && !restaurants.isEmpty()) {
        for (Restaurants r : restaurants) { %>

        <div class="restaurant-card">

            <img src="<%=esc(imageUrl(r.getImagePath(),ctx))%>"
                 alt="<%=esc(r.getName())%>"
                 onerror="this.onerror=null;this.src='<%=ctx%>/images/restaurant-default.jpg';">

            <div class="card-content">
                <h3><%=esc(r.getName())%></h3>

                <div class="info">
                    <div>Cuisine: <%=esc(r.getCuisineType())%></div>
                    <div>Delivery: <%=esc(r.getDeliveryTime())%></div>
                    <div>Rating: <%=r.getRating()%></div>
                    <div>Address: <%=esc(r.getAddress())%></div>
                </div>

                <% if (r.isActive()) { %>
                    <span class="status">● Active</span>
                <% } else { %>
                    <span class="status inactive">● Inactive</span>
                <% } %>

                <div class="actions">

                    <a class="btn view-btn"
                       href="<%=ctx%>/AdminServlet?action=viewRestaurant&id=<%=r.getRestaurantID()%>">
                        View
                    </a>

                    <a class="btn edit-btn"
                       href="<%=ctx%>/AdminServlet?action=editRestaurant&id=<%=r.getRestaurantID()%>">
                        Edit
                    </a>

                    <% if (r.isActive()) { %>

                    <form action="<%=ctx%>/AdminServlet" method="post"
                          onsubmit="return confirm('Deactivate this restaurant?');">

                        <input type="hidden" name="action"
                               value="deactivateRestaurant">

                        <input type="hidden" name="restaurantID"
                               value="<%=r.getRestaurantID()%>">

                        <button class="btn deactivate-btn" type="submit">
                            Deactivate
                        </button>
                    </form>

                    <% } else { %>

                    <form action="<%=ctx%>/AdminServlet" method="post">

                        <input type="hidden" name="action"
                               value="activateRestaurant">

                        <input type="hidden" name="restaurantID"
                               value="<%=r.getRestaurantID()%>">

                        <button class="btn activate-btn" type="submit">
                            Activate
                        </button>
                    </form>

                    <% } %>

                </div>
            </div>
        </div>

    <% } } else { %>

        <div class="empty">
            <h3>No Restaurants Found</h3>
            <p>Add your first restaurant to get started.</p>
        </div>

    <% } %>

    </div>
<% } %>

<!-- ADD RESTAURANT -->

<% if (pageMode.equals("add")) { %>

    <div class="panel form-panel">
        <h2>✦ Add New Restaurant</h2>
        <p class="subtitle">Enter the restaurant details below.</p>

        <form action="<%=ctx%>/AdminServlet" method="post">

            <input type="hidden" name="action" value="addRestaurant">

            <div class="field">
                <label>Restaurant Name</label>
                <input type="text" name="name" placeholder="Enter restaurant name" required>
            </div>

            <div class="field">
                <label>Cuisine Type</label>
                <input type="text" name="cuisineType" placeholder="South Indian, North Indian..." required>
            </div>

            <div class="field">
                <label>Delivery Time</label>
                <input type="text" name="deliveryTime" placeholder="30-40 mins" required>
            </div>

            <div class="field">
                <label>Address</label>
                <textarea name="address" rows="3" placeholder="Enter complete address" required></textarea>
            </div>

            <div class="field">
                <label>Rating</label>
                <input type="number" name="rating" min="0" max="5" step="0.1" placeholder="4.5" required>
            </div>

            <div class="field">
                <label>Restaurant Image Path</label>
                <input type="text" name="imagePath" placeholder="images/restaurant.jpg">
            </div>

            <div class="form-actions">
                <button class="btn add-btn" type="submit">Save Restaurant</button>
                <a class="btn back-btn" href="<%=ctx%>/AdminServlet">Cancel</a>
            </div>
        </form>
    </div>

<% } %>

<!-- EDIT RESTAURANT -->

<% if (pageMode.equals("edit") && selected != null) { %>

    <div class="panel form-panel">
        <h2>✦ Edit Restaurant</h2>
        <p class="subtitle">Update restaurant information.</p>

        <form action="<%=ctx%>/AdminServlet" method="post">

            <input type="hidden" name="action" value="updateRestaurant">
            <input type="hidden" name="restaurantID" value="<%=selected.getRestaurantID()%>">

            <div class="field">
                <label>Restaurant Name</label>
                <input type="text" name="name" value="<%=esc(selected.getName())%>" required>
            </div>

            <div class="field">
                <label>Cuisine Type</label>
                <input type="text" name="cuisineType" value="<%=esc(selected.getCuisineType())%>" required>
            </div>

            <div class="field">
                <label>Delivery Time</label>
                <input type="text" name="deliveryTime" value="<%=esc(selected.getDeliveryTime())%>" required>
            </div>

            <div class="field">
                <label>Address</label>
                <textarea name="address" rows="3" required><%=esc(selected.getAddress())%></textarea>
            </div>

            <div class="field">
                <label>Rating</label>
                <input type="number" name="rating" min="0" max="5" step="0.1" value="<%=selected.getRating()%>" required>
            </div>

            <div class="field">
                <label>Restaurant Image Path</label>
                <input type="text" name="imagePath" value="<%=esc(selected.getImagePath())%>">
            </div>

            <div class="form-actions">
                <button class="btn add-btn" type="submit">Update Restaurant</button>
                <a class="btn back-btn" href="<%=ctx%>/AdminServlet">Cancel</a>
            </div>
        </form>
    </div>

<% } %>

<!-- VIEW RESTAURANT -->

<% if (pageMode.equals("view") && selected != null) { %>

    <div class="details">
        <h2><%=esc(selected.getName())%></h2>

        <img src="<%=esc(imageUrl(selected.getImagePath(),ctx))%>"
             alt="<%=esc(selected.getName())%>"
             onerror="this.onerror=null;this.src='<%=ctx%>/images/restaurant-default.jpg';">

        <div class="detail-row"><strong>Cuisine:</strong> <%=esc(selected.getCuisineType())%></div>
        <div class="detail-row"><strong>Delivery Time:</strong> <%=esc(selected.getDeliveryTime())%></div>
        <div class="detail-row"><strong>Rating:</strong> <%=selected.getRating()%></div>
        <div class="detail-row"><strong>Address:</strong> <%=esc(selected.getAddress())%></div>
        <div class="detail-row"><strong>Status:</strong> <%=selected.isActive() ? "Active" : "Inactive"%></div>

        <div class="form-actions">
            <a class="btn edit-btn"
               href="<%=ctx%>/AdminServlet?action=editRestaurant&id=<%=selected.getRestaurantID()%>">
                Edit Restaurant
            </a>

            <a class="btn back-btn" href="<%=ctx%>/AdminServlet">
                Back to Dashboard
            </a>
        </div>
    </div>

    <!-- MENU MANAGEMENT -->

    <div class="top-heading" style="margin-top:45px">
        <div>
            <h1>Menu Management</h1>
            <p class="subtitle">Manage food items at <%=esc(selected.getName())%>.</p>
        </div>
    </div>

    <div class="panel">

        <% if (selectedMenu == null) { %>

        <h2>＋ Add Menu Item</h2>

        <form action="<%=ctx%>/AdminServlet" method="post">
            <input type="hidden" name="action" value="addMenu">
            <input type="hidden" name="restaurantID" value="<%=selected.getRestaurantID()%>">

            <div class="field">
                <label>Food Item Name</label>
                <input type="text" name="itemName" placeholder="Enter food name" required>
            </div>

            <div class="field">
                <label>Description</label>
                <textarea name="description" rows="2" placeholder="Describe the food item"></textarea>
            </div>

            <div class="field">
                <label>Price (₹)</label>
                <input type="number" name="price" min="0.01" step="0.01" placeholder="150.00" required>
            </div>

            <div class="field">
                <label>Food Image Path</label>
                <input type="text" name="imagePath" placeholder="images/food-item.jpg">
            </div>

            <button class="btn add-btn" type="submit">+ Add Menu Item</button>
        </form>

        <% } else { %>

        <h2>✦ Edit Menu Item</h2>

        <form action="<%=ctx%>/AdminServlet" method="post">
            <input type="hidden" name="action" value="updateMenu">
            <input type="hidden" name="menuID" value="<%=selectedMenu.getMenuID()%>">
            <input type="hidden" name="restaurantID" value="<%=selected.getRestaurantID()%>">

            <div class="field">
                <label>Food Item Name</label>
                <input type="text" name="itemName" value="<%=esc(selectedMenu.getItemName())%>" required>
            </div>

            <div class="field">
                <label>Description</label>
                <textarea name="description" rows="2"><%=esc(selectedMenu.getDescription())%></textarea>
            </div>

            <div class="field">
                <label>Price (₹)</label>
                <input type="number" name="price" min="0.01" step="0.01" value="<%=selectedMenu.getPrice()%>" required>
            </div>

            <div class="field">
                <label>Food Image Path</label>
                <input type="text" name="imagePath" value="<%=esc(selectedMenu.getImagePath())%>">
            </div>

            <div class="form-actions">
                <button class="btn add-btn" type="submit">Update Menu Item</button>
                <a class="btn back-btn"
                   href="<%=ctx%>/AdminServlet?action=viewRestaurant&id=<%=selected.getRestaurantID()%>">
                    Cancel
                </a>
            </div>
        </form>

        <% } %>
    </div>

    <!-- EXISTING MENU ITEMS -->

    <h2 class="section-title">Existing Menu Items</h2>

    <div class="restaurant-grid">

    <% if (restaurantMenus != null && !restaurantMenus.isEmpty()) {
        for (Menu m : restaurantMenus) { %>

        <div class="restaurant-card">

            <img src="<%=esc(imageUrl(m.getImagePath(),ctx))%>"
                 alt="<%=esc(m.getItemName())%>"
                 onerror="this.onerror=null;this.src='<%=ctx%>/images/restaurant-default.jpg';">

            <div class="card-content">
                <h3><%=esc(m.getItemName())%></h3>

                <div class="info">
                    <div><%=esc(m.getDescription())%></div>
                    <div style="color:#ffad24;font-weight:800;font-size:16px;">
                        Price: ₹<%=money.format(m.getPrice())%>
                    </div>
                </div>

                <% if (m.isAvailable()) { %>
                    <span class="status">● Available</span>
                <% } else { %>
                    <span class="status inactive">● Unavailable</span>
                <% } %>

                <div class="actions">

                    <a class="btn edit-btn"
                       href="<%=ctx%>/AdminServlet?action=editMenu&restaurantId=<%=selected.getRestaurantID()%>&menuId=<%=m.getMenuID()%>">
                        Edit
                    </a>

                    <% if (m.isAvailable()) { %>

                    <form action="<%=ctx%>/AdminServlet" method="post"
                          onsubmit="return confirm('Deactivate this item?');">
                        <input type="hidden" name="action" value="deactivateMenu">
                        <input type="hidden" name="menuID" value="<%=m.getMenuID()%>">
                        <input type="hidden" name="restaurantID" value="<%=selected.getRestaurantID()%>">

                        <button class="btn deactivate-btn" type="submit">Deactivate</button>
                    </form>

                    <% } else { %>

                    <form action="<%=ctx%>/AdminServlet" method="post">
                        <input type="hidden" name="action" value="activateMenu">
                        <input type="hidden" name="menuID" value="<%=m.getMenuID()%>">
                        <input type="hidden" name="restaurantID" value="<%=selected.getRestaurantID()%>">

                        <button class="btn activate-btn" type="submit">Activate</button>
                    </form>

                    <% } %>
                </div>
            </div>
        </div>

    <% } } else { %>

        <div class="empty">
            <h3>No Menu Items Yet</h3>
            <p>Add the first food item above.</p>
        </div>

    <% } %>

    </div>

    <!-- RESTAURANT ANALYTICS -->

    <div class="analytics-heading">
        <h1>Restaurant Analytics</h1>
        <p class="subtitle">Sales and order performance for <%=esc(selected.getName())%>.</p>
    </div>

    <form action="<%=ctx%>/AdminServlet" method="get" class="analytics-filter">
        <input type="hidden" name="action" value="viewRestaurant">
        <input type="hidden" name="id" value="<%=selected.getRestaurantID()%>">

        <div class="field">
            <label>From Date</label>
            <input type="date" name="from" value="<%=esc(fromDate)%>" required>
        </div>

        <div class="field">
            <label>To Date</label>
            <input type="date" name="to" value="<%=esc(toDate)%>" required>
        </div>

        <button class="btn add-btn" type="submit">Apply Filter</button>
    </form>

    <!-- ANALYTICS SUMMARY -->

    <div class="summary">
        <div class="summary-card">
            <p>Total Orders</p>
            <h2><%=analyticsSummary == null ? 0 : analyticsSummary.get("totalOrders")%></h2>
        </div>

        <div class="summary-card">
            <p>Revenue (excluding cancelled orders)</p>
            <h2>₹<%=analyticsSummary == null ? "0.00" : money.format(analyticsSummary.get("revenue"))%></h2>
        </div>

        <div class="summary-card">
            <p>Average Order Value</p>
            <h2>₹<%=analyticsSummary == null ? "0.00" : money.format(analyticsSummary.get("averageOrder"))%></h2>
        </div>
    </div>

    <!-- DAILY REVENUE -->

    <div class="panel">
        <h2>Daily Revenue Report</h2>

        <div class="chart-wrap">
            <canvas id="revenueChart"></canvas>
        </div>

        <% if (dailyRevenue == null || dailyRevenue.isEmpty()) { %>
            <p class="subtitle">No revenue data found for this period.</p>
        <% } %>
    </div>

    <!-- TOP ITEMS -->

    <div class="panel">
        <h2>Top 5 Selling Food Items</h2>

        <% if (topItems != null && !topItems.isEmpty()) { %>

        <table class="analytics-table">
            <tr>
                <th>Food Item</th>
                <th>Quantity Sold</th>
                <th>Sales</th>
            </tr>

            <% for (Map<String,Object> item : topItems) { %>
            <tr>
                <td><%=esc(item.get("itemName"))%></td>
                <td><%=item.get("quantity")%></td>
                <td>₹<%=money.format(item.get("sales"))%></td>
            </tr>
            <% } %>
        </table>

        <% } else { %>
            <p class="subtitle">No item sales found for this period.</p>
        <% } %>
    </div>

    <!-- ORDER STATUS -->

    <div class="panel">
        <h2>Order Status Breakdown</h2>

        <% if (orderStatuses != null && !orderStatuses.isEmpty()) { %>

        <div class="restaurant-grid">
            <% for (Map<String,Object> status : orderStatuses) { %>
            <div class="summary-card">
                <p><%=esc(status.get("status"))%></p>
                <h2><%=status.get("count")%></h2>
            </div>
            <% } %>
        </div>

        <% } else { %>
            <p class="subtitle">No orders found for this period.</p>
        <% } %>
    </div>

    <!-- CHART DATA -->

    <script>
    const revenueLabels = [
    <% if (dailyRevenue != null) {
        for (int i = 0; i < dailyRevenue.size(); i++) {
            Map<String,Object> row = dailyRevenue.get(i);
    %>
        "<%=esc(row.get("day"))%>"<%=i < dailyRevenue.size()-1 ? "," : ""%>
    <% } } %>
    ];

    const revenueValues = [
    <% if (dailyRevenue != null) {
        for (int i = 0; i < dailyRevenue.size(); i++) {
            Map<String,Object> row = dailyRevenue.get(i);
    %>
        <%=row.get("revenue")%><%=i < dailyRevenue.size()-1 ? "," : ""%>
    <% } } %>
    ];

    const chartElement = document.getElementById("revenueChart");

    if (chartElement && revenueLabels.length > 0) {
        const chartContext = chartElement.getContext("2d");
        const gradient = chartContext.createLinearGradient(0, 0, 0, 340);

        gradient.addColorStop(0, "rgba(255,190,90,0.95)");
        gradient.addColorStop(1, "rgba(224,112,35,0.30)");

        new Chart(chartElement, {
            type: "bar",

            data: {
                labels: revenueLabels,
                datasets: [{
                    label: "Daily Revenue (₹)",
                    data: revenueValues,
                    backgroundColor: gradient,
                    borderColor: "#ffad24",
                    borderWidth: 1,
                    borderRadius: 8,
                    borderSkipped: false,
                    maxBarThickness: 48,
                    hoverBackgroundColor: "#ffd078"
                }]
            },

            options: {
                responsive: true,
                maintainAspectRatio: false,

                interaction: {
                    intersect: false,
                    mode: "index"
                },

                plugins: {
                    legend: {
                        display: true,
                        labels: {
                            color: "#dedede",
                            usePointStyle: true,
                            pointStyle: "rectRounded",
                            padding: 20,
                            font: {
                                size: 12,
                                weight: "600"
                            }
                        }
                    },

                    tooltip: {
                        backgroundColor: "#171717",
                        titleColor: "#ffd27a",
                        bodyColor: "#ffffff",
                        borderColor: "#8c622f",
                        borderWidth: 1,
                        padding: 13,
                        displayColors: false,

                        callbacks: {
                            label: function(context) {
                                return " Revenue: ₹" +
                                    Number(context.raw).toLocaleString("en-IN", {
                                        minimumFractionDigits: 2,
                                        maximumFractionDigits: 2
                                    });
                            }
                        }
                    }
                },

                scales: {
                    x: {
                        grid: {
                            display: false
                        },
                        ticks: {
                            color: "#bdbdbd",
                            maxRotation: 45,
                            minRotation: 0,
                            font: {
                                size: 11
                            }
                        },
                        border: {
                            color: "#484848"
                        }
                    },

                    y: {
                        beginAtZero: true,
                        ticks: {
                            color: "#bdbdbd",
                            padding: 10,
                            callback: function(value) {
                                return "₹" + Number(value).toLocaleString("en-IN");
                            }
                        },
                        grid: {
                            color: "rgba(255,255,255,0.075)",
                            drawBorder: false
                        },
                        border: {
                            display: false
                        }
                    }
                }
            }
        });
    }
    </script>

<% } %>

</main>
</body>
</html>
