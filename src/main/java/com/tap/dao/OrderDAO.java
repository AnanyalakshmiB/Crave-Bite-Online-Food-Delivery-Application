
package com.tap.dao;

import java.util.List;
import com.tap.model.Orders;

public interface OrderDAO {

    int addOrder(Orders order);

    Orders getOrder(int id);

    void updateOrder(Orders order);

    void deleteOrder(int id);

    List<Orders> getAllOrders();

    List<Orders> getOrdersByUser(int userID);

}
