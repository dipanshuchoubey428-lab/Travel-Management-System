
<%@ page import="java.util.Locale" %>
<%@ page session="true" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    String username = (String) session.getAttribute("username");
    String orderId = (String) session.getAttribute("razorpayOrderId");
    String keyId = (String) session.getAttribute("razorpayKeyId");

    Object amountObject = session.getAttribute("razorpayAmount");

    if (username == null || orderId == null ||
        amountObject == null || keyId == null) {

        response.sendRedirect("login.html");
        return;
    }

    long amount = ((Number) amountObject).longValue();

    if (amount <= 0) {
        response.sendRedirect("viewBookedPackage.jsp");
        return;
    }

    String formattedAmount =
        String.format(Locale.ROOT, "%.2f", amount / 100.0);
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Secure Payment | Book My Stay</title>

    <script src="https://checkout.razorpay.com/v1/checkout.js"></script>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f3f6fb;
            color: #263247;
            min-height: 100vh;
        }

        .topbar {
            width: 100%;
            background: #ffffff;
            padding: 19px 7%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #e9edf3;
        }

        .brand {
            font-size: 23px;
            font-weight: 800;
            color: #173b66;
            letter-spacing: -0.5px;
        }

        .brand span {
            color: #e99a35;
        }

        .secure-top {
            color: #27845b;
            font-size: 13px;
            font-weight: 600;
        }

        .main-container {
            width: 100%;
            max-width: 1050px;
            margin: 55px auto;
            padding: 0 20px;
        }

        .page-heading {
            text-align: center;
            margin-bottom: 35px;
        }

        .page-heading h1 {
            font-size: 30px;
            color: #183b63;
            margin-bottom: 10px;
        }

        .page-heading p {
            color: #778397;
            font-size: 14px;
        }

        .payment-layout {
            display: grid;
            grid-template-columns: 1.1fr 0.9fr;
            gap: 25px;
            align-items: stretch;
        }

        .card {
            background: #ffffff;
            border: 1px solid #e8edf4;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 8px 30px rgba(27, 54, 87, 0.06);
        }

        .card-title {
            font-size: 19px;
            color: #1d385a;
            font-weight: 700;
            margin-bottom: 25px;
        }

        .booking-icon {
            width: 55px;
            height: 55px;
            border-radius: 12px;
            background: #edf4ff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 27px;
            margin-bottom: 18px;
        }

        .booking-name {
            font-size: 17px;
            font-weight: 700;
            color: #263d5c;
            margin-bottom: 8px;
        }

        .booking-description {
            color: #8290a3;
            font-size: 13px;
            line-height: 1.6;
        }

        .divider {
            border: none;
            border-top: 1px solid #edf0f5;
            margin: 25px 0;
        }

        .detail-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            margin: 17px 0;
            font-size: 14px;
        }

        .detail-label {
            color: #8390a1;
        }

        .detail-value {
            color: #344761;
            font-weight: 600;
            text-align: right;
            word-break: break-word;
        }

        .amount-card {
            background: #f7faff;
            border: 1px solid #e5edf8;
            border-radius: 12px;
            padding: 22px;
            margin-top: 25px;
        }

        .amount-label {
            color: #74849a;
            font-size: 13px;
            margin-bottom: 10px;
        }

        .amount {
            color: #183b66;
            font-size: 34px;
            font-weight: 800;
            letter-spacing: -1px;
        }

        .amount-note {
            color: #8996a8;
            font-size: 12px;
            margin-top: 8px;
        }

        .payment-methods {
            margin-top: 25px;
        }

        .payment-methods h3 {
            color: #334965;
            font-size: 14px;
            margin-bottom: 14px;
        }

        .method-list {
            display: flex;
            flex-wrap: wrap;
            gap: 9px;
        }

        .method {
            border: 1px solid #e6ebf2;
            border-radius: 7px;
            padding: 9px 12px;
            color: #64748b;
            font-size: 12px;
            background: #fff;
        }

        .pay-card {
            display: flex;
            flex-direction: column;
        }

        .pay-heading {
            font-size: 19px;
            font-weight: 700;
            color: #1d385a;
            margin-bottom: 9px;
        }

        .pay-subtitle {
            color: #8995a6;
            font-size: 13px;
            line-height: 1.6;
            margin-bottom: 25px;
        }

        .secure-box {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 15px;
            background: #f0faf5;
            border: 1px solid #d9f0e3;
            border-radius: 9px;
            margin-bottom: 25px;
        }

        .secure-icon {
            font-size: 23px;
        }

        .secure-text strong {
            display: block;
            font-size: 13px;
            color: #23764e;
            margin-bottom: 4px;
        }

        .secure-text span {
            font-size: 11px;
            color: #719482;
        }

        .pay-button {
            width: 100%;
            border: none;
            border-radius: 9px;
            padding: 16px;
            background: #1d67c1;
            color: #fff;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            transition: 0.25s;
            box-shadow: 0 5px 15px rgba(29, 103, 193, 0.2);
        }

        .pay-button:hover {
            background: #1555a5;
            transform: translateY(-1px);
        }

        .pay-button:disabled {
            background: #9aa9bb;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        .payment-info {
            text-align: center;
            font-size: 12px;
            color: #929eae;
            line-height: 1.7;
            margin-top: 18px;
        }

        .razorpay-brand {
            text-align: center;
            margin-top: auto;
            padding-top: 35px;
            color: #8b98a9;
            font-size: 12px;
        }

        .razorpay-brand strong {
            color: #285a94;
            font-size: 15px;
        }

        .footer {
            text-align: center;
            padding: 25px 15px;
            color: #9aa5b4;
            font-size: 12px;
        }

        @media (max-width: 750px) {
            .main-container {
                margin: 35px auto;
            }

            .payment-layout {
                grid-template-columns: 1fr;
            }

            .page-heading h1 {
                font-size: 24px;
            }

            .card {
                padding: 23px;
            }

            .topbar {
                padding: 17px 5%;
            }

            .brand {
                font-size: 20px;
            }
        }

        @media (max-width: 380px) {
            .secure-top {
                font-size: 11px;
            }

            .amount {
                font-size: 29px;
            }
        }
    </style>
</head>

<body>

<header class="topbar">
    <div class="brand">Book My <span>Stay.</span></div>

    <div class="secure-top">
        🔒 Secure Checkout
    </div>
</header>

<main class="main-container">

    <div class="page-heading">
        <h1>Complete Your Payment</h1>
        <p>You're just one step away from completing your booking.</p>
    </div>

    <div class="payment-layout">

        <!-- LEFT: BOOKING SUMMARY -->

        <section class="card">

            <h2 class="card-title">Booking Summary</h2>

            <div class="booking-icon">✈️</div>

            <div class="booking-name">
                Travel Package Booking
            </div>

            <div class="booking-description">
                Complete your payment to proceed with your travel package booking.
            </div>

            <hr class="divider">

            <div class="detail-row">
                <span class="detail-label">Customer Name</span>
                <span class="detail-value"><%= username %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Booking Type</span>
                <span class="detail-value">Package Booking</span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Order ID</span>
                <span class="detail-value"><%= orderId %></span>
            </div>

            <div class="amount-card">
                <div class="amount-label">Total Amount Payable</div>

                <div class="amount">
                    ₹<%= formattedAmount %>
                </div>

                <div class="amount-note">
                    Final amount including applicable charges.
                </div>
            </div>

            <div class="payment-methods">
                <h3>Available Payment Methods</h3>

                <div class="method-list">
                    <div class="method">💳 Cards</div>
                    <div class="method">📱 UPI</div>
                    <div class="method">🏦 Net Banking</div>
                    <div class="method">👛 Wallets</div>
                </div>
            </div>

        </section>

        <!-- RIGHT: PAYMENT ACTION -->

        <section class="card pay-card">

            <h2 class="pay-heading">Payment Details</h2>

            <p class="pay-subtitle">
                Review your booking amount and click the button below to continue to the secure payment gateway.
            </p>

            <div class="secure-box">
                <div class="secure-icon">🛡️</div>

                <div class="secure-text">
                    <strong>Secure Payment Gateway</strong>
                    <span>Payment is processed through Razorpay Checkout.</span>
                </div>
            </div>

            <div class="detail-row">
                <span class="detail-label">Booking Amount</span>
                <span class="detail-value">₹<%= formattedAmount %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Currency</span>
                <span class="detail-value">INR (₹)</span>
            </div>

            <hr class="divider">

            <button type="button" class="pay-button" id="payButton">
                🔒 Pay ₹<%= formattedAmount %> Now
            </button>

            <div class="payment-info">
                By proceeding, you will be redirected to Razorpay Checkout
                to complete your payment.

                <br><br>

                Please do not refresh or close the page during payment.
            </div>

            <div class="razorpay-brand">
                Powered by <strong>Razorpay</strong>
            </div>

        </section>

    </div>

</main>

<footer class="footer">
    © 2026 Book My Stay. All Rights Reserved.
    <br><br>
    Your journey begins with us.
</footer>

<script>

    var options = {
        "key": "<%= keyId %>",
        "amount": <%= amount %>,
        "currency": "INR",
        "name": "Book My Stay",
        "description": "Package Booking Payment",
        "order_id": "<%= orderId %>",

        "handler": function(response) {

            var form = document.createElement("form");

            form.method = "POST";
            form.action = "VerifyRazorpayPaymentServlet";

            var fields = {
                razorpay_payment_id: response.razorpay_payment_id,
                razorpay_order_id: response.razorpay_order_id,
                razorpay_signature: response.razorpay_signature
            };

            for (var name in fields) {

                var input = document.createElement("input");

                input.type = "hidden";
                input.name = name;
                input.value = fields[name];

                form.appendChild(input);
            }

            document.body.appendChild(form);
            form.submit();
        }
    };

    document.getElementById("payButton").onclick = function() {

        this.disabled = true;

        var rzp = new Razorpay(options);

        rzp.on("payment.failed", function(response) {

            alert("Payment Failed: " +
                  response.error.description);

            document.getElementById("payButton").disabled = false;
        });

        rzp.open();
    };

</script>

</body>
</html>
