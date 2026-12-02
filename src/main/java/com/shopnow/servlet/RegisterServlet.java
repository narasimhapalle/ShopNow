package com.shopnow.servlet;

import com.shopnow.dao.UserDAO;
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
 * Handles customer registration with server-side validation, duplicate email check, and BCrypt hashing.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName = ValidationUtil.trim(req.getParameter("fullName"));
        String email = ValidationUtil.trim(req.getParameter("email")).toLowerCase();
        String phone = ValidationUtil.trim(req.getParameter("phone"));
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");

        String error = validateInput(fullName, email, phone, password, confirmPassword);
        if (error != null) {
            preserveForm(req, fullName, email, phone, error);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        try {
            if (userDAO.emailExists(email)) {
                preserveForm(req, fullName, email, phone, "An account with this email already exists. Please sign in.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPhone(phone);
            user.setPassword(PasswordUtil.hashPassword(password));
            user.setRole("CUSTOMER");

            userDAO.createUser(user);
            resp.sendRedirect(req.getContextPath() + "/login?registered=true");
        } catch (SQLException e) {
            throw new ServletException("Registration failed due to a database error.", e);
        }
    }

    private String validateInput(String fullName, String email, String phone, String password, String confirmPassword) {
        if (ValidationUtil.isBlank(fullName) || fullName.length() < 2 || fullName.length() > 100) {
            return "Please enter a valid full name (2 to 100 characters).";
        }
        if (!ValidationUtil.isValidEmail(email)) {
            return "Please enter a valid email address.";
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            return "Please enter a valid 10-digit Indian mobile number starting with 6-9.";
        }
        if (!ValidationUtil.isValidPassword(password)) {
            return "Password must be between 6 and 64 characters.";
        }
        if (!password.equals(confirmPassword)) {
            return "Password and Confirm Password do not match.";
        }
        return null;
    }

    private void preserveForm(HttpServletRequest req, String fullName, String email, String phone, String error) {
        req.setAttribute("error", error);
        req.setAttribute("fullName", fullName);
        req.setAttribute("email", email);
        req.setAttribute("phone", phone);
    }
}
