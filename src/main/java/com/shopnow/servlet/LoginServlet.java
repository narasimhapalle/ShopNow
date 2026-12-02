package com.shopnow.servlet;

import com.shopnow.dao.CartDAO;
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
 * Authenticates customers and administrators using BCrypt verification and HttpSession.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User existing = (User) session.getAttribute("user");
            resp.sendRedirect(req.getContextPath() + (existing.isAdmin() ? "/admin" : "/home"));
            return;
        }
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = ValidationUtil.trim(req.getParameter("email")).toLowerCase();
        String password = req.getParameter("password");
        String redirect = ValidationUtil.trim(req.getParameter("redirect"));

        if (!ValidationUtil.isValidEmail(email) || ValidationUtil.isBlank(password)) {
            req.setAttribute("error", "Please enter a valid email and password.");
            req.setAttribute("email", email);
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        try {
            User user = userDAO.findByEmail(email);
            if (user == null || !PasswordUtil.verifyPassword(password, user.getPassword())) {
                req.setAttribute("error", "Invalid email or password.");
                req.setAttribute("email", email);
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            // Clear password hash before storing User object in session
            user.setPassword(null);

            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = req.getSession(true);
            newSession.setAttribute("user", user);
            newSession.setAttribute("cartCount", cartDAO.getCartItemQuantityCount(user.getUserId()));

            if (!redirect.isEmpty() && redirect.startsWith("/") && !redirect.startsWith("//")) {
                if (redirect.startsWith("/admin") && !user.isAdmin()) {
                    resp.sendRedirect(req.getContextPath() + "/home");
                } else {
                    resp.sendRedirect(req.getContextPath() + redirect);
                }
                return;
            }

            if (user.isAdmin()) {
                resp.sendRedirect(req.getContextPath() + "/admin");
            } else {
                resp.sendRedirect(req.getContextPath() + "/home");
            }
        } catch (SQLException e) {
            throw new ServletException("Login failed due to a database error.", e);
        }
    }
}
