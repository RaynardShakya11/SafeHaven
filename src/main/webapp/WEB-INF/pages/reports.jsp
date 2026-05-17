<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null || !loggedUser.isAdmin()) {
        response.sendRedirect(request.getContextPath() + "/adminLogin");
        return;
    }
    String fullName = loggedUser.getFullName();

    int totalUsers       = request.getAttribute("totalUsers")       != null ? (int)request.getAttribute("totalUsers")       : 0;
    int totalMembers     = request.getAttribute("totalMembers")     != null ? (int)request.getAttribute("totalMembers")     : 0;
    int totalAdmins      = request.getAttribute("totalAdmins")      != null ? (int)request.getAttribute("totalAdmins")      : 0;
    int lockedUsers      = request.getAttribute("lockedUsers")      != null ? (int)request.getAttribute("lockedUsers")      : 0;
    int totalShelters    = request.getAttribute("totalShelters")    != null ? (int)request.getAttribute("totalShelters")    : 0;
    int activeShelters   = request.getAttribute("activeShelters")   != null ? (int)request.getAttribute("activeShelters")   : 0;
    int pendingShelters  = request.getAttribute("pendingShelters")  != null ? (int)request.getAttribute("pendingShelters")  : 0;
    int totalBeds        = request.getAttribute("totalBeds")        != null ? (int)request.getAttribute("totalBeds")        : 0;
    int availableBeds    = request.getAttribute("availableBeds")    != null ? (int)request.getAttribute("availableBeds")    : 0;
    int totalRequests    = request.getAttribute("totalRequests")    != null ? (int)request.getAttribute("totalRequests")    : 0;
    int pendingRequests  = request.getAttribute("pendingRequests")  != null ? (int)request.getAttribute("pendingRequests")  : 0;
    int fulfilledReqs    = request.getAttribute("fulfilledRequests")!= null ? (int)request.getAttribute("fulfilledRequests"): 0;

    int occupiedBeds     = totalBeds - availableBeds;
    int bedPct           = (totalBeds > 0) ? (int)Math.round(100.0 * occupiedBeds / totalBeds) : 0;
    int fulfillPct       = (totalRequests > 0) ? (int)Math.round(100.0 * fulfilledReqs / totalRequests) : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — Reports &amp; Analytics</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        :root{
            --hud-navy:#1e3a5f;--hud-blue:#2563eb;--hud-teal:#0891b2;
            --hud-green:#16a34a;--hud-amber:#d97706;--hud-red:#dc2626;
            --hud-border:#e2e8f0;--hud-bg:#f8fafc;--hud-gray:#64748b;
            --hud-light:#f1f5f9;--hud-white:#ffffff;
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

        /* ── Report groups ── */
        .report-group-label{font-size:.7rem;font-weight:700;color:var(--hud-gray);text-transform:uppercase;letter-spacing:.1em;margin:1.75rem 0 .75rem;display:flex;align-items:center;gap:.5rem;}
        .report-group-label::after{content:'';flex:1;height:1px;background:var(--hud-border);}

        /* ── Metric cards ── */
        .metrics-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:1rem;}
        .metric-card{
            background:var(--hud-white);border:1px solid var(--hud-border);border-radius:14px;
            padding:1.4rem 1.5rem;display:flex;flex-direction:column;gap:.5rem;
            transition:transform .2s,box-shadow .2s;position:relative;overflow:hidden;
        }
        .metric-card::before{content:'';position:absolute;top:0;left:0;right:0;height:3px;}
        .metric-card.blue::before{background:var(--hud-blue);}
        .metric-card.green::before{background:var(--hud-green);}
        .metric-card.amber::before{background:var(--hud-amber);}
        .metric-card.red::before{background:var(--hud-red);}
        .metric-card.teal::before{background:var(--hud-teal);}
        .metric-card.purple::before{background:#7c3aed;}
        .metric-card:hover{transform:translateY(-3px);box-shadow:0 8px 28px rgba(0,0,0,.08);}

        .metric-icon{width:42px;height:42px;border-radius:11px;display:flex;align-items:center;justify-content:center;font-size:1rem;margin-bottom:.3rem;}
        .metric-icon.blue  {background:#eff6ff;color:var(--hud-blue);}
        .metric-icon.green {background:#dcfce7;color:var(--hud-green);}
        .metric-icon.amber {background:#fef3c7;color:var(--hud-amber);}
        .metric-icon.red   {background:#fee2e2;color:var(--hud-red);}
        .metric-icon.teal  {background:#cffafe;color:var(--hud-teal);}
        .metric-icon.purple{background:#f3e8ff;color:#7c3aed;}

        .metric-val{font-size:2rem;font-weight:800;color:var(--hud-navy);line-height:1;}
        .metric-label{font-size:.78rem;font-weight:500;color:var(--hud-gray);}
        .metric-sub{font-size:.72rem;color:#94a3b8;margin-top:.1rem;}

        /* ── Progress bars ── */
        .progress-section{background:var(--hud-white);border:1px solid var(--hud-border);border-radius:14px;padding:1.5rem;margin-top:1rem;}
        .progress-section h3{font-size:.95rem;font-weight:700;color:var(--hud-navy);margin-bottom:1.25rem;display:flex;align-items:center;gap:.5rem;}
        .progress-item{margin-bottom:1.25rem;}
        .progress-item:last-child{margin-bottom:0;}
        .progress-header{display:flex;justify-content:space-between;align-items:center;margin-bottom:.4rem;}
        .progress-label{font-size:.82rem;font-weight:500;color:#374151;}
        .progress-pct{font-size:.82rem;font-weight:700;color:var(--hud-navy);}
        .progress-bar-track{height:8px;background:#f1f5f9;border-radius:99px;overflow:hidden;}
        .progress-bar-fill{height:100%;border-radius:99px;transition:width 1s ease;}
        .fill-blue  {background:linear-gradient(90deg,var(--hud-blue),#60a5fa);}
        .fill-green {background:linear-gradient(90deg,var(--hud-green),#4ade80);}
        .fill-amber {background:linear-gradient(90deg,var(--hud-amber),#fbbf24);}

        /* ── Quick action cards ── */
        .quick-actions{display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:1rem;margin-top:1rem;}
        .qa-card{display:flex;flex-direction:column;align-items:center;text-align:center;background:var(--hud-white);border:1px solid var(--hud-border);border-radius:12px;padding:1.5rem 1rem;text-decoration:none;transition:all .2s;gap:.5rem;}
        .qa-card:hover{background:#eff6ff;border-color:#bfdbfe;transform:translateY(-2px);}
        .qa-card i{font-size:1.5rem;color:var(--hud-blue);}
        .qa-card span{font-size:.82rem;font-weight:600;color:var(--hud-navy);}

        .btn{display:inline-flex;align-items:center;gap:.4rem;padding:.45rem .9rem;border-radius:7px;font-size:.8rem;font-weight:600;cursor:pointer;border:none;transition:all .18s;text-decoration:none;font-family:inherit;white-space:nowrap;}
        .btn-sm{padding:.35rem .7rem;font-size:.78rem;}
        .btn-outline{background:transparent;color:var(--hud-navy);border:1.5px solid var(--hud-border);}
        .btn-outline:hover{background:var(--hud-light);}

        @media(max-width:992px){
            .sidebar{position:fixed;top:0;left:-260px;height:100vh;z-index:300;transition:left .3s ease;padding-top:1rem;}
            .sidebar.open{left:0;}
        }
        @media(max-width:600px){
            .main-content{padding:1.25rem;}
            .metrics-grid{grid-template-columns:1fr 1fr;}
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
            <a href="${pageContext.request.contextPath}/verificationRequests" class="sidebar-link"><i class="fa-solid fa-clipboard-check"></i> Verification Requests</a>
            <a href="${pageContext.request.contextPath}/reports"              class="sidebar-link active"><i class="fa-solid fa-file-contract"></i> Reports</a>
        </nav>
    </aside>

    <!-- Main -->
    <main class="main-content">
        <h2 class="section-title"><i class="fa-solid fa-chart-pie"></i> Platform Analytics &amp; Reports</h2>

        <% if (request.getParameter("error") != null) { %>
            <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %></div>
        <% } %>

        <!-- ── USER METRICS ── -->
        <div class="report-group-label"><i class="fa-solid fa-users"></i> User Statistics</div>
        <div class="metrics-grid">
            <div class="metric-card blue">
                <div class="metric-icon blue"><i class="fa-solid fa-users"></i></div>
                <div class="metric-val"><%= totalUsers %></div>
                <div class="metric-label">Total Registered Users</div>
                <div class="metric-sub"><%= totalMembers %> members · <%= totalAdmins %> admins</div>
            </div>
            <div class="metric-card green">
                <div class="metric-icon green"><i class="fa-solid fa-user"></i></div>
                <div class="metric-val"><%= totalMembers %></div>
                <div class="metric-label">Host Members</div>
                <div class="metric-sub">Can list shelters</div>
            </div>
            <div class="metric-card purple">
                <div class="metric-icon purple"><i class="fa-solid fa-user-shield"></i></div>
                <div class="metric-val"><%= totalAdmins %></div>
                <div class="metric-label">Administrators</div>
                <div class="metric-sub">Full system access</div>
            </div>
            <div class="metric-card red">
                <div class="metric-icon red"><i class="fa-solid fa-lock"></i></div>
                <div class="metric-val"><%= lockedUsers %></div>
                <div class="metric-label">Locked Accounts</div>
                <div class="metric-sub">Too many failed logins</div>
            </div>
        </div>

        <!-- ── SHELTER METRICS ── -->
        <div class="report-group-label"><i class="fa-solid fa-building"></i> Shelter Statistics</div>
        <div class="metrics-grid">
            <div class="metric-card blue">
                <div class="metric-icon blue"><i class="fa-solid fa-building-user"></i></div>
                <div class="metric-val"><%= totalShelters %></div>
                <div class="metric-label">Total Shelters</div>
                <div class="metric-sub"><%= activeShelters %> active · <%= pendingShelters %> pending</div>
            </div>
            <div class="metric-card green">
                <div class="metric-icon green"><i class="fa-solid fa-building-circle-check"></i></div>
                <div class="metric-val"><%= activeShelters %></div>
                <div class="metric-label">Active &amp; Approved</div>
                <div class="metric-sub">Publicly listed</div>
            </div>
            <div class="metric-card amber">
                <div class="metric-icon amber"><i class="fa-solid fa-hourglass-half"></i></div>
                <div class="metric-val"><%= pendingShelters %></div>
                <div class="metric-label">Pending Verification</div>
                <div class="metric-sub">Awaiting admin review</div>
            </div>
            <div class="metric-card teal">
                <div class="metric-icon teal"><i class="fa-solid fa-bed"></i></div>
                <div class="metric-val"><%= totalBeds %></div>
                <div class="metric-label">Total Bed Capacity</div>
                <div class="metric-sub"><%= availableBeds %> available now</div>
            </div>
        </div>

        <!-- ── REQUEST METRICS ── -->
        <div class="report-group-label"><i class="fa-solid fa-inbox"></i> Accommodation Requests</div>
        <div class="metrics-grid">
            <div class="metric-card blue">
                <div class="metric-icon blue"><i class="fa-solid fa-inbox"></i></div>
                <div class="metric-val"><%= totalRequests %></div>
                <div class="metric-label">Total Requests</div>
                <div class="metric-sub">All-time submissions</div>
            </div>
            <div class="metric-card amber">
                <div class="metric-icon amber"><i class="fa-solid fa-clock"></i></div>
                <div class="metric-val"><%= pendingRequests %></div>
                <div class="metric-label">Pending Requests</div>
                <div class="metric-sub">Awaiting host response</div>
            </div>
            <div class="metric-card green">
                <div class="metric-icon green"><i class="fa-solid fa-circle-check"></i></div>
                <div class="metric-val"><%= fulfilledReqs %></div>
                <div class="metric-label">Fulfilled Requests</div>
                <div class="metric-sub">People helped</div>
            </div>
        </div>

        <!-- ── PROGRESS BARS ── -->
        <div class="report-group-label"><i class="fa-solid fa-chart-bar"></i> Utilisation Overview</div>
        <div class="progress-section">
            <h3><i class="fa-solid fa-sliders"></i> Key Ratios</h3>

            <div class="progress-item">
                <div class="progress-header">
                    <span class="progress-label"><i class="fa-solid fa-bed" style="margin-right:.35rem;color:var(--hud-teal);"></i>Bed Occupancy Rate</span>
                    <span class="progress-pct"><%= bedPct %>%</span>
                </div>
                <div class="progress-bar-track"><div class="progress-bar-fill fill-blue" id="bedBar" style="width:0%"></div></div>
                <div style="font-size:.74rem;color:var(--hud-gray);margin-top:.3rem;"><%= occupiedBeds %> occupied of <%= totalBeds %> total beds</div>
            </div>

            <div class="progress-item">
                <div class="progress-header">
                    <span class="progress-label"><i class="fa-solid fa-circle-check" style="margin-right:.35rem;color:var(--hud-green);"></i>Request Fulfilment Rate</span>
                    <span class="progress-pct"><%= fulfillPct %>%</span>
                </div>
                <div class="progress-bar-track"><div class="progress-bar-fill fill-green" id="reqBar" style="width:0%"></div></div>
                <div style="font-size:.74rem;color:var(--hud-gray);margin-top:.3rem;"><%= fulfilledReqs %> fulfilled of <%= totalRequests %> requests</div>
            </div>

            <% int approvalPct = (totalShelters > 0) ? (int)Math.round(100.0 * activeShelters / totalShelters) : 0; %>
            <div class="progress-item">
                <div class="progress-header">
                    <span class="progress-label"><i class="fa-solid fa-building-circle-check" style="margin-right:.35rem;color:var(--hud-amber);"></i>Shelter Approval Rate</span>
                    <span class="progress-pct"><%= approvalPct %>%</span>
                </div>
                <div class="progress-bar-track"><div class="progress-bar-fill fill-amber" id="shelterBar" style="width:0%"></div></div>
                <div style="font-size:.74rem;color:var(--hud-gray);margin-top:.3rem;"><%= activeShelters %> approved of <%= totalShelters %> submitted</div>
            </div>
        </div>

        <!-- ── QUICK ACTIONS ── -->
        <div class="report-group-label"><i class="fa-solid fa-bolt"></i> Quick Actions</div>
        <div class="quick-actions">
            <a href="${pageContext.request.contextPath}/manageUsers"          class="qa-card"><i class="fa-solid fa-users-gear"></i><span>Manage Users</span></a>
            <a href="${pageContext.request.contextPath}/manageShelters"       class="qa-card"><i class="fa-solid fa-building-user"></i><span>All Shelters</span></a>
            <a href="${pageContext.request.contextPath}/verificationRequests" class="qa-card"><i class="fa-solid fa-clipboard-check"></i><span>Review Pending</span></a>
            <a href="${pageContext.request.contextPath}/dashboard"            class="qa-card"><i class="fa-solid fa-chart-line"></i><span>Dashboard</span></a>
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

    // Animate progress bars on load
    window.addEventListener('load', () => {
        setTimeout(() => {
            document.getElementById('bedBar').style.width     = '<%= bedPct %>%';
            document.getElementById('reqBar').style.width     = '<%= fulfillPct %>%';
            document.getElementById('shelterBar').style.width = '<%= (totalShelters > 0) ? (int)Math.round(100.0 * activeShelters / totalShelters) : 0 %>%';
        }, 200);
    });
</script>
</body>
</html>
