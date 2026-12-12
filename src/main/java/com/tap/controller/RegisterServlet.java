package com.tap.controller;

import java.io.IOException;

import org.mindrot.jbcrypt.BCrypt;

import com.tap.daoimpl.UserDAOImpl;
import com.tap.model.User;
import com.tap.utility.OtpService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// UPDATED VERSION: Multi-step registration with Email or Mobile SMS OTP verification
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final String ATTR_PENDING_USER = "pendingRegUser";
    private static final String ATTR_OTP_HASH = "pendingOtpHash";
    private static final String ATTR_OTP_EXPIRY = "pendingOtpExpiry";
    private static final String ATTR_OTP_CHANNEL = "pendingOtpChannel";
    private static final String ATTR_OTP_TARGET_MASKED = "pendingOtpTargetMasked";
    private static final String ATTR_OTP_ATTEMPTS = "pendingOtpAttempts";
    private static final String ATTR_OTP_PREVIEW = "pendingOtpDemoCode";
    private static final String ATTR_OTP_SENT_AT = "pendingOtpSentAt";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        HttpSession session = req.getSession();
        String step = req.getParameter("step");

        if ("edit".equals(step)) {
            User pending = (User) session.getAttribute(ATTR_PENDING_USER);
            if (pending != null) {
                req.setAttribute("formName", pending.getName());
                req.setAttribute("formEmail", pending.getEmail());
                req.setAttribute("formPhone", pending.getPhone());
                req.setAttribute("formAddress", pending.getAddress());
                req.setAttribute("formRole", pending.getRole());
            }
            req.setAttribute("formOtpChannel", session.getAttribute(ATTR_OTP_CHANNEL));
            clearOtpSession(session);
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        if ("resend".equals(step)) {
            handleResendOtp(req, resp, session);
            return;
        }

        if ("verify".equals(step)) {
            handleVerifyOtp(req, resp, session);
            return;
        }

        handleInitiateRegistration(req, resp, session);
    }

    private void handleInitiateRegistration(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {

        String name = trim(req.getParameter("name"));
        String email = trim(req.getParameter("email"));
        String password = req.getParameter("password");
        String phone = trim(req.getParameter("phone"));
        String address = trim(req.getParameter("address"));
        String role = trim(req.getParameter("role"));
        String otpChannel = trim(req.getParameter("otpChannel"));

        if (!"sms".equalsIgnoreCase(otpChannel)) {
            otpChannel = "email";
        } else {
            otpChannel = "sms";
        }

        preserveFormFields(req, name, email, phone, address, role, otpChannel);

        if (name.isEmpty() || email.isEmpty() || password == null || password.isEmpty()
                || phone.isEmpty() || address.isEmpty() || role.isEmpty()) {
            req.setAttribute("error", "Please fill in all required registration fields.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            req.setAttribute("error", "Please enter a valid email address.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 6) {
            req.setAttribute("error", "Password must be at least 6 characters long.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        String phoneDigits = phone.replaceAll("[^0-9]", "");
        if (phoneDigits.length() < 10 || phoneDigits.length() > 15) {
            req.setAttribute("error", "Please enter a valid 10-digit mobile number.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        UserDAOImpl userDAOImpl = new UserDAOImpl();
        if (userDAOImpl.getUserByEmail(email) != null) {
            req.setAttribute("error", "An account with this email already exists. Please log in instead.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        String hashpw = BCrypt.hashpw(password, BCrypt.gensalt(12));
        User pendingUser = new User(name, email, hashpw, phone, address, role);

        issueOtpToSession(session, pendingUser, otpChannel);

        req.setAttribute("otpStep", Boolean.TRUE);
        req.setAttribute("success", "A 6-digit verification code has been sent via "
                + ("sms".equals(otpChannel) ? "Mobile SMS" : "Email") + ".");
        req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
    }

    private void handleResendOtp(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {

        User pendingUser = (User) session.getAttribute(ATTR_PENDING_USER);
        String otpChannel = (String) session.getAttribute(ATTR_OTP_CHANNEL);

        if (pendingUser == null || otpChannel == null) {
            req.setAttribute("error", "Your registration session expired. Please enter your details again.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        Long lastSent = (Long) session.getAttribute(ATTR_OTP_SENT_AT);
        long now = System.currentTimeMillis();
        if (lastSent != null && (now - lastSent) < 15000L) {
            long waitSec = 15 - ((now - lastSent) / 1000L);
            req.setAttribute("otpStep", Boolean.TRUE);
            req.setAttribute("error", "Please wait " + waitSec + " seconds before requesting another OTP.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        issueOtpToSession(session, pendingUser, otpChannel);
        req.setAttribute("otpStep", Boolean.TRUE);
        req.setAttribute("success", "A fresh 6-digit OTP has been dispatched.");
        req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
    }

    private void handleVerifyOtp(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {

        User pendingUser = (User) session.getAttribute(ATTR_PENDING_USER);
        String storedHash = (String) session.getAttribute(ATTR_OTP_HASH);
        Long expiry = (Long) session.getAttribute(ATTR_OTP_EXPIRY);
        Integer attempts = (Integer) session.getAttribute(ATTR_OTP_ATTEMPTS);

        if (pendingUser == null || storedHash == null || expiry == null) {
            req.setAttribute("error", "Your OTP session expired. Please register again.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        if (System.currentTimeMillis() > expiry) {
            req.setAttribute("otpStep", Boolean.TRUE);
            req.setAttribute("error", "This OTP has expired. Please click Resend OTP to get a new code.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        int attemptCount = attempts != null ? attempts : 0;
        if (attemptCount >= OtpService.MAX_ATTEMPTS) {
            req.setAttribute("otpStep", Boolean.TRUE);
            req.setAttribute("error", "Maximum OTP attempts reached. Please click Resend OTP for a new code.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        String enteredOtp = trim(req.getParameter("otpCode"));
        if (!enteredOtp.matches("\\d{6}")) {
            session.setAttribute(ATTR_OTP_ATTEMPTS, attemptCount + 1);
            req.setAttribute("otpStep", Boolean.TRUE);
            req.setAttribute("error", "Please enter the valid 6-digit numeric OTP.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        if (!OtpService.verifyOtpHash(enteredOtp, storedHash)) {
            int remaining = OtpService.MAX_ATTEMPTS - (attemptCount + 1);
            session.setAttribute(ATTR_OTP_ATTEMPTS, attemptCount + 1);
            req.setAttribute("otpStep", Boolean.TRUE);
            req.setAttribute("error", "Invalid OTP code. " + Math.max(0, remaining) + " attempt(s) remaining.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
            return;
        }

        UserDAOImpl userDAOImpl = new UserDAOImpl();
        if (userDAOImpl.getUserByEmail(pendingUser.getEmail()) != null) {
            clearOtpSession(session);
            req.setAttribute("error", "An account with this email already exists. Please log in.");
            req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
            return;
        }

        int inserted = userDAOImpl.addUser(pendingUser);
        if (inserted == 1) {
            User persistedUser = userDAOImpl.getUserByEmail(pendingUser.getEmail());
            clearOtpSession(session);
            session.setAttribute("user", persistedUser != null ? persistedUser : pendingUser);
            resp.sendRedirect(req.getContextPath() + "/CallRestaurantServlet");
        } else {
            req.setAttribute("otpStep", Boolean.TRUE);
            req.setAttribute("error", "Could not complete registration due to a database error. Please try again.");
            req.getRequestDispatcher("/jsp/signup.jsp").forward(req, resp);
        }
    }

    private void issueOtpToSession(HttpSession session, User pendingUser, String otpChannel) {
        String otp = OtpService.generateOtp();
        String otpHash = OtpService.hashOtp(otp);
        String destination = "sms".equals(otpChannel) ? pendingUser.getPhone() : pendingUser.getEmail();
        String maskedTarget = "sms".equals(otpChannel)
                ? OtpService.maskPhone(destination)
                : OtpService.maskEmail(destination);

        boolean externalSent = OtpService.dispatchOtp(otpChannel, destination, otp);

        session.setAttribute(ATTR_PENDING_USER, pendingUser);
        session.setAttribute(ATTR_OTP_HASH, otpHash);
        session.setAttribute(ATTR_OTP_EXPIRY, System.currentTimeMillis() + OtpService.OTP_TTL_MILLIS);
        session.setAttribute(ATTR_OTP_CHANNEL, otpChannel);
        session.setAttribute(ATTR_OTP_TARGET_MASKED, maskedTarget);
        session.setAttribute(ATTR_OTP_ATTEMPTS, 0);
        session.setAttribute(ATTR_OTP_SENT_AT, System.currentTimeMillis());
        session.setAttribute(ATTR_OTP_PREVIEW, externalSent ? null : otp);
    }

    private void clearOtpSession(HttpSession session) {
        session.removeAttribute(ATTR_PENDING_USER);
        session.removeAttribute(ATTR_OTP_HASH);
        session.removeAttribute(ATTR_OTP_EXPIRY);
        session.removeAttribute(ATTR_OTP_CHANNEL);
        session.removeAttribute(ATTR_OTP_TARGET_MASKED);
        session.removeAttribute(ATTR_OTP_ATTEMPTS);
        session.removeAttribute(ATTR_OTP_PREVIEW);
        session.removeAttribute(ATTR_OTP_SENT_AT);
    }

    private void preserveFormFields(HttpServletRequest req, String name, String email,
            String phone, String address, String role, String otpChannel) {
        req.setAttribute("formName", name);
        req.setAttribute("formEmail", email);
        req.setAttribute("formPhone", phone);
        req.setAttribute("formAddress", address);
        req.setAttribute("formRole", role);
        req.setAttribute("formOtpChannel", otpChannel);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
