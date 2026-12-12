package com.tap.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.tap.daoimpl.OrderDAOImpl;
import com.tap.daoimpl.OrderItemDAOImpl;
import com.tap.daoimpl.MenuDAOImpl;
import com.tap.model.User;
import com.tap.model.Orders;
import com.tap.model.OrderItem;
import com.tap.model.Menu;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/orderHistory")
public class OrderHistoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            // UPDATED VERSION: Redirect unauthenticated user to jsp/login.jsp
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        int userID = user.getId();

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        OrderItemDAOImpl orderItemDAO = new OrderItemDAOImpl();
        MenuDAOImpl menuDAO = new MenuDAOImpl();

        // Fetch only this logged-in user's orders
        List<Orders> orders = orderDAO.getOrdersByUser(userID);

        // Store order items separately for each order
        Map<Integer, List<OrderItem>> itemsByOrder = new HashMap<>();

        // Store menu details using MenuID
        Map<Integer, Menu> menuById = new HashMap<>();

        for (Orders order : orders) {

            List<OrderItem> orderItems =
                    orderItemDAO.getOrderItemsByOrder(order.getOrderID());

            itemsByOrder.put(order.getOrderID(), orderItems);

            for (OrderItem item : orderItems) {

                int menuID = item.getMenuID();

                if (!menuById.containsKey(menuID)) {

                    Menu menu = menuDAO.getMenu(menuID);

                    if (menu != null) {
                        menuById.put(menuID, menu);
                    }
                }
            }
        }

        req.setAttribute("orders", orders);
        req.setAttribute("itemsByOrder", itemsByOrder);
        req.setAttribute("menuById", menuById);

        req.getRequestDispatcher("/jsp/orderHistory.jsp")
                .forward(req, resp);
    }
}