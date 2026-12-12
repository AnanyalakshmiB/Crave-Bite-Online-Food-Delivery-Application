
package com.tap.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.tap.dao.RestaurantsDAO;
import com.tap.dao.MenuDAO;
import com.tap.daoimpl.RestaurantsDAOImpl;
import com.tap.daoimpl.MenuDAOImpl;
import com.tap.model.Restaurants;
import com.tap.model.Menu;
import com.tap.model.User;
import com.tap.utility.DBConnection;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {

    private RestaurantsDAO restaurantDAO;
    private MenuDAO menuDAO;

    @Override
    public void init() {
        restaurantDAO = new RestaurantsDAOImpl();
        menuDAO = new MenuDAOImpl();
    }

    private boolean checkAdmin(HttpServletRequest request,
                               HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return false;
        }

        User user = (User) session.getAttribute("user");

        if (user == null || user.getRole() == null
                || !"admin".equalsIgnoreCase(user.getRole())) {

            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return false;
        }

        return true;
    }

    private void loadDashboard(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("allRestaurants",
                restaurantDAO.getAllRestaurant());

        request.getRequestDispatcher("/jsp/adminDashboard.jsp")
               .forward(request, response);
    }

    private void loadRestaurantDetails(HttpServletRequest request,
                                       int restaurantID)
            throws Exception {

        Restaurants restaurant =
                restaurantDAO.getRestaurant(restaurantID);

        if (restaurant == null) {
            throw new Exception("Restaurant not found.");
        }

        request.setAttribute("restaurant", restaurant);

        request.setAttribute("restaurantMenus",
                menuDAO.getMenuByRestaurant(restaurantID));

        String from = request.getParameter("from");
        String to = request.getParameter("to");

        LocalDate today = LocalDate.now();

        if (from == null || from.trim().isEmpty()) {
            from = today.minusDays(6).toString();
        }

        if (to == null || to.trim().isEmpty()) {
            to = today.toString();
        }

        LocalDate fromDate = LocalDate.parse(from);
        LocalDate toDate = LocalDate.parse(to);

        if (fromDate.isAfter(toDate)) {
            throw new IllegalArgumentException(
                    "From date cannot be after To date.");
        }

        request.setAttribute("fromDate", from);
        request.setAttribute("toDate", to);

        request.setAttribute("analyticsSummary",
                getAnalyticsSummary(restaurantID, from, to));

        request.setAttribute("dailyRevenue",
                getDailyRevenue(restaurantID, from, to));

        request.setAttribute("topItems",
                getTopItems(restaurantID, from, to));

        request.setAttribute("orderStatuses",
                getOrderStatuses(restaurantID, from, to));
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!checkAdmin(request, response)) {
            return;
        }

        String action = request.getParameter("action");

        try {

            if (action == null || action.equals("dashboard")) {

                request.setAttribute("pageMode", "dashboard");

            } else if (action.equals("addRestaurant")) {

                request.setAttribute("pageMode", "add");

            } else if (action.equals("editRestaurant")) {

                int id = Integer.parseInt(request.getParameter("id"));

                Restaurants restaurant = restaurantDAO.getRestaurant(id);

                if (restaurant == null) {
                    throw new Exception("Restaurant not found.");
                }

                request.setAttribute("restaurant", restaurant);
                request.setAttribute("pageMode", "edit");

            } else if (action.equals("viewRestaurant")
                    || action.equals("editMenu")) {

                int restaurantID;

                if (action.equals("editMenu")) {
                    restaurantID = Integer.parseInt(
                            request.getParameter("restaurantId"));
                } else {
                    restaurantID = Integer.parseInt(
                            request.getParameter("id"));
                }

                loadRestaurantDetails(request, restaurantID);

                if (action.equals("editMenu")) {

                    int menuID = Integer.parseInt(
                            request.getParameter("menuId"));

                    Menu selectedMenu = menuDAO.getMenu(menuID);

                    if (selectedMenu == null
                            || selectedMenu.getRestaurantID() != restaurantID) {
                        throw new Exception("Menu item not found.");
                    }

                    request.setAttribute("selectedMenu", selectedMenu);
                }

                request.setAttribute("pageMode", "view");

            } else {

                request.setAttribute("pageMode", "dashboard");
            }

            loadDashboard(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            request.getSession().setAttribute(
                    "adminError", e.getMessage());

            response.sendRedirect(request.getContextPath() + "/AdminServlet");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!checkAdmin(request, response)) {
            return;
        }

        String action = request.getParameter("action");
        String restaurantID = request.getParameter("restaurantID");

        try {

            // ADD RESTAURANT

            if ("addRestaurant".equals(action)) {

                Restaurants restaurant = new Restaurants();

                restaurant.setName(request.getParameter("name"));
                restaurant.setCuisineType(
                        request.getParameter("cuisineType"));
                restaurant.setDeliveryTime(
                        request.getParameter("deliveryTime"));
                restaurant.setAddress(request.getParameter("address"));
                restaurant.setRating(
                        Double.parseDouble(request.getParameter("rating")));
                restaurant.setImagePath(request.getParameter("imagePath"));
                restaurant.setActive(true);

                restaurantDAO.addRestaurant(restaurant);

                request.getSession().setAttribute(
                        "adminMessage", "Restaurant added successfully.");

            }

            // UPDATE RESTAURANT

            else if ("updateRestaurant".equals(action)) {

                int id = Integer.parseInt(restaurantID);

                Restaurants restaurant = restaurantDAO.getRestaurant(id);

                if (restaurant == null) {
                    throw new Exception("Restaurant not found.");
                }

                restaurant.setName(request.getParameter("name"));
                restaurant.setCuisineType(
                        request.getParameter("cuisineType"));
                restaurant.setDeliveryTime(
                        request.getParameter("deliveryTime"));
                restaurant.setAddress(request.getParameter("address"));
                restaurant.setRating(
                        Double.parseDouble(request.getParameter("rating")));
                restaurant.setImagePath(request.getParameter("imagePath"));

                restaurantDAO.updateRestaurant(restaurant);

                request.getSession().setAttribute(
                        "adminMessage", "Restaurant updated successfully.");

            }

            // DEACTIVATE RESTAURANT

            else if ("deactivateRestaurant".equals(action)) {

                int id = Integer.parseInt(restaurantID);

                Restaurants restaurant = restaurantDAO.getRestaurant(id);

                if (restaurant != null) {
                    restaurant.setActive(false);
                    restaurantDAO.updateRestaurant(restaurant);
                }

                request.getSession().setAttribute(
                        "adminMessage", "Restaurant deactivated successfully.");
            }

            // ACTIVATE RESTAURANT

            else if ("activateRestaurant".equals(action)) {

                int id = Integer.parseInt(restaurantID);

                Restaurants restaurant = restaurantDAO.getRestaurant(id);

                if (restaurant != null) {
                    restaurant.setActive(true);
                    restaurantDAO.updateRestaurant(restaurant);
                }

                request.getSession().setAttribute(
                        "adminMessage", "Restaurant activated successfully.");
            }

            // ADD MENU ITEM

            else if ("addMenu".equals(action)) {

                int id = Integer.parseInt(restaurantID);

                Menu menu = new Menu();

                menu.setRestaurantID(id);
                menu.setItemName(request.getParameter("itemName"));
                menu.setDescription(request.getParameter("description"));
                menu.setPrice(
                        Double.parseDouble(request.getParameter("price")));
                menu.setImagePath(request.getParameter("imagePath"));
                menu.setAvailable(true);

                menuDAO.addMenu(menu);

                request.getSession().setAttribute(
                        "adminMessage", "Menu item added successfully.");
            }

            // UPDATE MENU ITEM

            else if ("updateMenu".equals(action)) {

                int id = Integer.parseInt(restaurantID);
                int menuID = Integer.parseInt(
                        request.getParameter("menuID"));

                Menu menu = menuDAO.getMenu(menuID);

                if (menu == null || menu.getRestaurantID() != id) {
                    throw new Exception("Menu item not found.");
                }

                menu.setItemName(request.getParameter("itemName"));
                menu.setDescription(request.getParameter("description"));
                menu.setPrice(
                        Double.parseDouble(request.getParameter("price")));
                menu.setImagePath(request.getParameter("imagePath"));

                menuDAO.updateMenu(menu);

                request.getSession().setAttribute(
                        "adminMessage", "Menu item updated successfully.");
            }

            // DEACTIVATE MENU ITEM

            else if ("deactivateMenu".equals(action)) {

                int id = Integer.parseInt(restaurantID);
                int menuID = Integer.parseInt(
                        request.getParameter("menuID"));

                Menu menu = menuDAO.getMenu(menuID);

                if (menu == null || menu.getRestaurantID() != id) {
                    throw new Exception("Menu item not found.");
                }

                menu.setAvailable(false);
                menuDAO.updateMenu(menu);

                request.getSession().setAttribute(
                        "adminMessage", "Menu item deactivated successfully.");
            }

            // ACTIVATE MENU ITEM

            else if ("activateMenu".equals(action)) {

                int id = Integer.parseInt(restaurantID);
                int menuID = Integer.parseInt(
                        request.getParameter("menuID"));

                Menu menu = menuDAO.getMenu(menuID);

                if (menu == null || menu.getRestaurantID() != id) {
                    throw new Exception("Menu item not found.");
                }

                menu.setAvailable(true);
                menuDAO.updateMenu(menu);

                request.getSession().setAttribute(
                        "adminMessage", "Menu item activated successfully.");
            }

            if (restaurantID != null && !restaurantID.trim().isEmpty()) {

                response.sendRedirect(request.getContextPath()
                        + "/AdminServlet?action=viewRestaurant&id="
                        + restaurantID);

            } else {

                response.sendRedirect(request.getContextPath()
                        + "/AdminServlet");
            }

        } catch (Exception e) {

            e.printStackTrace();

            request.getSession().setAttribute(
                    "adminError", "Operation failed: " + e.getMessage());

            if (restaurantID != null && !restaurantID.trim().isEmpty()) {

                response.sendRedirect(request.getContextPath()
                        + "/AdminServlet?action=viewRestaurant&id="
                        + restaurantID);

            } else {

                response.sendRedirect(request.getContextPath()
                        + "/AdminServlet");
            }
        }
    }

    // -----------------------------------------
    // ANALYTICS: SUMMARY
    // -----------------------------------------

    private Map<String, Object> getAnalyticsSummary(
            int restaurantID, String from, String to) {

        Map<String, Object> data = new LinkedHashMap<>();

        String sql =
            "SELECT COUNT(*) AS totalOrders, " +
            "COALESCE(SUM(CASE WHEN Status <> 'cancelled' " +
            "THEN TotalAmount ELSE 0 END),0) AS revenue, " +
            "COALESCE(AVG(CASE WHEN Status <> 'cancelled' " +
            "THEN TotalAmount END),0) AS averageOrder " +
            "FROM orders WHERE RestaurantId=? " +
            "AND DATE(OrderDate) BETWEEN ? AND ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, restaurantID);
            ps.setString(2, from);
            ps.setString(3, to);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    data.put("totalOrders", rs.getInt("totalOrders"));
                    data.put("revenue", rs.getDouble("revenue"));
                    data.put("averageOrder", rs.getDouble("averageOrder"));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return data;
    }

    // -----------------------------------------
    // ANALYTICS: DAILY REVENUE
    // -----------------------------------------

    private List<Map<String, Object>> getDailyRevenue(
            int restaurantID, String from, String to) {

        List<Map<String, Object>> list = new ArrayList<>();

        String sql =
            "SELECT DATE(OrderDate) AS orderDay, " +
            "COUNT(*) AS orderCount, " +
            "COALESCE(SUM(TotalAmount),0) AS revenue " +
            "FROM orders WHERE RestaurantId=? " +
            "AND DATE(OrderDate) BETWEEN ? AND ? " +
            "AND Status <> 'cancelled' " +
            "GROUP BY DATE(OrderDate) ORDER BY orderDay";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, restaurantID);
            ps.setString(2, from);
            ps.setString(3, to);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> row = new LinkedHashMap<>();

                    row.put("day", rs.getString("orderDay"));
                    row.put("orders", rs.getInt("orderCount"));
                    row.put("revenue", rs.getDouble("revenue"));

                    list.add(row);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    // -----------------------------------------
    // ANALYTICS: TOP SELLING ITEMS
    // -----------------------------------------

    private List<Map<String, Object>> getTopItems(
            int restaurantID, String from, String to) {

        List<Map<String, Object>> list = new ArrayList<>();

        String sql =
            "SELECT m.ItemName, " +
            "SUM(oi.Quantity) AS quantitySold, " +
            "SUM(oi.ItemTotal) AS sales " +
            "FROM orderitem oi " +
            "JOIN orders o ON oi.OrderId=o.OrderID " +
            "JOIN Menu m ON oi.MenuId=m.MenuID " +
            "WHERE o.RestaurantId=? " +
            "AND DATE(o.OrderDate) BETWEEN ? AND ? " +
            "AND o.Status <> 'cancelled' " +
            "GROUP BY m.MenuID,m.ItemName " +
            "ORDER BY quantitySold DESC LIMIT 5";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, restaurantID);
            ps.setString(2, from);
            ps.setString(3, to);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> row = new LinkedHashMap<>();

                    row.put("itemName", rs.getString("ItemName"));
                    row.put("quantity", rs.getInt("quantitySold"));
                    row.put("sales", rs.getDouble("sales"));

                    list.add(row);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    // -----------------------------------------
    // ANALYTICS: ORDER STATUS
    // -----------------------------------------

    private List<Map<String, Object>> getOrderStatuses(
            int restaurantID, String from, String to) {

        List<Map<String, Object>> list = new ArrayList<>();

        String sql =
            "SELECT Status, COUNT(*) AS statusCount " +
            "FROM orders WHERE RestaurantId=? " +
            "AND DATE(OrderDate) BETWEEN ? AND ? " +
            "GROUP BY Status ORDER BY statusCount DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, restaurantID);
            ps.setString(2, from);
            ps.setString(3, to);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> row = new LinkedHashMap<>();

                    row.put("status", rs.getString("Status"));
                    row.put("count", rs.getInt("statusCount"));

                    list.add(row);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }
}
