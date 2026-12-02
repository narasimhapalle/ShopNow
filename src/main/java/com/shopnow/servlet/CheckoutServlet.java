package com.shopnow.servlet;

import com.shopnow.dao.AddressDAO;
import com.shopnow.dao.CartDAO;
import com.shopnow.dao.OrderDAO;
import com.shopnow.model.Address;
import com.shopnow.model.CartItem;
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
 * Handles checkout summary rendering and transactional Cash-on-Delivery order placement.
 */
@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();
    private final AddressDAO addressDAO = new AddressDAO();
    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");

        try {
            List<CartItem> cartItems = cartDAO.findByUserId(user.getUserId());
            if (cartItems.isEmpty()) {
                String msg = URLEncoder.encode("Your cart is empty. Add items before checking out.", StandardCharsets.UTF_8);
                resp.sendRedirect(req.getContextPath() + "/cart?error=" + msg);
                return;
            }

            BigDecimal total = calculateTotal(cartItems);
            List<Address> addresses = addressDAO.findByUserId(user.getUserId());

            req.setAttribute("cartItems", cartItems);
            req.setAttribute("cartTotal", total);
            req.setAttribute("addresses", addresses);
            req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Unable to load checkout page.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");

        try {
            List<CartItem> cartItems = cartDAO.findByUserId(user.getUserId());
            if (cartItems.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/cart");
                return;
            }

            String addressChoice = ValidationUtil.trim(req.getParameter("addressId"));
            String paymentMethod = ValidationUtil.trim(req.getParameter("paymentMethod"));
            if (!"CASH_ON_DELIVERY".equals(paymentMethod)) {
                paymentMethod = "CASH_ON_DELIVERY";
            }

            Integer selectedAddressId = null;

            if ("new".equalsIgnoreCase(addressChoice) || addressChoice.isEmpty()) {
                String addressLine = ValidationUtil.trim(req.getParameter("addressLine"));
                String city = ValidationUtil.trim(req.getParameter("city"));
                String state = ValidationUtil.trim(req.getParameter("state"));
                String pincode = ValidationUtil.trim(req.getParameter("pincode"));
                String country = ValidationUtil.trim(req.getParameter("country"));
                if (country.isEmpty()) {
                    country = "India";
                }

                String addrErr = validateAddress(addressLine, city, state, pincode);
                if (addrErr != null) {
                    forwardWithError(req, resp, user.getUserId(), cartItems, addrErr);
                    return;
                }

                Address addr = new Address();
                addr.setUserId(user.getUserId());
                addr.setAddressLine(addressLine);
                addr.setCity(city);
                addr.setState(state);
                addr.setPincode(pincode);
                addr.setCountry(country);
                selectedAddressId = addressDAO.createAddress(addr);
            } else {
                Integer parsedId = ValidationUtil.parsePositiveInt(addressChoice);
                if (parsedId == null || addressDAO.findByIdAndUserId(parsedId, user.getUserId()) == null) {
                    forwardWithError(req, resp, user.getUserId(), cartItems, "Please select a valid delivery address.");
                    return;
                }
                selectedAddressId = parsedId;
            }

            int orderId = orderDAO.placeOrderTransaction(user.getUserId(), selectedAddressId, paymentMethod);
            session.setAttribute("cartCount", 0);

            resp.sendRedirect(req.getContextPath() + "/order-details?id=" + orderId + "&placed=true");
        } catch (IllegalStateException e) {
            try {
                List<CartItem> cartItems = cartDAO.findByUserId(user.getUserId());
                forwardWithError(req, resp, user.getUserId(), cartItems, e.getMessage());
            } catch (SQLException ex) {
                throw new ServletException("Checkout failed.", ex);
            }
        } catch (SQLException e) {
            throw new ServletException("Order placement failed due to a database error.", e);
        }
    }

    private BigDecimal calculateTotal(List<CartItem> cartItems) {
        BigDecimal total = BigDecimal.ZERO;
        for (CartItem item : cartItems) {
            total = total.add(item.getLineTotal());
        }
        return total.setScale(2, RoundingMode.HALF_UP);
    }

    private String validateAddress(String addressLine, String city, String state, String pincode) {
        if (ValidationUtil.isBlank(addressLine) || addressLine.length() < 5) {
            return "Please enter a complete street address (at least 5 characters).";
        }
        if (ValidationUtil.isBlank(city) || ValidationUtil.isBlank(state)) {
            return "City and State are required.";
        }
        if (!ValidationUtil.isValidPincode(pincode)) {
            return "Please enter a valid 6-digit PIN code.";
        }
        return null;
    }

    private void forwardWithError(HttpServletRequest req, HttpServletResponse resp,
                                  int userId, List<CartItem> cartItems, String error)
            throws SQLException, ServletException, IOException {
        req.setAttribute("error", error);
        req.setAttribute("cartItems", cartItems);
        req.setAttribute("cartTotal", calculateTotal(cartItems));
        req.setAttribute("addresses", addressDAO.findByUserId(userId));
        req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
    }
}
