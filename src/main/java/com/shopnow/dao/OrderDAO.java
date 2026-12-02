package com.shopnow.dao;

import com.shopnow.model.Order;
import com.shopnow.model.OrderItem;
import com.shopnow.model.Product;
import com.shopnow.util.DBConnection;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for orders, order items, admin sales analytics, and transactional checkout.
 */
public class OrderDAO {

    /**
     * Places a Cash on Delivery order inside a single JDBC transaction:
     * 1. Reads user's cart items and locks product rows (FOR UPDATE).
     * 2. Validates stock availability and computes order total on the backend.
     * 3. Inserts into orders and order_items (locking purchase-time price).
     * 4. Deducts stock_quantity from products.
     * 5. Clears user's cart_items.
     * Rolls back completely if any validation or SQL error occurs.
     */
    public int placeOrderTransaction(int userId, int addressId, String paymentMethod) throws SQLException {
        String fetchCartSql =
                "SELECT ci.product_id, ci.quantity, p.product_name, p.price, p.discount, p.stock_quantity "
              + "FROM cart_items ci "
              + "INNER JOIN products p ON ci.product_id = p.product_id "
              + "WHERE ci.user_id = ? FOR UPDATE";

        String insertOrderSql =
                "INSERT INTO orders (user_id, address_id, total_amount, payment_method, payment_status, order_status) "
              + "VALUES (?, ?, ?, ?, 'PENDING', 'PLACED')";

        String insertItemSql =
                "INSERT INTO order_items (order_id, product_id, quantity, purchase_price) VALUES (?, ?, ?, ?)";

        String updateStockSql =
                "UPDATE products SET stock_quantity = stock_quantity - ? WHERE product_id = ? AND stock_quantity >= ?";

        String clearCartSql = "DELETE FROM cart_items WHERE user_id = ?";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            List<OrderItem> pendingItems = new ArrayList<>();
            BigDecimal totalAmount = BigDecimal.ZERO;

            try (PreparedStatement ps = conn.prepareStatement(fetchCartSql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int productId = rs.getInt("product_id");
                        int qty = rs.getInt("quantity");
                        String name = rs.getString("product_name");
                        int stock = rs.getInt("stock_quantity");
                        BigDecimal price = rs.getBigDecimal("price");
                        BigDecimal discount = rs.getBigDecimal("discount");

                        if (qty <= 0) {
                            throw new IllegalStateException("Invalid cart quantity for " + name);
                        }
                        if (stock < qty) {
                            throw new IllegalStateException("Insufficient stock for " + name + " (available: " + stock + ")");
                        }

                        Product temp = new Product();
                        temp.setPrice(price);
                        temp.setDiscount(discount);
                        BigDecimal unitPrice = temp.getDiscountedPrice();

                        totalAmount = totalAmount.add(unitPrice.multiply(BigDecimal.valueOf(qty)))
                                .setScale(2, RoundingMode.HALF_UP);

                        OrderItem oi = new OrderItem();
                        oi.setProductId(productId);
                        oi.setQuantity(qty);
                        oi.setPurchasePrice(unitPrice);
                        pendingItems.add(oi);
                    }
                }
            }

            if (pendingItems.isEmpty()) {
                throw new IllegalStateException("Your cart is empty.");
            }

            int orderId;
            try (PreparedStatement psOrder = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                psOrder.setInt(1, userId);
                psOrder.setInt(2, addressId);
                psOrder.setBigDecimal(3, totalAmount);
                psOrder.setString(4, paymentMethod);
                psOrder.executeUpdate();
                try (ResultSet keys = psOrder.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to retrieve generated order ID.");
                    }
                    orderId = keys.getInt(1);
                }
            }

            try (PreparedStatement psItem = conn.prepareStatement(insertItemSql);
                 PreparedStatement psStock = conn.prepareStatement(updateStockSql)) {
                for (OrderItem item : pendingItems) {
                    psItem.setInt(1, orderId);
                    psItem.setInt(2, item.getProductId());
                    psItem.setInt(3, item.getQuantity());
                    psItem.setBigDecimal(4, item.getPurchasePrice());
                    psItem.addBatch();

                    psStock.setInt(1, item.getQuantity());
                    psStock.setInt(2, item.getProductId());
                    psStock.setInt(3, item.getQuantity());
                    if (psStock.executeUpdate() == 0) {
                        throw new IllegalStateException("Stock changed concurrently during checkout.");
                    }
                }
                psItem.executeBatch();
            }

            try (PreparedStatement psClear = conn.prepareStatement(clearCartSql)) {
                psClear.setInt(1, userId);
                psClear.executeUpdate();
            }

            conn.commit();
            return orderId;
        } catch (SQLException | RuntimeException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackEx) {
                    e.addSuppressed(rollbackEx);
                }
            }
            if (e instanceof SQLException) {
                throw (SQLException) e;
            }
            throw (RuntimeException) e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    public List<Order> findByUserId(int userId) throws SQLException {
        String sql = "SELECT o.order_id, o.user_id, o.address_id, o.total_amount, o.payment_method, "
                   + "o.payment_status, o.order_status, o.ordered_at, "
                   + "CONCAT(a.address_line, ', ', a.city, ', ', a.state, ' - ', a.pincode, ', ', a.country) AS shipping_address "
                   + "FROM orders o "
                   + "INNER JOIN addresses a ON o.address_id = a.address_id "
                   + "WHERE o.user_id = ? ORDER BY o.ordered_at DESC, o.order_id DESC";
        List<Order> orders = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = mapOrderRow(rs);
                    order.setShippingAddress(rs.getString("shipping_address"));
                    orders.add(order);
                }
            }
        }
        return orders;
    }

    public Order findByIdAndUser(int orderId, int userId) throws SQLException {
        String sql = "SELECT o.order_id, o.user_id, o.address_id, o.total_amount, o.payment_method, "
                   + "o.payment_status, o.order_status, o.ordered_at, "
                   + "u.full_name, u.email, u.phone, "
                   + "CONCAT(a.address_line, ', ', a.city, ', ', a.state, ' - ', a.pincode, ', ', a.country) AS shipping_address "
                   + "FROM orders o "
                   + "INNER JOIN users u ON o.user_id = u.user_id "
                   + "INNER JOIN addresses a ON o.address_id = a.address_id "
                   + "WHERE o.order_id = ? AND o.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order order = mapOrderWithDetails(rs);
                    order.setItems(findOrderItems(conn, orderId));
                    return order;
                }
            }
        }
        return null;
    }

    public Order findByIdForAdmin(int orderId) throws SQLException {
        String sql = "SELECT o.order_id, o.user_id, o.address_id, o.total_amount, o.payment_method, "
                   + "o.payment_status, o.order_status, o.ordered_at, "
                   + "u.full_name, u.email, u.phone, "
                   + "CONCAT(a.address_line, ', ', a.city, ', ', a.state, ' - ', a.pincode, ', ', a.country) AS shipping_address "
                   + "FROM orders o "
                   + "INNER JOIN users u ON o.user_id = u.user_id "
                   + "INNER JOIN addresses a ON o.address_id = a.address_id "
                   + "WHERE o.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order order = mapOrderWithDetails(rs);
                    order.setItems(findOrderItems(conn, orderId));
                    return order;
                }
            }
        }
        return null;
    }

    public List<Order> findAllOrders() throws SQLException {
        return findRecentOrders(500);
    }

    public List<Order> findRecentOrders(int limit) throws SQLException {
        String sql = "SELECT o.order_id, o.user_id, o.address_id, o.total_amount, o.payment_method, "
                   + "o.payment_status, o.order_status, o.ordered_at, "
                   + "u.full_name, u.email, u.phone, "
                   + "CONCAT(a.address_line, ', ', a.city, ', ', a.state, ' - ', a.pincode, ', ', a.country) AS shipping_address "
                   + "FROM orders o "
                   + "INNER JOIN users u ON o.user_id = u.user_id "
                   + "INNER JOIN addresses a ON o.address_id = a.address_id "
                   + "ORDER BY o.ordered_at DESC, o.order_id DESC LIMIT ?";
        List<Order> orders = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapOrderWithDetails(rs));
                }
            }
        }
        return orders;
    }

    public boolean updateOrderStatus(int orderId, String orderStatus, String paymentStatus) throws SQLException {
        String sql = "UPDATE orders SET order_status = ?, payment_status = ? WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, orderStatus);
            ps.setString(2, paymentStatus);
            ps.setInt(3, orderId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countOrders() throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public BigDecimal getTotalSales() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total_amount), 0.00) FROM orders WHERE order_status <> 'CANCELLED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }

    private List<OrderItem> findOrderItems(Connection conn, int orderId) throws SQLException {
        String sql = "SELECT oi.order_item_id, oi.order_id, oi.product_id, oi.quantity, oi.purchase_price, "
                   + "p.product_name, p.image_url "
                   + "FROM order_items oi "
                   + "INNER JOIN products p ON oi.product_id = p.product_id "
                   + "WHERE oi.order_id = ? ORDER BY oi.order_item_id ASC";
        List<OrderItem> items = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem oi = new OrderItem();
                    oi.setOrderItemId(rs.getInt("order_item_id"));
                    oi.setOrderId(rs.getInt("order_id"));
                    oi.setProductId(rs.getInt("product_id"));
                    oi.setQuantity(rs.getInt("quantity"));
                    oi.setPurchasePrice(rs.getBigDecimal("purchase_price"));
                    oi.setProductName(rs.getString("product_name"));
                    oi.setImageUrl(rs.getString("image_url"));
                    items.add(oi);
                }
            }
        }
        return items;
    }

    private Order mapOrderRow(ResultSet rs) throws SQLException {
        Order order = new Order();
        order.setOrderId(rs.getInt("order_id"));
        order.setUserId(rs.getInt("user_id"));
        order.setAddressId(rs.getInt("address_id"));
        order.setTotalAmount(rs.getBigDecimal("total_amount"));
        order.setPaymentMethod(rs.getString("payment_method"));
        order.setPaymentStatus(rs.getString("payment_status"));
        order.setOrderStatus(rs.getString("order_status"));
        order.setOrderedAt(rs.getTimestamp("ordered_at"));
        return order;
    }

    private Order mapOrderWithDetails(ResultSet rs) throws SQLException {
        Order order = mapOrderRow(rs);
        order.setCustomerName(rs.getString("full_name"));
        order.setCustomerEmail(rs.getString("email"));
        order.setCustomerPhone(rs.getString("phone"));
        order.setShippingAddress(rs.getString("shipping_address"));
        return order;
    }
}
