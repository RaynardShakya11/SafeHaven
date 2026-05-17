<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null || !loggedUser.isAdmin()) {
        response.sendRedirect(request.getContextPath() + "/adminLogin");
        return;
    }
    String fullName = loggedUser.getFullName();
    List<User> users = (List<User>) request.getAttribute("users");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — Manage Users</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        :root {
            --hud-navy: #1e3a5f;
            --hud-blue: #2563eb;
            --hud-teal: #0891b2;
            --hud-green: #16a34a;
            --hud-amber: #d97706;
            --hud-red: #dc2626;
            --hud-border: #e2e8f0;
            --hud-bg: #f8fafc;
            --hud-gray: #64748b;
            --hud-light: #f1f5f9;
            --hud-white: #ffffff;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Inter', sans-serif; background: var(--hud-bg); color: #1e293b; }

        /* ── Navbar ── */
        .navbar {
            background: var(--hud-navy);
            color: white;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: .75rem 1.5rem;
            position: sticky;
            top: 0;
            z-index: 200;
            box-shadow: 0 2px 8px rgba(0,0,0,.25);
        }
        .nav-brand { font-size: 1.15rem; font-weight: 700; display: flex; align-items: center; gap: .5rem; }
        .nav-brand i { color: #60a5fa; }
        .nav-links { display: flex; align-items: center; gap: 1rem; }
        .nav-user { font-size: .85rem; color: #cbd5e1; display: flex; align-items: center; gap: .4rem; }
        .hamburger-btn { background: none; border: none; color: white; font-size: 1.25rem; cursor: pointer; padding: .35rem; border-radius: 6px; transition: background .2s; }
        .hamburger-btn:hover { background: rgba(255,255,255,.1); }

        /* ── Layout ── */
        .dashboard-layout { display: flex; min-height: calc(100vh - 54px); }

        /* ── Sidebar ── */
        .sidebar {
            width: 240px;
            min-width: 240px;
            background: var(--hud-white);
            border-right: 1px solid var(--hud-border);
            display: flex;
            flex-direction: column;
            padding: 1.5rem 0;
            position: sticky;
            top: 54px;
            height: calc(100vh - 54px);
            overflow-y: auto;
        }
        .sidebar-brand { font-size: .8rem; font-weight: 700; color: var(--hud-gray); text-transform: uppercase; letter-spacing: .08em; padding: 0 1.25rem .75rem; border-bottom: 1px solid var(--hud-border); margin-bottom: .75rem; display: flex; align-items: center; gap: .4rem; }
        .sidebar-nav { display: flex; flex-direction: column; gap: .15rem; padding: 0 .75rem; }
        .sidebar-link {
            display: flex; align-items: center; gap: .65rem;
            padding: .6rem .9rem; border-radius: 8px;
            color: var(--hud-gray); text-decoration: none;
            font-size: .875rem; font-weight: 500;
            transition: all .18s ease;
        }
        .sidebar-link:hover { background: var(--hud-light); color: var(--hud-navy); }
        .sidebar-link.active { background: #eff6ff; color: var(--hud-blue); font-weight: 600; }
        .sidebar-link.active i { color: var(--hud-blue); }
        .sidebar-link i { width: 18px; text-align: center; font-size: .9rem; }

        /* ── Sidebar overlay (mobile) ── */
        .sidebar-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.45); z-index: 150; }
        .sidebar-overlay.active { display: block; }

        /* ── Main content ── */
        .main-content { flex: 1; padding: 2rem; overflow-x: hidden; }

        /* ── Section title ── */
        .section-title {
            font-size: 1.5rem; font-weight: 700; color: var(--hud-navy);
            margin-bottom: 1.5rem; display: flex; align-items: center; gap: .6rem;
        }
        .section-title::after { content: ''; flex: 1; height: 2px; background: linear-gradient(90deg, var(--hud-border), transparent); margin-left: .75rem; }

        /* ── Alerts ── */
        .alert { padding: .85rem 1.1rem; border-radius: 10px; margin-bottom: 1.25rem; display: flex; align-items: center; gap: .6rem; font-size: .9rem; font-weight: 500; }
        .alert-error   { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .alert-success { background: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }

        /* ── Stats strip ── */
        .stats-strip { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 1rem; margin-bottom: 1.75rem; }
        .strip-card {
            background: var(--hud-white);
            border: 1px solid var(--hud-border);
            border-radius: 12px;
            padding: 1rem 1.25rem;
            display: flex; align-items: center; gap: .9rem;
            transition: transform .2s, box-shadow .2s;
        }
        .strip-card:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(0,0,0,.06); }
        .strip-icon { width: 40px; height: 40px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 1rem; flex-shrink: 0; }
        .strip-label { font-size: .72rem; color: var(--hud-gray); font-weight: 500; text-transform: uppercase; letter-spacing: .04em; }
        .strip-val  { font-size: 1.4rem; font-weight: 800; color: var(--hud-navy); line-height: 1; }

        /* ── Search / filter bar ── */
        .filter-bar { display: flex; align-items: center; gap: .75rem; margin-bottom: 1.25rem; flex-wrap: wrap; }
        .search-input {
            flex: 1; min-width: 200px;
            padding: .6rem 1rem .6rem 2.4rem;
            border: 1px solid var(--hud-border);
            border-radius: 8px; font-size: .88rem; outline: none;
            font-family: inherit; background: var(--hud-white);
            transition: border .2s, box-shadow .2s;
        }
        .search-input:focus { border-color: var(--hud-blue); box-shadow: 0 0 0 3px rgba(37,99,235,.1); }
        .search-wrapper { position: relative; flex: 1; }
        .search-wrapper .fa-magnifying-glass { position: absolute; left: .8rem; top: 50%; transform: translateY(-50%); color: var(--hud-gray); font-size: .85rem; }
        .filter-select {
            padding: .6rem .9rem; border: 1px solid var(--hud-border); border-radius: 8px;
            font-size: .88rem; outline: none; font-family: inherit; background: var(--hud-white);
            cursor: pointer; color: #1e293b;
        }
        .filter-select:focus { border-color: var(--hud-blue); }

        /* ── Data table ── */
        .section { background: var(--hud-white); border: 1px solid var(--hud-border); border-radius: 14px; overflow: hidden; box-shadow: 0 1px 6px rgba(0,0,0,.04); }
        .section-header { display: flex; align-items: center; justify-content: space-between; padding: 1rem 1.5rem; border-bottom: 1px solid var(--hud-border); background: #fafbfc; flex-wrap: wrap; gap: .5rem; }
        .section-header h3 { font-size: .95rem; font-weight: 700; color: var(--hud-navy); display: flex; align-items: center; gap: .5rem; }
        .table-wrapper { overflow-x: auto; }
        .data-table { width: 100%; border-collapse: collapse; font-size: .875rem; }
        .data-table thead { background: #f8fafc; }
        .data-table th { padding: .75rem 1.1rem; text-align: left; font-size: .75rem; font-weight: 700; color: var(--hud-gray); text-transform: uppercase; letter-spacing: .06em; border-bottom: 1px solid var(--hud-border); white-space: nowrap; }
        .data-table td { padding: .85rem 1.1rem; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        .data-table tr:last-child td { border-bottom: none; }
        .data-table tr:hover td { background: #f8fafc; }

        /* ── Badges ── */
        .badge { display: inline-flex; align-items: center; gap: .3rem; padding: .22rem .65rem; border-radius: 20px; font-size: .72rem; font-weight: 600; white-space: nowrap; }
        .badge-admin   { background: #eff6ff; color: var(--hud-blue); }
        .badge-member  { background: #f0fdf4; color: var(--hud-green); }
        .badge-locked  { background: #fef2f2; color: var(--hud-red); }
        .badge-warning { background: #fef3c7; color: var(--hud-amber); }

        /* ── Avatar initials ── */
        .avatar { width: 34px; height: 34px; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; font-size: .75rem; font-weight: 700; flex-shrink: 0; }
        .avatar-admin  { background: #dbeafe; color: var(--hud-blue); }
        .avatar-member { background: #dcfce7; color: var(--hud-green); }
        .user-cell { display: flex; align-items: center; gap: .65rem; }
        .user-info-name  { font-weight: 600; color: #1e293b; font-size: .88rem; }
        .user-info-email { font-size: .77rem; color: var(--hud-gray); margin-top: 1px; }

        /* ── Action cell ── */
        .action-cell { display: flex; align-items: center; gap: .4rem; flex-wrap: wrap; }

        /* ── Buttons ── */
        .btn { display: inline-flex; align-items: center; gap: .4rem; padding: .45rem .9rem; border-radius: 7px; font-size: .8rem; font-weight: 600; cursor: pointer; border: none; transition: all .18s; text-decoration: none; font-family: inherit; white-space: nowrap; }
        .btn-sm { padding: .35rem .7rem; font-size: .78rem; }
        .btn-primary { background: var(--hud-blue); color: white; }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-danger  { background: #fee2e2; color: var(--hud-red); }
        .btn-danger:hover  { background: var(--hud-red); color: white; }
        .btn-outline { background: transparent; color: var(--hud-navy); border: 1.5px solid var(--hud-border); }
        .btn-outline:hover { background: var(--hud-light); }
        .btn-amber { background: #fef3c7; color: var(--hud-amber); }
        .btn-amber:hover { background: var(--hud-amber); color: white; }
        .btn-teal  { background: #cffafe; color: var(--hud-teal); }
        .btn-teal:hover  { background: var(--hud-teal); color: white; }

        /* ── Role inline select ── */
        .role-select { padding: .3rem .55rem; border: 1px solid var(--hud-border); border-radius: 6px; font-size: .78rem; font-family: inherit; outline: none; }
        .role-select:focus { border-color: var(--hud-blue); }

        /* ── Empty state ── */
        .empty-state { text-align: center; padding: 3.5rem 2rem; }
        .empty-state i { font-size: 2.5rem; color: #cbd5e1; display: block; margin-bottom: 1rem; }
        .empty-state p { color: var(--hud-gray); font-size: .9rem; }

        /* ── Modal ── */
        .modal-backdrop { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.5); z-index: 400; align-items: center; justify-content: center; }
        .modal-backdrop.open { display: flex; }
        .modal { background: white; border-radius: 16px; padding: 2rem; width: 100%; max-width: 400px; box-shadow: 0 20px 60px rgba(0,0,0,.2); }
        .modal h3 { font-size: 1.05rem; font-weight: 700; color: var(--hud-navy); margin-bottom: .6rem; }
        .modal p  { font-size: .88rem; color: var(--hud-gray); margin-bottom: 1.5rem; }
        .modal-actions { display: flex; gap: .75rem; justify-content: flex-end; }

        /* ── Responsive ── */
        @media (max-width: 992px) {
            .sidebar { position: fixed; top: 0; left: -260px; height: 100vh; z-index: 300; transition: left .3s ease; padding-top: 1rem; }
            .sidebar.open { left: 0; }
        }
        @media (max-width: 600px) {
            .main-content { padding: 1.25rem; }
            .stats-strip { grid-template-columns: 1fr 1fr; }
            .filter-bar { flex-direction: column; align-items: stretch; }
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
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm" style="color:#e2e8f0;border-color:rgba(255,255,255,.25);"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
        </div>
    </nav>

    <div class="dashboard-layout">
        <!-- Sidebar -->
        <aside class="sidebar" id="sidebar">
            <div class="sidebar-brand"><i class="fa-solid fa-building-shield"></i> Administration</div>
            <nav class="sidebar-nav">
                <a href="${pageContext.request.contextPath}/dashboard"              class="sidebar-link"><i class="fa-solid fa-chart-line"></i> Dashboard</a>
                <a href="${pageContext.request.contextPath}/manageUsers"            class="sidebar-link active"><i class="fa-solid fa-users-gear"></i> Manage Users</a>
                <a href="${pageContext.request.contextPath}/manageShelters"         class="sidebar-link"><i class="fa-solid fa-building-user"></i> Shelter Listings</a>
                <a href="${pageContext.request.contextPath}/verificationRequests"   class="sidebar-link"><i class="fa-solid fa-clipboard-check"></i> Verification Requests</a>
                <a href="${pageContext.request.contextPath}/reports"                class="sidebar-link"><i class="fa-solid fa-file-contract"></i> Reports</a>
            </nav>
        </aside>

        <!-- Main -->
        <main class="main-content">
            <h2 class="section-title"><i class="fa-solid fa-users-gear"></i> Manage Users</h2>

            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %></div>
            <% } %>
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %></div>
            <% } %>

            <%
                int totalUsers   = (users != null) ? users.size() : 0;
                int memberCount  = 0;
                int adminCount   = 0;
                int lockedCount  = 0;
                if (users != null) {
                    for (com.safehaven.model.User u : users) {
                        if (u.isAdmin())   adminCount++;
                        else               memberCount++;
                        if (u.isLocked())  lockedCount++;
                    }
                }
            %>

            <!-- Stats strip -->
            <div class="stats-strip">
                <div class="strip-card">
                    <div class="strip-icon" style="background:#eff6ff;color:var(--hud-blue);"><i class="fa-solid fa-users"></i></div>
                    <div><div class="strip-label">Total Users</div><div class="strip-val"><%= totalUsers %></div></div>
                </div>
                <div class="strip-card">
                    <div class="strip-icon" style="background:#dcfce7;color:var(--hud-green);"><i class="fa-solid fa-user"></i></div>
                    <div><div class="strip-label">Members</div><div class="strip-val"><%= memberCount %></div></div>
                </div>
                <div class="strip-card">
                    <div class="strip-icon" style="background:#f0e6ff;color:#7c3aed;"><i class="fa-solid fa-user-shield"></i></div>
                    <div><div class="strip-label">Admins</div><div class="strip-val"><%= adminCount %></div></div>
                </div>
                <div class="strip-card">
                    <div class="strip-icon" style="background:#fef2f2;color:var(--hud-red);"><i class="fa-solid fa-lock"></i></div>
                    <div><div class="strip-label">Locked</div><div class="strip-val"><%= lockedCount %></div></div>
                </div>
            </div>

            <!-- Filter bar -->
            <div class="filter-bar">
                <div class="search-wrapper">
                    <i class="fa-solid fa-magnifying-glass"></i>
                    <input type="text" id="searchInput" class="search-input" placeholder="Search by name or email…" oninput="filterTable()">
                </div>
                <select class="filter-select" id="roleFilter" onchange="filterTable()">
                    <option value="">All Roles</option>
                    <option value="Admin">Admin</option>
                    <option value="Member">Member</option>
                </select>
                <select class="filter-select" id="statusFilter" onchange="filterTable()">
                    <option value="">All Status</option>
                    <option value="active">Active</option>
                    <option value="locked">Locked</option>
                </select>
            </div>

            <!-- Users table -->
            <div class="section">
                <div class="section-header">
                    <h3><i class="fa-solid fa-table-list"></i> User Directory</h3>
                    <span class="badge badge-admin"><i class="fa-solid fa-database"></i> <%= totalUsers %> records</span>
                </div>
                <div class="table-wrapper">
                    <table class="data-table" id="usersTable">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>User</th>
                                <th>Phone</th>
                                <th>Role</th>
                                <th>Status</th>
                                <th>Joined</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (users != null && !users.isEmpty()) {
                               int rowNum = 0;
                               for (com.safehaven.model.User u : users) {
                                   rowNum++;
                                   String initials = u.getFullName().length() >= 2
                                       ? String.valueOf(u.getFullName().charAt(0)).toUpperCase()
                                       : "?";
                                   String avatarClass = u.isAdmin() ? "avatar-admin" : "avatar-member";
                        %>
                        <tr data-name="<%= u.getFullName().toLowerCase() %>"
                            data-email="<%= u.getEmail().toLowerCase() %>"
                            data-role="<%= u.getRole() %>"
                            data-status="<%= u.isLocked() ? "locked" : "active" %>">
                            <td style="color:var(--hud-gray);font-size:.78rem;"><%= rowNum %></td>
                            <td>
                                <div class="user-cell">
                                    <div class="avatar <%= avatarClass %>"><%= initials %></div>
                                    <div>
                                        <div class="user-info-name"><%= u.getFullName() %></div>
                                        <div class="user-info-email"><%= u.getEmail() %></div>
                                    </div>
                                </div>
                            </td>
                            <td style="color:var(--hud-gray);font-size:.85rem;"><%= (u.getPhone() != null && !u.getPhone().isEmpty()) ? u.getPhone() : "—" %></td>
                            <td>
                                <span class="badge <%= u.isAdmin() ? "badge-admin" : "badge-member" %>">
                                    <i class="fa-solid <%= u.isAdmin() ? "fa-user-shield" : "fa-user" %>"></i>
                                    <%= u.getRole() %>
                                </span>
                            </td>
                            <td>
                                <% if (u.isLocked()) { %>
                                    <span class="badge badge-locked"><i class="fa-solid fa-lock"></i> Locked</span>
                                <% } else { %>
                                    <span class="badge badge-member"><i class="fa-solid fa-circle-check"></i> Active</span>
                                <% } %>
                            </td>
                            <td style="color:var(--hud-gray);font-size:.8rem;white-space:nowrap;"><%= u.getCreatedAt() != null ? u.getCreatedAt().toString().substring(0,10) : "—" %></td>
                            <td>
                                <div class="action-cell">
                                    <!-- Change Role form -->
                                    <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post" style="display:flex;align-items:center;gap:.35rem;">
                                        <input type="hidden" name="action" value="updateRole">
                                        <input type="hidden" name="userID" value="<%= u.getUserID() %>">
                                        <select name="role" class="role-select">
                                            <option value="Member" <%= "Member".equals(u.getRole()) ? "selected" : "" %>>Member</option>
                                            <option value="Admin"  <%= "Admin".equals(u.getRole())  ? "selected" : "" %>>Admin</option>
                                        </select>
                                        <button type="submit" class="btn btn-teal btn-sm" title="Update role"><i class="fa-solid fa-rotate"></i></button>
                                    </form>
                                    <!-- Delete user form -->
                                    <% if (u.getUserID() != loggedUser.getUserID()) { %>
                                    <form action="${pageContext.request.contextPath}/AdminActionServlet" method="post"
                                          onsubmit="return confirmDelete('<%= u.getFullName() %>')">
                                        <input type="hidden" name="action"  value="deleteUser">
                                        <input type="hidden" name="userID"  value="<%= u.getUserID() %>">
                                        <button type="submit" class="btn btn-danger btn-sm" title="Delete user"><i class="fa-solid fa-trash-can"></i></button>
                                    </form>
                                    <% } else { %>
                                        <span class="badge" style="background:#f1f5f9;color:#94a3b8;font-size:.7rem;">You</span>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                        <% } } else { %>
                        <tr>
                            <td colspan="7">
                                <div class="empty-state">
                                    <i class="fa-solid fa-users-slash"></i>
                                    <p>No users found in the database.</p>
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
        // Sidebar toggle
        const hamburgerBtn = document.getElementById('hamburgerBtn');
        const sidebar      = document.getElementById('sidebar');
        const overlay      = document.getElementById('sidebarOverlay');
        function openSidebar()  { sidebar.classList.add('open');    overlay.classList.add('active');    hamburgerBtn.querySelector('i').className = 'fa-solid fa-xmark'; }
        function closeSidebar() { sidebar.classList.remove('open'); overlay.classList.remove('active'); hamburgerBtn.querySelector('i').className = 'fa-solid fa-bars';  }
        hamburgerBtn.addEventListener('click', () => sidebar.classList.contains('open') ? closeSidebar() : openSidebar());
        overlay.addEventListener('click', closeSidebar);
        document.addEventListener('keydown', e => { if (e.key === 'Escape') closeSidebar(); });

        // Table search & filter
        function filterTable() {
            const q      = document.getElementById('searchInput').value.toLowerCase();
            const role   = document.getElementById('roleFilter').value;
            const status = document.getElementById('statusFilter').value;
            document.querySelectorAll('#usersTable tbody tr[data-name]').forEach(row => {
                const nameMatch   = row.dataset.name.includes(q) || row.dataset.email.includes(q);
                const roleMatch   = !role   || row.dataset.role   === role;
                const statusMatch = !status || row.dataset.status === status;
                row.style.display = (nameMatch && roleMatch && statusMatch) ? '' : 'none';
            });
        }

        // Delete confirmation
        function confirmDelete(name) {
            return confirm('Permanently delete user "' + name + '"? This cannot be undone.');
        }
    </script>
</body>
</html>
