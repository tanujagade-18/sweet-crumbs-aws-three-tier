<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%!
String esc(String s) {
    if (s == null) return "";
    return s.replace("&","&amp;").replace("<","&lt;")
            .replace(">","&gt;").replace("\"","&quot;")
            .replace("'","&#39;");
}
%>

<%
if (!Boolean.TRUE.equals(session.getAttribute("adminAuthenticated"))) {
    response.sendRedirect("admin-login.jsp");
    return;
}
if (session.getAttribute("csrfToken") == null) {
    byte[] tokenBytes = new byte[32];
    new java.security.SecureRandom().nextBytes(tokenBytes);
    session.setAttribute("csrfToken",
        java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(tokenBytes));
}
String csrfToken = (String) session.getAttribute("csrfToken");
%>

<%
int totalOrders = 0;
int pendingOrders = 0;
BigDecimal revenue = BigDecimal.ZERO;
List<Map<String,Object>> orders = new ArrayList<>();
String error = null;

String host = System.getenv("DB_HOST");
String db = System.getenv("DB_NAME");
String user = System.getenv("DB_USER");
String password = System.getenv("DB_PASSWORD");

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    String url = "jdbc:mysql://" + host + ":3306/" + db
        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    try (Connection con = DriverManager.getConnection(url,user,password)) {

        try (PreparedStatement ps = con.prepareStatement(
            "SELECT COUNT(*) AS total, " +
            "COALESCE(SUM(total_amount),0) AS revenue, " +
            "COALESCE(SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END),0) AS pending " +
            "FROM bakery_orders");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                totalOrders = rs.getInt("total");
                revenue = rs.getBigDecimal("revenue");
                pendingOrders = rs.getInt("pending");
            }
        }

        String sql =
            "SELECT o.id,o.total_amount,o.status,o.created_at, " +
            "c.name,c.email,c.phone " +
            "FROM bakery_orders o " +
            "JOIN bakery_customers c ON o.customer_id=c.id " +
            "ORDER BY o.id DESC LIMIT 50";

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,Object> item = new HashMap<>();
                item.put("id",rs.getInt("id"));
                item.put("total",rs.getBigDecimal("total_amount"));
                item.put("status",rs.getString("status"));
                item.put("date",rs.getTimestamp("created_at"));
                item.put("name",rs.getString("name"));
                item.put("email",rs.getString("email"));
                item.put("phone",rs.getString("phone"));
                orders.add(item);
            }
        }
    }
} catch (Exception e) {
    application.log("Sweet Crumbs admin dashboard error",e);
    error = "Dashboard data is temporarily unavailable.";
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Admin Dashboard | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.admin-page{background:#f8f2e9;min-height:80vh;padding:45px 5%}
.admin-page h1{color:#4b2e22;text-align:center}
.stats{display:grid;grid-template-columns:repeat(3,1fr);gap:20px;margin:35px 0}
.stat{background:#fffaf3;padding:25px;text-align:center;border-radius:8px}
.stat h2{color:#bd9462;font-size:30px}
.stat p{color:#806b5c}
.table-wrap{overflow-x:auto;background:#fffaf3;padding:20px;border-radius:8px}
table{width:100%;border-collapse:collapse;min-width:750px}
th,td{text-align:left;padding:14px;border-bottom:1px solid #ead6c2}
th{color:#4b2e22;background:#f4e8d9}
td{color:#6b5546}
.error{color:#9b3434;text-align:center;padding:25px}
@media(max-width:700px){.stats{grid-template-columns:1fr}}
</style>
</head>
<body>

<header>
<a href="index.html" class="logo">Sweet <span>Crumbs.</span></a>
<nav>
<a href="index.html">Home</a>
<a href="menu.jsp">Menu</a>
</nav>
</header>

<main class="admin-page">
<h1>Sweet Crumbs Admin Dashboard</h1>
<div style="text-align:center;margin:20px">
<a href="admin-logout.jsp" style="display:inline-block;background:#70452f;color:white;padding:11px 25px;border-radius:6px;text-decoration:none">Logout</a>
</div>
<p style="text-align:center;color:#806b5c">Orders & Business Overview</p>

<% if(error != null) { %>
<div class="error"><%= esc(error) %></div>
<% } else { %>

<section class="stats">
<div class="stat">
<p>Total Orders</p>
<h2><%= totalOrders %></h2>
</div>
<div class="stat">
<p>Pending Orders</p>
<h2><%= pendingOrders %></h2>
</div>
<div class="stat">
<p>Total Revenue</p>
<h2>₹<%= revenue %></h2>
</div>
</section>

<h2 style="color:#4b2e22">Recent Orders</h2>
<div class="table-wrap">
<table>
<thead>
<tr>
<th>Order ID</th>
<th>Customer</th>
<th>Email</th>
<th>Phone</th>
<th>Amount</th>
<th>Status</th>
<th>Date</th>
</tr>
</thead>
<tbody>
<% for(Map<String,Object> o : orders) { %>
<tr>
<td>#<%= o.get("id") %></td>
<td><%= esc((String)o.get("name")) %></td>
<td><%= esc((String)o.get("email")) %></td>
<td><%= esc((String)o.get("phone")) %></td>
<td>₹<%= o.get("total") %></td>
<td>
<form method="post" action="update-order.jsp" style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
<input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
<input type="hidden" name="orderId" value="<%= o.get("id") %>">
<select name="status" required>
<% String currentStatus = (String)o.get("status"); %>
<option value="Pending" <%= "Pending".equals(currentStatus) ? "selected" : "" %>>Pending</option>
<option value="Confirmed" <%= "Confirmed".equals(currentStatus) ? "selected" : "" %>>Confirmed</option>
<option value="Preparing" <%= "Preparing".equals(currentStatus) ? "selected" : "" %>>Preparing</option>
<option value="Out for Delivery" <%= "Out for Delivery".equals(currentStatus) ? "selected" : "" %>>Out for Delivery</option>
<option value="Delivered" <%= "Delivered".equals(currentStatus) ? "selected" : "" %>>Delivered</option>
</select>
<button type="submit">Update</button>
</form>
</td>
<td><%= o.get("date") %></td>
</tr>
<% } %>
<% if(orders.isEmpty()) { %>
<tr><td colspan="7">No orders found.</td></tr>
<% } %>
</tbody>
</table>
</div>

<% } %>
</main>

<footer>
<p class="copyright">© 2026 Sweet Crumbs.</p>
</footer>
</body>
</html>
