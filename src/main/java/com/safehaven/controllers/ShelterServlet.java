package com.safehaven.controllers;

import com.safehaven.config.DBConfig;
import com.safehaven.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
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
 * ShelterServlet — handles all shelter CRUD operations.
 *
 * POST actions (via hidden "action" field):
 *   "add"    → Member submits a new property listing (stored as pending, isActive=0)
 *   "update" → Member updates available beds for their own shelter
 *   "delete" → Admin-only: deletes a shelter
 *
 * Auth: reads loggedUser (User object) from session, consistent with the rest of the app.
 */
@WebServlet("/ShelterServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize       = 5 * 1024 * 1024,  // 5 MB per file
    maxRequestSize    = 20 * 1024 * 1024  // 20 MB total
)
public class ShelterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // -----------------------------------------------------------------------
    // POST — main entry point
    // -----------------------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Auth check — uses loggedUser (User object), consistent with DashboardServlet
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User loggedUser = (User) session.getAttribute("loggedUser");
        String action   = request.getParameter("action");

        if (action == null || action.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        switch (action.trim()) {
            case "add":
                handleAddShelter(request, response, loggedUser);
                break;

            case "update":
                handleUpdateShelter(request, response, loggedUser);
                break;

            case "delete":
                if (!loggedUser.isAdmin()) {
                    response.sendRedirect(request.getContextPath() + "/dashboard");
                    return;
                }
                handleDeleteShelter(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    // -----------------------------------------------------------------------
    // ADD — Member submits a new property listing
    // -----------------------------------------------------------------------
    /**
     * Inserts a new shelter with isActive = 0 (pending admin verification).
     * Required form fields: shelterName, contactNumber, address, totalCapacity, currentAvailableBeds
     * Optional: providerID hidden field (falls back to loggedUser.getUserID())
     */
    private void handleAddShelter(HttpServletRequest request, HttpServletResponse response,
                                  User loggedUser)
            throws ServletException, IOException {

        String shelterName        = request.getParameter("shelterName");
        String contactNumber      = request.getParameter("contactNumber");
        String address            = request.getParameter("address");
        String totalCapacityParam = request.getParameter("totalCapacity");
        String availableBedsParam = request.getParameter("currentAvailableBeds");

        // --- Validation ---
        if (isNullOrEmpty(shelterName) || isNullOrEmpty(address) ||
            isNullOrEmpty(totalCapacityParam) || isNullOrEmpty(availableBedsParam)) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Please+fill+all+required+fields.");
            return;
        }

        int totalCap, availableBeds;
        try {
            totalCap      = Integer.parseInt(totalCapacityParam.trim());
            availableBeds = Integer.parseInt(availableBedsParam.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Capacity+values+must+be+valid+numbers.");
            return;
        }

        if (totalCap <= 0) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Maximum+capacity+must+be+at+least+1.");
            return;
        }
        if (availableBeds < 0) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Available+spaces+cannot+be+negative.");
            return;
        }
        if (availableBeds > totalCap) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Available+spaces+cannot+exceed+maximum+capacity.");
            return;
        }

        // providerID: use loggedUser as the authoritative source
        int providerID = loggedUser.getUserID();

        // --- Insert into database ---
        try (Connection conn = DBConfig.getConnection()) {
            // Check if the user already has a shelter with the same name
            String checkSql = "SELECT COUNT(*) FROM shelters WHERE providerID = ? AND shelterName = ?";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setInt(1, providerID);
                checkStmt.setString(2, shelterName.trim());
                ResultSet rs = checkStmt.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    response.sendRedirect(request.getContextPath() +
                        "/dashboard?error=You+already+have+a+property+with+this+name.");
                    return;
                }
            }

            // Insert with isActive = 0 → goes to admin Pending Verification queue
            String insertSql =
                "INSERT INTO shelters (providerID, shelterName, address, city, " +
                "totalCapacity, currentAvailableBeds, isActive, createdAt) " +
                "VALUES (?, ?, ?, '', ?, ?, 0, NOW())";

            try (PreparedStatement stmt = conn.prepareStatement(insertSql)) {
                stmt.setInt(1, providerID);
                stmt.setString(2, shelterName.trim());
                stmt.setString(3, address.trim());
                stmt.setInt(4, totalCap);
                stmt.setInt(5, availableBeds);
                stmt.executeUpdate();
            }

            // Redirect back to dashboard with success message
            response.sendRedirect(request.getContextPath() +
                "/dashboard?success=Your+property+has+been+submitted+for+admin+verification.");

        } catch (SQLException e) {
            e.printStackTrace();
            String errorMsg = e.getMessage() != null ? e.getMessage().replace(" ", "+").replace("\n", "") : "Unknown+DB+Error";
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Database+error:+" + errorMsg);
        }
    }

    // -----------------------------------------------------------------------
    // UPDATE — Member adjusts available beds for their own shelter
    // -----------------------------------------------------------------------
    private void handleUpdateShelter(HttpServletRequest request, HttpServletResponse response,
                                     User loggedUser)
            throws ServletException, IOException {

        String shelterIDParam     = request.getParameter("shelterID");
        String availableBedsParam = request.getParameter("currentAvailableBeds");

        if (isNullOrEmpty(shelterIDParam) || isNullOrEmpty(availableBedsParam)) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Missing+required+fields+for+update.");
            return;
        }

        int shelterID, availableBeds;
        try {
            shelterID     = Integer.parseInt(shelterIDParam.trim());
            availableBeds = Integer.parseInt(availableBedsParam.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Invalid+number+values.");
            return;
        }

        if (availableBeds < 0) {
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Available+spaces+cannot+be+negative.");
            return;
        }

        try (Connection conn = DBConfig.getConnection()) {
            // Members can only update their own shelters (providerID guard)
            String sql = "UPDATE shelters SET currentAvailableBeds = ? " +
                         "WHERE shelterID = ? AND providerID = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, availableBeds);
                stmt.setInt(2, shelterID);
                stmt.setInt(3, loggedUser.getUserID());
                int rows = stmt.executeUpdate();
                if (rows == 0) {
                    response.sendRedirect(request.getContextPath() +
                        "/dashboard?error=Update+failed.+Property+not+found+or+access+denied.");
                    return;
                }
            }
            response.sendRedirect(request.getContextPath() +
                "/dashboard?success=Available+spaces+updated+successfully.");

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() +
                "/dashboard?error=Database+error.+Please+try+again.");
        }
    }

    // -----------------------------------------------------------------------
    // DELETE — Admin only
    // -----------------------------------------------------------------------
    private void handleDeleteShelter(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String shelterIDParam = request.getParameter("shelterID");

        if (isNullOrEmpty(shelterIDParam)) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Shelter+ID+required.");
            return;
        }

        try {
            int shelterID = Integer.parseInt(shelterIDParam.trim());

            try (Connection conn = DBConfig.getConnection()) {
                String sql = "DELETE FROM shelters WHERE shelterID = ?";
                try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                    stmt.setInt(1, shelterID);
                    stmt.executeUpdate();
                }
            }
            response.sendRedirect(request.getContextPath() +
                "/manageShelters?success=Shelter+removed+successfully.");

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Invalid+shelter+ID.");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Database+error.");
        }
    }

    // -----------------------------------------------------------------------
    // Utility
    // -----------------------------------------------------------------------
    private boolean isNullOrEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}
