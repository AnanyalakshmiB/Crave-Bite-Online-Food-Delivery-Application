package com.tap.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.tap.daoimpl.MenuDAOImpl;
import com.tap.daoimpl.RestaurantsDAOImpl;
import com.tap.model.Menu;
import com.tap.model.Restaurants;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// UPDATED VERSION: Added dynamic cuisine extraction and server-side cuisine filtering support
// ADDED VERSION: Category filtering uses existing menu rows (item name and description), not hardcoded restaurants
@WebServlet("/CallRestaurantServlet")
public class RestaurantServlet extends HttpServlet {

    // ADDED VERSION: Homepage category labels mapped to words that actually appear on menu items
    private static final Map<String, String[]> CATEGORY_KEYWORDS = new LinkedHashMap<>();

    static {
        CATEGORY_KEYWORDS.put("Meals", new String[] { "meal", "thali", "combo" });
        CATEGORY_KEYWORDS.put("Cakes", new String[] { "cake" });
        CATEGORY_KEYWORDS.put("Burgers", new String[] { "burger" });
        CATEGORY_KEYWORDS.put("Rice & Biryani", new String[] { "biryani", "rice", "pulao", "palav" });
        CATEGORY_KEYWORDS.put("Dosa", new String[] { "dosa" });
        CATEGORY_KEYWORDS.put("Pizza", new String[] { "pizza" });
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        RestaurantsDAOImpl restaurantDAOImpl = new RestaurantsDAOImpl();
        List<Restaurants> allRestaurants = restaurantDAOImpl.getAllRestaurant();
        if (allRestaurants == null) {
            allRestaurants = new ArrayList<>();
        }

        // ADDED VERSION: Match each category to restaurants that sell a matching menu item
        Map<String, Set<Integer>> categoryRestaurantIds = findCategoryRestaurantIds();
        Set<Integer> knownRestaurantIds = new HashSet<>();
        for (Restaurants restaurant : allRestaurants) {
            knownRestaurantIds.add(restaurant.getRestaurantID());
        }

        Set<String> linkedCategories = new LinkedHashSet<>();
        for (Map.Entry<String, Set<Integer>> entry : categoryRestaurantIds.entrySet()) {
            Set<Integer> availableIds = new HashSet<>(entry.getValue());
            availableIds.retainAll(knownRestaurantIds);
            if (!availableIds.isEmpty()) {
                linkedCategories.add(entry.getKey());
            }
        }

        String selectedCategory = resolveCategory(req.getParameter("category"));

        // ADDED VERSION: Collect distinct cuisine tags for cuisine-based filtering
        Set<String> cuisineSet = new LinkedHashSet<>();
        if (allRestaurants != null) {
            for (Restaurants r : allRestaurants) {
                if (r.getCuisineType() != null && !r.getCuisineType().trim().isEmpty()) {
                    String[] parts = r.getCuisineType().split(",");
                    for (String part : parts) {
                        String trimmed = part.trim();
                        if (!trimmed.isEmpty()) {
                            cuisineSet.add(trimmed);
                        }
                    }
                }
            }
        }

        // ADDED VERSION: Optional backend query filter ?cuisine=...
        String selectedCuisine = req.getParameter("cuisine");
        List<Restaurants> displayRestaurants = allRestaurants;
        if (selectedCuisine != null && !selectedCuisine.trim().isEmpty()
                && !"all".equalsIgnoreCase(selectedCuisine.trim())) {
            String target = selectedCuisine.trim().toLowerCase();
            List<Restaurants> filtered = new ArrayList<>();
            if (allRestaurants != null) {
                for (Restaurants r : allRestaurants) {
                    String c = r.getCuisineType() != null ? r.getCuisineType().toLowerCase() : "";
                    if (c.contains(target)) {
                        filtered.add(r);
                    }
                }
            }
            displayRestaurants = filtered;
        } else {
            selectedCuisine = "All";
        }

        // ADDED VERSION: Keep only restaurants whose menu matches the selected category
        if (selectedCategory != null) {
            Set<Integer> matchingIds = categoryRestaurantIds.get(selectedCategory);
            List<Restaurants> categoryFiltered = new ArrayList<>();
            if (matchingIds != null) {
                for (Restaurants restaurant : displayRestaurants) {
                    if (matchingIds.contains(restaurant.getRestaurantID())) {
                        categoryFiltered.add(restaurant);
                    }
                }
            }
            displayRestaurants = categoryFiltered;
        }

        req.setAttribute("allRestaurants", displayRestaurants);
        req.setAttribute("cuisineList", new ArrayList<>(cuisineSet));
        req.setAttribute("selectedCuisine", selectedCuisine);
        req.setAttribute("selectedCategory", selectedCategory == null ? "" : selectedCategory);
        req.setAttribute("linkedCategories", linkedCategories);

        RequestDispatcher rd = req.getRequestDispatcher("/jsp/restaurants.jsp");
        rd.forward(req, resp);
    }

    // ADDED VERSION: Accept only the known category labels so a bad query cannot invent a filter
    private String resolveCategory(String requestedCategory) {
        if (requestedCategory == null) {
            return null;
        }
        String trimmed = requestedCategory.trim();
        for (String category : CATEGORY_KEYWORDS.keySet()) {
            if (category.equalsIgnoreCase(trimmed)) {
                return category;
            }
        }
        return null;
    }

    // ADDED VERSION: Reuses MenuDAOImpl.getAllMenu() to see which restaurants sell each craving
    private Map<String, Set<Integer>> findCategoryRestaurantIds() {
        Map<String, Set<Integer>> categoryRestaurantIds = new LinkedHashMap<>();
        for (String category : CATEGORY_KEYWORDS.keySet()) {
            categoryRestaurantIds.put(category, new LinkedHashSet<>());
        }

        List<Menu> allMenus = new MenuDAOImpl().getAllMenu();
        if (allMenus == null) {
            return categoryRestaurantIds;
        }

        for (Menu menu : allMenus) {
            String itemName = menu.getItemName() == null ? "" : menu.getItemName();
            String description = menu.getDescription() == null ? "" : menu.getDescription();
            String searchableText = (itemName + " " + description).toLowerCase();

            for (Map.Entry<String, String[]> entry : CATEGORY_KEYWORDS.entrySet()) {
                for (String keyword : entry.getValue()) {
                    if (searchableText.contains(keyword)) {
                        categoryRestaurantIds.get(entry.getKey()).add(menu.getRestaurantID());
                        break;
                    }
                }
            }
        }

        return categoryRestaurantIds;
    }
}
