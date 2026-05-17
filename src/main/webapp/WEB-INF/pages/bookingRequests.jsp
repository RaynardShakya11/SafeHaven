<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    String fullName = loggedUser.getFullName();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — Booking Requests</title>
    <meta name="description" content="View and manage shelter booking requests on the SafeHaven Host Portal.">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="sidebar-overlay" id="sidebarOverlay"></div>

    <!-- Navbar -->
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
        <!-- Sidebar -->
        <aside class="sidebar" id="sidebar">
            <div class="sidebar-brand"><i class="fa-solid fa-hand-holding-heart"></i> Host Control Panel</div>
            <nav class="sidebar-nav">
                <a href="${pageContext.request.contextPath}/dashboard" class="sidebar-link"><i class="fa-solid fa-house-circle-check"></i> My Properties</a>
                <a href="${pageContext.request.contextPath}/bookingRequests" class="sidebar-link active"><i class="fa-solid fa-bell-concierge"></i> Booking Requests</a>
                <hr class="sidebar-divider">
                <a href="${pageContext.request.contextPath}/profile" class="sidebar-link"><i class="fa-solid fa-id-card"></i> Profile Settings</a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <h2 class="section-title">Booking Requests</h2>

            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getAttribute("error") %></div>
            <% } %>
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getAttribute("success") %></div>
            <% } %>

            <!-- Stats Row -->
            <div class="stats-grid">
                <div class="stat-card" style="border-top-color:#d97706;">
                    <div class="stat-icon" style="background:#fef3c7;color:#d97706;"><i class="fa-solid fa-clock"></i></div>
                    <div class="stat-content"><div class="stat-label">Pending</div><div class="stat-value">0</div></div>
                </div>
                <div class="stat-card" style="border-top-color:#16a34a;">
                    <div class="stat-icon" style="background:#dcfce7;color:#16a34a;"><i class="fa-solid fa-circle-check"></i></div>
                    <div class="stat-content"><div class="stat-label">Confirmed</div><div class="stat-value">0</div></div>
                </div>
                <div class="stat-card" style="border-top-color:#dc2626;">
                    <div class="stat-icon" style="background:#fee2e2;color:#dc2626;"><i class="fa-solid fa-circle-xmark"></i></div>
                    <div class="stat-content"><div class="stat-label">Declined</div><div class="stat-value">0</div></div>
                </div>
            </div>

            <!-- Filter / Search Bar -->
            <div class="form-card mb-3" style="margin-bottom:1.5rem;padding:1.25rem 1.5rem;">
                <div style="display:flex;gap:1rem;align-items:flex-end;flex-wrap:wrap;">
                    <div class="form-group" style="margin-bottom:0;flex:1;min-width:180px;">
                        <label for="filterProperty">Filter by Property</label>
                        <select id="filterProperty">
                            <option value="">All Properties</option>
                        </select>
                    </div>
                    <div class="form-group" style="margin-bottom:0;flex:1;min-width:160px;">
                        <label for="filterStatus">Filter by Status</label>
                        <select id="filterStatus">
                            <option value="">All Statuses</option>
                            <option value="pending">Pending</option>
                            <option value="confirmed">Confirmed</option>
                            <option value="declined">Declined</option>
                        </select>
                    </div>
                    <div class="form-group" style="margin-bottom:0;flex:1;min-width:180px;">
                        <label for="searchGuest">Search Guest</label>
                        <input type="text" id="searchGuest" placeholder="Guest name or contact...">
                    </div>
                    <button class="btn btn-primary btn-sm" style="height:42px;align-self:flex-end;">
                        <i class="fa-solid fa-magnifying-glass"></i> Search
                    </button>
                </div>
            </div>

            <!-- Booking Requests Table -->
            <div class="section">
                <div class="section-header">
                    <h3><i class="fa-solid fa-calendar-days"></i> All Booking Requests</h3>
                    <div style="display:flex;gap:.5rem;flex-wrap:wrap;">
                        <span class="badge badge-warning"><i class="fa-solid fa-clock"></i> 0 Pending</span>
                        <span class="badge badge-success"><i class="fa-solid fa-check"></i> 0 Confirmed</span>
                    </div>
                </div>

                <div class="table-wrapper">
                    <table class="data-table" id="bookingsTable">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Guest Name</th>
                                <th>Property</th>
                                <th>Check-in</th>
                                <th>Check-out</th>
                                <th>Guests</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <!-- No bookings yet — show empty state -->
                            <tr id="emptyRow">
                                <td colspan="8">
                                    <div class="empty-state">
                                        <i class="fa-solid fa-calendar-circle-exclamation"></i>
                                        <p>No booking requests yet.</p>
                                        <p class="text-sm text-muted mt-1">Once guests request your properties, they will appear here.</p>
                                    </div>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <!-- Pagination placeholder -->
                <div style="display:flex;justify-content:space-between;align-items:center;margin-top:1.5rem;flex-wrap:wrap;gap:.75rem;">
                    <p class="text-muted text-sm">Showing 0 of 0 requests</p>
                    <div style="display:flex;gap:.5rem;">
                        <button class="btn btn-outline btn-sm" style="color:var(--hud-navy);border-color:var(--hud-border);" disabled>
                            <i class="fa-solid fa-chevron-left"></i> Previous
                        </button>
                        <button class="btn btn-outline btn-sm" style="color:var(--hud-navy);border-color:var(--hud-border);" disabled>
                            Next <i class="fa-solid fa-chevron-right"></i>
                        </button>
                    </div>
                </div>
            </div>

            <!-- Info Banner -->
            <div class="alert alert-info mt-2" style="margin-top:1.5rem;">
                <i class="fa-solid fa-circle-info"></i>
                <span>Booking management is coming soon. You will be able to accept or decline requests, communicate with guests, and track occupancy in real time.</span>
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
