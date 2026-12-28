<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Checkout | Sweet Crumbs</title>
<link rel="stylesheet" href="style.css">
<style>
.checkout-page {
    background: #f8f2e9;
    min-height: 75vh;
    padding: 55px 7%;
}
.checkout-container {
    max-width: 650px;
    margin: auto;
    background: #fffaf3;
    padding: 35px;
    border-radius: 8px;
}
.checkout-container h1 {
    color: #4b2e22;
    text-align: center;
}
.checkout-container label {
    display: block;
    margin-top: 18px;
    color: #4b2e22;
    font-weight: bold;
}
.checkout-container input,
.checkout-container textarea {
    width: 100%;
    box-sizing: border-box;
    padding: 13px;
    margin-top: 7px;
    border: 1px solid #d8c5b3;
    border-radius: 4px;
    font-size: 15px;
}
.checkout-container button {
    width: 100%;
    padding: 15px;
    margin-top: 25px;
    background: #6b422e;
    color: white;
    border: none;
    cursor: pointer;
    font-size: 16px;
}
#checkout-total {
    color: #4b2e22;
    font-size: 23px;
    font-weight: bold;
    text-align: center;
    margin: 25px 0;
}
#checkout-error {
    color: #9b3434;
    text-align: center;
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
</header>

<main class="checkout-page">
<div class="checkout-container">
    <h1>Complete Your Order</h1>
    <p style="text-align:center;color:#806b5c">
        Freshly baked happiness is just one step away.
    </p>

    <div id="checkout-total"></div>
    <div id="checkout-error"></div>

    <form id="checkout-form" method="post" action="place-order.jsp">
        <label for="name">Full Name</label>
        <input id="name" name="name" type="text" maxlength="100" required>

        <label for="email">Email Address</label>
        <input id="email" name="email" type="email" maxlength="150" required>

        <label for="phone">Phone Number</label>
        <input id="phone" name="phone" type="tel"
               maxlength="20" required>

        <label for="address">Delivery Address</label>
        <textarea id="address" name="address"
                  rows="4" maxlength="2000" required></textarea>

        <div id="cart-fields"></div>

        <button type="submit">Place My Order</button>
    </form>
</div>
</main>

<script>
const cart = JSON.parse(localStorage.getItem("sweetCrumbsCart") || "[]");
const totalElement = document.getElementById("checkout-total");
const errorElement = document.getElementById("checkout-error");
const fields = document.getElementById("cart-fields");

if (!cart.length) {
    errorElement.textContent = "Your cart is empty. Please add products first.";
    document.querySelector("#checkout-form button").disabled = true;
} else {
    const total = cart.reduce((sum, item) =>
        sum + Number(item.price) * Number(item.quantity), 0);

    totalElement.textContent = "Your Cart Total: ₹" + total.toFixed(2);

    cart.forEach(item => {
        if (!/^\d+$/.test(String(item.id)) ||
            !Number.isInteger(Number(item.quantity)) ||
            Number(item.quantity) < 1 ||
            Number(item.quantity) > 50) {
            errorElement.textContent = "Invalid cart item. Please return to your cart.";
            document.querySelector("#checkout-form button").disabled = true;
            return;
        }

        const id = document.createElement("input");
        id.type = "hidden";
        id.name = "productId";
        id.value = item.id;

        const quantity = document.createElement("input");
        quantity.type = "hidden";
        quantity.name = "quantity";
        quantity.value = item.quantity;

        fields.append(id, quantity);
    });
}

document.getElementById("checkout-form").addEventListener("submit", function(event) {
    if (!cart.length || errorElement.textContent) {
        event.preventDefault();
        return;
    }

    if (!fields.querySelector('input[name="productId"]')) {
        event.preventDefault();
        errorElement.textContent = "Your cart is empty or invalid.";
    }
});
</script>

</body>
</html>
