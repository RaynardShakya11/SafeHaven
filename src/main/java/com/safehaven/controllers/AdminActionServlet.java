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
        String shelterIDParam = request.getParameter("shelterID");

        if (action == null || shelterIDParam == null || shelterIDParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        try {
            int shelterID = Integer.parseInt(shelterIDParam.trim());
            Connection conn = null;

            try {
                conn = DBConfig.getConnection();

                if ("approve".equals(action)) {
                    String sql = "UPDATE shelters SET isActive = TRUE WHERE shelterID = ?";
                    try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                        stmt.setInt(1, shelterID);
                        stmt.executeUpdate();
                    }
                    response.sendRedirect(request.getContextPath() + "/dashboard?success=Shelter+approved+successfully.");
                } else if ("reject".equals(action)) {
                    String sql = "DELETE FROM shelters WHERE shelterID = ?";
                    try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                        stmt.setInt(1, shelterID);
                        stmt.executeUpdate();
                    }
                    response.sendRedirect(request.getContextPath() + "/dashboard?success=Shelter+request+rejected+and+removed.");
                } else {
                    response.sendRedirect(request.getContextPath() + "/dashboard");
                }

            } finally {
                if (conn != null) conn.close();
            }

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Invalid+shelter+ID.");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Database+error+occurred.");
        }
    }
}
