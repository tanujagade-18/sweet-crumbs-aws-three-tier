<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%!
    String escapeHTML(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    List<Map<String, Object>> products = new ArrayList<>();
    String error = null;

    String host = System.getenv("DB_HOST");
    String db = System.getenv("DB_NAME");
    String user = System.getenv("DB_USER");
    String password = System.getenv("DB_PASSWORD");

    try {
        if (host == null || db == null || user == null || password == null) {
            throw new Exception("Database configuration is missing.");
        }

        Class.forName("com.mysql.cj.jdbc.Driver");

        String url = "jdbc:mysql://" + host + ":3306/" + db
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

        try (Connection con = DriverManager.getConnection(url, user, password);
             PreparedStatement ps = con.prepareStatement(
                 "SELECT id, name, category, description, price, image_url "
                 + "FROM bakery_products WHERE available = TRUE ORDER BY id");
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                item.put("id", rs.getInt("id"));
                item.put("name", rs.getString("name"));
                item.put("category", rs.getString("category"));
                item.put("description", rs.getString("description"));
                item.put("price", rs.getBigDecimal("price"));
                item.put("image", rs.getString("image_url"));
                products.add(item);
            }
        }
    } catch (Exception e) {
        application.log("Sweet Crumbs menu database error", e);
        error = "Our menu is temporarily unavailable. Please try again later.";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Our Menu | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.menu-page { padding: 65px 7%; background: #f8f2e9; min-height: 75vh; }
.menu-intro { text-align: center; margin-bottom: 40px; }
.menu-intro h1 { font-size: 48px; }
.menu-grid { display: grid; grid-template-columns: repeat(3,1fr); gap: 25px; }
.menu-item { background: #fffaf3; overflow: hidden; }
.menu-item img { width:100%; height:220px; object-fit:cover; display:block; }
.menu-placeholder { height:220px; display:grid; place-items:center; font-size:75px; background:#ead6c2; }
.menu-details { padding:22px; }
.menu-details small { color:#bd9462; letter-spacing:2px; text-transform:uppercase; }
.menu-details h2 { color:#4b2e22; font-size:23px; margin:10px 0; }
.menu-details p { color:#8b7769; font-size:14px; min-height:40px; }
.menu-price { display:block; margin-top:15px; color:#4b2e22; font-size:20px; font-weight:bold; }
.menu-error { text-align:center; color:#9b3434; padding:25px; }
.add-to-cart {
    width: 100%;
    margin-top: 18px;
    padding: 13px;
    border: none;
    background: #6b422e;
    color: white;
    font-size: 15px;
    cursor: pointer;
    border-radius: 4px;
}
.add-to-cart:hover { background: #4b2e22; }

@media(max-width:800px) { .menu-grid { grid-template-columns:1fr; } .menu-intro h1 {font-size:36px;} }
</style>
</head>
<body>

<header>
    <a href="index.html" class="logo">Sweet <span>Crumbs.</span></a>
    <nav>
        <a href="index.html">Home</a>
        <a href="menu.jsp">Our Menu</a>
        <a href="index.html#about">Our Story</a>
        <a href="index.html#contact">Contact</a>
    </nav>
    <a href="menu.jsp" class="nav-button">Our Menu</a>
    <a href="cart.jsp" class="nav-button">Cart (<span id="cart-count">0</span>)</a>
</header>

<main class="menu-page">
    <div class="menu-intro">
        <p class="eyebrow">FRESHLY BAKED FOR YOU</p>
        <h1>Our <em>Delicious Menu</em></h1>
        <p>Discover your next favourite treat.</p>
    </div>

    <% if (error != null) { %>
        <div class="menu-error"><%= escapeHTML(error) %></div>
    <% } else if (products.isEmpty()) { %>
        <p class="menu-error">No products are available right now.</p>
    <% } else { %>
        <div class="menu-grid">
        <% for (Map<String, Object> product : products) {
            String image = (String) product.get("image");
            String category = (String) product.get("category");
            String emoji = "🍰";
            if ("Cookies".equalsIgnoreCase(category)) emoji = "🍪";
            else if ("Bakery".equalsIgnoreCase(category)) emoji = "🥐";
            else if ("Cupcakes".equalsIgnoreCase(category)) emoji = "🧁";
            else if ("Beverages".equalsIgnoreCase(category)) emoji = "☕";
        %>
            <article class="menu-item">
                <% if (image != null && image.matches("https://[a-zA-Z0-9./_?=&%-]+")) { %>
                    <img src="<%= escapeHTML(image) %>" alt="<%= escapeHTML((String)product.get("name")) %>">
                <% } else { %>
                    <div class="menu-placeholder"><%= emoji %></div>
                <% } %>
                <div class="menu-details">
                    <small><%= escapeHTML(category) %></small>
                    <h2><%= escapeHTML((String)product.get("name")) %></h2>
                    <p><%= escapeHTML((String)product.get("description")) %></p>
                    <span class="menu-price">₹<%= product.get("price") %></span>
                    <button class="add-to-cart"
                        data-id="<%= product.get("id") %>"
                        data-name="<%= escapeHTML((String)product.get("name")) %>"
                        data-price="<%= product.get("price") %>">
                        Add to Cart
                    </button>
                </div>
            </article>
        <% } %>
        </div>
    <% } %>
</main>

<footer>
    <div>
        <a href="index.html" class="logo footer-logo">Sweet <span>Crumbs.</span></a>
        <p>Every celebration deserves something sweet.</p>
    </div>
    <div>
        <h3>Visit Us</h3>
        <p>Freshly baked happiness, every day.</p>
    </div>
    <p class="copyright">© 2026 Sweet Crumbs. Made with love.</p>
</footer>

<script>
function updateCartCount() {
    const cart = JSON.parse(localStorage.getItem("sweetCrumbsCart") || "[]");
    const count = cart.reduce((total, item) => total + item.quantity, 0);
    const counter = document.getElementById("cart-count");
    if (counter) counter.textContent = count;
}

document.querySelectorAll(".add-to-cart").forEach(button => {
    button.addEventListener("click", () => {
        const cart = JSON.parse(localStorage.getItem("sweetCrumbsCart") || "[]");
        const id = button.dataset.id;
        const existing = cart.find(item => item.id === id);

        if (existing) {
            existing.quantity += 1;
        } else {
            cart.push({
                id: id,
                name: button.dataset.name,
                price: Number(button.dataset.price),
                quantity: 1
            });
        }

        localStorage.setItem("sweetCrumbsCart", JSON.stringify(cart));
        updateCartCount();
        button.textContent = "Added ✓";
        setTimeout(() => button.textContent = "Add to Cart", 1200);
    });
});

updateCartCount();
</script>
</body>
</html>
