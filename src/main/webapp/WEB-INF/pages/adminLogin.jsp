<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>SafeHaven - Staff Administration Login</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    </head>

    <body>
        <div class="auth-wrapper"
            style="background: linear-gradient(rgba(135, 206, 235, 0.85), rgba(135, 206, 235, 0.85)), url('https://images.unsplash.com/photo-1541888086925-0c770fb59c55?ixlib=rb-1.2.1&auto=format&fit=crop&w=1920&q=80') center/cover;">
            <div class="auth-card"
                style="box-shadow: 0 25px 50px -12px rgba(0,0,0,0.5); border-top: 4px solid var(--hud-red);">
                <div class="auth-logo">
                    <h1 style="color: var(--hud-navy);"><i class="fa-solid fa-shield-halved"></i> Staff Portal</h1>
                    <p>Authorized Administrator Access Only</p>
                </div>

                <% if (request.getAttribute("error") !=null) { %>
                    <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i>
                        <%= request.getAttribute("error") %>
                    </div>
                    <% } %>

                        <form action="${pageContext.request.contextPath}/adminLogin" method="post">
                            <div class="form-group">
                                <label for="email">Staff Email</label>
                                <input type="email" id="email" name="email" placeholder="admin@safehaven.org" required>
                            </div>
                            <div class="form-group">
                                <label for="password">Password</label>
                                <input type="password" id="password" name="password" placeholder="Enter secure password"
                                    required>
                            </div>
                            <button type="submit" class="btn btn-danger btn-full"><i
                                    class="fa-solid fa-unlock-keyhole"></i> Secure Login</button>
                        </form>

                        <p class="auth-link" style="margin-top: 1.5rem;"><a
                                href="${pageContext.request.contextPath}/login"><i class="fa-solid fa-arrow-left"></i>
                                Return to Member Login</a></p>
            </div>
        </div>
    </body>

    </html>