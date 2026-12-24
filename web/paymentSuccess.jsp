
<%@ page import="java.sql.*" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>

<%
    HttpSession userSession = request.getSession(false);

    if (userSession == null ||
        userSession.getAttribute("username") == null) {
        response.sendRedirect("login.html");
        return;
    }

    String username = (String) userSession.getAttribute("username");

    Object bookingObject = userSession.getAttribute("razorpayBookingId");

    if (bookingObject == null) {
        response.sendRedirect("viewBookedPackage.jsp");
        return;
    }

    int bookingId = Integer.parseInt(bookingObject.toString());

    String paymentId = "";
    String paymentStatus = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");

        try (Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/travelmanagementsystem",
                "root",
                "Mysql@1234")) {

            String sql = "SELECT razorpay_payment_id, payment_status "
                       + "FROM payment "
                       + "WHERE username = ? "
                       + "AND booking_type = 'PACKAGE' "
                       + "AND booking_id = ? "
                       + "AND razorpay_order_id = ? "
                       + "AND payment_status = 'PAID'";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, username);
                ps.setInt(2, bookingId);
                ps.setString(3,
                    (String) userSession.getAttribute("razorpayOrderId"));

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        paymentId = rs.getString("razorpay_payment_id");
                        paymentStatus = rs.getString("payment_status");
                    }
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
    }

    if (!"PAID".equals(paymentStatus)) {
        response.sendRedirect("viewBookedPackage.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Payment Successful - Book My Stay</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f7fb;
            text-align: center;
            padding: 60px 15px;
            margin: 0;
        }

        .success-box {
            background: white;
            max-width: 500px;
            margin: auto;
            padding: 40px 25px;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }

        .success-icon {
            background: #2ecc71;
            color: white;
            width: 75px;
            height: 75px;
            line-height: 75px;
            border-radius: 50%;
            font-size: 40px;
            margin: 0 auto 20px;
        }

        h1 {
            color: #27ae60;
        }

        .details {
            background: #f4f7fb;
            padding: 15px;
            border-radius: 10px;
            margin-top: 25px;
            text-align: left;
        }

        .details p {
            color: #333;
            overflow-wrap: anywhere;
        }

        .btn {
            display: inline-block;
            background: #27ae60;
            color: white;
            padding: 12px 25px;
            text-decoration: none;
            border-radius: 6px;
            margin-top: 20px;
        }

        .btn:hover {
            background: #219150;
        }
    </style>
</head>

<body>

    <%@ include file="backButton.jsp" %>

    <div class="success-box">

        <div class="success-icon">&#10003;</div>

        <h1>Payment Successful!</h1>

        <p>Your package booking payment has been completed successfully.</p>

        <div class="details">

            <p><strong>Customer:</strong> <%= username %></p>

            <p><strong>Booking ID:</strong> <%= bookingId %></p>

            <p><strong>Payment ID:</strong> <%= paymentId %></p>

            <p><strong>Payment Status:</strong>
                <span style="color:green;"><%= paymentStatus %></span>
            </p>

        </div>

        <a href="viewBookedPackage.jsp" class="btn">
            View My Bookings
        </a>

    </div>

</body>
</html>

