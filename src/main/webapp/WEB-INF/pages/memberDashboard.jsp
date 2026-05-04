<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.safehaven.model.Shelter" %>
<%@ page import="com.safehaven.model.User" %>
<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    String fullName = (loggedUser != null) ? loggedUser.getFullName() : "Host";
    List<Shelter> shelterList = (List<Shelter>) request.getAttribute("shelters");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven - Host Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <!-- Top Navbar -->
    <nav class="navbar">
        <div class="nav-brand"><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven Host Portal</div>
        <div class="nav-links">
            <span class="nav-user"><i class="fa-solid fa-circle-user"></i> Welcome, <%= fullName %></span>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
        </div>
    </nav>

    <div class="dashboard-layout">
        <aside class="sidebar">
            <div class="sidebar-brand">
                <i class="fa-solid fa-hand-holding-heart"></i> Host Control Panel
            </div>
            <div class="sidebar-nav">
                <a href="#" class="sidebar-link active"><i class="fa-solid fa-house-circle-check"></i> My Properties</a>
                <a href="#" class="sidebar-link"><i class="fa-solid fa-bell-concierge"></i> Booking Requests</a>
                <a href="#" class="sidebar-link"><i class="fa-solid fa-id-card"></i> Profile Settings</a>
            </div>
        </aside>

        <main class="main-content">
            <h2 class="section-title">Host Dashboard</h2>

            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <%= request.getAttribute("error") %></div>
            <% } %>
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <%= request.getAttribute("success") %></div>
            <% } %>

            <!-- Add Property Form -->
            <div class="form-card" style="margin-bottom: 2.5rem; border-top: 4px solid var(--hud-blue);">
                <h3><i class="fa-solid fa-plus-circle" style="color:var(--hud-blue);"></i> Register a Property</h3>
                <p class="text-muted" style="margin-bottom: 1.5rem;">List your property to provide temporary shelter for disaster victims.</p>
                
                <form action="${pageContext.request.contextPath}/ShelterServlet" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="providerID" value="<%= (loggedUser != null) ? loggedUser.getUserID() : "" %>">
                    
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
                            <input type="number" id="totalCapacity" name="totalCapacity" min="1" required>
                        </div>
                        <div class="form-group">
                            <label for="currentAvailableBeds">Available Rooms / Spaces</label>
                            <input type="number" id="currentAvailableBeds" name="currentAvailableBeds" min="1" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="propertyImages">Property Images (Upload)</label>
                        <input type="file" id="propertyImages" name="propertyImages" accept="image/*" multiple style="padding:0.4rem;">
                    </div>

                    <button type="submit" class="btn btn-primary" style="margin-top: 1rem;"><i class="fa-solid fa-paper-plane"></i> Submit Listing for Verification</button>
                </form>
            </div>

            <!-- Active Properties Table -->
            <div class="section">
                <h3><i class="fa-solid fa-list-ul"></i> My Active Property Listings</h3>
                <div class="table-wrapper">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Property Title</th>
                                <th>Location</th>
                                <th>Max Capacity</th>
                                <th>Available Spaces</th>
                                <th>Booking Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if (shelterList != null && !shelterList.isEmpty()) {
                                    for (Shelter shelter : shelterList) {
                            %>
                                        <tr>
                                            <td><strong><%= shelter.getShelterName() %></strong></td>
                                            <td><i class="fa-solid fa-location-dot" style="color:var(--hud-gray);"></i> <%= shelter.getAddress() %></td>
                                            <td><%= shelter.getTotalCapacity() %></td>
                                            <td>
                                                <form action="${pageContext.request.contextPath}/ShelterServlet" method="post" style="display:inline; display:flex; align-items:center; gap:0.5rem;">
                                                    <input type="hidden" name="action" value="update">
                                                    <input type="hidden" name="shelterID" value="<%= shelter.getShelterID() %>">
                                                    <input type="number" name="currentAvailableBeds" value="<%= shelter.getCurrentAvailableBeds() %>" class="input-sm" min="0" max="<%= shelter.getTotalCapacity() %>">
                                                    <button type="submit" class="btn btn-primary btn-sm"><i class="fa-solid fa-rotate"></i> Update</button>
                                                </form>
                                            </td>
                                            <td>
                                                <% if (shelter.getCurrentAvailableBeds() == 0) { %>
                                                    <span class="badge badge-danger"><i class="fa-solid fa-ban"></i> Fully Booked</span>
                                                <% } else { %>
                                                    <span class="badge badge-success"><i class="fa-solid fa-check-circle"></i> Available</span>
                                                <% } %>
                                            </td>
                                            <td>
                                                <a href="#" class="btn btn-outline btn-sm" style="color:var(--hud-navy); border-color:var(--hud-border);"><i class="fa-solid fa-eye"></i> View</a>
                                            </td>
                                        </tr>
                            <%
                                    }
                                } else {
                            %>
                                    <tr>
                                        <td colspan="6" class="text-center" style="padding: 3rem;">
                                            <i class="fa-solid fa-building-circle-xmark" style="font-size: 3rem; color: #cbd5e1; margin-bottom: 1rem;"></i>
                                            <p class="text-muted" style="font-size: 16px;">You have no active properties listed yet.</p>
                                        </td>
                                    </tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>

        </main>
    </div>

</body>
</html>
