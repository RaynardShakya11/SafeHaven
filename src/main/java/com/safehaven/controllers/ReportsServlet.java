package com.safehaven.controllers;

import com.safehaven.config.DBConfig;
import com.safehaven.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class ReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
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

        try (Connection conn = DBConfig.getConnection()) {

            // --- User stats ---
            int totalUsers   = queryInt(conn, "SELECT COUNT(*) FROM users");
            int totalMembers = queryInt(conn, "SELECT COUNT(*) FROM users WHERE role = 'Member'");
            int totalAdmins  = queryInt(conn, "SELECT COUNT(*) FROM users WHERE role = 'Admin'");
            int lockedUsers  = queryInt(conn, "SELECT COUNT(*) FROM users WHERE isLocked = TRUE");

            // --- Shelter stats ---
            int totalShelters   = queryInt(conn, "SELECT COUNT(*) FROM shelters");
            int activeShelters  = queryInt(conn, "SELECT COUNT(*) FROM shelters WHERE isActive = TRUE");
            int pendingShelters = queryInt(conn, "SELECT COUNT(*) FROM shelters WHERE isActive = FALSE");
            int totalBeds       = queryInt(conn, "SELECT COALESCE(SUM(totalCapacity), 0) FROM shelters WHERE isActive = TRUE");
            int availableBeds   = queryInt(conn, "SELECT COALESCE(SUM(currentAvailableBeds), 0) FROM shelters WHERE isActive = TRUE");

            // --- Request stats ---
            int totalRequests    = queryInt(conn, "SELECT COUNT(*) FROM requests");
            int pendingRequests  = queryInt(conn, "SELECT COUNT(*) FROM requests WHERE status = 'Pending'");
            int fulfilledRequests = queryInt(conn, "SELECT COUNT(*) FROM requests WHERE status = 'Fulfilled'");

            // Set attributes
            request.setAttribute("totalUsers",        totalUsers);
            request.setAttribute("totalMembers",      totalMembers);
            request.setAttribute("totalAdmins",       totalAdmins);
            request.setAttribute("lockedUsers",       lockedUsers);
            request.setAttribute("totalShelters",     totalShelters);
            request.setAttribute("activeShelters",    activeShelters);
            request.setAttribute("pendingShelters",   pendingShelters);
            request.setAttribute("totalBeds",         totalBeds);
            request.setAttribute("availableBeds",     availableBeds);
            request.setAttribute("totalRequests",     totalRequests);
            request.setAttribute("pendingRequests",   pendingRequests);
            request.setAttribute("fulfilledRequests", fulfilledRequests);

            request.getRequestDispatcher("/WEB-INF/pages/reports.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to load reports.");
            request.getRequestDispatcher("/WEB-INF/pages/reports.jsp").forward(request, response);
        }
    }

    /** Helper: run a COUNT/SUM query and return its single integer result. */
    private int queryInt(Connection conn, String sql) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }
}
