
package com.tap.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.RestaurantsDAO;
import com.tap.model.Restaurants;
import com.tap.utility.DBConnection;

public class RestaurantsDAOImpl implements RestaurantsDAO {

    @Override
    public void addRestaurant(Restaurants restaurant) {

        String INSERT_query = "INSERT INTO Restaurant "
                + "(Name, CuisineType, DeliveryTime, Address, "
                + "Rating, IsActive, ImagePath) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(INSERT_query);

            ps.setString(1, restaurant.getName());
            ps.setString(2, restaurant.getCuisineType());
            ps.setString(3, restaurant.getDeliveryTime());
            ps.setString(4, restaurant.getAddress());
            ps.setDouble(5, restaurant.getRating());
            ps.setBoolean(6, restaurant.isActive());
            ps.setString(7, restaurant.getImagePath());

            ps.executeUpdate();

            System.out.println("Restaurant added successfully");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public Restaurants getRestaurant(int id) {

        Restaurants restaurant = null;

        String SELECT_query =
                "SELECT * FROM Restaurant WHERE RestaurantID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(SELECT_query);

            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                restaurant = getResultSetRestaurant(rs);

            } else {

                System.out.println("Restaurant not found");

            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return restaurant;
    }

    public static Restaurants getResultSetRestaurant(ResultSet rs)
            throws SQLException {

        int restaurantID = rs.getInt("RestaurantID");
        String name = rs.getString("Name");
        String cuisineType = rs.getString("CuisineType");
        String deliveryTime = rs.getString("DeliveryTime");
        String address = rs.getString("Address");
        double rating = rs.getDouble("Rating");
        boolean isActive = rs.getBoolean("IsActive");
        String imagePath = rs.getString("ImagePath");

        Restaurants restaurant = new Restaurants(
                restaurantID,
                name,
                cuisineType,
                deliveryTime,
                address,
                rating,
                isActive,
                imagePath
        );

        return restaurant;
    }

    @Override
    public void updateRestaurant(Restaurants restaurant) {

        String UPDATE_query = "UPDATE Restaurant SET "
                + "Name = ?, CuisineType = ?, DeliveryTime = ?, "
                + "Address = ?, Rating = ?, IsActive = ?, "
                + "ImagePath = ? WHERE RestaurantID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(UPDATE_query);

            ps.setString(1, restaurant.getName());
            ps.setString(2, restaurant.getCuisineType());
            ps.setString(3, restaurant.getDeliveryTime());
            ps.setString(4, restaurant.getAddress());
            ps.setDouble(5, restaurant.getRating());
            ps.setBoolean(6, restaurant.isActive());
            ps.setString(7, restaurant.getImagePath());
            ps.setInt(8, restaurant.getRestaurantID());

            int rows = ps.executeUpdate();

            if (rows > 0) {

                System.out.println("Restaurant updated successfully");

            } else {

                System.out.println("Restaurant not found");

            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteRestaurant(int id) {

        String DELETE_query =
                "DELETE FROM Restaurant WHERE RestaurantID = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(DELETE_query);

            ps.setInt(1, id);

            int rows = ps.executeUpdate();

            if (rows > 0) {

                System.out.println("Restaurant deleted successfully");

            } else {

                System.out.println("Restaurant not found");

            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Restaurants> getAllRestaurant() {

        List<Restaurants> restaurants = new ArrayList<>();

        String SELECT_query = "SELECT * FROM Restaurant";

        Connection con = DBConnection.getConnection();

        try {
            Statement s = con.createStatement();

            ResultSet rs = s.executeQuery(SELECT_query);

            while (rs.next()) {

                Restaurants restaurant =
                        getResultSetRestaurant(rs);

                restaurants.add(restaurant);

            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return restaurants;
    }
}
