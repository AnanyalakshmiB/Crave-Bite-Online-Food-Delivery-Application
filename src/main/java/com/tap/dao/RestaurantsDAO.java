
package com.tap.dao;

import java.util.List;
import com.tap.model.Restaurants;

public interface RestaurantsDAO {

    void addRestaurant(Restaurants restaurant);

    Restaurants getRestaurant(int id);

    void updateRestaurant(Restaurants restaurant);

    void deleteRestaurant(int id);

    List<Restaurants> getAllRestaurant();

}
