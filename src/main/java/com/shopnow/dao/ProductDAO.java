package com.shopnow.dao;

import com.shopnow.model.Product;
import com.shopnow.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for products, search/filtering, homepage sections, and admin CRUD.
 */
public class ProductDAO {

    private static final String BASE_SELECT =
            "SELECT p.product_id, p.category_id, c.category_name, p.product_name, p.description, "
          + "p.price, p.discount, p.stock_quantity, p.image_url, p.created_at "
          + "FROM products p "
          + "INNER JOIN categories c ON p.category_id = c.category_id ";

    public List<Product> findAll() throws SQLException {
        String sql = BASE_SELECT + "ORDER BY p.created_at DESC, p.product_id DESC";
        return queryList(sql);
    }

    public Product findById(int productId) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public List<Product> searchAndFilter(String keyword, Integer categoryId, String sort) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (p.product_name LIKE ? OR p.description LIKE ? OR c.category_name LIKE ?) ");
            String pattern = "%" + keyword.trim() + "%";
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }
        if (categoryId != null && categoryId > 0) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
        }

        if ("price_asc".equals(sort)) {
            sql.append("ORDER BY (p.price * (100 - p.discount) / 100) ASC ");
        } else if ("price_desc".equals(sort)) {
            sql.append("ORDER BY (p.price * (100 - p.discount) / 100) DESC ");
        } else if ("discount".equals(sort)) {
            sql.append("ORDER BY p.discount DESC, p.product_id DESC ");
        } else {
            sql.append("ORDER BY p.created_at DESC, p.product_id DESC ");
        }

        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Product> findFeatured(int limit) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.stock_quantity > 0 ORDER BY p.discount DESC, p.product_id ASC LIMIT ?";
        return queryListWithLimit(sql, limit);
    }

    public List<Product> findBestSellers(int limit) throws SQLException {
        String sql = "SELECT p.product_id, p.category_id, c.category_name, p.product_name, p.description, "
                   + "p.price, p.discount, p.stock_quantity, p.image_url, p.created_at, "
                   + "COALESCE(SUM(oi.quantity), 0) AS total_sold "
                   + "FROM products p "
                   + "INNER JOIN categories c ON p.category_id = c.category_id "
                   + "LEFT JOIN order_items oi ON p.product_id = oi.product_id "
                   + "GROUP BY p.product_id "
                   + "ORDER BY total_sold DESC, p.stock_quantity ASC, p.product_id ASC LIMIT ?";
        return queryListWithLimit(sql, limit);
    }

    public List<Product> findTrending(int limit) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.stock_quantity > 0 ORDER BY p.product_id DESC LIMIT ?";
        return queryListWithLimit(sql, limit);
    }

    public List<Product> findTodaysDeals(int limit) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.discount > 0 AND p.stock_quantity > 0 ORDER BY p.discount DESC, p.price ASC LIMIT ?";
        return queryListWithLimit(sql, limit);
    }

    public List<Product> findByCategoryName(String categoryName, int limit) throws SQLException {
        String sql = BASE_SELECT + "WHERE c.category_name = ? ORDER BY p.product_id ASC LIMIT ?";
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, categoryName);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Product> findRecommended(int limit) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.stock_quantity > 0 ORDER BY (p.product_id % 5) ASC, p.discount DESC LIMIT ?";
        return queryListWithLimit(sql, limit);
    }

    public int createProduct(Product product) throws SQLException {
        String sql = "INSERT INTO products (category_id, product_name, description, price, discount, stock_quantity, image_url) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, product.getCategoryId());
            ps.setString(2, product.getProductName());
            ps.setString(3, product.getDescription());
            ps.setBigDecimal(4, product.getPrice());
            ps.setBigDecimal(5, product.getDiscount());
            ps.setInt(6, product.getStockQuantity());
            ps.setString(7, product.getImageUrl());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    product.setProductId(id);
                    return id;
                }
            }
        }
        return -1;
    }

    public boolean updateProduct(Product product) throws SQLException {
        String sql = "UPDATE products SET category_id = ?, product_name = ?, description = ?, "
                   + "price = ?, discount = ?, stock_quantity = ?, image_url = ? WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, product.getCategoryId());
            ps.setString(2, product.getProductName());
            ps.setString(3, product.getDescription());
            ps.setBigDecimal(4, product.getPrice());
            ps.setBigDecimal(5, product.getDiscount());
            ps.setInt(6, product.getStockQuantity());
            ps.setString(7, product.getImageUrl());
            ps.setInt(8, product.getProductId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteProduct(int productId) throws SQLException {
        String sql = "DELETE FROM products WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countProducts() throws SQLException {
        String sql = "SELECT COUNT(*) FROM products";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private List<Product> queryList(String sql) throws SQLException {
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    private List<Product> queryListWithLimit(String sql, int limit) throws SQLException {
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setCategoryName(rs.getString("category_name"));
        p.setProductName(rs.getString("product_name"));
        p.setDescription(rs.getString("description"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setDiscount(rs.getBigDecimal("discount"));
        p.setStockQuantity(rs.getInt("stock_quantity"));
        p.setImageUrl(rs.getString("image_url"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        return p;
    }
}
