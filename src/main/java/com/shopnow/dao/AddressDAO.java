package com.shopnow.dao;

import com.shopnow.model.Address;
import com.shopnow.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for delivery addresses in the addresses table.
 */
public class AddressDAO {

    public int createAddress(Address address) throws SQLException {
        String sql = "INSERT INTO addresses (user_id, address_line, city, state, pincode, country) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, address.getUserId());
            ps.setString(2, address.getAddressLine());
            ps.setString(3, address.getCity());
            ps.setString(4, address.getState());
            ps.setString(5, address.getPincode());
            ps.setString(6, address.getCountry() != null ? address.getCountry() : "India");
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    address.setAddressId(id);
                    return id;
                }
            }
        }
        return -1;
    }

    public List<Address> findByUserId(int userId) throws SQLException {
        String sql = "SELECT address_id, user_id, address_line, city, state, pincode, country "
                   + "FROM addresses WHERE user_id = ? ORDER BY address_id DESC";
        List<Address> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public Address findByIdAndUserId(int addressId, int userId) throws SQLException {
        String sql = "SELECT address_id, user_id, address_line, city, state, pincode, country "
                   + "FROM addresses WHERE address_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, addressId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public boolean deleteAddress(int addressId, int userId) throws SQLException {
        String sql = "DELETE FROM addresses WHERE address_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, addressId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }

    private Address mapRow(ResultSet rs) throws SQLException {
        Address addr = new Address();
        addr.setAddressId(rs.getInt("address_id"));
        addr.setUserId(rs.getInt("user_id"));
        addr.setAddressLine(rs.getString("address_line"));
        addr.setCity(rs.getString("city"));
        addr.setState(rs.getString("state"));
        addr.setPincode(rs.getString("pincode"));
        addr.setCountry(rs.getString("country"));
        return addr;
    }
}
