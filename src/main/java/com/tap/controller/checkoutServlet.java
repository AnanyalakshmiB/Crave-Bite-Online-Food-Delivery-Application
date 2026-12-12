package com.tap.controller;

import java.io.IOException;

import com.tap.daoimpl.OrderDAOImpl;
import com.tap.daoimpl.OrderItemDAOImpl;
import com.tap.model.Cart;
import com.tap.model.CartItem;
import com.tap.model.OrderItem;
import com.tap.model.Orders;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// UPDATED VERSION: Fixed redirect paths to jsp/login.jsp and jsp/checkout.jsp with null session guards
@WebServlet("/checkout")
public class checkoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();

        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp?info=checkout");
            return;
        }

        // Get payment method selected by the user in checkout.jsp
        String paymentMethod = req.getParameter("paymentMethod");

        if (paymentMethod == null || paymentMethod.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/checkout.jsp?error=payment");
            return;
        }

        Integer restaurantIdObj = (Integer) session.getAttribute("restaurantId");
        Cart cart = (Cart) session.getAttribute("cart");

        if (restaurantIdObj == null || cart == null || cart.getItems().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/cart.jsp");
            return;
        }

        int UserId = user.getId();
        int restaurantId = restaurantIdObj;

        double totalAmount = 0;

        for (CartItem cartItem : cart.getItems().values()) {

            totalAmount = totalAmount + cartItem.getItemTotal();

        }

        // Create order with selected payment method
        Orders orders = new Orders(
                UserId,
                totalAmount,
                "pending",
                paymentMethod,
                restaurantId
        );

        OrderDAOImpl orderDAOImpl = new OrderDAOImpl();

        int orderID = orderDAOImpl.addOrder(orders);

        // Store order details in session for confirmation page
        session.setAttribute("paymentMethod", paymentMethod);
        session.setAttribute("orderID", orderID);

        // Insert order items
        for (CartItem cartItem : cart.getItems().values()) {

            int menuID = cartItem.getMenuId();

            int quantity = cartItem.getQuantity();

            double itemTotal = cartItem.getItemTotal();

            OrderItem orderItem = new OrderItem(
                    orderID,
                    quantity,
                    itemTotal,
                    menuID
            );

            OrderItemDAOImpl orderItemDAOImpl = new OrderItemDAOImpl();

            orderItemDAOImpl.addOrderItem(orderItem);
        }

        // Clear cart after placing order
        session.removeAttribute("cart");

        session.removeAttribute("restaurantId");

        resp.sendRedirect(req.getContextPath() + "/jsp/lastpage.jsp");
    }
}
