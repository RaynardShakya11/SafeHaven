package com.safehaven.controllers;

import com.safehaven.config.DBConfig;
import com.safehaven.model.Shelter;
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
import java.util.ArrayList;
import java.util.List;

public class VerificationRequestsServlet extends HttpServlet {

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
            List<Shelter> unapprovedShelters = getUnapprovedShelters(conn);
            request.setAttribute("unapprovedShelters", unapprovedShelters);
            request.setAttribute("pendingCount", unapprovedShelters.size());
            request.getRequestDispatcher("/WEB-INF/pages/verificationRequests.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to load verification requests.");
            request.getRequestDispatcher("/WEB-INF/pages/verificationRequests.jsp").forward(request, response);
        }
    }

    private List<Shelter> getUnapprovedShelters(Connection conn) throws SQLException {
        List<Shelter> list = new ArrayList<>();
        String sql = "SELECT s.*, u.fullName AS providerName FROM shelters s " +
                     "JOIN users u ON s.providerID = u.userID WHERE s.isActive = FALSE ORDER BY s.createdAt ASC";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Shelter s = new Shelter(
                    rs.getInt("shelterID"),
                    rs.getInt("providerID"),
                    rs.getString("shelterName"),
                    rs.getString("address"),
                    rs.getString("city"),
                    rs.getInt("totalCapacity"),
                    rs.getInt("currentAvailableBeds"),
                    rs.getBoolean("isActive"),
                    rs.getString("createdAt")
                );
                s.setProviderName(rs.getString("providerName"));
                list.add(s);
            }
        }
        return list;
    }
}
