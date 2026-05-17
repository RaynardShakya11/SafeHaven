<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.Shelter" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null || !loggedUser.isAdmin()) {
        response.sendRedirect(request.getContextPath() + "/adminLogin");
        return;
    }
    String fullName = loggedUser.getFullName();
    List<Shelter> shelters = (List<Shelter>) request.getAttribute("shelters");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — Manage Shelters</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="sidebar-overlay" id="sidebarOverlay"></div>

    <nav class="navbar">
        <div style="display:flex;align-items:center;gap:.25rem;">
            <button class="hamburger-btn" id="hamburgerBtn" aria-label="Toggle menu"><i class="fa-solid fa-bars"></i></button>
            <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven Portal</div>
        </div>
        <div class="nav-links">
            <span class="nav-user"><i class="fa-solid fa-user-shield"></i> Welcome, <%= fullName %></span>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
        </div>
    </nav>

    <div class="dashboard-layout">
        <aside class="sidebar" id="sidebar">
            <div class="sidebar-brand"><i class="fa-solid fa-building-shield"></i> Administration</div>
            <nav class="sidebar-nav">
                <a href="${pageContext.request.contextPath}/dashboard" class="sidebar-link"><i class="fa-solid fa-chart-line"></i> Dashboard</a>
                <a href="${pageContext.request.contextPath}/manageUsers" class="sidebar-link"><i class="fa-solid fa-users-gear"></i> Manage Users</a>
                <a href="${pageContext.request.contextPath}/manageShelters" class="sidebar-link active"><i class="fa-solid fa-building-user"></i> Shelter Listings</a>
                <a href="${pageContext.request.contextPath}/verificationRequests" class="sidebar-link"><i class="fa-solid fa-clipboard-check"></i> Verification Requests</a>
                <a href="${pageContext.request.contextPath}/reports" class="sidebar-link"><i class="fa-solid fa-file-contract"></i> Reports</a>
            </nav>
        </aside>

        <main class="main-content">
            <h2 class="section-title">Manage Shelter Listings</h2>

            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %></div>
            <% } %>
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %></div>
            <% } %>

            <div class="section" style="margin-top:1.5rem;">
                <div class="section-header">
                    <h3><i class="fa-solid fa-building"></i> All Shelters Database</h3>
                    <% if (shelters != null) { %>
                        <span class="badge badge-info"><%= shelters.size() %> total</span>
                    <% } %>
                </div>
                <div class="table-wrapper">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Host Name</th>
                                <th>Property Name</th>
                                <th>Location</th>
                                <th>Status</th>
                                <th>Capacity</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (shelters != null && !shelters.isEmpty()) { for (Shelter shelter : shelters) { %>
                            <tr>
                                <td><strong><%= shelter.getProviderName() %></strong></td>
                                <td><%= shelter.getShelterName() %></td>
                                <td><i class="fa-solid fa-location-dot" style="color:var(--hud-gray);"></i> <%= shelter.getCity() != null ? shelter.getCity() : shelter.getAddress() %></td>
                                <td>
                                    <% if (shelter.isActive()) { %>
                                        <span class="badge badge-success"><i class="fa-solid fa-circle-check"></i> Active</span>
                                    <% } else { %>
                                        <span class="badge badge-warning"><i class="fa-solid fa-clock"></i> Pending</span>
                                    <% } %>
                                </td>
                                <td><span class="badge badge-info"><%= shelter.getTotalCapacity() %> beds</span></td>
                                <td>
                                    <div class="action-cell">
                                        <% if (!shelter.isActive()) { %>
                                        <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="approve">
                                            <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                            <button type="submit" class="btn btn-success btn-sm"><i class="fa-solid fa-check"></i> Approve</button>
                                        </form>
                                        <% } %>
                                        <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:inline;"
                                              onsubmit="return confirm('Permanently remove this shelter?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                            <button type="submit" class="btn btn-danger btn-sm"><i class="fa-solid fa-trash-can"></i> Remove</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                            <% } } else { %>
                            <tr>
                                <td colspan="6">
                                    <div class="empty-state">
                                        <i class="fa-solid fa-building-circle-xmark"></i>
                                        <p>No shelters found in the database.</p>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>

    <script>
        const hamburgerBtn = document.getElementById('hamburgerBtn');
        const sidebar = document.getElementById('sidebar');
        const overlay = document.getElementById('sidebarOverlay');
        function openSidebar() { sidebar.classList.add('open'); overlay.classList.add('active'); hamburgerBtn.querySelector('i').className = 'fa-solid fa-xmark'; }
        function closeSidebar() { sidebar.classList.remove('open'); overlay.classList.remove('active'); hamburgerBtn.querySelector('i').className = 'fa-solid fa-bars'; }
        hamburgerBtn.addEventListener('click', () => sidebar.classList.contains('open') ? closeSidebar() : openSidebar());
        overlay.addEventListener('click', closeSidebar);
        document.addEventListener('keydown', e => { if (e.key === 'Escape') closeSidebar(); });
        document.querySelectorAll('.sidebar-link').forEach(l => l.addEventListener('click', () => { if (window.innerWidth <= 992) closeSidebar(); }));
    </script>
</body>
</html>