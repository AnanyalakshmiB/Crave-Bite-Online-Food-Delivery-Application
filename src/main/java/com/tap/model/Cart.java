package com.tap.model;

import java.util.HashMap;

public class Cart {
	
	HashMap<Integer,CartItem>items;
	
	
	public Cart() {
		items=new HashMap<Integer,CartItem>();
	}

	public HashMap<Integer,CartItem>getItems(){
		return items;
	}
	
	public void setItems(HashMap<Integer,CartItem> items) {
		this.items=items;
	}
	
	

	public void addItem(CartItem cartItem) {
		
		int menuId=cartItem.getMenuId();
		
		if(items.containsKey(menuId)) {
			CartItem exixtingcartItem=items.get(menuId);
			exixtingcartItem.setQuantity(exixtingcartItem.getQuantity()+1);
		}
		else {
			items.put(menuId, cartItem);
		}
	}

	public void updateItem(int menuId, int quantity) {

	    CartItem exixtingcartItem = items.get(menuId);

	    if (exixtingcartItem != null) {

	        int newQuantity = exixtingcartItem.getQuantity() + quantity;

	        if (newQuantity <= 0) {
	            items.remove(menuId);
	        }
	        else {
	            exixtingcartItem.setQuantity(newQuantity);
	        }
	    }
	}

	public void deleteItem(int menuId, Cart cart) {
		items.remove(menuId);
	}
	
	public int getTotalItems() {
	    return items.size();
	}
	
	public int getTotalQuantity() {
	    int totalQuantity = 0;

	    for (CartItem cartItem : items.values()) {
	        totalQuantity += cartItem.getQuantity();
	    }

	    return totalQuantity;
	}
	
	public double getTotalPrice() {
	    double totalPrice = 0;

	    for (CartItem cartItem : items.values()) {
	        totalPrice += cartItem.getItemTotal();
	    }

	    return totalPrice;
	}
}
