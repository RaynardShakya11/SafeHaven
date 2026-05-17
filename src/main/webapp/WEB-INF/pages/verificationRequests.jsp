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
    List<Shelter> unapprovedShelters = (List<Shelter>) request.getAttribute("unapprovedShelters");
    int pendingCount = (unapprovedShelters != null) ? unapprovedShelters.size() : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — Verification Requests</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        :root {
            --hud-navy:#1e3a5f; --hud-blue:#2563eb; --hud-teal:#0891b2;
            --hud-green:#16a34a; --hud-amber:#d97706; --hud-red:#dc2626;
            --hud-border:#e2e8f0; --hud-bg:#f8fafc; --hud-gray:#64748b;
            --hud-light:#f1f5f9; --hud-white:#ffffff;
        }
        *{box-sizing:border-box;margin:0;padding:0;}
        body{font-family:'Inter',sans-serif;background:var(--hud-bg);color:#1e293b;}

        .navbar{background:var(--hud-navy);color:white;display:flex;align-items:center;justify-content:space-between;padding:.75rem 1.5rem;position:sticky;top:0;z-index:200;box-shadow:0 2px 8px rgba(0,0,0,.25);}
        .nav-brand{font-size:1.15rem;font-weight:700;display:flex;align-items:center;gap:.5rem;}
        .nav-brand i{color:#60a5fa;}
        .nav-links{display:flex;align-items:center;gap:1rem;}
        .nav-user{font-size:.85rem;color:#cbd5e1;display:flex;align-items:center;gap:.4rem;}
        .hamburger-btn{background:none;border:none;color:white;font-size:1.25rem;cursor:pointer;padding:.35rem;border-radius:6px;transition:background .2s;}
        .hamburger-btn:hover{background:rgba(255,255,255,.1);}

        .dashboard-layout{display:flex;min-height:calc(100vh - 54px);}

        .sidebar{width:240px;min-width:240px;background:var(--hud-white);border-right:1px solid var(--hud-border);display:flex;flex-direction:column;padding:1.5rem 0;position:sticky;top:54px;height:calc(100vh - 54px);overflow-y:auto;}
        .sidebar-brand{font-size:.8rem;font-weight:700;color:var(--hud-gray);text-transform:uppercase;letter-spacing:.08em;padding:0 1.25rem .75rem;border-bottom:1px solid var(--hud-border);margin-bottom:.75rem;display:flex;align-items:center;gap:.4rem;}
        .sidebar-nav{display:flex;flex-direction:column;gap:.15rem;padding:0 .75rem;}
        .sidebar-link{display:flex;align-items:center;gap:.65rem;padding:.6rem .9rem;border-radius:8px;color:var(--hud-gray);text-decoration:none;font-size:.875rem;font-weight:500;transition:all .18s ease;}
        .sidebar-link:hover{background:var(--hud-light);color:var(--hud-navy);}
        .sidebar-link.active{background:#eff6ff;color:var(--hud-blue);font-weight:600;}
        .sidebar-link.active i{color:var(--hud-blue);}
        .sidebar-link i{width:18px;text-align:center;font-size:.9rem;}
        .sidebar-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,.45);z-index:150;}
        .sidebar-overlay.active{display:block;}

        .main-content{flex:1;padding:2rem;overflow-x:hidden;}

        .section-title{font-size:1.5rem;font-weight:700;color:var(--hud-navy);margin-bottom:1.5rem;display:flex;align-items:center;gap:.6rem;}
        .section-title::after{content:'';flex:1;height:2px;background:linear-gradient(90deg,var(--hud-border),transparent);margin-left:.75rem;}

        .alert{padding:.85rem 1.1rem;border-radius:10px;margin-bottom:1.25rem;display:flex;align-items:center;gap:.6rem;font-size:.9rem;font-weight:500;}
        .alert-error{background:#fef2f2;color:#b91c1c;border:1px solid #fecaca;}
        .alert-success{background:#f0fdf4;color:#15803d;border:1px solid #bbf7d0;}

        /* Hero banner */
        .pending-hero{background:linear-gradient(135deg,#1e3a5f 0%,#2563eb 100%);border-radius:16px;padding:2rem 2rem 2rem 2.5rem;display:flex;align-items:center;justify-content:space-between;gap:1.5rem;margin-bottom:1.75rem;box-shadow:0 8px 32px rgba(37,99,235,.2);}
        .pending-hero-text h3{font-size:1.2rem;font-weight:700;color:white;margin-bottom:.3rem;}
        .pending-hero-text p{font-size:.875rem;color:#bfdbfe;max-width:400px;}
        .pending-count-badge{background:rgba(255,255,255,.15);border:2px solid rgba(255,255,255,.3);border-radius:16px;padding:1rem 1.5rem;text-align:center;backdrop-filter:blur(8px);}
        .pending-count-badge .count-num{font-size:2.5rem;font-weight:900;color:white;line-height:1;}
        .pending-count-badge .count-label{font-size:.75rem;color:#bfdbfe;text-transform:uppercase;letter-spacing:.05em;margin-top:.2rem;}

        .section{background:var(--hud-white);border:1px solid var(--hud-border);border-radius:14px;overflow:hidden;box-shadow:0 1px 6px rgba(0,0,0,.04);}
        .section-header{display:flex;align-items:center;justify-content:space-between;padding:1rem 1.5rem;border-bottom:1px solid var(--hud-border);background:#fafbfc;flex-wrap:wrap;gap:.5rem;}
        .section-header h3{font-size:.95rem;font-weight:700;color:var(--hud-navy);display:flex;align-items:center;gap:.5rem;}
        .table-wrapper{overflow-x:auto;}
        .data-table{width:100%;border-collapse:collapse;font-size:.875rem;}
        .data-table thead{background:#f8fafc;}
        .data-table th{padding:.75rem 1.1rem;text-align:left;font-size:.75rem;font-weight:700;color:var(--hud-gray);text-transform:uppercase;letter-spacing:.06em;border-bottom:1px solid var(--hud-border);white-space:nowrap;}
        .data-table td{padding:.9rem 1.1rem;border-bottom:1px solid #f1f5f9;vertical-align:middle;}
        .data-table tr:last-child td{border-bottom:none;}
        .data-table tr:hover td{background:#f8fafc;}

        .badge{display:inline-flex;align-items:center;gap:.3rem;padding:.22rem .65rem;border-radius:20px;font-size:.72rem;font-weight:600;white-space:nowrap;}
        .badge-success{background:#dcfce7;color:var(--hud-green);}
        .badge-warning{background:#fef3c7;color:var(--hud-amber);}
        .badge-info{background:#eff6ff;color:var(--hud-blue);}

        .action-cell{display:flex;align-items:center;gap:.4rem;flex-wrap:wrap;}
        .btn{display:inline-flex;align-items:center;gap:.4rem;padding:.45rem .9rem;border-radius:7px;font-size:.8rem;font-weight:600;cursor:pointer;border:none;transition:all .18s;text-decoration:none;font-family:inherit;white-space:nowrap;}
        .btn-sm{padding:.35rem .75rem;font-size:.78rem;}
        .btn-success{background:#dcfce7;color:var(--hud-green);}
        .btn-success:hover{background:var(--hud-green);color:white;}
        .btn-danger{background:#fee2e2;color:var(--hud-red);}
        .btn-danger:hover{background:var(--hud-red);color:white;}
        .btn-outline{background:transparent;color:var(--hud-navy);border:1.5px solid var(--hud-border);}
        .btn-outline:hover{background:var(--hud-light);}

        .shelter-name{font-weight:600;color:#1e293b;font-size:.9rem;}
        .shelter-addr{font-size:.78rem;color:var(--hud-gray);margin-top:2px;}

        .empty-state{text-align:center;padding:4rem 2rem;}
        .empty-state i{font-size:3rem;color:#86efac;display:block;margin-bottom:1rem;}
        .empty-state h3{font-size:1.05rem;font-weight:700;color:var(--hud-navy);margin-bottom:.5rem;}
        .empty-state p{color:var(--hud-gray);font-size:.88rem;}

        @media(max-width:992px){
            .sidebar{position:fixed;top:0;left:-260px;height:100vh;z-index:300;transition:left .3s ease;padding-top:1rem;}
            .sidebar.open{left:0;}
            .pending-hero{flex-direction:column;align-items:flex-start;}
        }
        @media(max-width:600px){
            .main-content{padding:1.25rem;}
        }
    </style>
</head>
<body>
<div class="sidebar-overlay" id="sidebarOverlay"></div>

<!-- Navbar -->
<nav class="navbar">
    <div style="display:flex;align-items:center;gap:.25rem;">
        <button class="hamburger-btn" id="hamburgerBtn" aria-label="Toggle menu"><i class="fa-solid fa-bars"></i></button>
        <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven Portal</div>
    </div>
    <div class="nav-links">
        <span class="nav-user"><i class="fa-solid fa-user-shield"></i> <%= fullName %></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"
           style="color:#e2e8f0;border-color:rgba(255,255,255,.25);">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </a>
    </div>
</nav>

<div class="dashboard-layout">
    <!-- Sidebar -->
    <aside class="sidebar" id="sidebar">
        <div class="sidebar-brand"><i class="fa-solid fa-building-shield"></i> Administration</div>
        <nav class="sidebar-nav">
            <a href="${pageContext.request.contextPath}/dashboard"            class="sidebar-link"><i class="fa-solid fa-chart-line"></i> Dashboard</a>
            <a href="${pageContext.request.contextPath}/manageUsers"          class="sidebar-link"><i class="fa-solid fa-users-gear"></i> Manage Users</a>
            <a href="${pageContext.request.contextPath}/manageShelters"       class="sidebar-link"><i class="fa-solid fa-building-user"></i> Shelter Listings</a>
            <a href="${pageContext.request.contextPath}/verificationRequests" class="sidebar-link active"><i class="fa-solid fa-clipboard-check"></i> Verification Requests</a>
            <a href="${pageContext.request.contextPath}/reports"              class="sidebar-link"><i class="fa-solid fa-file-contract"></i> Reports</a>
        </nav>
    </aside>

    <!-- Main -->
    <main class="main-content">
        <h2 class="section-title"><i class="fa-solid fa-clipboard-check"></i> Verification Requests</h2>

        <% if (request.getParameter("error") != null) { %>
            <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %></div>
        <% } %>
        <% if (request.getParameter("success") != null) { %>
            <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %></div>
        <% } %>

        <!-- Hero banner -->
        <div class="pending-hero">
            <div class="pending-hero-text">
                <h3><i class="fa-solid fa-hourglass-half"></i> Shelter Verification Queue</h3>
                <p>Review each submitted shelter listing below. Approve to make it publicly visible or reject to remove it from the system.</p>
            </div>
            <div class="pending-count-badge">
                <div class="count-num"><%= pendingCount %></div>
                <div class="count-label">Awaiting Review</div>
            </div>
        </div>

        <!-- Table -->
        <div class="section">
            <div class="section-header">
                <h3><i class="fa-solid fa-list-check"></i> Pending Shelter Applications</h3>
                <% if (pendingCount > 0) { %>
                    <span class="badge badge-warning"><i class="fa-solid fa-clock"></i> <%= pendingCount %> pending</span>
                <% } else { %>
                    <span class="badge badge-success"><i class="fa-solid fa-check-double"></i> All clear</span>
                <% } %>
            </div>
            <div class="table-wrapper">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Shelter Details</th>
                            <th>Host</th>
                            <th>Location</th>
                            <th>Capacity</th>
                            <th>Submitted</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (unapprovedShelters != null && !unapprovedShelters.isEmpty()) {
                           int rowNum = 0;
                           for (Shelter shelter : unapprovedShelters) {
                               rowNum++;
                    %>
                    <tr>
                        <td style="color:var(--hud-gray);font-size:.78rem;"><%= rowNum %></td>
                        <td>
                            <div class="shelter-name"><%= shelter.getShelterName() %></div>
                            <div class="shelter-addr"><%= shelter.getAddress() %></div>
                        </td>
                        <td>
                            <div style="display:flex;align-items:center;gap:.5rem;">
                                <div style="width:30px;height:30px;border-radius:50%;background:#eff6ff;color:var(--hud-blue);display:flex;align-items:center;justify-content:center;font-size:.7rem;font-weight:700;flex-shrink:0;">
                                    <%= shelter.getProviderName() != null && shelter.getProviderName().length() > 0 ? String.valueOf(shelter.getProviderName().charAt(0)).toUpperCase() : "?" %>
                                </div>
                                <span style="font-size:.875rem;font-weight:500;"><%= shelter.getProviderName() != null ? shelter.getProviderName() : "Unknown" %></span>
                            </div>
                        </td>
                        <td>
                            <span style="font-size:.85rem;color:var(--hud-gray);">
                                <i class="fa-solid fa-location-dot" style="margin-right:.3rem;"></i>
                                <%= (shelter.getCity() != null && !shelter.getCity().isEmpty()) ? shelter.getCity() : shelter.getAddress() %>
                            </span>
                        </td>
                        <td><span class="badge badge-info"><i class="fa-solid fa-bed"></i> <%= shelter.getTotalCapacity() %> beds</span></td>
                        <td style="color:var(--hud-gray);font-size:.8rem;white-space:nowrap;">
                            <%= shelter.getCreatedAt() != null ? shelter.getCreatedAt().toString().substring(0,10) : "—" %>
                        </td>
                        <td>
                            <div class="action-cell">
                                <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:inline;">
                                    <input type="hidden" name="action"    value="approve">
                                    <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                    <button type="submit" class="btn btn-success btn-sm">
                                        <i class="fa-solid fa-circle-check"></i> Approve
                                    </button>
                                </form>
                                <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:inline;"
                                      onsubmit="return confirm('Reject and permanently remove this shelter listing?');">
                                    <input type="hidden" name="action"    value="reject">
                                    <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                    <button type="submit" class="btn btn-danger btn-sm">
                                        <i class="fa-solid fa-circle-xmark"></i> Reject
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    <% } } else { %>
                    <tr>
                        <td colspan="7">
                            <div class="empty-state">
                                <i class="fa-solid fa-clipboard-check"></i>
                                <h3>All caught up!</h3>
                                <p>There are no pending shelter verification requests at this time.</p>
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
    const sidebar      = document.getElementById('sidebar');
    const overlay      = document.getElementById('sidebarOverlay');
    function openSidebar()  { sidebar.classList.add('open');    overlay.classList.add('active');    hamburgerBtn.querySelector('i').className='fa-solid fa-xmark'; }
    function closeSidebar() { sidebar.classList.remove('open'); overlay.classList.remove('active'); hamburgerBtn.querySelector('i').className='fa-solid fa-bars';  }
    hamburgerBtn.addEventListener('click', () => sidebar.classList.contains('open') ? closeSidebar() : openSidebar());
    overlay.addEventListener('click', closeSidebar);
    document.addEventListener('keydown', e => { if (e.key === 'Escape') closeSidebar(); });
</script>
</body>
</html>
