package com.tap.utility;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3306/foods";

    private static final String USERNAME = "root";

    private static final String PASSWORD = "MyNewPassword123";
    
    public static Connection con;

    public static Connection getConnection() {


        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

             con = DriverManager.getConnection(
                    URL,
                    USERNAME,
                    PASSWORD
            );

        } catch (ClassNotFoundException e) {
            System.out.println("MySQL JDBC driver not found.");
            e.printStackTrace();

        } catch (SQLException e) {
            System.out.println("Database connection failed.");
            e.printStackTrace();
        }

        return con;
    }
}