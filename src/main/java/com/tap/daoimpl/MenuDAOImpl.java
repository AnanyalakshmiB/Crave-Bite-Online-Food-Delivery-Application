
package com.tap.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.MenuDAO;
import com.tap.model.Menu;
import com.tap.utility.DBConnection;

public class MenuDAOImpl implements MenuDAO {

    @Override
    public void addMenu(Menu menu) {

        String INSERT_query = "INSERT INTO Menu "
                + "(RestaurantID, ItemName, Description, Price, "
                + "IsAvailable, ImagePath) VALUES (?, ?, ?, ?, ?, ?)";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(INSERT_query);

            ps.setInt(1, menu.getRestaurantID());
            ps.setString(2, menu.getItemName());
            ps.setString(3, menu.getDescription());
            ps.setDouble(4, menu.getPrice());
            ps.setBoolean(5, menu.isAvailable());
            ps.setString(6, menu.getImagePath());

            ps.executeUpdate();

            System.out.println("Menu added successfully");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public Menu getMenu(int id) {

        Menu menu = null;

        String SELECT_query = "SELECT * FROM Menu WHERE MenuID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(SELECT_query);

            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                menu = getResultSetMenu(rs);
            } else {
                System.out.println("Menu not found");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menu;
    }

    public static Menu getResultSetMenu(ResultSet rs)
            throws SQLException {

        int menuID = rs.getInt("MenuID");
        int restaurantID = rs.getInt("RestaurantID");
        String itemName = rs.getString("ItemName");
        String description = rs.getString("Description");
        double price = rs.getDouble("Price");
        boolean isAvailable = rs.getBoolean("IsAvailable");
        String imagePath = rs.getString("ImagePath");

        Menu menu = new Menu(menuID, restaurantID, itemName,
                description, price, isAvailable, imagePath);

        return menu;
    }

    @Override
    public void updateMenu(Menu menu) {

        String UPDATE_query = "UPDATE Menu SET RestaurantID = ?, "
                + "ItemName = ?, Description = ?, Price = ?, "
                + "IsAvailable = ?, ImagePath = ? WHERE MenuID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(UPDATE_query);

            ps.setInt(1, menu.getRestaurantID());
            ps.setString(2, menu.getItemName());
            ps.setString(3, menu.getDescription());
            ps.setDouble(4, menu.getPrice());
            ps.setBoolean(5, menu.isAvailable());
            ps.setString(6, menu.getImagePath());
            ps.setInt(7, menu.getMenuID());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                System.out.println("Menu updated successfully");
            } else {
                System.out.println("Menu not found");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteMenu(int id) {

        String DELETE_query = "DELETE FROM Menu WHERE MenuID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(DELETE_query);

            ps.setInt(1, id);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                System.out.println("Menu deleted successfully");
            } else {
                System.out.println("Menu not found");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Menu> getAllMenu() {

        List<Menu> menus = new ArrayList<>();

        String SELECT_query = "SELECT * FROM Menu";

        Connection con = DBConnection.getConnection();

        try {
            Statement s = con.createStatement();

            ResultSet rs = s.executeQuery(SELECT_query);

            while (rs.next()) {

                Menu menu = getResultSetMenu(rs);

                menus.add(menu);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menus;
    }

    @Override
    public List<Menu> getMenuByRestaurant(int restaurantID) {

        List<Menu> menus = new ArrayList<>();

        String SELECT_query =
                "SELECT * FROM Menu WHERE RestaurantID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(SELECT_query);

            ps.setInt(1, restaurantID);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Menu menu = getResultSetMenu(rs);

                menus.add(menu);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menus;
    }
}
