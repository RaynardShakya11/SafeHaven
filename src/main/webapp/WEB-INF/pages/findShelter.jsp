<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.Shelter" %>
<%
    List<Shelter> searchResults = (List<Shelter>) request.getAttribute("searchResults");
    String locationParam = request.getParameter("location") != null ? request.getParameter("location") : "";
    String capacityParam = request.getParameter("capacity") != null ? request.getParameter("capacity") : "";
    String availabilityParam = request.getParameter("availability") != null ? request.getParameter("availability") : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven — Find Shelter</title>
    <meta name="description" content="Search through verified community shelter providers on SafeHaven.">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .search-box {
            background: #fff;
            border: 1px solid var(--hud-border);
            border-radius: 8px;
            padding: 2rem;
            margin-bottom: 2.5rem;
            border-top: 4px solid var(--hud-blue);
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        }
        .search-box h3 { margin-bottom: 1.25rem; color: var(--hud-navy); }
        .page-hero {
            background: linear-gradient(135deg, rgba(10,44,86,0.96), rgba(0,95,174,0.88)),
                        url('https://images.unsplash.com/photo-1469571486292-0ba58a3f068b?ixlib=rb-1.2.1&auto=format&fit=crop&w=1920&q=80') center/cover;
            color: #fff;
            padding: 4rem 1.5rem 5rem;
            text-align: center;
        }
        .page-hero h1 { color: #fff; font-size: 2.5rem; margin-bottom: .75rem; }
        .page-hero p  { color: #e2e8f0; font-size: 1.1rem; max-width: 600px; margin: 0 auto; }
        .public-navbar {
            background: var(--hud-navy);
            padding: 0 1.5rem;
            height: var(--navbar-height);
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: sticky;
            top: 0;
            z-index: 200;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.15);
        }
        .public-nav-links { display: flex; align-items: center; gap: 1.5rem; }
        .mobile-nav-toggle {
            display: none;
            background: none;
            border: none;
            color: #fff;
            font-size: 1.4rem;
            cursor: pointer;
            padding: .5rem;
            border-radius: 4px;
        }
        .mobile-nav-toggle:hover { background: rgba(255,255,255,.12); }
        @media (max-width: 768px) {
            .mobile-nav-toggle { display: flex; align-items: center; }
            .public-nav-links {
                display: none;
                position: fixed;
                top: var(--navbar-height);
                left: 0; right: 0;
                background: var(--hud-navy);
                flex-direction: column;
                align-items: flex-start;
                padding: 1rem 1.5rem 1.5rem;
                gap: .5rem;
                z-index: 199;
                box-shadow: 0 8px 16px rgba(0,0,0,.2);
            }
            .public-nav-links.open { display: flex; }
            .public-nav-links .nav-link { padding: .65rem 0; width: 100%; border-bottom: 1px solid rgba(255,255,255,.08); }
            .public-nav-links .btn { margin-top: .5rem; width: 100%; justify-content: center; }
            .page-hero { padding: 3rem 1rem 4rem; }
            .page-hero h1 { font-size: 1.9rem; }
        }
    </style>
</head>
<body>

    <!-- Public Navbar -->
    <nav class="public-navbar">
        <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven</div>
        <button class="mobile-nav-toggle" id="mobileNavToggle" aria-label="Toggle navigation">
            <i class="fa-solid fa-bars"></i>
        </button>
        <div class="public-nav-links" id="publicNavLinks">
            <a href="${pageContext.request.contextPath}/" class="nav-link">Home</a>
            <a href="${pageContext.request.contextPath}/findShelter" class="nav-link" style="color:#60a5fa;font-weight:600;">Find Shelter</a>
            <a href="${pageContext.request.contextPath}/register" class="nav-link">Become a Host</a>
            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline btn-sm">Login</a>
        </div>
    </nav>

    <!-- Page Hero -->
    <div class="page-hero">
        <h1><i class="fa-solid fa-magnifying-glass-location"></i> Find a Safe Haven</h1>
        <p>Search verified community shelter providers ready to offer temporary housing to disaster survivors.</p>
    </div>

    <main class="container">

        <!-- Search Box -->
        <div class="search-box">
            <h3><i class="fa-solid fa-sliders" style="color:var(--hud-blue);"></i> Search Shelters</h3>
            <form action="${pageContext.request.contextPath}/findShelter" method="get">
                <div class="form-row">
                    <div class="form-group">
                        <label for="location"><i class="fa-solid fa-location-dot"></i> Location / City</label>
                        <input type="text" id="location" name="location" placeholder="e.g. Kathmandu" value="<%= locationParam %>">
                    </div>
                    <div class="form-group">
                        <label for="capacity"><i class="fa-solid fa-people-group"></i> Required Capacity</label>
                        <input type="number" id="capacity" name="capacity" min="1" placeholder="Number of people" value="<%= capacityParam %>">
                    </div>
                    <div class="form-group">
                        <label for="availability"><i class="fa-solid fa-calendar-days"></i> Availability Date</label>
                        <input type="date" id="availability" name="availability" value="<%= availabilityParam %>">
                    </div>
                </div>
                <div style="margin-top:1rem;display:flex;gap:.75rem;flex-wrap:wrap;">
                    <button type="submit" class="btn btn-primary"><i class="fa-solid fa-magnifying-glass"></i> Search Shelters</button>
                    <% if (!locationParam.isEmpty() || !capacityParam.isEmpty() || !availabilityParam.isEmpty()) { %>
                        <a href="${pageContext.request.contextPath}/findShelter" class="btn btn-outline" style="color:var(--hud-navy);border-color:var(--hud-border);">
                            <i class="fa-solid fa-xmark"></i> Clear Filters
                        </a>
                    <% } %>
                </div>
            </form>
        </div>

        <!-- Results Count -->
        <% if (searchResults != null) { %>
        <div style="margin-bottom:1.5rem;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:.5rem;">
            <p class="text-muted"><i class="fa-solid fa-filter"></i>
                <strong style="color:var(--hud-navy);"><%= searchResults.size() %></strong> shelter<%= searchResults.size() != 1 ? "s" : "" %> found
                <% if (!locationParam.isEmpty()) { %> near "<%= locationParam %>"<% } %>
            </p>
        </div>
        <% } %>

        <!-- Shelter Grid -->
        <div class="shelter-grid">
            <% if (searchResults != null && !searchResults.isEmpty()) {
                int[] imgSeeds = {1518780664697L > 0 ? 0 : 0, 1, 2, 3};
                String[] imgs = {
                    "https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=800&q=80",
                    "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800&q=80",
                    "https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=800&q=80",
                    "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=800&q=80"
                };
                int idx = 0;
                for (Shelter shelter : searchResults) {
                    String imgUrl = imgs[idx % imgs.length]; idx++;
            %>
                <div class="shelter-card">
                    <div class="shelter-img" style="background-image:url('<%= imgUrl %>');">
                        <div class="shelter-img-overlay">
                            <h3><%= shelter.getShelterName() %></h3>
                        </div>
                    </div>
                    <div class="shelter-card-body">
                        <div class="shelter-meta">
                            <div class="shelter-meta-item"><i class="fa-solid fa-location-dot" style="color:var(--hud-blue);"></i> <%= shelter.getAddress() %></div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-bed" style="color:#16a34a;"></i>
                                <span class="badge badge-success"><%= shelter.getCurrentAvailableBeds() %> spaces available</span>
                            </div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-person" style="color:var(--hud-gray);"></i> <strong>Host:</strong> <%= shelter.getProviderName() != null ? shelter.getProviderName() : "Community Host" %></div>
                        </div>
                        <div class="shelter-card-footer">
                            <span class="badge badge-info"><i class="fa-solid fa-people-roof"></i> <%= shelter.getTotalCapacity() %> total beds</span>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm">
                                <i class="fa-solid fa-house-circle-check"></i> Request Stay
                            </a>
                        </div>
                    </div>
                </div>
            <% } } else { %>
                <!-- Fallback sample shelters -->
                <div class="shelter-card">
                    <div class="shelter-img" style="background-image:url('https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=800&q=80');">
                        <div class="shelter-img-overlay"><h3>Community Hall Center</h3></div>
                    </div>
                    <div class="shelter-card-body">
                        <div class="shelter-meta">
                            <div class="shelter-meta-item"><i class="fa-solid fa-location-dot" style="color:var(--hud-blue);"></i> Durbar Square, Kathmandu</div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-bed" style="color:#16a34a;"></i> <span class="badge badge-success">50 spaces available</span></div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-phone" style="color:var(--hud-gray);"></i> 9801234567</div>
                        </div>
                        <div class="shelter-card-footer">
                            <span class="badge badge-info">100 total beds</span>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm"><i class="fa-solid fa-house-circle-check"></i> Request Stay</a>
                        </div>
                    </div>
                </div>
                <div class="shelter-card">
                    <div class="shelter-img" style="background-image:url('https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800&q=80');">
                        <div class="shelter-img-overlay"><h3>Green Valley Guest House</h3></div>
                    </div>
                    <div class="shelter-card-body">
                        <div class="shelter-meta">
                            <div class="shelter-meta-item"><i class="fa-solid fa-location-dot" style="color:var(--hud-blue);"></i> Lakeside, Pokhara</div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-bed" style="color:#16a34a;"></i> <span class="badge badge-success">12 spaces available</span></div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-phone" style="color:var(--hud-gray);"></i> 9845678910</div>
                        </div>
                        <div class="shelter-card-footer">
                            <span class="badge badge-info">20 total beds</span>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm"><i class="fa-solid fa-house-circle-check"></i> Request Stay</a>
                        </div>
                    </div>
                </div>
                <div class="shelter-card">
                    <div class="shelter-img" style="background-image:url('https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=800&q=80');">
                        <div class="shelter-img-overlay"><h3>Riverside Relief Camp</h3></div>
                    </div>
                    <div class="shelter-card-body">
                        <div class="shelter-meta">
                            <div class="shelter-meta-item"><i class="fa-solid fa-location-dot" style="color:var(--hud-blue);"></i> Narayanghat, Chitwan</div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-bed" style="color:#16a34a;"></i> <span class="badge badge-success">100 spaces available</span></div>
                            <div class="shelter-meta-item"><i class="fa-solid fa-phone" style="color:var(--hud-gray);"></i> 9811223344</div>
                        </div>
                        <div class="shelter-card-footer">
                            <span class="badge badge-info">150 total beds</span>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm"><i class="fa-solid fa-house-circle-check"></i> Request Stay</a>
                        </div>
                    </div>
                </div>
            <% } %>
        </div>

    </main>

    <footer class="footer">
        <div class="container text-center">
            <p>&copy; 2026 SafeHaven Initiative. All Rights Reserved.</p>
        </div>
    </footer>

    <script>
        const toggle = document.getElementById('mobileNavToggle');
        const navLinks = document.getElementById('publicNavLinks');
        toggle.addEventListener('click', () => {
            const isOpen = navLinks.classList.toggle('open');
            toggle.querySelector('i').className = isOpen ? 'fa-solid fa-xmark' : 'fa-solid fa-bars';
        });
    </script>
</body>
</html>