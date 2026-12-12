package com.tap.controller;

import java.io.IOException;

import com.tap.daoimpl.MenuDAOImpl;
import com.tap.model.Cart;
import com.tap.model.CartItem;
import com.tap.model.Menu;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// UPDATED VERSION: Added doGet support and added-item confirmation metadata for UI button & banner feedback
@WebServlet("/CallCartServlet")
public class CartServlet extends HttpServlet {

    // ADDED VERSION: Allow direct GET access to /CallCartServlet without HTTP 405
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/jsp/cart.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();

        Cart cart = (Cart) session.getAttribute("cart");

        Integer oldRestaurantId =
                (Integer) session.getAttribute("restaurantId");

        String restaurantIdParam = req.getParameter("restaurantId");

        if (restaurantIdParam == null) {
            throw new ServletException("restaurantId is missing");
        }

        int restaurantId = Integer.parseInt(restaurantIdParam);

        if (cart == null || oldRestaurantId == null
                || oldRestaurantId.intValue() != restaurantId) {

            cart = new Cart();

            session.setAttribute("cart", cart);
            session.setAttribute("restaurantId", restaurantId);
        }

        String action = req.getParameter("action");

        if ("add".equals(action)) {
            addItemToTheCart(cart, req);
        }
        else if ("update".equals(action)) {
            updateItemCart(cart, req);
        }
        else if ("delete".equals(action)) {
            deleteCartItem(cart, req);
        }

        req.getRequestDispatcher("/jsp/cart.jsp").forward(req, resp);
    }

    private void addItemToTheCart(Cart cart, HttpServletRequest req) {

        HttpSession session = req.getSession();

        int menuId = Integer.parseInt(req.getParameter("menuId"));

        int quantity = Integer.parseInt(req.getParameter("quantity"));

        MenuDAOImpl menuDAOImpl = new MenuDAOImpl();

        Menu menu = menuDAOImpl.getMenu(menuId);

        if (menu == null) {
            return;
        }

        session.setAttribute("restaurantId", menu.getRestaurantID());

        CartItem cartItem = new CartItem(
                menuId,
                menu.getRestaurantID(),
                menu.getItemName(),
                menu.getPrice(),
                quantity,
                menu.getImagePath()
        );

        cart.addItem(cartItem);

        // ADDED VERSION: Track newly added item for Cart page confirmation & visual button state
        req.setAttribute("addedSuccess", Boolean.TRUE);
        req.setAttribute("lastAddedMenuId", menuId);
        req.setAttribute("lastAddedItemName", menu.getItemName());
    }

    private void updateItemCart(Cart cart, HttpServletRequest req) {

        int quantity = Integer.parseInt(req.getParameter("quantity"));

        int menuId = Integer.parseInt(req.getParameter("menuId"));

        cart.updateItem(menuId, quantity);
    }

    private void deleteCartItem(Cart cart, HttpServletRequest req) {

        int menuId = Integer.parseInt(req.getParameter("menuId"));

        cart.deleteItem(menuId, cart);
    }

}
