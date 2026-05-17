<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven - Find Shelter</title>
    <!-- FontAwesome for interactive icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <!-- Navigation Bar -->
    <nav class="navbar">
        <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven</div>
        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/" class="nav-link">Home</a>
            <a href="${pageContext.request.contextPath}/findShelter.jsp" class="nav-link">Find Shelter</a>
            <a href="${pageContext.request.contextPath}/register" class="nav-link">Become a Host</a>
            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline"><i class="fa-solid fa-right-to-bracket"></i> Login</a>
        </div>
    </nav>

    <!-- Hero Section -->
    <header class="hero-section">
        <h1 class="hero-title">Hope in Times of Crisis</h1>
        <p class="hero-subtitle">Connecting natural disaster survivors with verified, safe, and welcoming temporary shelter providers.</p>
    </header>

    <!-- Interactive HUD-Style Search Overlay -->
    <div class="hero-search-box">
        <h3><i class="fa-solid fa-magnifying-glass-location"></i> Find Safe Temporary Shelter</h3>
        <form action="${pageContext.request.contextPath}/findShelter.jsp" method="get" class="search-form">
            <div class="form-group">
                <label for="location">Location / City</label>
                <input type="text" id="location" name="location" placeholder="e.g. Kathmandu, Nepal">
            </div>
            <div class="form-group">
                <label for="capacity">Required Beds</label>
                <input type="number" id="capacity" name="capacity" min="1" placeholder="Number of people">
            </div>
            <button type="submit" class="btn btn-primary" style="padding: 0.65rem 2rem; margin-bottom: 0px;"><i class="fa-solid fa-search"></i> Search</button>
        </form>
    </div>

    <!-- Impact Statistics -->
    <section class="container" style="padding-top: 1rem;">
        <h2 class="text-center section-title" style="margin-bottom: 3rem;">Our National Impact</h2>
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon"><i class="fa-solid fa-users-rays"></i></div>
                <div class="stat-content">
                    <div class="stat-label">Families Sheltered</div>
                    <div class="stat-value">1,240+</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fa-solid fa-hand-holding-heart"></i></div>
                <div class="stat-content">
                    <div class="stat-label">Active Hosts</div>
                    <div class="stat-value">500+</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fa-solid fa-map-location-dot"></i></div>
                <div class="stat-content">
                    <div class="stat-label">Cities Covered</div>
                    <div class="stat-value">48</div>
                </div>
            </div>
        </div>
    </section>

    <!-- Recent Shelters Showcase -->
    <section class="container">
        <h2 class="text-center section-title" style="margin-bottom: 3rem;">Recently Verified Shelters</h2>
        <div class="shelter-grid">
            <div class="shelter-card">
                <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1518780664697-55e3ad937233?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');">
                    <div class="shelter-img-overlay">
                        <h3>Community Hall Center</h3>
                    </div>
                </div>
                <div class="shelter-card-body">
                    <div class="shelter-meta">
                        <div class="shelter-meta-item"><i class="fa-solid fa-location-dot"></i> Kathmandu, Nepal</div>
                        <div class="shelter-meta-item"><i class="fa-solid fa-bed"></i> <span class="badge badge-success">50 Beds Available</span></div>
                    </div>
                    <div class="shelter-card-footer">
                        <a href="${pageContext.request.contextPath}/findShelter.jsp" class="btn btn-outline" style="color: var(--hud-blue); border-color: var(--hud-border);">View Details <i class="fa-solid fa-arrow-right"></i></a>
                    </div>
                </div>
            </div>
            
            <div class="shelter-card">
                <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');">
                    <div class="shelter-img-overlay">
                        <h3>Green Valley Guest House</h3>
                    </div>
                </div>
                <div class="shelter-card-body">
                    <div class="shelter-meta">
                        <div class="shelter-meta-item"><i class="fa-solid fa-location-dot"></i> Pokhara, Nepal</div>
                        <div class="shelter-meta-item"><i class="fa-solid fa-bed"></i> <span class="badge badge-success">12 Beds Available</span></div>
                    </div>
                    <div class="shelter-card-footer">
                        <a href="${pageContext.request.contextPath}/findShelter.jsp" class="btn btn-outline" style="color: var(--hud-blue); border-color: var(--hud-border);">View Details <i class="fa-solid fa-arrow-right"></i></a>
                    </div>
                </div>
            </div>
            
            <div class="shelter-card">
                <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1555854877-bab0e564b8d5?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');">
                    <div class="shelter-img-overlay">
                        <h3>Riverside Relief Camp</h3>
                    </div>
                </div>
                <div class="shelter-card-body">
                    <div class="shelter-meta">
                        <div class="shelter-meta-item"><i class="fa-solid fa-location-dot"></i> Chitwan, Nepal</div>
                        <div class="shelter-meta-item"><i class="fa-solid fa-bed"></i> <span class="badge badge-success">100 Beds Available</span></div>
                    </div>
                    <div class="shelter-card-footer">
                        <a href="${pageContext.request.contextPath}/findShelter.jsp" class="btn btn-outline" style="color: var(--hud-blue); border-color: var(--hud-border);">View Details <i class="fa-solid fa-arrow-right"></i></a>
                    </div>
                </div>
            </div>
        </div>
        <div class="text-center" style="margin-top: 3rem;">
            <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-lg"><i class="fa-solid fa-plus"></i> List Your Property</a>
        </div>
    </section>

    <footer class="footer">
        <div class="container text-center">
            <p><i class="fa-solid fa-shield-heart"></i> &copy; 2026 SafeHaven Initiative. All Rights Reserved.</p>
        </div>
    </footer>

</body>
</html>
