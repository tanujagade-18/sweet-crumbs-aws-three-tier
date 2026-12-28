<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
if (!Boolean.TRUE.equals(session.getAttribute("adminAuthenticated"))) {
    response.sendRedirect("admin-login.jsp");
    return;
}

if (!"POST".equalsIgnoreCase(request.getMethod())) {
    response.sendError(405);
    return;
}

String sessionToken = (String) session.getAttribute("csrfToken");
String requestToken = request.getParameter("csrfToken");

if (sessionToken == null || requestToken == null ||
    !java.security.MessageDigest.isEqual(
        sessionToken.getBytes("UTF-8"),
        requestToken.getBytes("UTF-8"))) {
    response.sendError(403, "Invalid request token");
    return;
}

String orderId = request.getParameter("orderId");
String newStatus = request.getParameter("status");

Set<String> allowedStatuses = new HashSet<>(Arrays.asList(
    "Pending",
    "Confirmed",
    "Preparing",
    "Out for Delivery",
    "Delivered"
));

try {
    int id = Integer.parseInt(orderId);

    if (!allowedStatuses.contains(newStatus)) {
        response.sendError(400, "Invalid order status");
        return;
    }

    String host = System.getenv("DB_HOST");
    String db = System.getenv("DB_NAME");
    String user = System.getenv("DB_USER");
    String password = System.getenv("DB_PASSWORD");

    Class.forName("com.mysql.cj.jdbc.Driver");

    String url = "jdbc:mysql://" + host + ":3306/" + db
        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    try (Connection con = DriverManager.getConnection(url,user,password);
         PreparedStatement ps = con.prepareStatement(
             "UPDATE bakery_orders SET status=? WHERE id=?")) {

        ps.setString(1, newStatus);
        ps.setInt(2, id);

        if (ps.executeUpdate() == 1) {
            response.sendRedirect("admin.jsp");
        } else {
            response.sendError(404, "Order not found");
        }
    }

} catch (Exception e) {
    application.log("Sweet Crumbs order update error", e);
    response.sendError(500, "Unable to update order status");
}
%>
