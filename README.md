# 🍔 Crave Bite – Online Food Delivery Application

**Crave Bite** is a full-stack online food delivery web application developed using Java, JSP, Servlets, JDBC, and MySQL. It allows customers to explore restaurants, browse menus, add food items to their cart, and place orders. It also provides an admin panel to manage restaurant and menu details.

## ✨ Features

### 👤 Customer Module
- User registration and login.
- Browse restaurants and filter by cuisine type.
- View restaurant-specific menus.
- Add food items to the cart.
- Login validation when accessing protected features such as cart and order placement.
- Place orders and receive order confirmation.
- View order history.

### 🛠️ Admin Module
- Admin login and access to the admin dashboard.
- View restaurant details.
- Add, update, and delete restaurants.
- Manage restaurant menu items.
- Perform CRUD (Create, Read, Update, Delete) operations on restaurant and menu data.

## 💻 Technologies Used

- **Frontend:** HTML, CSS, JSP
- **Backend:** Java, Servlets
- **Database Connectivity:** JDBC
- **Database:** MySQL
- **Server:** Apache Tomcat
- **IDE:** Eclipse
- **Version Control:** Git & GitHub
- **JavaScript:** Basic frontend interactions

## 🏗️ Project Architecture

The application follows a layered MVC-style architecture:

- **Controller:** Java Servlets handle user requests and application flow.
- **Model:** Java classes represent entities such as User, Restaurants, Menu, and Orders.
- **DAO:** DAO interfaces and implementations handle database operations using JDBC.
- **View:** JSP pages display dynamic content and provide the user interface.
- **Utility:** Manages database connectivity.

## 🗄️ Database

MySQL is used to store and retrieve application data, including:

- User details and login information.
- Restaurant details.
- Menu information.
- Cart and cart items.
- Orders and order items.

The application retrieves and updates data through JDBC based on user and admin operations.

## ⚙️ How to Run

1. Clone this repository:

   ```bash
   git clone https://github.com/AnanyalakshmiB/Crave-Bite.git
   ```

2. Import the project into Eclipse IDE.
3. Create the required MySQL database and tables.
4. Configure database credentials in the DBConnection utility class.
5. Configure Apache Tomcat Server.
6. Run the project on the server and open it in your browser.

## 🎯 Project Objective

To develop a dynamic food delivery application while implementing Java web technologies, servlet-based request handling, JDBC database connectivity, role-based access, and CRUD operations.

---

### 👩‍💻 Developed By

Ananyalakshmi B

*Crave Bite – Satisfy Your Cravings, One Bite at a Time! 🍕*
