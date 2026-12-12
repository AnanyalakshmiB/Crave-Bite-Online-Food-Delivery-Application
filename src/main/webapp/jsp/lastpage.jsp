
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    Object orderId = session.getAttribute("orderID");
    String paymentMethod = (String) session.getAttribute("paymentMethod");

    String displayPayment = paymentMethod;

    if ("UPI".equalsIgnoreCase(paymentMethod)) {
        displayPayment = "UPI";
    } else if ("credit_card".equalsIgnoreCase(paymentMethod)) {
        displayPayment = "Card";
    } else if ("cash_on_delivery".equalsIgnoreCase(paymentMethod)) {
        displayPayment = "Cash on Delivery";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Order Confirmed | CraveBite</title>

<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Outfit:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

:root {
    --orange: #ff7b1c;
    --gold: #ffbd59;
    --background: #101010;
    --card: #1c1c1c;
    --text: #fff4e8;
    --muted: #aaa29a;
    --border: rgba(255,177,87,0.16);
}

body {
    font-family: 'DM Sans', sans-serif;
    min-height: 100vh;
    background:
        radial-gradient(circle at 10% 10%, rgba(255,123,28,0.10), transparent 30%),
        radial-gradient(circle at 90% 90%, rgba(255,189,89,0.07), transparent 30%),
        var(--background);
    color: var(--text);
    overflow-x: hidden;
}

.background-glow,
.background-glow2 {
    position: fixed;
    border-radius: 50%;
    filter: blur(110px);
    pointer-events: none;
    z-index: -1;
}

.background-glow {
    width: 400px;
    height: 400px;
    background: rgba(255,123,28,0.12);
    top: -130px;
    left: -120px;
}

.background-glow2 {
    width: 350px;
    height: 350px;
    background: rgba(255,189,89,0.08);
    bottom: -120px;
    right: -100px;
}

/* NAVBAR */
.navbar {
    min-height: 75px;
    padding: 0 8%;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 18px;
    background: rgba(20,20,20,0.94);
    border-bottom: 1px solid var(--border);
    box-shadow: 0 5px 25px rgba(0,0,0,0.25);
}

.logo {
    font-family: 'Outfit', sans-serif;
    font-size: 27px;
    font-weight: 800;
    color: var(--orange);
    text-decoration: none;
}

.logo span {
    color: #fff2df;
}

.nav-right {
    display: flex;
    align-items: center;
    gap: 22px;
}

.nav-right a {
    color: var(--gold);
    font-size: 13px;
    font-weight: 700;
    text-decoration: none;
}

.nav-right a:hover {
    color: white;
}

.nav-label {
    color: var(--muted);
    font-size: 12px;
}

/* MAIN */
.main {
    min-height: calc(100vh - 75px);
    display: flex;
    justify-content: center;
    align-items: center;
    padding: 45px 20px;
}

/* SUCCESS CARD */
.success-card {
    width: 100%;
    max-width: 1050px;
    display: grid;
    grid-template-columns: 1.08fr 0.92fr;
    background: linear-gradient(145deg,#1d1d1d,#171717);
    border: 1px solid var(--border);
    border-radius: 25px;
    overflow: hidden;
    box-shadow: 0 25px 75px rgba(0,0,0,0.4);
    animation: cardAppear 0.7s ease both;
}

/* LEFT */
.left-section {
    padding: 42px;
    display: flex;
    flex-direction: column;
    justify-content: center;
}

.success-label {
    display: inline-flex;
    align-items: center;
    gap: 9px;
    width: fit-content;
    padding: 9px 15px;
    border-radius: 30px;
    background: rgba(255,123,28,0.12);
    border: 1px solid var(--border);
    color: var(--gold);
    font-size: 11px;
    font-weight: 800;
    letter-spacing: 1px;
}

.label-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #63d58a;
    box-shadow: 0 0 10px rgba(99,213,138,0.7);
    animation: pulse 1.5s infinite;
}

h1 {
    font-family: 'Outfit', sans-serif;
    font-size: 43px;
    line-height: 1.13;
    margin-top: 24px;
    color: #fff8ef;
    letter-spacing: -1.5px;
}

h1 span {
    color: var(--orange);
}

.description {
    margin-top: 16px;
    color: var(--muted);
    font-size: 14px;
    line-height: 1.8;
}

/* ORDER DETAILS */
.order-details {
    margin-top: 25px;
    padding: 20px;
    background: #24201c;
    border: 1px solid var(--border);
    border-radius: 16px;
}

.order-details h3 {
    color: var(--gold);
    font-family: 'Outfit', sans-serif;
    font-size: 16px;
    margin-bottom: 14px;
}

.detail-row {
    display: flex;
    justify-content: space-between;
    gap: 12px;
    padding: 11px 0;
    border-bottom: 1px solid rgba(255,255,255,0.07);
    font-size: 13px;
}

.detail-row:last-child {
    border-bottom: none;
}

.detail-label {
    color: var(--muted);
}

.detail-value {
    color: #fff4e5;
    font-weight: 700;
    text-align: right;
    overflow-wrap: anywhere;
}

/* DELIVERY STATUS */
.delivery-status {
    margin-top: 20px;
    padding: 21px;
    background: #202020;
    border: 1px solid var(--border);
    border-radius: 17px;
}

.status-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 10px;
    margin-bottom: 22px;
}

.status-heading h3 {
    font-family: 'Outfit', sans-serif;
    font-size: 15px;
}

.live-tag {
    color: #70dc91;
    background: rgba(65,190,104,0.12);
    border: 1px solid rgba(65,190,104,0.2);
    padding: 6px 10px;
    border-radius: 20px;
    font-size: 10px;
    font-weight: 800;
}

/* TIMELINE */
.timeline {
    display: flex;
    align-items: center;
}

.timeline-step {
    display: flex;
    flex-direction: column;
    align-items: center;
    min-width: 48px;
    gap: 9px;
}

.step-icon {
    width: 39px;
    height: 39px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #30271f;
    border: 1px solid rgba(255,189,89,0.2);
    color: var(--gold);
    font-size: 16px;
}

.timeline-step.current .step-icon {
    background: linear-gradient(135deg,#ff7b1c,#ffae42);
    color: #17120d;
    border: none;
    box-shadow: 0 0 0 5px rgba(255,123,28,0.13);
}

.step-text {
    font-size: 10px;
    color: #9d948b;
    white-space: nowrap;
}

.timeline-step.current .step-text {
    color: var(--gold);
    font-weight: 800;
}

.timeline-line {
    flex: 1;
    height: 3px;
    background: rgba(255,189,89,0.2);
    margin: 0 4px 25px;
    border-radius: 5px;
}

/* RIGHT ILLUSTRATION */
.right-section {
    position: relative;
    padding: 35px;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
    background:
        radial-gradient(circle at center,rgba(255,123,28,0.18),transparent 60%),
        linear-gradient(145deg,#302016,#211711);
    border-left: 1px solid var(--border);
}

.right-section::before,
.right-section::after {
    content: "";
    position: absolute;
    border-radius: 50%;
}

.right-section::before {
    width: 350px;
    height: 350px;
    border: 1px solid rgba(255,189,89,0.16);
}

.right-section::after {
    width: 260px;
    height: 260px;
    border: 1px dashed rgba(255,189,89,0.2);
}

.food-scene {
    width: 100%;
    max-width: 340px;
    height: 360px;
    position: relative;
    z-index: 1;
    display: flex;
    align-items: center;
    justify-content: center;
}

.food-circle {
    width: 215px;
    height: 215px;
    border-radius: 50%;
    background: linear-gradient(145deg,#ffbd59,#e87520);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 105px;
    box-shadow: 0 22px 55px rgba(255,123,28,0.2);
    animation: float 4s ease-in-out infinite;
}

.floating-food {
    position: absolute;
    width: 60px;
    height: 60px;
    background: #29221d;
    border: 1px solid var(--border);
    border-radius: 18px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 30px;
    box-shadow: 0 12px 30px rgba(0,0,0,0.25);
}

.food-a {
    top: 35px;
    left: 25px;
    animation: float 3.5s ease-in-out infinite;
}

.food-b {
    top: 55px;
    right: 15px;
    animation: float 4s ease-in-out infinite 0.5s;
}

.food-c {
    bottom: 35px;
    left: 20px;
    animation: float 4s ease-in-out infinite 1s;
}

.food-d {
    bottom: 30px;
    right: 20px;
    animation: float 3.8s ease-in-out infinite 0.7s;
}

.star {
    position: absolute;
    color: var(--gold);
    animation: twinkle 2s ease-in-out infinite;
}

.star1 {
    top: 65px;
    left: 100px;
    font-size: 24px;
}

.star2 {
    bottom: 80px;
    right: 85px;
    font-size: 18px;
    animation-delay: 1s;
}

.star3 {
    top: 120px;
    right: 75px;
    animation-delay: 0.5s;
}

/* BOTTOM */
.bottom-section {
    grid-column: 1 / -1;
    padding: 24px 38px;
    background: #191919;
    border-top: 1px solid var(--border);
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 20px;
}

.bottom-message {
    color: var(--muted);
    font-size: 13px;
    line-height: 1.7;
}

.bottom-message strong {
    display: block;
    color: #fff1df;
    font-family: 'Outfit', sans-serif;
    font-size: 15px;
    margin-bottom: 5px;
}

.action-buttons {
    display: flex;
    gap: 12px;
    flex-wrap: wrap;
}

.continue-btn {
    text-decoration: none;
    color: #21150c;
    background: linear-gradient(135deg,#ffbd59,#ff7b1c);
    padding: 14px 21px;
    border-radius: 12px;
    font-size: 13px;
    font-weight: 800;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 12px;
    transition: 0.3s ease;
}

.continue-btn.secondary {
    background: #292929;
    color: var(--gold);
    border: 1px solid var(--border);
}

.continue-btn:hover {
    transform: translateY(-3px);
    filter: brightness(1.1);
}

.arrow {
    transition: transform 0.3s ease;
}

.continue-btn:hover .arrow {
    transform: translateX(5px);
}

/* ANIMATIONS */
@keyframes cardAppear {
    from {
        opacity: 0;
        transform: translateY(25px);
    }
    to {
        opacity: 1;
        transform: translateY(0);
    }
}

@keyframes float {
    0%,100% { transform: translateY(0); }
    50% { transform: translateY(-12px); }
}

@keyframes pulse {
    0%,100% { opacity: 1; transform: scale(1); }
    50% { opacity: 0.45; transform: scale(0.8); }
}

@keyframes twinkle {
    0%,100% { opacity: 0.4; transform: scale(0.8); }
    50% { opacity: 1; transform: scale(1.2); }
}

/* RESPONSIVE */
@media(max-width:760px) {
    .navbar {
        padding: 14px 5%;
        flex-wrap: wrap;
    }

    .nav-right {
        gap: 10px;
    }

    .success-card {
        grid-template-columns: 1fr;
        max-width: 540px;
    }

    .left-section {
        padding: 35px 27px 25px;
    }

    h1 {
        font-size: 37px;
    }

    .right-section {
        min-height: 300px;
        padding: 10px;
        border-left: none;
        border-top: 1px solid var(--border);
    }

    .food-scene {
        height: 280px;
    }

    .food-circle {
        width: 170px;
        height: 170px;
        font-size: 85px;
    }

    .bottom-section {
        flex-direction: column;
        align-items: stretch;
        padding: 25px 27px;
    }

    .action-buttons {
        width: 100%;
    }

    .continue-btn {
        flex: 1;
    }
}

@media(max-width:400px) {
    h1 {
        font-size: 32px;
    }

    .left-section {
        padding: 30px 20px 22px;
    }

    .delivery-status {
        padding: 15px;
    }

    .step-text {
        font-size: 9px;
    }

    .step-icon {
        width: 34px;
        height: 34px;
    }

    .detail-row {
        font-size: 12px;
    }
}
</style>
</head>

<body>

<div class="background-glow"></div>
<div class="background-glow2"></div>

<header class="navbar">

    <a href="<%= request.getContextPath() %>/CallRestaurantServlet"
       class="logo">
        Crave<span>Bite.</span>
    </a>

    <div class="nav-right">
        <a href="<%= request.getContextPath() %>/OrderHistoryServlet">
            View Order History
        </a>
        <div class="nav-label">Good Mood, Good Food</div>
    </div>

</header>

<main class="main">

    <div class="success-card">

        <!-- LEFT SECTION -->
        <section class="left-section">

            <div class="success-label">
                <span class="label-dot"></span>
                ORDER CONFIRMED
            </div>

            <h1>
                Good mood.<br>
                <span>Good food!</span>
            </h1>

            <p class="description">
                Your order is successfully placed!
                Our kitchen is getting ready to make
                something delicious just for you.
            </p>

            <!-- ORDER DETAILS -->
            <div class="order-details">

                <h3>Your Order Details</h3>

                <div class="detail-row">
                    <span class="detail-label">Order ID</span>
                    <span class="detail-value">
                        <%= orderId != null ? orderId : "Not available" %>
                    </span>
                </div>

                <div class="detail-row">
                    <span class="detail-label">Payment Method</span>
                    <span class="detail-value">
                        <%= displayPayment != null ? displayPayment : "Not available" %>
                    </span>
                </div>

                <div class="detail-row">
                    <span class="detail-label">Order Status</span>
                    <span class="detail-value">Pending</span>
                </div>

            </div>

            <!-- DELIVERY STATUS -->
            <div class="delivery-status">

                <div class="status-heading">
                    <h3>Your order journey</h3>
                    <span class="live-tag">● CONFIRMED</span>
                </div>

                <div class="timeline">

                    <div class="timeline-step current">
                        <div class="step-icon">✓</div>
                        <span class="step-text">Confirmed</span>
                    </div>

                    <div class="timeline-line"></div>

                    <div class="timeline-step">
                        <div class="step-icon">🍳</div>
                        <span class="step-text">Preparing</span>
                    </div>

                    <div class="timeline-line"></div>

                    <div class="timeline-step">
                        <div class="step-icon">🛵</div>
                        <span class="step-text">On the way</span>
                    </div>

                </div>

            </div>

        </section>

        <!-- RIGHT ILLUSTRATION -->
        <section class="right-section">

            <div class="food-scene">

                <div class="food-circle">🍕</div>

                <div class="floating-food food-a">🍔</div>
                <div class="floating-food food-b">🍟</div>
                <div class="floating-food food-c">🥤</div>
                <div class="floating-food food-d">🍩</div>

                <div class="star star1">✦</div>
                <div class="star star2">✧</div>
                <div class="star star3">✦</div>

            </div>

        </section>

        <!-- BOTTOM ACTIONS -->
        <section class="bottom-section">

            <div class="bottom-message">
                <strong>
                    Cravings never end, and neither does CraveBite!
                </strong>
                Good Mood, Good Food — ready to discover your next favourite?
            </div>

            <div class="action-buttons">

                <a href="<%= request.getContextPath() %>/orderHistory"
                   class="continue-btn secondary">
                    Order History
                </a>

                <a href="<%= request.getContextPath() %>/CallRestaurantServlet"
                   class="continue-btn">
                    Continue Shopping
                    <span class="arrow">→</span>
                </a>

            </div>

        </section>

    </div>

</main>

</body>
</html>
