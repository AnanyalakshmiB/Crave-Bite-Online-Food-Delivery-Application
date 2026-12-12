
package com.tap.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.OrderDAO;
import com.tap.model.Orders;
import com.tap.utility.DBConnection;

public class OrderDAOImpl implements OrderDAO {

	@Override
	public int addOrder(Orders order) {
		int OrderID=0;

		String INSERT_query = "INSERT INTO orders"
				+ "(UserID, OrderDate, TotalAmount, Status, "
				+ "PaymentMethod, RestaurantID) "
				+ "VALUES (?, ?, ?, ?, ?, ?)";

		Connection con = DBConnection.getConnection();

		try {
			PreparedStatement ps = con.prepareStatement(INSERT_query,Statement.RETURN_GENERATED_KEYS);

			ps.setInt(1, order.getUserID());
			ps.setTimestamp(2,new Timestamp(System.currentTimeMillis()));
			ps.setDouble(3, order.getTotalAmount());
			ps.setString(4, order.getStatus());
			ps.setString(5, order.getPaymentMethod());
			ps.setInt(6, order.getRestaurantID());

			ps.executeUpdate();

			ResultSet res=ps.getGeneratedKeys();
			if(res.next()) {
				OrderID=res.getInt(1);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}
		return OrderID;
	}

	@Override
	public Orders getOrder(int id) {

		Orders order = null;

		String SELECT_query =
				"SELECT * FROM orders WHERE OrderID = ?";

		Connection con = DBConnection.getConnection();

		try {
			PreparedStatement ps = con.prepareStatement(SELECT_query);

			ps.setInt(1, id);

			ResultSet rs = ps.executeQuery();

			if (rs.next()) {
				order = getResultSetOrder(rs);
			} else {
				System.out.println("Order not found");
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return order;
	}

	public static Orders getResultSetOrder(ResultSet rs)
			throws SQLException {

		int orderID = rs.getInt("OrderID");
		int userID = rs.getInt("UserID");
		Timestamp orderDate = rs.getTimestamp("OrderDate");
		double totalAmount = rs.getDouble("TotalAmount");
		String status = rs.getString("Status");
		String paymentMethod = rs.getString("PaymentMethod");
		int restaurantID = rs.getInt("RestaurantID");

		Orders order = new Orders(orderID, userID, orderDate,
				totalAmount, status, paymentMethod, restaurantID);

		return order;
	}

	@Override
	public void updateOrder(Orders order) {

		String UPDATE_query = "UPDATE orders SET "
				+ "UserID = ?, TotalAmount = ?, Status = ?, "
				+ "PaymentMethod = ?, RestaurantID = ? "
				+ "WHERE OrderID = ?";

		Connection con = DBConnection.getConnection();

		try {
			PreparedStatement ps = con.prepareStatement(UPDATE_query);

			ps.setInt(1, order.getUserID());
			ps.setDouble(2, order.getTotalAmount());
			ps.setString(3, order.getStatus());
			ps.setString(4, order.getPaymentMethod());
			ps.setInt(5, order.getRestaurantID());
			ps.setInt(6, order.getOrderID());

			int rows = ps.executeUpdate();

			if (rows > 0) {
				System.out.println("Order updated successfully");
			} else {
				System.out.println("Order not found");
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void deleteOrder(int id) {

		String DELETE_query =
				"DELETE FROM orders WHERE OrderID = ?";

		Connection con = DBConnection.getConnection();

		try {
			PreparedStatement ps = con.prepareStatement(DELETE_query);

			ps.setInt(1, id);

			int rows = ps.executeUpdate();

			if (rows > 0) {
				System.out.println("Order deleted successfully");
			} else {
				System.out.println("Order not found");
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public List<Orders> getAllOrders() {

		List<Orders> orders = new ArrayList<>();

		String SELECT_query = "SELECT * FROM orders";

		Connection con = DBConnection.getConnection();

		try {
			Statement s = con.createStatement();

			ResultSet rs = s.executeQuery(SELECT_query);

			while (rs.next()) {

				Orders order = getResultSetOrder(rs);

				orders.add(order);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return orders;
	}

	@Override
	public List<Orders> getOrdersByUser(int userID) {

		List<Orders> orders = new ArrayList<>();

		String SELECT_query =
		        "SELECT * FROM orders WHERE UserId = ? ORDER BY OrderDate DESC";

		Connection con = DBConnection.getConnection();

		try {
			PreparedStatement ps = con.prepareStatement(SELECT_query);

			ps.setInt(1, userID);

			ResultSet rs = ps.executeQuery();

			while (rs.next()) {

				Orders order = getResultSetOrder(rs);

				orders.add(order);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return orders;
	}
}
