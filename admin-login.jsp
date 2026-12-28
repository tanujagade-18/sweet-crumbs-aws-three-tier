<%@ page import="java.security.MessageDigest" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String configuredUser = System.getenv("ADMIN_USERNAME");
    String configuredPass = System.getenv("ADMIN_PASSWORD");

    String enteredUser = request.getParameter("username");
    String enteredPass = request.getParameter("password");

    boolean valid = false;

    if (configuredUser != null && configuredPass != null
        && enteredUser != null && enteredPass != null) {
        valid =
            MessageDigest.isEqual(
                configuredUser.getBytes(StandardCharsets.UTF_8),
                enteredUser.getBytes(StandardCharsets.UTF_8)
            ) &&
            MessageDigest.isEqual(
                configuredPass.getBytes(StandardCharsets.UTF_8),
                enteredPass.getBytes(StandardCharsets.UTF_8)
            );
    }

    if (valid) {
        session.setAttribute("adminAuthenticated", Boolean.TRUE);
        session.setMaxInactiveInterval(900);
        response.sendRedirect("admin.jsp");
        return;
    } else {
        request.setAttribute("loginError", "Invalid username or password.");
    }
}
%>
<!DOCTYPE html>
<html>
<head>
<title>Sweet Crumbs | Admin Login</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
body{margin:0;background:#f4eee5;font-family:Arial,sans-serif;display:flex;align-items:center;justify-content:center;min-height:100vh;color:#493326}
.login{background:#fffaf3;padding:38px;border-radius:16px;width:340px;max-width:85%;box-shadow:0 10px 35px #49332622}
h1{text-align:center;margin-bottom:8px}
p{text-align:center;color:#806b5c}
input{box-sizing:border-box;width:100%;padding:13px;margin:10px 0;border:1px solid #d8c7b5;border-radius:7px;font-size:15px}
button{width:100%;padding:14px;background:#70452f;color:white;border:0;border-radius:7px;font-size:16px;cursor:pointer}
.error{color:#b42318;text-align:center}
</style>
</head>
<body>
<div class="login">
<h1>Sweet Crumbs</h1>
<p>Administrator Login</p>
<% if (request.getAttribute("loginError") != null) { %>
<div class="error">Invalid username or password.</div>
<% } %>
<form method="post" action="admin-login.jsp">
<input name="username" placeholder="Username" required autocomplete="username">
<input type="password" name="password" placeholder="Password" required autocomplete="current-password">
<button type="submit">Login Securely</button>
</form>
</div>
</body>
</html>
