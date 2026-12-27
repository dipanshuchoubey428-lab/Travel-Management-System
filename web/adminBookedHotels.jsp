
<%@ page import="java.sql.*" %>

<%
String username = (String) session.getAttribute("username");

if (username == null) {
    response.sendRedirect("login.html");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Approved Hotel Bookings</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f4f4;
            margin: 0;
            padding: 20px;
        }

        h2 {
            text-align: center;
            color: #2c3e50;
        }

        .table-container {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 1200px;
            margin: 20px auto;
            border-collapse: collapse;
            background: white;
            box-shadow: 0 5px 15px rgba(0,0,0,.15);
        }

        th, td {
            border: 1px solid #ddd;
            padding: 12px;
            text-align: center;
            white-space: nowrap;
        }

        th {
            background: #3498db;
            color: white;
        }

        tr:nth-child(even) {
            background: #f9f9f9;
        }

        tr:hover {
            background: #eef7ff;
        }

        .delete-btn {
            background: red;
            color: white;
            padding: 7px 12px;
            text-decoration: none;
            border-radius: 5px;
            border: none;
            cursor: pointer;
        }

        .delete-btn:hover {
            background: darkred;
        }

        .dashboard {
            display: block;
            width: 180px;
            margin: 20px auto;
            text-align: center;
            padding: 10px;
            background: #3498db;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }

        .dashboard:hover {
            background: #21618c;
        }

        .no-data {
            color: red;
            text-align: center;
            font-weight: bold;
        }

        .message {
            text-align: center;
            font-weight: bold;
            margin: 15px;
            color: green;
        }
    </style>
</head>

<body>

<%@ include file="backButton.jsp" %>


<h2>Approved Hotel Bookings (Admin)</h2>

<a href="adminDashboard.jsp" class="dashboard">
    Back to Dashboard
</a>

<%
String message = request.getParameter("message");

if ("deleted".equals(message)) {
%>
    <p class="message">Hotel booking deleted successfully!</p>
<%
} else if ("notfound".equals(message)) {
%>
    <p class="message" style="color:red;">Booking not found!</p>
<%
} else if ("error".equals(message)) {
%>
    <p class="message" style="color:red;">Unable to delete booking. Please check server output.</p>
<%
}
%>

<div class="table-container">
<table>

<tr>
    <th>Booking ID</th>
    <th>Username</th>
    <th>Hotel</th>
    <th>Persons</th>
    <th>Check-in Date</th>
    <th>Check-out Date</th>
    <th>Total Nights</th>
    <th>AC</th>
    <th>Food</th>
    <th>Price</th>
    <th>Status</th>
    <th>Action</th>
</tr>

<%
boolean found = false;

String dbURL = "jdbc:mysql://localhost:3306/travelmanagementsystem";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection con = DriverManager.getConnection(
            dbURL, "root", "Mysql@1234");

         PreparedStatement ps = con.prepareStatement(
            "SELECT * FROM bookhotel WHERE status='Approved' ORDER BY booking_id DESC");

         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            found = true;

            int bookingId = rs.getInt("booking_id");

            Date checkIn = rs.getDate("check_in_date");
            Date checkOut = rs.getDate("check_out_date");

            String checkInDate = checkIn != null
                    ? checkIn.toString() : "Not Available";

            String checkOutDate = checkOut != null
                    ? checkOut.toString() : "Not Available";
%>

<tr>
    <td><%= bookingId %></td>
    <td><%= rs.getString("username") %></td>
    <td><%= rs.getString("name") %></td>
    <td><%= rs.getString("persons") %></td>
    <td><%= checkInDate %></td>
    <td><%= checkOutDate %></td>
    <td><%= rs.getString("days") %></td>
    <td><%= rs.getString("ac") %></td>
    <td><%= rs.getString("food") %></td>
    <td><%= rs.getString("price") %></td>

    <td style="color:green;font-weight:bold;">
        Approved
    </td>

    <td>
        <form action="DeleteHotelServlet" method="post"
              onsubmit="return confirm('Are you sure you want to delete this hotel booking?');">

            <input type="hidden" name="booking_id"
                   value="<%= bookingId %>">

            <button type="submit" class="delete-btn">
                Delete
            </button>
        </form>
    </td>
</tr>

<%
        }

        if (!found) {
%>
<tr>
    <td colspan="12" class="no-data">
        No Approved Hotel Booking Found.
    </td>
</tr>
<%
        }
    }

} catch (Exception e) {
    e.printStackTrace();
%>
<tr>
    <td colspan="12" class="no-data">
        Database Error: <%= e.getMessage() %>
    </td>
</tr>
<%
}
%>

</table>
</div>

</body>
</html>
