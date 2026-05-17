<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.Shelter" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    String fullName = loggedUser.getFullName();
    List<Shelter> shelterList = (List<Shelter>) request.getAttribute("shelters");
    int totalProperties = (shelterList != null) ? shelterList.size() : 0;
    int availableSpaces = 0, pendingReview = 0;
    if (shelterList != null) { for (Shelter s : shelterList) { availableSpaces += s.getCurrentAvailableBeds(); if (!s.isActive()) pendingReview++; } }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — My Properties</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="sidebar-overlay" id="sidebarOverlay"></div>
    <nav class="navbar">
        <div style="display:flex;align-items:center;gap:.25rem;">
            <button class="hamburger-btn" id="hamburgerBtn" aria-label="Toggle menu">
                <i class="fa-solid fa-bars"></i>
            </button>
            <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven Host Portal</div>
        </div>
        <div class="nav-links">
            <span class="nav-user"><i class="fa-solid fa-circle-user"></i> Welcome, <%= fullName %></span>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
        </div>
    </nav>

    <div class="dashboard-layout">
        <aside class="sidebar" id="sidebar">
            <div class="sidebar-brand"><i class="fa-solid fa-hand-holding-heart"></i> Host Control Panel</div>
            <nav class="sidebar-nav">
                <a href="${pageContext.request.contextPath}/dashboard" class="sidebar-link active"><i class="fa-solid fa-house-circle-check"></i> My Properties</a>
                <a href="${pageContext.request.contextPath}/bookingRequests" class="sidebar-link"><i class="fa-solid fa-bell-concierge"></i> Booking Requests</a>
                <hr class="sidebar-divider">
                <a href="${pageContext.request.contextPath}/profile" class="sidebar-link"><i class="fa-solid fa-id-card"></i> Profile Settings</a>
            </nav>
        </aside>

        <main class="main-content">
            <h2 class="section-title">Host Dashboard</h2>

            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %></div>
            <% } %>
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %></div>
            <% } %>

            <!-- Stats -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon"><i class="fa-solid fa-building"></i></div>
                    <div class="stat-content"><div class="stat-label">Total Properties</div><div class="stat-value"><%= totalProperties %></div></div>
                </div>
                <div class="stat-card" style="border-top-color:#16a34a;">
                    <div class="stat-icon" style="background:#dcfce7;color:#16a34a;"><i class="fa-solid fa-bed"></i></div>
                    <div class="stat-content"><div class="stat-label">Available Spaces</div><div class="stat-value"><%= availableSpaces %></div></div>
                </div>
                <div class="stat-card" style="border-top-color:#d97706;">
                    <div class="stat-icon" style="background:#fef3c7;color:#d97706;"><i class="fa-solid fa-hourglass-half"></i></div>
                    <div class="stat-content"><div class="stat-label">Pending Review</div><div class="stat-value"><%= pendingReview %></div></div>
                </div>
            </div>

            <!-- Register Property Form -->
            <div class="form-card mb-3" style="border-top:4px solid var(--hud-blue);margin-bottom:2rem;">
                <h3><i class="fa-solid fa-plus-circle" style="color:var(--hud-blue);"></i> Register a New Property</h3>
                <p class="text-muted" style="margin-bottom:1.5rem;font-size:14px;">List your property to provide temporary shelter for disaster victims.</p>
                <form action="${pageContext.request.contextPath}/ShelterServlet" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="providerID" value="<%= loggedUser.getUserID() %>">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="shelterName">Property Title</label>
                            <input type="text" id="shelterName" name="shelterName" placeholder="e.g. Hope Community Shelter" required>
                        </div>
                        <div class="form-group">
                            <label for="contactNumber">Contact Number</label>
                            <input type="text" id="contactNumber" name="contactNumber" placeholder="Your best contact number" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="address">Location / Address</label>
                        <input type="text" id="address" name="address" placeholder="Full street address and city" required>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="totalCapacity">Maximum Capacity (People/Beds)</label>
                            <input type="number" id="totalCapacity" name="totalCapacity" min="1" placeholder="0" required>
                        </div>
                        <div class="form-group">
                            <label for="currentAvailableBeds">Available Rooms / Spaces</label>
                            <input type="number" id="currentAvailableBeds" name="currentAvailableBeds" min="0" placeholder="0" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="propertyImages">Property Images (Upload)</label>
                        <input type="file" id="propertyImages" name="propertyImages" accept="image/*" multiple style="padding:.5rem;cursor:pointer;">
                    </div>
                    <div style="margin-top:1.25rem;">
                        <button type="submit" class="btn btn-primary"><i class="fa-solid fa-paper-plane"></i> Submit Listing for Verification</button>
                    </div>
                </form>
            </div>

            <!-- Property Listings Table -->
            <div class="section">
                <div class="section-header">
                    <h3><i class="fa-solid fa-list-ul"></i> My Property Listings</h3>
                    <% if (totalProperties > 0) { %><span class="badge badge-info"><%= totalProperties %> listing<%= totalProperties != 1 ? "s" : "" %></span><% } %>
                </div>
                <div class="table-wrapper">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Property Title</th><th>Location</th><th>Capacity</th>
                                <th>Available Spaces</th><th>Status</th><th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (shelterList != null && !shelterList.isEmpty()) { for (Shelter shelter : shelterList) { %>
                            <tr>
                                <td><strong><%= shelter.getShelterName() %></strong></td>
                                <td><i class="fa-solid fa-location-dot" style="color:var(--hud-gray);"></i> <%= shelter.getAddress() %></td>
                                <td><%= shelter.getTotalCapacity() %> beds</td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/ShelterServlet" method="post" class="action-cell" style="flex-wrap:nowrap;">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                        <input type="number" name="currentAvailableBeds" value="<%= shelter.getCurrentAvailableBeds() %>" class="input-sm" min="0" max="<%= shelter.getTotalCapacity() %>">
                                        <button type="submit" class="btn btn-primary btn-sm"><i class="fa-solid fa-rotate"></i> Update</button>
                                    </form>
                                </td>
                                <td>
                                    <% if (!shelter.isActive()) { %>
                                        <span class="badge badge-warning"><i class="fa-solid fa-clock"></i> Pending</span>
                                    <% } else if (shelter.getCurrentAvailableBeds() == 0) { %>
                                        <span class="badge badge-danger"><i class="fa-solid fa-ban"></i> Full</span>
                                    <% } else { %>
                                        <span class="badge badge-success"><i class="fa-solid fa-check-circle"></i> Available</span>
                                    <% } %>
                                </td>
                                <td>
                                    <div class="action-cell">
                                        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline btn-sm" style="color:var(--hud-navy);border-color:var(--hud-border);"><i class="fa-solid fa-eye"></i> View</a>
                                    </div>
                                </td>
                            </tr>
                            <% } } else { %>
                            <tr>
                                <td colspan="6">
                                    <div class="empty-state">
                                        <i class="fa-solid fa-building-circle-xmark"></i>
                                        <p>You have no active properties listed yet.</p>
                                        <p class="text-sm text-muted mt-1">Use the form above to register your first property.</p>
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
