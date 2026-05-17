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
import java.sql.SQLException;

/**
 * AdminActionServlet - Handles Admin actions like approving or removing shelters.
 */
@WebServlet("/AdminActionServlet")
public class AdminActionServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/adminLogin");
            return;
        }

        User loggedUser = (User) session.getAttribute("loggedUser");
        if (!loggedUser.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");

        if (action == null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        try {
            Connection conn = null;
            try {
                conn = DBConfig.getConnection();

                if ("approve".equals(action) || "reject".equals(action) || "delete".equals(action)) {
                    String shelterIDParam = request.getParameter("shelterID");
                    if (shelterIDParam == null || shelterIDParam.trim().isEmpty()) {
                        response.sendRedirect(request.getContextPath() + "/dashboard");
                        return;
                    }
                    int shelterID = Integer.parseInt(shelterIDParam.trim());

                    if ("approve".equals(action)) {
                        String sql = "UPDATE shelters SET isActive = TRUE WHERE shelterID = ?";
                        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                            stmt.setInt(1, shelterID);
                            stmt.executeUpdate();
                        }
                        response.sendRedirect(request.getContextPath() + "/verificationRequests?success=Shelter+approved+successfully.");
                    } else if ("reject".equals(action) || "delete".equals(action)) {
                        String sql = "DELETE FROM shelters WHERE shelterID = ?";
                        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                            stmt.setInt(1, shelterID);
                            stmt.executeUpdate();
                        }
                        if ("delete".equals(action)) {
                            response.sendRedirect(request.getContextPath() + "/manageShelters?success=Shelter+removed+successfully.");
                        } else {
                            response.sendRedirect(request.getContextPath() + "/verificationRequests?success=Shelter+request+rejected+and+removed.");
                        }
                    }
                } else if ("updateRole".equals(action) || "deleteUser".equals(action)) {
                    String userIDParam = request.getParameter("userID");
                    if (userIDParam == null || userIDParam.trim().isEmpty()) {
                        response.sendRedirect(request.getContextPath() + "/manageUsers");
                        return;
                    }
                    int userID = Integer.parseInt(userIDParam.trim());

                    if ("updateRole".equals(action)) {
                        String role = request.getParameter("role");
                        String sql = "UPDATE users SET role = ? WHERE userID = ?";
                        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                            stmt.setString(1, role);
                            stmt.setInt(2, userID);
                            stmt.executeUpdate();
                        }
                        response.sendRedirect(request.getContextPath() + "/manageUsers?success=User+role+updated.");
                    } else if ("deleteUser".equals(action)) {
                        // Prevent deleting oneself
                        if (userID == loggedUser.getUserID()) {
                            response.sendRedirect(request.getContextPath() + "/manageUsers?error=Cannot+delete+your+own+account.");
                            return;
                        }
                        String sql = "DELETE FROM users WHERE userID = ?";
                        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                            stmt.setInt(1, userID);
                            stmt.executeUpdate();
                        }
                        response.sendRedirect(request.getContextPath() + "/manageUsers?success=User+removed+successfully.");
                    }
                } else {
                    response.sendRedirect(request.getContextPath() + "/dashboard");
                }

            } finally {
                if (conn != null) conn.close();
            }

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Invalid+ID.");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Database+error+occurred.");
        }
    }
}
