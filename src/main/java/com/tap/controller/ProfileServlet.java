package com.tap.controller;

import java.io.IOException;

import org.mindrot.jbcrypt.BCrypt;

import com.tap.daoimpl.UserDAOImpl;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// UPDATED VERSION: Profile view, profile detail updates, and secure BCrypt password changes
@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        User sessionUser = (User) session.getAttribute("user");
        UserDAOImpl userDAOImpl = new UserDAOImpl();
        User user = userDAOImpl.getUser(sessionUser.getId());

        if (user == null) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        session.setAttribute("user", user);
        req.setAttribute("user", user);
        req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        User sessionUser = (User) session.getAttribute("user");
        UserDAOImpl userDAOImpl = new UserDAOImpl();
        User dbUser = userDAOImpl.getUser(sessionUser.getId());

        if (dbUser == null) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String action = req.getParameter("action");

        if ("updateProfile".equals(action)) {
            handleUpdateProfile(req, resp, session, userDAOImpl, dbUser);
            return;
        }

        if ("changePassword".equals(action)) {
            handleChangePassword(req, resp, session, userDAOImpl, dbUser);
            return;
        }

        req.setAttribute("user", dbUser);
        req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
    }

    private void handleUpdateProfile(HttpServletRequest req, HttpServletResponse resp,
            HttpSession session, UserDAOImpl userDAOImpl, User dbUser)
            throws ServletException, IOException {

        String name = trim(req.getParameter("name"));
        String email = trim(req.getParameter("email"));
        String phone = trim(req.getParameter("phone"));
        String address = trim(req.getParameter("address"));

        if (name.isEmpty() || email.isEmpty() || phone.isEmpty() || address.isEmpty()) {
            req.setAttribute("profileError", "All profile fields (name, email, phone, address) are required.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            req.setAttribute("profileError", "Please enter a valid email address.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        String phoneDigits = phone.replaceAll("[^0-9]", "");
        if (phoneDigits.length() < 10 || phoneDigits.length() > 15) {
            req.setAttribute("profileError", "Please enter a valid 10-digit phone number.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        User existingWithEmail = userDAOImpl.getUserByEmail(email);
        if (existingWithEmail != null && existingWithEmail.getId() != dbUser.getId()) {
            req.setAttribute("profileError", "That email address is already registered to another account.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        boolean updated = userDAOImpl.updateProfile(dbUser.getId(), name, email, phone, address);
        if (updated) {
            User refreshed = userDAOImpl.getUser(dbUser.getId());
            session.setAttribute("user", refreshed);
            req.setAttribute("user", refreshed);
            req.setAttribute("profileSuccess", "Your profile details have been updated.");
        } else {
            req.setAttribute("user", dbUser);
            req.setAttribute("profileError", "Unable to update profile details. Please try again.");
        }

        req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
    }

    private void handleChangePassword(HttpServletRequest req, HttpServletResponse resp,
            HttpSession session, UserDAOImpl userDAOImpl, User dbUser)
            throws ServletException, IOException {

        String currentPassword = req.getParameter("currentPassword");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        req.setAttribute("activeTab", "password");

        if (currentPassword == null || currentPassword.isEmpty()
                || newPassword == null || newPassword.isEmpty()
                || confirmPassword == null || confirmPassword.isEmpty()) {
            req.setAttribute("passwordError", "Please fill in all password fields.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        boolean currentMatches = false;
        try {
            currentMatches = dbUser.getPassword() != null && BCrypt.checkpw(currentPassword, dbUser.getPassword());
        } catch (IllegalArgumentException ex) {
            currentMatches = false;
        }

        if (!currentMatches) {
            req.setAttribute("passwordError", "Current password is incorrect.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        if (newPassword.length() < 6) {
            req.setAttribute("passwordError", "New password must be at least 6 characters long.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("passwordError", "New password and confirmation password do not match.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        if (currentPassword.equals(newPassword)) {
            req.setAttribute("passwordError", "New password must be different from your current password.");
            req.setAttribute("user", dbUser);
            req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
            return;
        }

        String hashedNewPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt(12));
        boolean updated = userDAOImpl.updatePassword(dbUser.getId(), hashedNewPassword);

        if (updated) {
            User refreshed = userDAOImpl.getUser(dbUser.getId());
            session.setAttribute("user", refreshed);
            req.setAttribute("user", refreshed);
            req.setAttribute("passwordSuccess", "Password updated securely in the database.");
        } else {
            req.setAttribute("user", dbUser);
            req.setAttribute("passwordError", "Failed to update password. Please try again.");
        }

        req.getRequestDispatcher("/jsp/profile.jsp").forward(req, resp);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
