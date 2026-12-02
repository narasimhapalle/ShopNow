package com.shopnow.util;

import java.math.BigDecimal;
import java.util.regex.Pattern;

/**
 * Server-side input validation helpers used across Servlets.
 */
public final class ValidationUtil {

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^[6-9]\\d{9}$");
    private static final Pattern PINCODE_PATTERN = Pattern.compile("^\\d{6}$");

    private ValidationUtil() {
        // Utility class
    }

    public static String trim(String value) {
        return value == null ? "" : value.trim();
    }

    public static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    public static boolean isValidEmail(String email) {
        return !isBlank(email) && EMAIL_PATTERN.matcher(email.trim()).matches();
    }

    public static boolean isValidPhone(String phone) {
        return !isBlank(phone) && PHONE_PATTERN.matcher(phone.trim()).matches();
    }

    public static boolean isValidPincode(String pincode) {
        return !isBlank(pincode) && PINCODE_PATTERN.matcher(pincode.trim()).matches();
    }

    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= 6 && password.length() <= 64;
    }

    public static Integer parsePositiveInt(String raw) {
        if (isBlank(raw)) {
            return null;
        }
        try {
            int val = Integer.parseInt(raw.trim());
            return val > 0 ? val : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static Integer parseNonNegativeInt(String raw) {
        if (isBlank(raw)) {
            return null;
        }
        try {
            int val = Integer.parseInt(raw.trim());
            return val >= 0 ? val : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static BigDecimal parseNonNegativeDecimal(String raw) {
        if (isBlank(raw)) {
            return null;
        }
        try {
            BigDecimal val = new BigDecimal(raw.trim());
            return val.compareTo(BigDecimal.ZERO) >= 0 ? val : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
