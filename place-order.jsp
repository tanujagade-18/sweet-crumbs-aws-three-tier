<%@ page import="java.sql.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%!
String esc(String s) {
    if (s == null) return "";
    return s.replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
}
%>

<%
request.setCharacterEncoding("UTF-8");

boolean success = false;
String message = "We could not process your order. Please try again.";
int orderId = 0;

if (!"POST".equalsIgnoreCase(request.getMethod())) {
    response.setStatus(405);
    message = "Please submit your order using the checkout form.";
} else {
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");
    String address = request.getParameter("address");

    String[] productIds = request.getParameterValues("productId");
    String[] quantities = request.getParameterValues("quantity");

    if (name == null || email == null || phone == null || address == null ||
        name.trim().isEmpty() || email.trim().isEmpty() ||
        phone.trim().isEmpty() || address.trim().isEmpty() ||
        name.length() > 100 || email.length() > 150 ||
        phone.length() > 20 || address.length() > 2000 ||
        !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$") ||
        productIds == null || quantities == null ||
        productIds.length == 0 || productIds.length != quantities.length ||
        productIds.length > 50) {

        message = "Please enter valid customer details and check your cart.";
    } else {
        Map<Integer, Integer> cart = new LinkedHashMap<>();
        boolean validCart = true;

        try {
            for (int i = 0; i < productIds.length; i++) {
                int id = Integer.parseInt(productIds[i]);
                int qty = Integer.parseInt(quantities[i]);

                if (id <= 0 || qty < 1 || qty > 50) {
                    validCart = false;
                    break;
                }

                int combined = cart.getOrDefault(id, 0) + qty;
                if (combined > 50) {
                    validCart = false;
                    break;
                }
                cart.put(id, combined);
            }
        } catch (Exception ex) {
            validCart = false;
        }

        if (!validCart || cart.isEmpty()) {
            message = "Your cart contains invalid items. Please review it.";
        } else {
            String host = System.getenv("DB_HOST");
            String db = System.getenv("DB_NAME");
            String user = System.getenv("DB_USER");
            String password = System.getenv("DB_PASSWORD");

            try {
                if (host == null || db == null || user == null || password == null) {
                    throw new Exception("Database configuration missing");
                }

                Class.forName("com.mysql.cj.jdbc.Driver");

                String url = "jdbc:mysql://" + host + ":3306/" + db
                    + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

                try (Connection con = DriverManager.getConnection(url, user, password)) {
                    con.setAutoCommit(false);

                    try {
                        Map<Integer, BigDecimal> prices = new LinkedHashMap<>();
                        BigDecimal total = BigDecimal.ZERO;

                        String priceSql =
                            "SELECT price FROM bakery_products WHERE id = ? AND available = TRUE";

                        try (PreparedStatement ps = con.prepareStatement(priceSql)) {
                            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                                ps.setInt(1, entry.getKey());

                                try (ResultSet rs = ps.executeQuery()) {
                                    if (!rs.next()) {
                                        throw new Exception("A product is unavailable");
                                    }

                                    BigDecimal price = rs.getBigDecimal("price");
                                    prices.put(entry.getKey(), price);

                                    total = total.add(
                                        price.multiply(BigDecimal.valueOf(entry.getValue()))
                                    );
                                }
                            }
                        }

                        int customerId;

                        String customerSql =
                            "INSERT INTO bakery_customers (name,email,phone,address) VALUES (?,?,?,?)";

                        try (PreparedStatement ps = con.prepareStatement(
                                customerSql, Statement.RETURN_GENERATED_KEYS)) {
                            ps.setString(1, name.trim());
                            ps.setString(2, email.trim());
                            ps.setString(3, phone.trim());
                            ps.setString(4, address.trim());
                            ps.executeUpdate();

                            try (ResultSet keys = ps.getGeneratedKeys()) {
                                if (!keys.next()) throw new Exception("Customer ID unavailable");
                                customerId = keys.getInt(1);
                            }
                        }

                        String orderSql =
                            "INSERT INTO bakery_orders (customer_id,total_amount,status) VALUES (?,?,?)";

                        try (PreparedStatement ps = con.prepareStatement(
                                orderSql, Statement.RETURN_GENERATED_KEYS)) {
                            ps.setInt(1, customerId);
                            ps.setBigDecimal(2, total);
                            ps.setString(3, "Pending");
                            ps.executeUpdate();

                            try (ResultSet keys = ps.getGeneratedKeys()) {
                                if (!keys.next()) throw new Exception("Order ID unavailable");
                                orderId = keys.getInt(1);
                            }
                        }

                        String itemSql =
                            "INSERT INTO bakery_order_items (order_id,product_id,quantity,price) VALUES (?,?,?,?)";

                        try (PreparedStatement ps = con.prepareStatement(itemSql)) {
                            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                                ps.setInt(1, orderId);
                                ps.setInt(2, entry.getKey());
                                ps.setInt(3, entry.getValue());
                                ps.setBigDecimal(4, prices.get(entry.getKey()));
                                ps.addBatch();
                            }
                            ps.executeBatch();
                        }

                        con.commit();
                        success = true;
                        message = "Your order has been placed successfully!";

                        // Send admin notification only after successful DB commit.
                        try {
                            String snsMessage =
                                "New Sweet Crumbs order received!\n" +
                                "Order ID: " + orderId + "\n" +
                                "Customer: " + name.trim() + "\n" +
                                "Customer Email: " + email.trim() + "\n" +
                                "Total: INR " + total.toPlainString() + "\n" +
                                "Status: Pending";

                            Process snsProcess = new ProcessBuilder(
                                "/usr/local/bin/aws",
                                "sns", "publish",
                                "--region", "ap-south-1",
                                "--topic-arn",
                                "arn:aws:sns:ap-south-1:418904161715:sweet-crumbs-new-orders",
                                "--subject", "New Sweet Crumbs Order #" + orderId,
                                "--message", snsMessage
                            ).redirectErrorStream(true).start();

                            boolean snsFinished = snsProcess.waitFor(
                                20, java.util.concurrent.TimeUnit.SECONDS
                            );

                            if (!snsFinished) {
                                snsProcess.destroyForcibly();
                                throw new Exception("SNS publish timed out");
                            }

                            String snsOutput = new String(
                                snsProcess.getInputStream().readAllBytes(),
                                java.nio.charset.StandardCharsets.UTF_8
                            );

                            if (snsProcess.exitValue() != 0) {
                                throw new Exception("SNS publish failed: " + snsOutput);
                            }

                            application.log("Sweet Crumbs SNS notification sent for order " + orderId);

                        } catch (Exception snsEx) {
                            application.log("Order saved, but SNS notification failed for order " + orderId, snsEx);
                        }

                    } catch (Exception ex) {
                        con.rollback();
                        throw ex;
                    } finally {
                        con.setAutoCommit(true);
                    }
                }

            } catch (Exception ex) {
                application.log("Sweet Crumbs order processing error", ex);
                message = "We could not process your order. Please try again later.";
            }
        }
    }
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Order Status | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.result {
    max-width: 650px;
    margin: 70px auto;
    padding: 40px;
    text-align: center;
    background: #fffaf3;
    color: #4b2e22;
}
.result h1 { font-size: 34px; }
.result p { line-height: 1.8; }
.result a {
    display: inline-block;
    padding: 13px 25px;
    margin: 10px;
    background: #6b422e;
    color: white;
    text-decoration: none;
}
</style>
</head>
<body>
<header>
    <a href="index.html" class="logo">Sweet <span>Crumbs.</span></a>
    <nav>
        <a href="index.html">Home</a>
        <a href="menu.jsp">Our Menu</a>
    </nav>
</header>

<main class="result">
    <% if (success) { %>
        <h1>Thank You for Your Order!</h1>
        <p><%= esc(message) %></p>
        <h2>Order ID: #<%= orderId %></h2>
        <p>Your order status is Pending.</p>
        <p>We appreciate your order at Sweet Crumbs.</p>
        <a href="track-order.jsp" class="nav-button">Track Your Order</a>
    <% } else { %>
        <h1>Order Not Completed</h1>
        <p><%= esc(message) %></p>
    <% } %>
    <a href="menu.jsp">Continue Shopping</a>
    <a href="index.html">Home</a>
</main>
<% if (success) { %>
<script>
    localStorage.removeItem("sweetCrumbsCart");
</script>
<% } %>
</body>
</html>
