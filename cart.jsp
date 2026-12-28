<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Your Cart | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.cart-page {
    padding: 60px 7%;
    min-height: 65vh;
    background: #f8f2e9;
}
.cart-page h1 {
    text-align: center;
    color: #4b2e22;
    font-size: 42px;
    margin-bottom: 35px;
}
.cart-container {
    max-width: 900px;
    margin: auto;
}
.cart-row {
    display: grid;
    grid-template-columns: 2fr 1fr 1fr 1fr auto;
    gap: 15px;
    align-items: center;
    background: #fffaf3;
    padding: 20px;
    margin-bottom: 12px;
    color: #4b2e22;
}
.cart-row h3 { margin: 0; font-size: 17px; }
.cart-row button {
    border: none;
    padding: 8px 12px;
    cursor: pointer;
    background: #6b422e;
    color: white;
    border-radius: 3px;
}
.cart-row .remove { background: #9b3434; }
.quantity { display: flex; align-items: center; gap: 10px; }
.cart-total {
    text-align: right;
    font-size: 25px;
    font-weight: bold;
    color: #4b2e22;
    margin-top: 25px;
}
.empty-cart {
    text-align: center;
    padding: 45px;
    color: #806b5c;
}
.continue {
    display: inline-block;
    margin-top: 20px;
    padding: 13px 25px;
    background: #6b422e;
    color: white;
    text-decoration: none;
}
@media(max-width:650px) {
    .cart-row {
        grid-template-columns: 1fr 1fr;
    }
    .cart-page h1 { font-size: 32px; }
}
</style>
</head>
<body>

<header>
    <a href="index.html" class="logo">Sweet <span>Crumbs.</span></a>
    <nav>
        <a href="index.html">Home</a>
        <a href="menu.jsp">Our Menu</a>
        <a href="cart.jsp">Cart</a>
    </nav>
    <a href="menu.jsp" class="nav-button">Continue Shopping</a>
</header>

<main class="cart-page">
    <h1>Your Shopping Cart</h1>
    <div class="cart-container">
        <div id="cart-items"></div>
        <div id="cart-summary"></div>
        <div style="text-align:center">
            <a href="menu.jsp" class="continue">Continue Shopping</a>
        </div>
    </div>
</main>

<footer>
    <div>
        <a href="index.html" class="logo footer-logo">Sweet <span>Crumbs.</span></a>
        <p>Every celebration deserves something sweet.</p>
    </div>
    <p class="copyright">© 2026 Sweet Crumbs. Made with love.</p>
</footer>

<script>
function getCart() {
    return JSON.parse(localStorage.getItem("sweetCrumbsCart") || "[]");
}

function saveCart(cart) {
    localStorage.setItem("sweetCrumbsCart", JSON.stringify(cart));
    renderCart();
}

function renderCart() {
    const cart = getCart();
    const items = document.getElementById("cart-items");
    const summary = document.getElementById("cart-summary");

    items.replaceChildren();
    summary.replaceChildren();

    if (cart.length === 0) {
        const message = document.createElement("div");
        message.className = "empty-cart";
        message.textContent = "Your cart is empty. Discover something delicious!";
        items.appendChild(message);
        return;
    }

    let total = 0;

    cart.forEach((item, index) => {
        const row = document.createElement("div");
        row.className = "cart-row";

        const name = document.createElement("h3");
        name.textContent = item.name;

        const price = document.createElement("span");
        price.textContent = "₹" + Number(item.price).toFixed(2);

        const quantity = document.createElement("div");
        quantity.className = "quantity";

        const minus = document.createElement("button");
        minus.textContent = "−";
        minus.setAttribute("aria-label", "Decrease quantity");
        minus.addEventListener("click", () => {
            const updated = getCart();
            updated[index].quantity -= 1;
            if (updated[index].quantity <= 0) updated.splice(index, 1);
            saveCart(updated);
        });

        const count = document.createElement("span");
        count.textContent = item.quantity;

        const plus = document.createElement("button");
        plus.textContent = "+";
        plus.setAttribute("aria-label", "Increase quantity");
        plus.addEventListener("click", () => {
            const updated = getCart();
            updated[index].quantity += 1;
            saveCart(updated);
        });

        quantity.append(minus, count, plus);

        const subtotal = document.createElement("strong");
        const lineTotal = Number(item.price) * item.quantity;
        subtotal.textContent = "₹" + lineTotal.toFixed(2);
        total += lineTotal;

        const remove = document.createElement("button");
        remove.className = "remove";
        remove.textContent = "Remove";
        remove.addEventListener("click", () => {
            const updated = getCart();
            updated.splice(index, 1);
            saveCart(updated);
        });

        row.append(name, price, quantity, subtotal, remove);
        items.appendChild(row);
    });

    const totalElement = document.createElement("div");
    totalElement.className = "cart-total";
    totalElement.textContent = "Total: ₹" + total.toFixed(2);
    summary.appendChild(totalElement);

    const checkout = document.createElement("a");
    checkout.href = "checkout.jsp";
    checkout.className = "main-button";
    checkout.textContent = "Proceed to Checkout";
    summary.appendChild(checkout);
}

renderCart();
</script>

</body>
</html>
