<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%!
String esc(String s) {
    if(s == null) return "";
    return s.replace("&","&amp;").replace("<","&lt;")
            .replace(">","&gt;").replace("\"","&quot;")
            .replace("'","&#39;");
}
%>

<%
Map<String,Object> order = null;
String message = "";
String orderId = request.getParameter("orderId");
String email = request.getParameter("email");

if ("POST".equalsIgnoreCase(request.getMethod())) {
    try {
        int id = Integer.parseInt(orderId);

        String host = System.getenv("DB_HOST");
        String db = System.getenv("DB_NAME");
        String user = System.getenv("DB_USER");
        String password = System.getenv("DB_PASSWORD");

        Class.forName("com.mysql.cj.jdbc.Driver");

        String url = "jdbc:mysql://" + host + ":3306/" + db
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

        try(Connection con = DriverManager.getConnection(url,user,password);
            PreparedStatement ps = con.prepareStatement(
                "SELECT o.id,o.total_amount,o.status,o.created_at,c.name " +
                "FROM bakery_orders o JOIN bakery_customers c " +
                "ON o.customer_id=c.id WHERE o.id=? AND LOWER(c.email)=LOWER(?)")) {

            ps.setInt(1,id);
            ps.setString(2,email.trim());

            try(ResultSet rs = ps.executeQuery()) {
                if(rs.next()) {
                    order = new HashMap<>();
                    order.put("id",rs.getInt("id"));
                    order.put("name",rs.getString("name"));
                    order.put("amount",rs.getBigDecimal("total_amount"));
                    order.put("status",rs.getString("status"));
                    order.put("date",rs.getTimestamp("created_at"));
                }
            }
        }

        if(order == null) message = "No matching order found. Please check your details.";

    } catch(Exception e) {
        application.log("Sweet Crumbs order tracking error",e);
        message = "Unable to retrieve order details. Please try again.";
    }
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Track Your Order | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.track-page{background:#f8f2e9;min-height:75vh;padding:55px 20px}
.track-card{max-width:650px;margin:auto;background:#fffaf3;padding:35px;border-radius:12px;box-shadow:0 5px 25px #4b2e2215}
.track-card h1{text-align:center;color:#4b2e22}
.track-card label{display:block;margin:18px 0 7px;color:#4b2e22}
.track-card input{width:100%;padding:13px;border:1px solid #d9c4ad;border-radius:6px;box-sizing:border-box}
.track-card button{margin-top:22px;width:100%;padding:14px;background:#70452f;color:white;border:0;border-radius:6px;cursor:pointer}
.track-error{text-align:center;color:#a33;margin-top:18px}
.track-result{margin-top:28px;padding:20px;background:#f4e8d9;border-radius:8px;color:#4b2e22}
.track-result li{margin:12px 0}
</style>
</head>
<body>

<header>
<a href="index.html" class="logo">Sweet <span>Crumbs.</span></a>
<nav><a href="index.html">Home</a><a href="menu.jsp">Menu</a></nav>
</header>

<main class="track-page">
<div class="track-card">
<h1>Track Your Order</h1>
<p style="text-align:center;color:#806b5c">Enter your order details to check its latest status.</p>

<form method="post" action="track-order.jsp">
<label>Order ID</label>
<input type="number" name="orderId" min="1" required>
<label>Checkout Email</label>
<input type="email" name="email" required>
<button type="submit">Track My Order</button>
</form>

<% if(!message.isEmpty()) { %>
<p class="track-error"><%= esc(message) %></p>
<% } %>

<% if(order != null) {
String status = (String)order.get("status");
List<String> stages = Arrays.asList("Pending","Confirmed","Preparing","Out for Delivery","Delivered");
int current = stages.indexOf(status);
%>
<div class="track-result">
<h2>Order #<%= order.get("id") %></h2>
<p>Hello, <strong><%= esc((String)order.get("name")) %></strong></p>
<p>Amount: ₹<%= order.get("amount") %></p>
<p>Order Date: <%= order.get("date") %></p>
<h3>Current Status: <%= esc(status) %></h3>
<ul>
<% for(int i=0;i<stages.size();i++) { %>
<li><%= i <= current && current >= 0 ? "✓" : "○" %> <%= stages.get(i) %></li>
<% } %>
</ul>
</div>
<% } %>
</div>
</main>
</body>
</html>
