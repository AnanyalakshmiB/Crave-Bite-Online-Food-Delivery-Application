
package com.tap.model;

public class OrderItem {

    private int orderItemID;
    private int orderID;
    private int quantity;
    private double itemTotal;
    private int menuID;

    public OrderItem() {

    }

    public OrderItem(int orderItemID, int orderID, int quantity,
            double itemTotal, int menuID) {

        this.orderItemID = orderItemID;
        this.orderID = orderID;
        this.quantity = quantity;
        this.itemTotal = itemTotal;
        this.menuID = menuID;
    }

    public OrderItem(int orderID, int quantity,
            double itemTotal, int menuID) {

        this.orderID = orderID;
        this.quantity = quantity;
        this.itemTotal = itemTotal;
        this.menuID = menuID;
    }

    public int getOrderItemID() {
        return orderItemID;
    }

    public void setOrderItemID(int orderItemID) {
        this.orderItemID = orderItemID;
    }

    public int getOrderID() {
        return orderID;
    }

    public void setOrderID(int orderID) {
        this.orderID = orderID;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public double getItemTotal() {
        return itemTotal;
    }

    public void setItemTotal(double itemTotal) {
        this.itemTotal = itemTotal;
    }

    public int getMenuID() {
        return menuID;
    }

    public void setMenuID(int menuID) {
        this.menuID = menuID;
    }

    @Override
    public String toString() {
        return "OrderItem {" +
                "orderItemID=" + orderItemID +
                ", orderID=" + orderID +
                ", quantity=" + quantity +
                ", itemTotal=" + itemTotal +
                ", menuID=" + menuID +
                '}';
    }
}
