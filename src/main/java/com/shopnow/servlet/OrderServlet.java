package com.shopnow.servlet;

import com.shopnow.dao.OrderDAO;
import com.shopnow.model.Order;
import com.shopnow.model.User;
import com.shopnow.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Displays customer order history (/orders) and individual order details (/order-details).
 * Strictly enforces ownership so a customer can only view their own orders.
 */
@WebServlet(urlPatterns = {"/orders", "/order-details"})
public class OrderServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");
        String path = req.getServletPath();

        try {
            if ("/order-details".equals(path)) {
                Integer orderId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
                if (orderId == null) {
                    resp.sendRedirect(req.getContextPath() + "/orders");
                    return;
                }

                Order order = orderDAO.findByIdAndUser(orderId, user.getUserId());
                if (order == null) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    req.setAttribute("errorMessage", "Order not found or you do not have permission to view it.");
                    req.getRequestDispatcher("/error.jsp").forward(req, resp);
                    return;
                }

                req.setAttribute("order", order);
                req.getRequestDispatcher("/order-details.jsp").forward(req, resp);
            } else {
                List<Order> orders = orderDAO.findByUserId(user.getUserId());
                req.setAttribute("orders", orders);
                req.getRequestDispatcher("/orders.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            throw new ServletException("Unable to load order information.", e);
        }
    }
}
