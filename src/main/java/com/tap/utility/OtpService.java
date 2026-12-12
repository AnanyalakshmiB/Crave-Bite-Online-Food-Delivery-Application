package com.tap.utility;

import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;

// ADDED VERSION: Secure OTP generation, hashing, masking, and Email/SMS dispatch service
public class OtpService {

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    public static final long OTP_TTL_MILLIS = 5 * 60 * 1000L; // 5 minutes
    public static final int MAX_ATTEMPTS = 5;

    public static String generateOtp() {
        int code = 100000 + SECURE_RANDOM.nextInt(900000);
        return String.valueOf(code);
    }

    public static String hashOtp(String otp) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(otp.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 not available", e);
        }
    }

    public static boolean verifyOtpHash(String candidateOtp, String expectedHash) {
        if (candidateOtp == null || expectedHash == null) {
            return false;
        }
        String candidateHash = hashOtp(candidateOtp.trim());
        return MessageDigest.isEqual(
                candidateHash.getBytes(StandardCharsets.UTF_8),
                expectedHash.getBytes(StandardCharsets.UTF_8));
    }

    public static String maskEmail(String email) {
        if (email == null || !email.contains("@")) {
            return "your email";
        }
        int at = email.indexOf('@');
        if (at <= 2) {
            return email.charAt(0) + "***" + email.substring(at);
        }
        return email.substring(0, 2) + "***" + email.substring(at - 1);
    }

    public static String maskPhone(String phone) {
        if (phone == null || phone.length() < 4) {
            return "your mobile number";
        }
        String digits = phone.trim();
        return "******" + digits.substring(digits.length() - 4);
    }

    /**
     * Dispatches OTP via configured Email/SMS webhook if available,
     * and logs to server console for local Tomcat verification.
     *
     * @return true if external gateway delivery succeeded, false if running in local demo mode.
     */
    public static boolean dispatchOtp(String channel, String destination, String otp) {
        boolean externalDelivered = false;
        String webhookUrl = "sms".equalsIgnoreCase(channel)
                ? System.getenv("CRAVEBITE_SMS_WEBHOOK_URL")
                : System.getenv("CRAVEBITE_EMAIL_WEBHOOK_URL");

        if (webhookUrl != null && !webhookUrl.isBlank()) {
            try {
                HttpURLConnection conn = (HttpURLConnection) new URL(webhookUrl).openConnection();
                conn.setRequestMethod("POST");
                conn.setDoOutput(true);
                conn.setConnectTimeout(4000);
                conn.setReadTimeout(4000);
                conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
                String payload = "{\"channel\":\"" + escapeJson(channel) + "\","
                        + "\"to\":\"" + escapeJson(destination) + "\","
                        + "\"message\":\"Your CraveBite verification code is " + otp + ". Valid for 5 minutes.\"}";
                try (OutputStream os = conn.getOutputStream()) {
                    os.write(payload.getBytes(StandardCharsets.UTF_8));
                }
                int status = conn.getResponseCode();
                externalDelivered = (status >= 200 && status < 300);
            } catch (Exception ex) {
                System.err.println("[CraveBite OTP] External gateway dispatch failed, falling back to local preview: " + ex.getMessage());
            }
        }

        System.out.println("[CraveBite OTP] Channel=" + channel.toUpperCase()
                + " | To=" + destination + " | OTP=" + otp);
        return externalDelivered;
    }

    private static String escapeJson(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
