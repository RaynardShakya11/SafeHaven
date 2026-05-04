package com.safehaven.controllers;

import com.safehaven.config.DBConfig;
import com.safehaven.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * AdminLoginServlet - Handles admin authentication for SafeHaven.
 */
@WebServlet("/adminLogin")
public class AdminLoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int MAX_FAILED_ATTEMPTS = 5;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("loggedUser") != null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email    = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Email and password are required.");
            request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBConfig.getConnection();

            String sql = "SELECT userID, fullName, email, password, phone, role, failedAttempts, isLocked " +
                         "FROM users WHERE email = ?";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, email.trim());
            rs = stmt.executeQuery();

            if (rs.next()) {
                boolean isLocked     = rs.getBoolean("isLocked");
                int failedAttempts   = rs.getInt("failedAttempts");
                String storedPassword = rs.getString("password");
                String role = rs.getString("role");

                if (isLocked) {
                    request.setAttribute("error", "Your account has been temporarily locked.");
                    request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);
                    return;
                }

                // Prevent Member login through Admin portal
                if (!"Admin".equalsIgnoreCase(role)) {
                    request.setAttribute("error", "Unauthorized. Only administrators can use this portal.");
                    request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);
                    return;
                }

                if (storedPassword.equals(password)) {
                    resetFailedAttempts(conn, email.trim());

                    HttpSession session = request.getSession(true);
                    
                    User loggedUser = new User();
                    loggedUser.setUserID(rs.getInt("userID"));
                    loggedUser.setFullName(rs.getString("fullName"));
                    loggedUser.setEmail(rs.getString("email"));
                    loggedUser.setRole(rs.getString("role"));
                    loggedUser.setPhone(rs.getString("phone"));

                    session.setAttribute("loggedUser", loggedUser);
                    session.setMaxInactiveInterval(30 * 60);

                    response.sendRedirect(request.getContextPath() + "/dashboard");
                } else {
                    int newAttempts = failedAttempts + 1;
                    updateFailedAttempts(conn, email.trim(), newAttempts);

                    if (newAttempts >= MAX_FAILED_ATTEMPTS) {
                        lockAccount(conn, email.trim());
                        request.setAttribute("error", "Your account has been locked after " + MAX_FAILED_ATTEMPTS + " failed attempts.");
                    } else {
                        request.setAttribute("error", "Invalid credentials. " + (MAX_FAILED_ATTEMPTS - newAttempts) + " attempt(s) remaining.");
                    }
                    request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);
                }

            } else {
                request.setAttribute("error", "Invalid credentials. Please try again.");
                request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Something went wrong. Please try again later.");
            request.getRequestDispatcher("/WEB-INF/pages/adminLogin.jsp").forward(request, response);

        } finally {
            try { if (rs   != null) rs.close();   } catch (SQLException ignored) {}
            try { if (stmt != null) stmt.close();  } catch (SQLException ignored) {}
            try { if (conn != null) conn.close();  } catch (SQLException ignored) {}
        }
    }

    private void updateFailedAttempts(Connection conn, String email, int attempts) throws SQLException {
        String sql = "UPDATE users SET failedAttempts = ? WHERE email = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, attempts);
            stmt.setString(2, email);
            stmt.executeUpdate();
        }
    }

    private void lockAccount(Connection conn, String email) throws SQLException {
        String sql = "UPDATE users SET isLocked = TRUE WHERE email = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            stmt.executeUpdate();
        }
    }

    private void resetFailedAttempts(Connection conn, String email) throws SQLException {
        String sql = "UPDATE users SET failedAttempts = 0, isLocked = FALSE WHERE email = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            stmt.executeUpdate();
        }
    }
}
