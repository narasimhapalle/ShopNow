package com.shopnow.servlet;

import com.shopnow.dao.AddressDAO;
import com.shopnow.dao.UserDAO;
import com.shopnow.model.Address;
import com.shopnow.model.User;
import com.shopnow.util.PasswordUtil;
import com.shopnow.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Manages customer profile details, password changes, and saved delivery addresses.
 */
@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final AddressDAO addressDAO = new AddressDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (User) session.getAttribute("user");
        try {
            loadProfileView(req, resp, sessionUser.getUserId());
        } catch (SQLException e) {
            throw new ServletException("Unable to load user profile.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (User) session.getAttribute("user");
        String action = ValidationUtil.trim(req.getParameter("action"));

        try {
            switch (action) {
                case "updateProfile":
                    handleUpdateProfile(req, resp, session, sessionUser.getUserId());
                    break;
                case "changePassword":
                    handleChangePassword(req, resp, sessionUser.getUserId());
                    break;
                case "addAddress":
                    handleAddAddress(req, resp, sessionUser.getUserId());
                    break;
                case "deleteAddress":
                    handleDeleteAddress(req, resp, sessionUser.getUserId());
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/profile");
                    break;
            }
        } catch (SQLException e) {
            throw new ServletException("Profile update failed due to a database error.", e);
        }
    }

    private void handleUpdateProfile(HttpServletRequest req, HttpServletResponse resp, HttpSession session, int userId)
            throws SQLException, ServletException, IOException {
        String fullName = ValidationUtil.trim(req.getParameter("fullName"));
        String phone = ValidationUtil.trim(req.getParameter("phone"));

        if (ValidationUtil.isBlank(fullName) || fullName.length() < 2 || fullName.length() > 100) {
            req.setAttribute("profileError", "Full name must be between 2 and 100 characters.");
            loadProfileView(req, resp, userId);
            return;
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            req.setAttribute("profileError", "Please enter a valid 10-digit Indian mobile number.");
            loadProfileView(req, resp, userId);
            return;
        }

        userDAO.updateProfile(userId, fullName, phone);
        User updated = userDAO.findById(userId);
        if (updated != null) {
            updated.setPassword(null);
            session.setAttribute("user", updated);
        }
        resp.sendRedirect(req.getContextPath() + "/profile?msg=profileUpdated");
    }

    private void handleChangePassword(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, ServletException, IOException {
        String currentPassword = req.getParameter("currentPassword");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (ValidationUtil.isBlank(currentPassword) || !ValidationUtil.isValidPassword(newPassword)) {
            req.setAttribute("passwordError", "Enter your current password and a new password (6 to 64 characters).");
            loadProfileView(req, resp, userId);
            return;
        }
        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("passwordError", "New password and confirmation do not match.");
            loadProfileView(req, resp, userId);
            return;
        }

        User dbUser = userDAO.findById(userId);
        if (dbUser == null || !PasswordUtil.verifyPassword(currentPassword, dbUser.getPassword())) {
            req.setAttribute("passwordError", "Current password is incorrect.");
            loadProfileView(req, resp, userId);
            return;
        }

        userDAO.updatePassword(userId, PasswordUtil.hashPassword(newPassword));
        resp.sendRedirect(req.getContextPath() + "/profile?msg=passwordUpdated");
    }

    private void handleAddAddress(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, ServletException, IOException {
        String addressLine = ValidationUtil.trim(req.getParameter("addressLine"));
        String city = ValidationUtil.trim(req.getParameter("city"));
        String state = ValidationUtil.trim(req.getParameter("state"));
        String pincode = ValidationUtil.trim(req.getParameter("pincode"));
        String country = ValidationUtil.trim(req.getParameter("country"));
        if (country.isEmpty()) {
            country = "India";
        }

        if (ValidationUtil.isBlank(addressLine) || ValidationUtil.isBlank(city)
                || ValidationUtil.isBlank(state) || !ValidationUtil.isValidPincode(pincode)) {
            req.setAttribute("addressError", "Enter complete address, city, state, and a 6-digit PIN code.");
            loadProfileView(req, resp, userId);
            return;
        }

        Address addr = new Address();
        addr.setUserId(userId);
        addr.setAddressLine(addressLine);
        addr.setCity(city);
        addr.setState(state);
        addr.setPincode(pincode);
        addr.setCountry(country);
        addressDAO.createAddress(addr);

        resp.sendRedirect(req.getContextPath() + "/profile?msg=addressAdded");
    }

    private void handleDeleteAddress(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, IOException {
        Integer addressId = ValidationUtil.parsePositiveInt(req.getParameter("addressId"));
        if (addressId == null) {
            resp.sendRedirect(req.getContextPath() + "/profile");
            return;
        }
        try {
            addressDAO.deleteAddress(addressId, userId);
            resp.sendRedirect(req.getContextPath() + "/profile?msg=addressDeleted");
        } catch (SQLException e) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=addressInUse");
        }
    }

    private void loadProfileView(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, ServletException, IOException {
        User freshUser = userDAO.findById(userId);
        if (freshUser != null) {
            freshUser.setPassword(null);
        }
        req.setAttribute("profileUser", freshUser);
        req.setAttribute("addresses", addressDAO.findByUserId(userId));
        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }
}
