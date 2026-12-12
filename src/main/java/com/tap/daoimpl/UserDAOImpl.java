
package com.tap.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.UserDAO;
import com.tap.model.User;
import com.tap.utility.DBConnection;

public class UserDAOImpl implements UserDAO {

	@Override
	public int addUser(User user) {

	    String INSERT_query = "INSERT INTO user "
	            + "(name, email, password, phone, address, role, "
	            + "created_date, last_login_date) "
	            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

	    Connection con = DBConnection.getConnection();

	    try {

	        PreparedStatement pstmt = con.prepareStatement(INSERT_query);

	        pstmt.setString(1, user.getName());
	        pstmt.setString(2, user.getEmail());
	        pstmt.setString(3, user.getPassword());
	        pstmt.setString(4, user.getPhone());
	        pstmt.setString(5, user.getAddress());
	        pstmt.setString(6, user.getRole());

	        pstmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));
	        pstmt.setTimestamp(8, new Timestamp(System.currentTimeMillis()));

	        int rows = pstmt.executeUpdate();

	        System.out.println("User added successfully");

	        return rows;

	    } catch (SQLException e) {
	    	System.out.println("User registration failed");
	        e.printStackTrace();
	        return 0;
	    }
	}
	
	
    @Override
    public User getUser(int id) {

        User user = null;

        String SELECT_query = "SELECT * FROM user WHERE id = ?";
        Connection con = DBConnection.getConnection();
        try {
             PreparedStatement ps = con.prepareStatement(SELECT_query);

            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                user = getUserFromResultSet(rs);
            }

            
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return user;
    }
    


public static User getUserFromResultSet(ResultSet rs) throws SQLException {

    int id = rs.getInt("id");
    String name = rs.getString("name");
    String email = rs.getString("email");
    String password = rs.getString("password");
    String phone = rs.getString("phone");
    String address = rs.getString("address");
    String role = rs.getString("role");
    Timestamp created_date = rs.getTimestamp("created_date");
    Timestamp last_login_date = rs.getTimestamp("last_login_date");

  User user = new User(id, name, email, password, phone,
            address, role, created_date, last_login_date);

    return user;
}


    @Override
    public void updateUser(User user) {

        String UPDATE_query = "UPDATE user SET name = ?, email = ?, "
                + "password = ?, phone = ?, address = ?, role = ?, "
                + "last_login_date = ? WHERE id = ?";
        Connection con = DBConnection.getConnection();

        try {
             PreparedStatement ps = con.prepareStatement(UPDATE_query) ;

            Timestamp currentTime =
                    new Timestamp(System.currentTimeMillis());

            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getPhone());
            ps.setString(5, user.getAddress());
            ps.setString(6, user.getRole());
            ps.setTimestamp(7, currentTime);
            ps.setInt(8, user.getId());

             ps.executeUpdate();

        

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // ADDED VERSION: Update user profile details (without overwriting password/role)
    @Override
    public boolean updateProfile(int id, String name, String email, String phone, String address) {

        String UPDATE_PROFILE_QUERY = "UPDATE user SET name = ?, email = ?, phone = ?, address = ? WHERE id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_PROFILE_QUERY)) {

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, address);
            ps.setInt(5, id);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // ADDED VERSION: Securely update user's BCrypt-hashed password in database
    @Override
    public boolean updatePassword(int id, String hashedPassword) {

        String UPDATE_PASSWORD_QUERY = "UPDATE user SET password = ? WHERE id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_PASSWORD_QUERY)) {

            ps.setString(1, hashedPassword);
            ps.setInt(2, id);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // ADDED VERSION: Update last_login_date upon successful login
    @Override
    public void updateLastLoginDate(int id) {

        String UPDATE_LOGIN_QUERY = "UPDATE user SET last_login_date = ? WHERE id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_LOGIN_QUERY)) {

            ps.setTimestamp(1, new Timestamp(System.currentTimeMillis()));
            ps.setInt(2, id);
            ps.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteUser(int id) {

        String query = "DELETE FROM user WHERE id = ?";
        Connection con = DBConnection.getConnection();

        try {
             PreparedStatement ps = con.prepareStatement(query);

            ps.setInt(1, id);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                System.out.println("User deleted successfully");
            } else {
                System.out.println("User not found");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public User getUserByEmail(String email) {

        User user = null;

        String SELECT_query = "SELECT * FROM user WHERE email = ?";

        Connection con = DBConnection.getConnection();

        try {
            PreparedStatement ps = con.prepareStatement(SELECT_query);

            ps.setString(1, email);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                user = getUserFromResultSet(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return user;
    }

    @Override
    public List<User> getAllUser() {

        List<User> users = new ArrayList<>();
        String SELECT_query = "SELECT * FROM user";
        	//User user=null;
        Connection con = DBConnection.getConnection();

        try {
            Statement s = con.createStatement();
             ResultSet rs = s.executeQuery(SELECT_query);
             
             while(rs.next()) {
            	  User user =getUserFromResultSet(rs);
            	  users.add(user);
             }
           
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return users;
    }
}
