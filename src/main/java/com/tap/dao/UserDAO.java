package com.tap.dao;
import java.util.List;

import com.tap.model.User;

public interface UserDAO {
	
	int addUser(User user);
	
	User getUser(int id);
	
	User getUserByEmail(String email);
	
	void updateUser(User user);

	// ADDED VERSION: Granular profile, password, and login timestamp updates
	boolean updateProfile(int id, String name, String email, String phone, String address);

	boolean updatePassword(int id, String hashedPassword);

	void updateLastLoginDate(int id);

	void deleteUser(int id);
	
	List<User> getAllUser();

}
