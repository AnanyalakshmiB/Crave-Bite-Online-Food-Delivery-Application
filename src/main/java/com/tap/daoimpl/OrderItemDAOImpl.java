package com.tap.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.OrderItemDAO;
import com.tap.model.OrderItem;
import com.tap.utility.DBConnection;

public class OrderItemDAOImpl implements OrderItemDAO {

    @Override
    public void addOrderItem(OrderItem orderItem) {

        String INSERT_query = "INSERT INTO orderitem "
                + "(OrderId, Quantity, ItemTotal, MenuId) "
                + "VALUES (?, ?, ?, ?)";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(INSERT_query);

            ps.setInt(1, orderItem.getOrderID());
            ps.setInt(2, orderItem.getQuantity());
            ps.setDouble(3, orderItem.getItemTotal());
            ps.setInt(4, orderItem.getMenuID());

            ps.executeUpdate();

            System.out.println("Order item added successfully");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public OrderItem getOrderItem(int id) {

        OrderItem orderItem = null;

        String SELECT_query =
                "SELECT * FROM orderitem WHERE OrderItemId = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(SELECT_query);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                orderItem = getResultSetOrderItem(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return orderItem;
    }

    public static OrderItem getResultSetOrderItem(ResultSet rs)
            throws SQLException {

        int orderItemID = rs.getInt("OrderItemId");
        int orderID = rs.getInt("OrderId");
        int quantity = rs.getInt("Quantity");
        double itemTotal = rs.getDouble("ItemTotal");
        int menuID = rs.getInt("MenuId");

        return new OrderItem(
                orderItemID, orderID, quantity, itemTotal, menuID);
    }

    @Override
    public void updateOrderItem(OrderItem orderItem) {

        String UPDATE_query = "UPDATE orderitem SET "
                + "OrderId = ?, Quantity = ?, ItemTotal = ?, "
                + "MenuId = ? WHERE OrderItemId = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(UPDATE_query);

            ps.setInt(1, orderItem.getOrderID());
            ps.setInt(2, orderItem.getQuantity());
            ps.setDouble(3, orderItem.getItemTotal());
            ps.setInt(4, orderItem.getMenuID());
            ps.setInt(5, orderItem.getOrderItemID());

            ps.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteOrderItem(int id) {

        String DELETE_query =
                "DELETE FROM orderitem WHERE OrderItemId = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(DELETE_query);
            ps.setInt(1, id);
            ps.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<OrderItem> getAllOrderItems() {

        List<OrderItem> orderItems = new ArrayList<>();

        String SELECT_query = "SELECT * FROM orderitem";

        Connection con = DBConnection.getConnection();

        try {
            Statement s = con.createStatement();
            ResultSet rs = s.executeQuery(SELECT_query);

            while (rs.next()) {
                orderItems.add(getResultSetOrderItem(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return orderItems;
    }

    @Override
    public List<OrderItem> getOrderItemsByOrder(int orderID) {

        List<OrderItem> orderItems = new ArrayList<>();

        String SELECT_query =
                "SELECT * FROM orderitem WHERE OrderId = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(SELECT_query);
            ps.setInt(1, orderID);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                orderItems.add(getResultSetOrderItem(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return orderItems;
    }
}