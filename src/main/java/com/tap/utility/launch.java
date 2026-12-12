//package com.tap.utility;
//
//import java.sql.Connection;
//import java.util.List;
//
//import com.tap.dao.RestaurantsDAO;
//import com.tap.daoimpl.RestaurantsDAOImpl;
//import com.tap.daoimpl.UserDAOImpl;
//import com.tap.model.User;
//
//public class launch {
//
//	public static void main(String[] args) {
//		
//		//Connection con=DBConnection.getConnection();
//		//System.out.println(con);
//		
//		
//		//UserDAOImpl test=new UserDAOImpl();
//		
//		//User user=new User("Bob","bob@gmail.com","akkg", 12345767,"BTM","customer");
//		//test.addUser(user);
//		
////		User user=test.getUser(2);
////		System.out.println(user);
//		
////		User user=test.getUser(1);
////		user.setEmail("alex123@gmail.com");
////		test.updateUser(user);
////		System.out.println(user);
//		
////		List<User> allUsers=test.getAllUser();
////		for(User u:allUsers) {
////			System.out.println(u);
////		}
//		


package com.tap.utility;

import java.util.List;

import com.tap.dao.RestaurantsDAO;
import com.tap.daoimpl.RestaurantsDAOImpl;
import com.tap.model.Restaurants;

public class launch {

    public static void main(String[] args) {

        RestaurantsDAO dao = new RestaurantsDAOImpl();

        List<Restaurants> allRestaurants = dao.getAllRestaurant();

        for (Restaurants res : allRestaurants) {

            System.out.println(res);

        }
    }}
