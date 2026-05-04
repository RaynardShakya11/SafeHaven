package com.safehaven.service;

import com.safehaven.config.DBConfig;
import com.safehaven.model.User;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * UserService
 * Handles business logic related to User operations.
 */
public class UserService {

    /**
     * Authenticates a user by email and password.
     * Note: In a production app, the password would be hashed and compared via BCrypt.
     */
    public User authenticateUser(String email, String password) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";
        
        try (Connection conn = DBConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
             
            stmt.setString(1, email);
            stmt.setString(2, password);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new User(
                        rs.getInt("userID"),
                        rs.getString("fullName"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone"),
                        rs.getString("role"),
                        rs.getBoolean("isLocked"),
                        rs.getInt("failedAttempts"),
                        rs.getString("createdAt")
                    );
                }
            }
        }
        return null;
    }

    /**
     * Registers a new user.
     * Returns true if successful, false otherwise.
     */
    public boolean registerUser(User user) throws SQLException {
        String sql = "INSERT INTO users (fullName, email, password, phone, role) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
             
            stmt.setString(1, user.getFullName());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPassword()); // Should be hashed
            stmt.setString(4, user.getPhone());
            stmt.setString(5, user.getRole());
            
            int affectedRows = stmt.executeUpdate();
            return affectedRows > 0;
        }
    }
}
