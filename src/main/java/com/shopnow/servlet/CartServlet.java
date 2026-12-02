package com.shopnow.servlet;

import com.shopnow.dao.CartDAO;
import com.shopnow.dao.ProductDAO;
import com.shopnow.model.CartItem;
import com.shopnow.model.Product;
import com.shopnow.model.User;
import com.shopnow.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

/**
 * Handles viewing the shopping cart, adding items, updating quantities, removing items, and stock validation.
 */
@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();
    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");

        try {
            List<CartItem> cartItems = cartDAO.findByUserId(user.getUserId());

            BigDecimal mrpTotal = BigDecimal.ZERO;
            BigDecimal sellingTotal = BigDecimal.ZERO;
            int totalQuantity = 0;
            boolean hasStockIssue = false;

            for (CartItem item : cartItems) {
                Product p = item.getProduct();
                BigDecimal qty = BigDecimal.valueOf(item.getQuantity());
                mrpTotal = mrpTotal.add(p.getPrice().multiply(qty));
                sellingTotal = sellingTotal.add(item.getLineTotal());
                totalQuantity += item.getQuantity();

                if (p.getStockQuantity() < item.getQuantity() || !p.isInStock()) {
                    hasStockIssue = true;
                }
            }

            mrpTotal = mrpTotal.setScale(2, RoundingMode.HALF_UP);
            sellingTotal = sellingTotal.setScale(2, RoundingMode.HALF_UP);
            BigDecimal totalSavings = mrpTotal.subtract(sellingTotal).setScale(2, RoundingMode.HALF_UP);

            session.setAttribute("cartCount", totalQuantity);

            req.setAttribute("cartItems", cartItems);
            req.setAttribute("mrpTotal", mrpTotal);
            req.setAttribute("totalSavings", totalSavings);
            req.setAttribute("cartTotal", sellingTotal);
            req.setAttribute("totalQuantity", totalQuantity);
            req.setAttribute("hasStockIssue", hasStockIssue);

            req.getRequestDispatcher("/cart.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Unable to load shopping cart.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");
        String action = ValidationUtil.trim(req.getParameter("action"));

        try {
            switch (action) {
                case "add":
                    handleAdd(req, resp, user.getUserId());
                    break;
                case "increase":
                    handleStepQuantity(req, resp, user.getUserId(), 1);
                    break;
                case "decrease":
                    handleStepQuantity(req, resp, user.getUserId(), -1);
                    break;
                case "update":
                    handleUpdateQuantity(req, resp, user.getUserId());
                    break;
                case "remove":
                    handleRemove(req, resp, user.getUserId());
                    break;
                case "clear":
                    cartDAO.clearCart(user.getUserId());
                    session.setAttribute("cartCount", 0);
                    resp.sendRedirect(req.getContextPath() + "/cart?msg=cleared");
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/cart");
                    break;
            }
        } catch (SQLException e) {
            throw new ServletException("Cart update failed due to a database error.", e);
        }
    }

    private void handleAdd(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, IOException {
        Integer productId = ValidationUtil.parsePositiveInt(req.getParameter("productId"));
        Integer quantity = ValidationUtil.parsePositiveInt(req.getParameter("quantity"));

        if (productId == null || quantity == null) {
            redirectWithError(req, resp, "/cart", "Invalid product or quantity.");
            return;
        }

        Product product = productDAO.findById(productId);
        if (product == null || !product.isInStock()) {
            redirectWithError(req, resp, "/cart", "Sorry, this product is currently out of stock.");
            return;
        }

        int existingQty = cartDAO.getExistingQuantity(userId, productId);
        if (existingQty + quantity > product.getStockQuantity()) {
            redirectWithError(req, resp, "/cart",
                    "Only " + product.getStockQuantity() + " units of \"" + product.getProductName() + "\" are available.");
            return;
        }

        cartDAO.addOrIncrement(userId, productId, quantity);
        req.getSession(false).setAttribute("cartCount", cartDAO.getCartItemQuantityCount(userId));
        resp.sendRedirect(req.getContextPath() + "/cart?msg=added");
    }

    private void handleStepQuantity(HttpServletRequest req, HttpServletResponse resp, int userId, int delta)
            throws SQLException, IOException {
        Integer cartItemId = ValidationUtil.parsePositiveInt(req.getParameter("cartItemId"));
        if (cartItemId == null) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        CartItem item = cartDAO.findByCartItemIdAndUserId(cartItemId, userId);
        if (item == null) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        int targetQty = item.getQuantity() + delta;
        if (targetQty <= 0) {
            cartDAO.removeItem(userId, cartItemId);
            req.getSession(false).setAttribute("cartCount", cartDAO.getCartItemQuantityCount(userId));
            resp.sendRedirect(req.getContextPath() + "/cart?msg=removed");
            return;
        }

        Product product = productDAO.findById(item.getProductId());
        if (product == null || targetQty > product.getStockQuantity()) {
            int max = product != null ? product.getStockQuantity() : 0;
            redirectWithError(req, resp, "/cart",
                    "Cannot exceed available stock (" + max + " units).");
            return;
        }

        cartDAO.updateQuantity(userId, cartItemId, targetQty);
        req.getSession(false).setAttribute("cartCount", cartDAO.getCartItemQuantityCount(userId));
        resp.sendRedirect(req.getContextPath() + "/cart?msg=updated");
    }

    private void handleUpdateQuantity(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, IOException {
        Integer cartItemId = ValidationUtil.parsePositiveInt(req.getParameter("cartItemId"));
        Integer quantity = ValidationUtil.parsePositiveInt(req.getParameter("quantity"));

        if (cartItemId == null || quantity == null) {
            redirectWithError(req, resp, "/cart", "Quantity must be at least 1.");
            return;
        }

        CartItem item = cartDAO.findByCartItemIdAndUserId(cartItemId, userId);
        if (item == null) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        Product product = productDAO.findById(item.getProductId());
        if (product == null || quantity > product.getStockQuantity()) {
            int max = product != null ? product.getStockQuantity() : 0;
            redirectWithError(req, resp, "/cart",
                    "Requested quantity exceeds available stock (" + max + " units).");
            return;
        }

        cartDAO.updateQuantity(userId, cartItemId, quantity);
        req.getSession(false).setAttribute("cartCount", cartDAO.getCartItemQuantityCount(userId));
        resp.sendRedirect(req.getContextPath() + "/cart?msg=updated");
    }

    private void handleRemove(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws SQLException, IOException {
        Integer cartItemId = ValidationUtil.parsePositiveInt(req.getParameter("cartItemId"));
        if (cartItemId != null) {
            cartDAO.removeItem(userId, cartItemId);
            req.getSession(false).setAttribute("cartCount", cartDAO.getCartItemQuantityCount(userId));
        }
        resp.sendRedirect(req.getContextPath() + "/cart?msg=removed");
    }

    private void redirectWithError(HttpServletRequest req, HttpServletResponse resp, String path, String message)
            throws IOException {
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        resp.sendRedirect(req.getContextPath() + path + "?error=" + encoded);
    }
}
