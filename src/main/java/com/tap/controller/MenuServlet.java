package com.tap.controller;

import java.io.IOException;
import java.util.List;

import com.tap.daoimpl.MenuDAOImpl;
import com.tap.daoimpl.RestaurantsDAOImpl;
import com.tap.model.Menu;
import com.tap.model.Restaurants;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// UPDATED VERSION: Added restaurant metadata lookup and safe parameter validation
@WebServlet("/menuServlet")
public class MenuServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        String restaurantIdParam = req.getParameter("restaurantId");
        if (restaurantIdParam == null || restaurantIdParam.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/CallRestaurantServlet");
            return;
        }

        int restaurantId;
        try {
            restaurantId = Integer.parseInt(restaurantIdParam.trim());
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/CallRestaurantServlet");
            return;
        }

        MenuDAOImpl menuDAOImpl = new MenuDAOImpl();
        List<Menu> getMenu = menuDAOImpl.getMenuByRestaurant(restaurantId);

        // ADDED VERSION: Pass restaurant details so menu.jsp shows the restaurant header card
        RestaurantsDAOImpl restaurantDAOImpl = new RestaurantsDAOImpl();
        Restaurants restaurant = restaurantDAOImpl.getRestaurant(restaurantId);

        req.setAttribute("getMenu", getMenu);
        req.setAttribute("restaurant", restaurant);

        RequestDispatcher rd = req.getRequestDispatcher("/jsp/menu.jsp");
        rd.forward(req, resp);
    }
}
