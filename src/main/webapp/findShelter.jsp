<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.Shelter" %>
<%
    List<Shelter> searchResults = (List<Shelter>) request.getAttribute("searchResults");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven - Find Shelter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        @media (max-width: 768px) {
            .search-form { flex-direction: column; align-items: stretch; }
            .search-form .btn { margin-top: 1rem; }
        }
    </style>
</head>
<body>

    <!-- Navigation Bar -->
    <nav class="navbar">
        <div class="nav-brand">SafeHaven</div>
        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/" class="nav-link">Home</a>
            <a href="${pageContext.request.contextPath}/findShelter.jsp" class="nav-link" style="color: #1d4ed8; font-weight: 600;">Find Shelter</a>
            <a href="${pageContext.request.contextPath}/register" class="nav-link">Become a Host</a>
            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline">Login</a>
        </div>
    </nav>

    <!-- Main Content -->
    <main class="container">
        
        <div class="text-center section-title">
            <h2>Find a Temporary Safe Haven</h2>
            <p class="text-muted">Search through verified community hosts willing to provide shelter.</p>
        </div>

        <!-- Search Bar Interface -->
        <div class="search-container">
            <form action="${pageContext.request.contextPath}/findShelter.jsp" method="get" class="search-form">
                <div class="form-group">
                    <label for="location">Location / City</label>
                    <input type="text" id="location" name="location" placeholder="e.g. Kathmandu" value="<%= request.getParameter("location") != null ? request.getParameter("location") : "" %>">
                </div>
                <div class="form-group">
                    <label for="capacity">Required Capacity</label>
                    <input type="number" id="capacity" name="capacity" min="1" placeholder="Number of people" value="<%= request.getParameter("capacity") != null ? request.getParameter("capacity") : "" %>">
                </div>
                <div class="form-group">
                    <label for="availability">Availability Date</label>
                    <input type="date" id="availability" name="availability" value="<%= request.getParameter("availability") != null ? request.getParameter("availability") : "" %>">
                </div>
                <button type="submit" class="btn btn-primary" style="padding: 0.55rem 1.5rem; font-size: 15px;">Search</button>
            </form>
        </div>

        <!-- Search Results -->
        <div class="shelter-grid">
            <%
                if (searchResults != null && !searchResults.isEmpty()) {
                    for (Shelter shelter : searchResults) {
            %>
                        <div class="shelter-card">
                            <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1518780664697-55e3ad937233?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');"></div>
                            <div class="shelter-card-body">
                                <h3><%= shelter.getShelterName() %></h3>
                                <p class="text-muted"><%= shelter.getAddress() %></p>
                                <div class="shelter-meta" style="margin-bottom: 1rem;">
                                    <span class="badge badge-success"><%= shelter.getCurrentAvailableBeds() %> Spaces Available</span>
                                    <p style="margin-top: 0.5rem; font-size: 13px;"><strong>Host:</strong> <%= shelter.getProviderName() %></p>
                                </div>
                                <button class="btn btn-outline btn-full">Request Accommodation</button>
                            </div>
                        </div>
            <%
                    }
                } else {
            %>
                    <!-- Fallback mockup data when backend list is empty -->
                    <div class="shelter-card">
                        <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1518780664697-55e3ad937233?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');"></div>
                        <div class="shelter-card-body">
                            <h3>Community Hall Center</h3>
                            <p class="text-muted">Durbar Square, Kathmandu</p>
                            <div class="shelter-meta" style="margin-bottom: 1rem;">
                                <span class="badge badge-success">50 Spaces Available</span>
                                <p style="margin-top: 0.5rem; font-size: 13px;"><strong>Host Contact:</strong> 9801234567</p>
                            </div>
                            <button class="btn btn-primary btn-full">Request Accommodation</button>
                        </div>
                    </div>

                    <div class="shelter-card">
                        <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');"></div>
                        <div class="shelter-card-body">
                            <h3>Green Valley Guest House</h3>
                            <p class="text-muted">Lakeside, Pokhara</p>
                            <div class="shelter-meta" style="margin-bottom: 1rem;">
                                <span class="badge badge-success">12 Spaces Available</span>
                                <p style="margin-top: 0.5rem; font-size: 13px;"><strong>Host Contact:</strong> 9845678910</p>
                            </div>
                            <button class="btn btn-primary btn-full">Request Accommodation</button>
                        </div>
                    </div>

                    <div class="shelter-card">
                        <div class="shelter-img" style="background-image: url('https://images.unsplash.com/photo-1555854877-bab0e564b8d5?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80');"></div>
                        <div class="shelter-card-body">
                            <h3>Riverside Relief Camp</h3>
                            <p class="text-muted">Narayanghat, Chitwan</p>
                            <div class="shelter-meta" style="margin-bottom: 1rem;">
                                <span class="badge badge-success">100 Spaces Available</span>
                                <p style="margin-top: 0.5rem; font-size: 13px;"><strong>Host Contact:</strong> 9811223344</p>
                            </div>
                            <button class="btn btn-primary btn-full">Request Accommodation</button>
                        </div>
                    </div>
            <%
                }
            %>
        </div>

    </main>

    <footer class="footer">
        <div class="container text-center">
            <p>&copy; 2026 SafeHaven Initiative. All Rights Reserved.</p>
        </div>
    </footer>

</body>
</html>
