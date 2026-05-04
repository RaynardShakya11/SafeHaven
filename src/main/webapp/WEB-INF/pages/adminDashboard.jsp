<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.Shelter" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    String fullName = (loggedUser != null) ? loggedUser.getFullName() : "Admin";
    List<Shelter> unapprovedShelters = (List<Shelter>) request.getAttribute("unapprovedShelters");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven - Admin Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <!-- Top Navbar -->
    <nav class="navbar">
        <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven Portal</div>
        <div class="nav-links">
            <span class="nav-user"><i class="fa-solid fa-user-shield"></i> Welcome, <%= fullName %></span>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
        </div>
    </nav>

    <!-- Dashboard Layout with Sidebar -->
    <div class="dashboard-layout">
        <aside class="sidebar">
            <div class="sidebar-brand">
                <i class="fa-solid fa-building-shield"></i> Administration
            </div>
            <div class="sidebar-nav">
                <a href="#" class="sidebar-link active"><i class="fa-solid fa-chart-line"></i> Dashboard</a>
                <a href="#" class="sidebar-link"><i class="fa-solid fa-users-gear"></i> Manage Users</a>
                <a href="#" class="sidebar-link"><i class="fa-solid fa-building-user"></i> Shelter Listings</a>
                <a href="#" class="sidebar-link"><i class="fa-solid fa-clipboard-check"></i> Verification Requests</a>
                <a href="#" class="sidebar-link"><i class="fa-solid fa-file-contract"></i> Reports</a>
            </div>
        </aside>

        <main class="main-content">
            <h2 class="section-title">Dashboard Overview</h2>
            
            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %></div>
            <% } %>
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %></div>
            <% } %>

            <!-- Analytical Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon"><i class="fa-solid fa-building-circle-check"></i></div>
                    <div class="stat-content">
                        <div class="stat-label">Active Shelters</div>
                        <div class="stat-value"><%= (request.getAttribute("totalBeds") != null) ? request.getAttribute("totalBeds") : "0" %></div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background: #fef3c7; color: #d97706;"><i class="fa-solid fa-hourglass-half"></i></div>
                    <div class="stat-content">
                        <div class="stat-label">Pending Verification</div>
                        <div class="stat-value"><%= (request.getAttribute("pendingCount") != null) ? request.getAttribute("pendingCount") : "0" %></div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background: #e0e7ff; color: #4338ca;"><i class="fa-solid fa-people-roof"></i></div>
                    <div class="stat-content">
                        <div class="stat-label">Displaced Families</div>
                        <div class="stat-value"><%= (request.getAttribute("availableBeds") != null) ? request.getAttribute("availableBeds") : "0" %></div>
                    </div>
                </div>
            </div>

            <!-- Pending Verification Requests Table -->
            <div class="section">
                <h3><i class="fa-solid fa-list-check"></i> Pending Verification Requests</h3>
                <div class="table-wrapper">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Host Name</th>
                                <th>Property Name</th>
                                <th>Location</th>
                                <th>Capacity</th>
                                <th>Submitted On</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if (unapprovedShelters != null && !unapprovedShelters.isEmpty()) {
                                    for (Shelter shelter : unapprovedShelters) {
                            %>
                                            <tr>
                                                <td><strong><%= shelter.getProviderName() %></strong></td>
                                                <td><%= shelter.getShelterName() %></td>
                                                <td><i class="fa-solid fa-location-dot" style="color:var(--hud-gray);"></i> <%= shelter.getCity() != null ? shelter.getCity() : shelter.getAddress() %></td>
                                                <td><span class="badge badge-success"><%= shelter.getTotalCapacity() %> Beds</span></td>
                                                <td><%= shelter.getCreatedAt() %></td>
                                                <td>
                                                    <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:inline;">
                                                        <input type="hidden" name="action" value="approve">
                                                        <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                                        <button type="submit" class="btn btn-primary btn-sm"><i class="fa-solid fa-check"></i> Approve</button>
                                                    </form>
                                                    <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:inline;">
                                                        <input type="hidden" name="action" value="reject">
                                                        <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                                        <button type="submit" class="btn btn-danger btn-sm"><i class="fa-solid fa-xmark"></i> Reject</button>
                                                    </form>
                                                </td>
                                            </tr>
                            <%
                                    }
                                } else {
                            %>
                                    <tr>
                                        <td colspan="6" class="text-center" style="padding: 2rem;">
                                            <i class="fa-solid fa-clipboard-check" style="font-size: 3rem; color: #cbd5e1; margin-bottom: 1rem;"></i>
                                            <p class="text-muted" style="font-size: 16px;">No pending verification requests at this time.</p>
                                        </td>
                                    </tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>

        </main>
    </div>

</body>
</html>
