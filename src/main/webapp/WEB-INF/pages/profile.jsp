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
    <title>SafeHaven — Profile Settings</title>
    <meta name="description" content="Manage your SafeHaven host profile and account settings.">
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
                <a href="${pageContext.request.contextPath}/bookingRequests" class="sidebar-link"><i class="fa-solid fa-bell-concierge"></i> Booking Requests</a>
                <hr class="sidebar-divider">
                <a href="${pageContext.request.contextPath}/profile" class="sidebar-link active"><i class="fa-solid fa-id-card"></i> Profile Settings</a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <h2 class="section-title">Profile Settings</h2>

            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getAttribute("success") %></div>
            <% } %>
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getAttribute("error") %></div>
            <% } %>

            <div style="display:grid; grid-template-columns:1fr 2fr; gap:1.5rem; align-items:start;">

                <!-- Left: Avatar + account info card -->
                <div class="form-card" style="text-align:center;">
                    <div class="profile-avatar" style="margin:0 auto 1rem;">
                        <i class="fa-solid fa-user"></i>
                    </div>
                    <h3 style="margin-bottom:.25rem;"><%= loggedUser.getFullName() %></h3>
                    <p class="text-muted text-sm" style="margin-bottom:1rem;"><%= loggedUser.getEmail() %></p>
                    <span class="badge badge-success"><i class="fa-solid fa-shield-halved"></i> <%= loggedUser.getRole() %> Account</span>

                    <hr style="margin:1.5rem 0; border:none; border-top:1px solid var(--hud-border);">

                    <div style="text-align:left;">
                        <div class="info-row">
                            <span class="info-label">Member Since</span>
                            <span class="info-value"><i class="fa-solid fa-calendar" style="color:var(--hud-blue);margin-right:.35rem;"></i><%= loggedUser.getCreatedAt() != null ? loggedUser.getCreatedAt() : "—" %></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Account Role</span>
                            <span class="info-value"><%= loggedUser.getRole() %></span>
                        </div>
                        <div class="info-row" style="border-bottom:none;">
                            <span class="info-label">Status</span>
                            <span class="info-value"><span class="badge badge-success"><i class="fa-solid fa-circle" style="font-size:8px;"></i> Active</span></span>
                        </div>
                    </div>
                </div>

                <!-- Right: Edit forms -->
                <div style="display:flex;flex-direction:column;gap:1.5rem;">

                    <!-- Personal Info Card -->
                    <div class="form-card" style="border-top:4px solid var(--hud-blue);">
                        <h3><i class="fa-solid fa-user-pen" style="color:var(--hud-blue);"></i> Personal Information</h3>
                        <p class="text-muted text-sm" style="margin-bottom:1.5rem;">Update your display name and contact details.</p>

                        <form action="${pageContext.request.contextPath}/profile" method="post">
                            <input type="hidden" name="action" value="updateInfo">
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="fullName">Full Name</label>
                                    <input type="text" id="fullName" name="fullName" value="<%= loggedUser.getFullName() %>" required>
                                </div>
                                <div class="form-group">
                                    <label for="phone">Phone Number</label>
                                    <input type="text" id="phone" name="phone" value="<%= loggedUser.getPhone() != null ? loggedUser.getPhone() : "" %>" placeholder="e.g. +977-9800000000">
                                </div>
                            </div>
                            <div class="form-group">
                                <label for="email">Email Address</label>
                                <input type="email" id="email" name="email" value="<%= loggedUser.getEmail() %>" readonly>
                                <p class="text-muted text-sm mt-1" style="margin-top:.35rem;"><i class="fa-solid fa-lock" style="font-size:11px;"></i> Email cannot be changed. Contact support if needed.</p>
                            </div>
                            <div style="margin-top:1.25rem;">
                                <button type="submit" class="btn btn-primary"><i class="fa-solid fa-save"></i> Save Changes</button>
                            </div>
                        </form>
                    </div>

                    <!-- Change Password Card -->
                    <div class="form-card" style="border-top:4px solid #d97706;">
                        <h3><i class="fa-solid fa-lock" style="color:#d97706;"></i> Change Password</h3>
                        <p class="text-muted text-sm" style="margin-bottom:1.5rem;">Choose a strong password with at least 8 characters.</p>

                        <form action="${pageContext.request.contextPath}/profile" method="post" id="passwordForm">
                            <input type="hidden" name="action" value="changePassword">
                            <div class="form-group">
                                <label for="currentPassword">Current Password</label>
                                <div style="position:relative;">
                                    <input type="password" id="currentPassword" name="currentPassword" placeholder="Enter your current password" required autocomplete="current-password">
                                    <button type="button" class="toggle-pw" onclick="togglePw('currentPassword', this)" style="position:absolute;right:10px;top:50%;transform:translateY(-50%);background:none;border:none;cursor:pointer;color:var(--hud-gray);">
                                        <i class="fa-solid fa-eye"></i>
                                    </button>
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="newPassword">New Password</label>
                                    <div style="position:relative;">
                                        <input type="password" id="newPassword" name="newPassword" placeholder="Min. 8 characters" required autocomplete="new-password" minlength="8">
                                        <button type="button" class="toggle-pw" onclick="togglePw('newPassword', this)" style="position:absolute;right:10px;top:50%;transform:translateY(-50%);background:none;border:none;cursor:pointer;color:var(--hud-gray);">
                                            <i class="fa-solid fa-eye"></i>
                                        </button>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label for="confirmPassword">Confirm New Password</label>
                                    <div style="position:relative;">
                                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Repeat new password" required autocomplete="new-password" minlength="8">
                                        <button type="button" class="toggle-pw" onclick="togglePw('confirmPassword', this)" style="position:absolute;right:10px;top:50%;transform:translateY(-50%);background:none;border:none;cursor:pointer;color:var(--hud-gray);">
                                            <i class="fa-solid fa-eye"></i>
                                        </button>
                                    </div>
                                </div>
                            </div>
                            <!-- Password strength indicator -->
                            <div id="pwStrengthBar" style="display:none;margin-top:.25rem;margin-bottom:.75rem;">
                                <div style="height:5px;border-radius:3px;background:#e5e7eb;overflow:hidden;">
                                    <div id="pwStrengthFill" style="height:100%;width:0%;transition:width .3s,background .3s;border-radius:3px;"></div>
                                </div>
                                <p id="pwStrengthLabel" class="text-sm" style="margin-top:.3rem;"></p>
                            </div>
                            <div id="pwMismatch" class="alert alert-error" style="display:none;padding:.65rem 1rem;">
                                <i class="fa-solid fa-circle-exclamation"></i> Passwords do not match.
                            </div>
                            <div style="margin-top:1.25rem;">
                                <button type="submit" class="btn btn-warning"><i class="fa-solid fa-key"></i> Update Password</button>
                            </div>
                        </form>
                    </div>

                    <!-- Danger Zone -->
                    <div class="form-card" style="border-top:4px solid var(--hud-red);">
                        <h3><i class="fa-solid fa-triangle-exclamation" style="color:var(--hud-red);"></i> Danger Zone</h3>
                        <p class="text-muted text-sm" style="margin-bottom:1.25rem;">Permanently delete your account and all associated data. This action cannot be undone.</p>
                        <button type="button" class="btn btn-danger btn-sm" onclick="confirmDelete()">
                            <i class="fa-solid fa-trash-can"></i> Delete My Account
                        </button>
                    </div>

                </div><!-- end right column -->
            </div><!-- end grid -->
        </main>
    </div>

    <script>
        // Hamburger toggle
        const hamburgerBtn = document.getElementById('hamburgerBtn');
        const sidebar = document.getElementById('sidebar');
        const overlay = document.getElementById('sidebarOverlay');
        function openSidebar() { sidebar.classList.add('open'); overlay.classList.add('active'); hamburgerBtn.querySelector('i').className = 'fa-solid fa-xmark'; }
        function closeSidebar() { sidebar.classList.remove('open'); overlay.classList.remove('active'); hamburgerBtn.querySelector('i').className = 'fa-solid fa-bars'; }
        hamburgerBtn.addEventListener('click', () => sidebar.classList.contains('open') ? closeSidebar() : openSidebar());
        overlay.addEventListener('click', closeSidebar);
        document.addEventListener('keydown', e => { if (e.key === 'Escape') closeSidebar(); });
        document.querySelectorAll('.sidebar-link').forEach(l => l.addEventListener('click', () => { if (window.innerWidth <= 992) closeSidebar(); }));

        // Toggle password visibility
        function togglePw(fieldId, btn) {
            const field = document.getElementById(fieldId);
            const icon = btn.querySelector('i');
            if (field.type === 'password') { field.type = 'text'; icon.className = 'fa-solid fa-eye-slash'; }
            else { field.type = 'password'; icon.className = 'fa-solid fa-eye'; }
        }

        // Password strength meter
        const newPwField = document.getElementById('newPassword');
        const confirmPwField = document.getElementById('confirmPassword');
        const strengthBar = document.getElementById('pwStrengthBar');
        const strengthFill = document.getElementById('pwStrengthFill');
        const strengthLabel = document.getElementById('pwStrengthLabel');
        const mismatchAlert = document.getElementById('pwMismatch');

        newPwField.addEventListener('input', () => {
            const val = newPwField.value;
            strengthBar.style.display = val.length > 0 ? 'block' : 'none';
            let score = 0;
            if (val.length >= 8) score++;
            if (/[A-Z]/.test(val)) score++;
            if (/[0-9]/.test(val)) score++;
            if (/[^A-Za-z0-9]/.test(val)) score++;
            const levels = [{w:'25%',bg:'#dc2626',t:'Weak'},{w:'50%',bg:'#d97706',t:'Fair'},{w:'75%',bg:'#2563eb',t:'Good'},{w:'100%',bg:'#16a34a',t:'Strong'}];
            const lvl = levels[Math.min(score - 1, 3)] || levels[0];
            strengthFill.style.width = lvl.w; strengthFill.style.background = lvl.bg;
            strengthLabel.textContent = lvl.t; strengthLabel.style.color = lvl.bg;
        });

        confirmPwField.addEventListener('input', () => {
            mismatchAlert.style.display = (confirmPwField.value && confirmPwField.value !== newPwField.value) ? 'flex' : 'none';
        });

        document.getElementById('passwordForm').addEventListener('submit', e => {
            if (newPwField.value !== confirmPwField.value) { e.preventDefault(); mismatchAlert.style.display = 'flex'; }
        });

        // Danger zone
        function confirmDelete() {
            if (confirm('Are you absolutely sure? This will permanently delete your account and all your property listings.')) {
                alert('Account deletion request submitted. Our team will process it within 24 hours.');
            }
        }

        // Responsive: stack the grid on mobile
        function adjustLayout() {
            const grid = document.querySelector('.main-content > div[style*="grid-template-columns"]');
            if (!grid) return;
            if (window.innerWidth <= 768) {
                grid.style.gridTemplateColumns = '1fr';
            } else {
                grid.style.gridTemplateColumns = '1fr 2fr';
            }
        }
        adjustLayout();
        window.addEventListener('resize', adjustLayout);
    </script>
</body>
</html>
