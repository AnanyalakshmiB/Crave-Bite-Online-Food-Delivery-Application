<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.Set,java.util.Collections,com.tap.model.Restaurants,com.tap.model.User,com.tap.model.Cart" %>
<%
    // ADDED VERSION: Session state for unified CraveBite navigation and cart counter
    User loggedUser = (User) session.getAttribute("user");
    Cart sessionCart = (Cart) session.getAttribute("cart");
    int cartQty = (sessionCart != null) ? sessionCart.getTotalQuantity() : 0;

    List<String> cuisineList = (List<String>) request.getAttribute("cuisineList");
    String selectedCuisine = (String) request.getAttribute("selectedCuisine");
    if (selectedCuisine == null || selectedCuisine.isEmpty()) {
        selectedCuisine = "All";
    }

    // ADDED VERSION: Categories become links only when a real menu match exists
    Set<String> linkedCategories = (Set<String>) request.getAttribute("linkedCategories");
    if (linkedCategories == null) {
        linkedCategories = Collections.emptySet();
    }
    String selectedCategory = (String) request.getAttribute("selectedCategory");
    if (selectedCategory == null) {
        selectedCategory = "";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CraveBite | Good Mood, Good Food</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/jsp/frontpage.css?v=4">
</head>
<body class="front-page" id="top">

    <!-- UPDATED VERSION: CraveBite Navigation Bar with Dynamic Auth & Cart Links -->
    <header class="navbar" id="topNavbar">
        <a href="${pageContext.request.contextPath}/CallRestaurantServlet" class="brand-logo" aria-label="CraveBite home">
            <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <defs>
                    <linearGradient id="cbNavGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                        <stop offset="0%" stop-color="#ffb347"/>
                        <stop offset="100%" stop-color="#ff6b1a"/>
                    </linearGradient>
                </defs>
                <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.16)" stroke="url(#cbNavGrad)" stroke-width="1.8"/>
                <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbNavGrad)" stroke-width="2" stroke-linecap="round"/>
                <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbNavGrad)" stroke-width="2" stroke-linejoin="round"/>
                <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbNavGrad)" stroke-width="1.9" stroke-linecap="round"/>
            </svg>
            <span class="brand-text">Crave<span>Bite</span></span>
        </a>

        <nav class="nav-menu" aria-label="Main navigation">
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet" class="nav-link active">Home</a>
            <a href="#restaurants" class="nav-link">Restaurants</a>
            <% if (loggedUser != null) { %>
                <a href="${pageContext.request.contextPath}/orderHistory" class="nav-link">My Orders</a>
                <a href="${pageContext.request.contextPath}/profile" class="nav-link">Profile (<%= loggedUser.getName().split(" ")[0] %>)</a>
            <% } else { %>
                <a href="#profilePopup" class="nav-link">Profile</a>
            <% } %>
            <% if (cartQty > 0) { %>
                <a href="${pageContext.request.contextPath}/jsp/cart.jsp" class="nav-link">
                    Cart <span class="nav-cart-badge"><%= cartQty %></span>
                </a>
            <% } else { %>
                <a href="#cartPopup" class="nav-link">Cart</a>
            <% } %>
            <% if (loggedUser != null) { %>
                <a href="${pageContext.request.contextPath}/logout" class="logout-pill-btn">Logout</a>
            <% } else { %>
                <a href="${pageContext.request.contextPath}/jsp/login.jsp" class="nav-link">Login</a>
                <a href="${pageContext.request.contextPath}/jsp/signup.jsp" class="signup-btn">Sign Up</a>
            <% } %>
        </nav>
    </header>

    <!-- UPDATED VERSION: Brighter Vibrant Hero Section with CraveBite Branding -->
    <section class="hero" id="home">
        <!-- UPDATED VERSION: Original Crave Bite rider replaces the old Foodie courier photo. Placement is unchanged. -->
        <img src="${pageContext.request.contextPath}/images/hero-delivery.jpg?v=cravebite"
             alt=""
             class="hero-bg-photo"
             aria-hidden="true">
        <div class="hero-overlay"></div>
        <div class="hero-ambient-glow" aria-hidden="true"></div>

        <!-- Subtle floating golden embers -->
        <div class="hero-embers" aria-hidden="true">
            <span class="ember e1"></span>
            <span class="ember e2"></span>
            <span class="ember e3"></span>
            <span class="ember e4"></span>
            <span class="ember e5"></span>
            <span class="ember e6"></span>
        </div>

        <div class="hero-stage">
            <div class="hero-content">
                <span class="hero-tag">WELCOME TO CRAVEBITE</span>
                <h1>
                    <span class="headline-top">Good Mood,</span>
                    <span class="headline-bottom">Good Food.</span>
                </h1>
                <p class="hero-subtitle">
                    Crave It. Savour It. Delivered Piping Hot! Discover top-rated kitchens
                    around you and enjoy freshly prepared meals at your doorstep.
                </p>
                <a href="#restaurants" class="hero-btn">
                    Explore Restaurants <span class="btn-arrow" aria-hidden="true">&rarr;</span>
                </a>

                <div class="hero-features">
                    <span class="feature-item">
                        <span class="feature-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none"><circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.6"/><path d="M6.5 10.2L8.9 12.6L13.7 7.8" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
                        </span>
                        Freshly Cooked
                    </span>
                    <span class="feature-item">
                        <span class="feature-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none"><circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.6"/><path d="M10 6V10.4L12.8 12" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
                        </span>
                        30-Min Express
                    </span>
                    <span class="feature-item">
                        <span class="feature-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none"><circle cx="10" cy="8.5" r="5" stroke="currentColor" stroke-width="1.6"/><path d="M7.5 13L6.5 17.5L10 15.8L13.5 17.5L12.5 13" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>
                        </span>
                        Curated Kitchens
                    </span>
                </div>
            </div>

            <!-- CURVED GLOWING DELIVERY ROUTE -->
            <div class="delivery-route" aria-label="CraveBite delivery route">
                <svg class="route-svg" viewBox="0 0 1200 170" preserveAspectRatio="none" aria-hidden="true">
                    <defs>
                        <filter id="routeGlow" x="-20%" y="-40%" width="140%" height="180%">
                            <feGaussianBlur stdDeviation="4.5" result="blur"/>
                            <feMerge>
                                <feMergeNode in="blur"/>
                                <feMergeNode in="SourceGraphic"/>
                            </feMerge>
                        </filter>
                        <radialGradient id="pinSpot" cx="50%" cy="50%" r="50%">
                            <stop offset="0%" stop-color="#ffd280" stop-opacity="1"/>
                            <stop offset="45%" stop-color="#ff851b" stop-opacity="0.5"/>
                            <stop offset="100%" stop-color="#ff7e1a" stop-opacity="0"/>
                        </radialGradient>
                    </defs>

                    <ellipse cx="210" cy="94" rx="36" ry="11" fill="url(#pinSpot)"/>
                    <ellipse cx="930" cy="68" rx="58" ry="16" fill="url(#pinSpot)"/>

                    <path id="deliveryCurve"
                          d="M 210 94 Q 570 156 930 68"
                          fill="none"
                          stroke="#ff8c24"
                          stroke-width="2.8"
                          stroke-dasharray="9 9"
                          stroke-linecap="round"
                          filter="url(#routeGlow)"/>

                    <path class="route-flow"
                          d="M 210 94 Q 570 156 930 68"
                          fill="none"
                          stroke="#ffe8b8"
                          stroke-width="2.4"
                          stroke-dasharray="9 27"
                          stroke-linecap="round"
                          opacity="0.9"/>

                    <g filter="url(#routeGlow)">
                        <animateMotion dur="5s" repeatCount="indefinite" rotate="auto">
                            <mpath href="#deliveryCurve"/>
                        </animateMotion>
                        <animate attributeName="opacity"
                                 values="0;1;1;1;0"
                                 keyTimes="0;0.08;0.5;0.9;1"
                                 dur="5s"
                                 repeatCount="indefinite"/>
                        <circle cx="0" cy="0" r="11" fill="#ff8c24" opacity="0.4"/>
                        <circle cx="0" cy="0" r="5" fill="#fff0c9"/>
                    </g>

                    <circle cx="210" cy="94" r="5.5" fill="#ffc25c" filter="url(#routeGlow)"/>
                    <circle cx="930" cy="68" r="6.5" fill="#ffd98c" filter="url(#routeGlow)"/>
                </svg>

                <div class="route-steps">
                    <a href="#categories" class="route-step step-1">
                        <span class="step-circle">
                            <svg viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <circle cx="11" cy="11" r="6" stroke="#ffffff" stroke-width="1.9"/>
                                <path d="M15.8 15.8L20 20" stroke="#ffffff" stroke-width="2" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span class="step-label">Discover<br>Cravings</span>
                    </a>

                    <a href="#restaurants" class="route-step step-2">
                        <span class="step-circle">
                            <svg viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <path d="M4 10L5.5 5H18.5L20 10" stroke="#ffffff" stroke-width="1.8" stroke-linejoin="round"/>
                                <path d="M4 10C4 11.4 5.1 12.5 6.5 12.5C7.9 12.5 9 11.4 9 10C9 11.4 10.3 12.5 12 12.5C13.7 12.5 15 11.4 15 10C15 11.4 16.1 12.5 17.5 12.5C18.9 12.5 20 11.4 20 10" stroke="#ffffff" stroke-width="1.7"/>
                                <path d="M6 12.5V19H18V12.5" stroke="#ffffff" stroke-width="1.8" stroke-linejoin="round"/>
                                <path d="M10.2 19V15H13.8V19" stroke="#ffffff" stroke-width="1.7"/>
                            </svg>
                        </span>
                        <span class="step-label">Explore<br>Kitchens</span>
                    </a>

                    <a href="#restaurants" class="route-step step-3">
                        <span class="step-circle">
                            <svg viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <path d="M12 19.2C12 19.2 5 14.6 5 9.6C5 7.4 6.7 5.8 8.8 5.8C10.2 5.8 11.4 6.5 12 7.6C12.6 6.5 13.8 5.8 15.2 5.8C17.3 5.8 19 7.4 19 9.6C19 14.6 12 19.2 12 19.2Z" fill="#ff8c24"/>
                            </svg>
                        </span>
                        <span class="step-label">Pick Your<br>Favourite</span>
                    </a>

                    <a href="#restaurants" class="route-step step-4">
                        <span class="step-circle">
                            <svg viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <path d="M8 5V11M6.3 5V9.2C6.3 10.1 7.1 10.8 8 10.8C8.9 10.8 9.7 10.1 9.7 9.2V5M8 11V19" stroke="#ffffff" stroke-width="1.7" stroke-linecap="round"/>
                                <path d="M16 5C14.5 5 13.6 6.5 13.6 8.3C13.6 9.8 14.4 11 15.6 11.3V19H16.8V5H16Z" fill="#ffffff"/>
                            </svg>
                        </span>
                        <span class="step-label">Enjoy Your<br>Meal</span>
                    </a>

                    <div class="route-pin" aria-hidden="true">
                        <svg viewBox="0 0 38 50" fill="none">
                            <path d="M19 2C10.1634 2 3 9.16344 3 18C3 29.8 19 48 19 48C19 48 35 29.8 35 18C35 9.16344 27.8366 2 19 2Z" fill="#ff8c24"/>
                            <circle cx="19" cy="18" r="6.2" fill="#160d07"/>
                        </svg>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- FOOD CATEGORIES -->
    <section class="categories" id="categories" aria-labelledby="category-title">
        <div class="section-heading category-heading-wrap">
            <div class="title-with-lines">
                <span class="heading-line left-line" aria-hidden="true"></span>
                <h2 id="category-title">What's on your mind?</h2>
                <span class="heading-line right-line" aria-hidden="true"></span>
            </div>
            <p>Tap any craving below or browse curated cuisines!</p>
        </div>

        <!-- UPDATED VERSION: Local category photos, and links only when menu data supports them -->
        <div class="category-container">
           

            <% if (linkedCategories.contains("Cakes")) { %>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet?category=<%= java.net.URLEncoder.encode("Cakes", java.nio.charset.StandardCharsets.UTF_8) %>#restaurants"
               class="category-card <%= "Cakes".equals(selectedCategory) ? "is-selected" : "" %>">
            <% } else { %>
            <div class="category-card category-card-static" aria-disabled="true">
            <% } %>
                <img src="${pageContext.request.contextPath}/images/chocolate-lava-cake.jpg" alt="Chocolate cake">
                <div class="category-shade"></div>
                <div class="category-text">
                    <h3>Cakes</h3>
                    <p>Sweet treats<br>for every mood</p>
                </div>
            <% if (linkedCategories.contains("Cakes")) { %>
            </a>
            <% } else { %>
            </div>
            <% } %>

            <% if (linkedCategories.contains("Burgers")) { %>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet?category=<%= java.net.URLEncoder.encode("Burgers", java.nio.charset.StandardCharsets.UTF_8) %>#restaurants"
               class="category-card <%= "Burgers".equals(selectedCategory) ? "is-selected" : "" %>">
            <% } else { %>
            <div class="category-card category-card-static" aria-disabled="true">
            <% } %>
                <img src="${pageContext.request.contextPath}/images/crispy-chicken-burger.jpg" alt="Burger">
                <div class="category-shade"></div>
                <div class="category-text">
                    <h3>Burgers</h3>
                    <p>Juicy and delicious<br>burgers</p>
                </div>
            <% if (linkedCategories.contains("Burgers")) { %>
            </a>
            <% } else { %>
            </div>
            <% } %>

            <% if (linkedCategories.contains("Rice & Biryani")) { %>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet?category=<%= java.net.URLEncoder.encode("Rice & Biryani", java.nio.charset.StandardCharsets.UTF_8) %>#restaurants"
               class="category-card <%= "Rice & Biryani".equals(selectedCategory) ? "is-selected" : "" %>">
            <% } else { %>
            <div class="category-card category-card-static" aria-disabled="true">
            <% } %>
                <img src="${pageContext.request.contextPath}/images/paneer-biryani.jpg" alt="Rice and biryani">
                <div class="category-shade"></div>
                <div class="category-text">
                    <h3>Rice &amp; Biryani</h3>
                    <p>Hot and flavourful rice</p>
                </div>
            <% if (linkedCategories.contains("Rice & Biryani")) { %>
            </a>
            <% } else { %>
            </div>
            <% } %>

            <% if (linkedCategories.contains("Dosa")) { %>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet?category=<%= java.net.URLEncoder.encode("Dosa", java.nio.charset.StandardCharsets.UTF_8) %>#restaurants"
               class="category-card <%= "Dosa".equals(selectedCategory) ? "is-selected" : "" %>">
            <% } else { %>
            <div class="category-card category-card-static" aria-disabled="true">
            <% } %>
                <img src="${pageContext.request.contextPath}/images/benne-masala-dosa.jpg" alt="Dosa">
                <div class="category-shade"></div>
                <div class="category-text">
                    <h3>Dosa</h3>
                    <p>Crispy South Indian<br>favourites</p>
                </div>
            <% if (linkedCategories.contains("Dosa")) { %>
            </a>
            <% } else { %>
            </div>
            <% } %>

            <% if (linkedCategories.contains("Pizza")) { %>
            <a href="${pageContext.request.contextPath}/CallRestaurantServlet?category=<%= java.net.URLEncoder.encode("Pizza", java.nio.charset.StandardCharsets.UTF_8) %>#restaurants"
               class="category-card <%= "Pizza".equals(selectedCategory) ? "is-selected" : "" %>">
            <% } else { %>
            <div class="category-card category-card-static" aria-disabled="true">
            <% } %>
                <img src="${pageContext.request.contextPath}/images/bbq-paneer-pizza.jpg" alt="Pizza">
                <div class="category-shade"></div>
                <div class="category-text">
                    <h3>Pizza</h3>
                    <p>Cheesy bites &amp; more</p>
                </div>
            <% if (linkedCategories.contains("Pizza")) { %>
            </a>
            <% } else { %>
            </div>
            <% } %>
        </div>
    </section>

    <!-- UPDATED VERSION: Popular Restaurants Section with Cuisine-Based Filters -->
    <section class="restaurants" id="restaurants">
        <div class="section-heading">
            <span class="section-pill">CRAVEBITE SPECIAL</span>
            <h2>Popular Restaurants</h2>
            <p>Filter by your favourite cuisine and explore fresh menus</p>
        </div>

        <!-- ADDED VERSION: Cuisine-Based Filter Bar + Live Search -->
        <div class="restaurant-toolbar">
            <div class="search-box">
                <svg class="search-icon" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                    <circle cx="11" cy="11" r="7" stroke="currentColor" stroke-width="2"/>
                    <path d="M16.5 16.5L21 21" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                </svg>
                <input type="search" id="restaurantSearch"
                       placeholder="Search restaurants, cuisines, or areas..."
                       aria-label="Search restaurants">
            </div>

            <div class="cuisine-pills" role="group" aria-label="Filter by cuisine">
                <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants"
                   class="cuisine-pill <%= "All".equalsIgnoreCase(selectedCuisine) ? "active" : "" %>"
                   data-cuisine="all">All Cuisines</a>
                <% if (cuisineList != null) {
                       int shown = 0;
                       for (String cuisine : cuisineList) {
                           if (shown >= 7) break;
                           shown++;
                %>
                    <a href="${pageContext.request.contextPath}/CallRestaurantServlet?cuisine=<%= java.net.URLEncoder.encode(cuisine, "UTF-8") %>#restaurants"
                       class="cuisine-pill <%= cuisine.equalsIgnoreCase(selectedCuisine) ? "active" : "" %>"
                       data-cuisine="<%= cuisine.toLowerCase() %>"><%= cuisine %></a>
                <%     }
                   } %>
                <button type="button" class="cuisine-pill rating-filter-btn" data-cuisine="top-rated">
                    &#9733; Top Rated (4.3+)
                </button>
            </div>
        </div>

        <div class="restaurant-meta-row">
            <span id="visibleCountLabel">Showing curated CraveBite kitchens</span>
            <% if (!selectedCategory.isEmpty() || !"All".equalsIgnoreCase(selectedCuisine)) { %>
                <!-- UPDATED VERSION: Clear either the menu category filter or the cuisine filter -->
                <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants" class="clear-filter-link">
                    Clear Filter (<%= !selectedCategory.isEmpty() ? selectedCategory : selectedCuisine %>) &times;
                </a>
            <% } %>
        </div>

        <div class="restaurant-grid" id="restaurantGrid">
            <%
                List<Restaurants> allRestaurants =
                    (List<Restaurants>) request.getAttribute("allRestaurants");

                if (allRestaurants != null && !allRestaurants.isEmpty()) {
                    for (Restaurants restaurant : allRestaurants) {
                        String rImg = restaurant.getImagePath() != null ? restaurant.getImagePath() : "";
                        String resolvedImg = (rImg.startsWith("http://") || rImg.startsWith("https://") || rImg.startsWith("/"))
                                ? rImg
                                : request.getContextPath() + "/" + rImg;
            %>
                <a class="restaurant-link"
                   href="${pageContext.request.contextPath}/menuServlet?restaurantId=<%= restaurant.getRestaurantID() %>"
                   data-name="<%= restaurant.getName() %>"
                   data-cuisine="<%= restaurant.getCuisineType() %>"
                   data-address="<%= restaurant.getAddress() %>"
                   data-rating="<%= restaurant.getRating() %>">
                    <article class="restaurant-card">
                        <div class="restaurant-img-wrap">
                            <img src="<%= resolvedImg %>"
                                 alt="<%= restaurant.getName() %>"
                                 loading="lazy">
                            <div class="card-img-gradient"></div>
                            <span class="card-rating-badge">&#9733; <%= restaurant.getRating() %></span>
                            <span class="card-time-badge">&#128338; <%= restaurant.getDeliveryTime() %></span>
                        </div>
                        <div class="restaurant-info">
                            <h3><%= restaurant.getName() %></h3>
                            <p class="cuisine"><%= restaurant.getCuisineType() %></p>
                            <div class="card-divider"></div>
                            <div class="card-footer-row">
                                <p class="location">&#128205; <%= restaurant.getAddress() %></p>
                                <span class="view-menu-cta">Menu &rarr;</span>
                            </div>
                        </div>
                    </article>
                </a>
            <%
                    }
                } else {
            %>
                <p class="menu-message">No restaurants matched this cuisine right now. <a href="${pageContext.request.contextPath}/CallRestaurantServlet#restaurants" style="text-decoration:underline;">Show all restaurants</a></p>
            <%
                }
            %>
        </div>

        <div id="noFilterMatch" class="no-match-box" hidden>
            <p>No restaurants matched your current search or cuisine filter.</p>
            <button type="button" id="resetJsFilterBtn" class="reset-filter-btn">Show All Restaurants</button>
        </div>
    </section>

    <!-- UPDATED VERSION: CraveBite Footer -->
    <footer class="footer">
        <div class="footer-brand">
            <svg class="chef-icon" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <defs>
                    <linearGradient id="cbFootGrad" x1="0" y1="0" x2="40" y2="40" gradientUnits="userSpaceOnUse">
                        <stop offset="0%" stop-color="#ffb347"/>
                        <stop offset="100%" stop-color="#ff6b1a"/>
                    </linearGradient>
                </defs>
                <rect x="2" y="2" width="36" height="36" rx="11" fill="rgba(255,123,28,0.16)" stroke="url(#cbFootGrad)" stroke-width="1.8"/>
                <path d="M12 24.5V28C12 28.8284 12.6716 29.5 13.5 29.5H26.5C27.3284 29.5 28 28.8284 28 28V24.5" stroke="url(#cbFootGrad)" stroke-width="2" stroke-linecap="round"/>
                <path d="M12.5 24C9.5 24 7.5 21.8 7.5 19C7.5 16.5 9.3 14.4 11.7 13.9C12.7 10.9 15.5 8.8 19 8.8C19.3 8.8 19.7 8.82 20 8.86C20.3 8.82 20.7 8.8 21 8.8C24.5 8.8 27.3 10.9 28.3 13.9C30.7 14.4 32.5 16.5 32.5 19C32.5 21.8 30.5 24 27.5 24H12.5Z" stroke="url(#cbFootGrad)" stroke-width="2" stroke-linejoin="round"/>
                <path d="M16 18.8V21.8M20 17.8V21.8M24 18.8V21.8" stroke="url(#cbFootGrad)" stroke-width="1.9" stroke-linecap="round"/>
            </svg>
            <span class="brand-text">Crave<span>Bite</span></span>
        </div>
        <p>Good Mood, Good Food — Crave It. Savour It. Delivered Piping Hot.</p>
        <p class="copyright">&copy; 2026 CraveBite. All Rights Reserved.</p>
    </footer>

    <!-- BACK TO TOP BUTTON -->
    <a href="#top" class="back-to-top" aria-label="Back to top">&uarr;</a>

    <!-- PURE CSS CART POPUP (:target) -->
    <div id="cartPopup" class="popup-overlay" role="dialog" aria-modal="true" aria-labelledby="cartPopupTitle">
        <a href="#top" class="popup-backdrop" aria-label="Close popup"></a>
        <div class="popup-box">
            <a href="#top" class="close-btn" aria-label="Close">&times;</a>
            <div class="popup-badge-icon" aria-hidden="true">&#127829;</div>
            <h2 id="cartPopupTitle">Oops! Your cart is hungry!</h2>
            <p>Looks like you haven't added anything delicious yet.</p>
            <h3>Let's fix that!</h3>
            <p>Explore CraveBite kitchens, discover your favourite dishes and add happiness to your cart.</p>
            <div class="popup-actions">
                <a href="#restaurants" class="explore-btn">Explore Restaurants &rarr;</a>
                <a href="${pageContext.request.contextPath}/jsp/cart.jsp" class="popup-secondary-btn">View Cart</a>
            </div>
            <small>Good Mood, Good Food. &#10084;&#65039;</small>
        </div>
    </div>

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

    <!-- ADDED VERSION: Minimal client-side instant filter for cuisine pills, search & category cards -->
    <script>
        (function () {
            var searchInput = document.getElementById("restaurantSearch");
            var pills = document.querySelectorAll(".cuisine-pill");
            var cards = Array.prototype.slice.call(document.querySelectorAll(".restaurant-link"));
            var countLabel = document.getElementById("visibleCountLabel");
            var noMatch = document.getElementById("noFilterMatch");
            var resetBtn = document.getElementById("resetJsFilterBtn");
            var activeCuisine = "all";

            if (!cards.length) return;

            function filterCards() {
                var q = (searchInput.value || "").trim().toLowerCase();
                var count = 0;

                cards.forEach(function (card) {
                    var name = (card.getAttribute("data-name") || "").toLowerCase();
                    var cuisine = (card.getAttribute("data-cuisine") || "").toLowerCase();
                    var address = (card.getAttribute("data-address") || "").toLowerCase();
                    var rating = parseFloat(card.getAttribute("data-rating") || "0");

                    var matchSearch = !q || name.indexOf(q) !== -1 || cuisine.indexOf(q) !== -1 || address.indexOf(q) !== -1;
                    var matchCuisine = true;
                    if (activeCuisine === "top-rated") {
                        matchCuisine = rating >= 4.3;
                    } else if (activeCuisine !== "all") {
                        matchCuisine = cuisine.indexOf(activeCuisine) !== -1 || name.indexOf(activeCuisine) !== -1;
                    }

                    if (matchSearch && matchCuisine) {
                        card.style.display = "";
                        count++;
                    } else {
                        card.style.display = "none";
                    }
                });

                countLabel.textContent = "Showing " + count + " of " + cards.length + " kitchens";
                noMatch.hidden = count > 0;
            }

            pills.forEach(function (pill) {
                pill.addEventListener("click", function (e) {
                    e.preventDefault();
                    pills.forEach(function (p) { p.classList.remove("active"); });
                    pill.classList.add("active");
                    activeCuisine = pill.getAttribute("data-cuisine") || "all";
                    filterCards();
                });
            });

            searchInput.addEventListener("input", filterCards);

            // UPDATED VERSION: Category cards navigate to the servlet filter.
            // Static cards are not links, so they must not run a client-only search.

            resetBtn.addEventListener("click", function () {
                searchInput.value = "";
                activeCuisine = "all";
                pills.forEach(function (p) {
                    p.classList.toggle("active", p.getAttribute("data-cuisine") === "all");
                });
                filterCards();
            });

            filterCards();
        })();
    </script>

</body>
</html>
