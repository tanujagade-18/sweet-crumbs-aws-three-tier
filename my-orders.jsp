<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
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
List<Map<String,Object>> orders = new ArrayList<>();
String message = "";
String email = request.getParameter("email");
String phone = request.getParameter("phone");

if ("POST".equalsIgnoreCase(request.getMethod())) {
    try {
        if (email == null || phone == null ||
            email.trim().isEmpty() || phone.trim().isEmpty()) {
            message = "Please enter both email and phone number.";
        } else {
            String host = System.getenv("DB_HOST");
            String db = System.getenv("DB_NAME");
            String user = System.getenv("DB_USER");
            String password = System.getenv("DB_PASSWORD");

            Class.forName("com.mysql.cj.jdbc.Driver");

            String url = "jdbc:mysql://" + host + ":3306/" + db
                + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

            try (Connection con = DriverManager.getConnection(url,user,password);
                 PreparedStatement ps = con.prepareStatement(
                    "SELECT o.id,o.total_amount,o.status,o.created_at " +
                    "FROM bakery_orders o " +
                    "JOIN bakery_customers c ON o.customer_id=c.id " +
                    "WHERE LOWER(c.email)=LOWER(?) " +
                    "AND (c.phone=? OR c.phone=CONCAT('0',?)) " +
                    "ORDER BY o.created_at DESC")) {

                ps.setString(1,email.trim());
                String normalizedPhone = phone.replaceAll("[^0-9]", "");
                if (normalizedPhone.length() == 11 && normalizedPhone.startsWith("0")) {
                    normalizedPhone = normalizedPhone.substring(1);
                }
                ps.setString(2,normalizedPhone);
                ps.setString(3,normalizedPhone);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String,Object> order = new HashMap<>();
                        order.put("id",rs.getInt("id"));
                        order.put("amount",rs.getBigDecimal("total_amount"));
                        order.put("status",rs.getString("status"));
                        order.put("date",rs.getTimestamp("created_at"));
                        orders.add(order);
                    }
                }
            }

            if (orders.isEmpty()) {
                message = "No orders found. Please check your email and phone number.";
            }
        }
    } catch (Exception e) {
        application.log("Sweet Crumbs My Orders error",e);
        message = "Unable to retrieve orders. Please try again.";
    }
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>My Orders | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.orders-page{background:#f8f2e9;min-height:75vh;padding:55px 20px}
.orders-card{max-width:850px;margin:auto;background:#fffaf3;padding:35px;border-radius:12px;box-shadow:0 5px 25px #4b2e2215}
.orders-card h1{text-align:center;color:#4b2e22}
.orders-card>p{text-align:center;color:#806b5c}
.orders-card label{display:block;margin:18px 0 7px;color:#4b2e22}
.orders-card input{width:100%;padding:13px;border:1px solid #d9c4ad;border-radius:6px;box-sizing:border-box}
.orders-card button{margin-top:22px;width:100%;padding:14px;background:#70452f;color:white;border:0;border-radius:6px;cursor:pointer}
.order-item{background:#f4e8d9;padding:20px;margin-top:20px;border-radius:8px;color:#4b2e22}
.order-item h2{margin-top:0}
.order-item p{margin:9px 0}
.order-item a{color:#70452f;font-weight:bold}
.order-error{text-align:center;color:#a33;margin-top:18px}
</style>
</head>
<body>
<header>
<a href="index.html" class="logo">Sweet <span>Crumbs.</span></a>
<nav><a href="index.html">Home</a><a href="menu.jsp">Menu</a><a href="track-order.jsp">Track Order</a></nav>
</header>

<main class="orders-page">
<div class="orders-card">
<h1>My Orders</h1>
<p>Enter your checkout email and phone number to view your order history.</p>

<form method="post" action="my-orders.jsp">
<label>Checkout Email</label>
<input type="email" name="email" value="<%= esc(email) %>" required>
<label>Phone Number</label>
<input type="tel" name="phone" value="<%= esc(phone) %>" required>
<button type="submit">View My Orders</button>
</form>

<% if (!message.isEmpty()) { %>
<p class="order-error"><%= esc(message) %></p>
<% } %>

<% if (!orders.isEmpty()) { %>
<h2 style="color:#4b2e22;margin-top:30px">Your Order History</h2>
<% for (Map<String,Object> order : orders) { %>
<div class="order-item">
<h2>Order #<%= order.get("id") %></h2>
<p><strong>Amount:</strong> ₹<%= order.get("amount") %></p>
<p><strong>Status:</strong> <%= esc((String)order.get("status")) %></p>
<p><strong>Order Date:</strong> <%= order.get("date") %></p>
<a href="track-order.jsp">Track an Order</a>
</div>
<% } %>
<% } %>
</div>
</main>
</body>
</html>
