<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeHaven - Member Login</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .login-container {
            display: flex;
            min-height: 100vh;
        }
        .login-banner {
            flex: 1;
            background: linear-gradient(135deg, rgba(10, 44, 86, 0.9), rgba(0, 95, 174, 0.8)), url('https://images.unsplash.com/photo-1469571486292-0ba58a3f068b?ixlib=rb-1.2.1&auto=format&fit=crop&w=1920&q=80') center/cover;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            color: white;
            padding: 3rem;
            text-align: center;
        }
        .login-banner h1 {
            color: white;
            font-size: 3rem;
            margin-bottom: 1rem;
            text-shadow: 0 2px 4px rgba(0,0,0,0.3);
        }
        .login-banner p {
            font-size: 1.25rem;
            max-width: 500px;
            opacity: 0.9;
        }
        .login-form-wrapper {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            background-color: var(--hud-light-gray);
            padding: 2rem;
        }
        .auth-card-modern {
            background: white;
            padding: 3rem;
            border-radius: 12px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.05);
            width: 100%;
            max-width: 450px;
            border-top: 5px solid var(--hud-blue);
        }
        .social-login {
            display: flex;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }
        .btn-social {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            padding: 0.6rem;
            border-radius: 4px;
            border: 1px solid var(--hud-border);
            background: white;
            color: var(--hud-gray);
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-social:hover {
            background: var(--hud-light-gray);
            color: var(--hud-navy);
        }
        .divider {
            display: flex;
            align-items: center;
            text-align: center;
            margin: 1.5rem 0;
            color: var(--hud-gray);
            font-size: 0.9rem;
        }
        .divider::before, .divider::after {
            content: '';
            flex: 1;
            border-bottom: 1px solid var(--hud-border);
        }
        .divider:not(:empty)::before {
            margin-right: .5em;
        }
        .divider:not(:empty)::after {
            margin-left: .5em;
        }
        .form-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            font-size: 0.9rem;
        }
        .input-icon-wrapper {
            position: relative;
        }
        .input-icon-wrapper i {
            position: absolute;
            top: 50%;
            left: 1rem;
            transform: translateY(-50%);
            color: var(--hud-gray);
        }
        .input-icon-wrapper input {
            padding-left: 2.5rem;
        }
        @media (max-width: 768px) {
            .login-container { flex-direction: column; }
            .login-banner { padding: 3rem 2rem; }
            .login-banner h1 { font-size: 2rem; }
            .auth-card-modern { padding: 2rem 1.5rem; }
        }
        @media (max-width: 480px) {
            .login-banner { display: none; }
            .login-form-wrapper { min-height: 100vh; }
            .auth-card-modern { padding: 1.75rem 1.25rem; border-radius: 0; box-shadow: none; border-top-width: 4px; }
            .social-login { flex-direction: column; }
        }
        .pw-toggle {
            position: absolute;
            right: .75rem;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            color: var(--hud-gray);
            padding: .25rem;
            font-size: .95rem;
        }
        .pw-toggle:hover { color: var(--hud-navy); }
    </style>
</head>
<body>

<div class="login-container">
    <div class="login-banner">
        <h1><i class="fa-solid fa-house-chimney-medical"></i> SafeHaven</h1>
        <p>Connecting natural disaster survivors with verified, safe, and welcoming temporary shelter providers.</p>
    </div>

    <div class="login-form-wrapper">
        <div class="auth-card-modern">
            <div class="text-center" style="margin-bottom: 2rem;">
                <h2 style="color: var(--hud-navy); margin-bottom: 0.5rem;">Welcome Back</h2>
                <p class="text-muted">Sign in to your account to continue</p>
            </div>

            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error"><i class="fa-solid fa-triangle-exclamation"></i> <%= request.getAttribute("error") %></div>
            <% } %>
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success"><i class="fa-solid fa-check-circle"></i> <%= request.getAttribute("success") %></div>
            <% } %>

            <div class="social-login">
                <button class="btn-social" type="button" onclick="alert('Google login integration coming soon!')">
                    <img src="https://cdn-icons-png.flaticon.com/512/2991/2991148.png" alt="Google" style="width:18px;"> Google
                </button>
                <button class="btn-social" type="button" onclick="alert('Facebook login integration coming soon!')">
                    <i class="fa-brands fa-facebook" style="color: #1877F2; font-size: 1.2rem;"></i> Facebook
                </button>
            </div>

            <div class="divider">OR CONTINUE WITH EMAIL</div>

            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label for="email">Email address</label>
                    <div class="input-icon-wrapper">
                        <i class="fa-regular fa-envelope"></i>
                        <input type="email" id="email" name="email" placeholder="you@example.com" required>
                    </div>
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="input-icon-wrapper" style="position:relative;">
                        <i class="fa-solid fa-lock"></i>
                        <input type="password" id="password" name="password" placeholder="Enter your password" required style="padding-right:2.5rem;">
                        <button type="button" class="pw-toggle" onclick="toggleLoginPw()" aria-label="Show/hide password">
                            <i class="fa-solid fa-eye" id="pwEyeIcon"></i>
                        </button>
                    </div>
                </div>
                
                <div class="form-options">
                    <label style="display: flex; align-items: center; gap: 0.5rem; font-weight: normal; margin: 0; cursor: pointer; color: var(--hud-gray);">
                        <input type="checkbox" name="remember" style="width: auto;"> Remember me
                    </label>
                    <a href="#" onclick="alert('Password recovery process coming soon.')" style="font-weight: 600;">Forgot password?</a>
                </div>

                <button type="submit" class="btn btn-primary btn-full" style="font-size: 1rem; padding: 0.8rem;"><i class="fa-solid fa-right-to-bracket"></i> Sign in</button>
            </form>

            <div class="text-center" style="margin-top: 1.5rem; border-top: 1px solid var(--hud-border); padding-top: 1.5rem;">
                <p class="auth-link">Don't have an account? <a href="${pageContext.request.contextPath}/register" style="font-weight: 600;">Register here</a></p>
                <p class="auth-link" style="margin-top: 1rem; font-size: 14px;">
                    <a href="${pageContext.request.contextPath}/adminLogin" style="color: var(--hud-gray);"><i class="fa-solid fa-shield-halved"></i> Staff / Admin Login</a>
                </p>
            </div>
        </div>
    </div>
</div>

<script>
    function toggleLoginPw() {
        const field = document.getElementById('password');
        const icon  = document.getElementById('pwEyeIcon');
        if (field.type === 'password') { field.type = 'text'; icon.className = 'fa-solid fa-eye-slash'; }
        else { field.type = 'password'; icon.className = 'fa-solid fa-eye'; }
    }
</script>

</body>
</html>
