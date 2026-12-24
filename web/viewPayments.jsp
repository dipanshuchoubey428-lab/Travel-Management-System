
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
String username = (String)session.getAttribute("username");

if(username == null){
    response.sendRedirect("login.html");
    return;
}

double totalRevenue = 0;
int paidCount = 0;
int pendingCount = 0;
String errorMessage = null;
%>

<!DOCTYPE html>
<html>
<head>
<title>Payment Management</title>

<meta charset="UTF-8">

<style>
*{
    box-sizing:border-box;
}

body{
    margin:0;
    padding:20px;
    font-family:Arial,sans-serif;
    background:#f4f6f9;
}

h2{
    text-align:center;
    color:#2c3e50;
}

.dashboard{
    display:block;
    width:190px;
    margin:20px auto;
    padding:12px;
    text-align:center;
    background:#3498db;
    color:white;
    text-decoration:none;
    border-radius:6px;
}

.cards{
    display:flex;
    flex-wrap:wrap;
    justify-content:center;
    gap:20px;
    margin:30px 0;
}

.card{
    width:240px;
    padding:22px;
    background:white;
    border-radius:10px;
    text-align:center;
    box-shadow:0 5px 15px rgba(0,0,0,.12);
    font-size:18px;
    font-weight:bold;
}

.number{
    display:block;
    margin-top:15px;
    font-size:25px;
    color:#3498db;
}

.table-container{
    width:100%;
    overflow-x:auto;
}

table{
    width:100%;
    min-width:1100px;
    margin-top:25px;
    border-collapse:collapse;
    background:white;
    box-shadow:0 5px 15px rgba(0,0,0,.12);
}

th,td{
    padding:12px;
    border:1px solid #ddd;
    text-align:center;
}

th{
    background:#2c3e50;
    color:white;
}

tr:nth-child(even){
    background:#f9f9f9;
}

.paid{
    color:green;
    font-weight:bold;
}

.pending{
    color:orange;
    font-weight:bold;
}

.no-data{
    color:red;
    text-align:center;
    font-weight:bold;
}

.error{
    color:red;
    text-align:center;
    font-weight:bold;
}
</style>
</head>

<body>

<h2>💳 Payment Management</h2>

<a href="adminDashboard.jsp" class="dashboard">
Back to Admin Dashboard
</a>

<%
try{

    Class.forName("com.mysql.cj.jdbc.Driver");

    try(Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    )){

        String summarySql =
            "SELECT " +
            "COALESCE(SUM(CASE WHEN payment_status='PAID' " +
            "THEN CAST(amount AS DECIMAL(12,2)) ELSE 0 END),0) AS revenue, " +
            "SUM(CASE WHEN payment_status='PAID' THEN 1 ELSE 0 END) AS paid_count, " +
            "SUM(CASE WHEN payment_status='PENDING' THEN 1 ELSE 0 END) AS pending_count " +
            "FROM payment " +
            "WHERE booking_type IN ('PACKAGE','HOTEL','CUSTOM_PACKAGE')";

        try(PreparedStatement ps = con.prepareStatement(summarySql);
            ResultSet rs = ps.executeQuery()){

            if(rs.next()){
                totalRevenue = rs.getDouble("revenue");
                paidCount = rs.getInt("paid_count");
                pendingCount = rs.getInt("pending_count");
            }
        }

%>

<!-- SUMMARY CARDS -->

<div class="cards">

    <div class="card">
        💰 Total Revenue
        <span class="number">
            ₹ <%=String.format("%.2f",totalRevenue)%>
        </span>
    </div>

    <div class="card">
        ✅ Successful Payments
        <span class="number"><%=paidCount%></span>
    </div>

    <div class="card">
        ⏳ Pending Payments
        <span class="number"><%=pendingCount%></span>
    </div>

</div>


<!-- PAYMENT DETAILS -->

<h2>All Payment Transactions</h2>

<div class="table-container">

<table>

<tr>
    <th>Payment Record ID</th>
    <th>Username</th>
    <th>Booking Type</th>
    <th>Booking ID</th>
    <th>Booking Details</th>
    <th>Amount</th>
    <th>Order ID</th>
    <th>Payment ID</th>
    <th>Payment Status</th>
    <th>Payment Date</th>
</tr>

<%

String paymentSql =
    "SELECT p.id,p.username,p.booking_type,p.booking_id," +
    "p.amount,p.razorpay_order_id,p.razorpay_payment_id," +
    "p.payment_status,p.created_at," +

    "CASE " +
    "WHEN p.booking_type='PACKAGE' THEN bp.package " +
    "WHEN p.booking_type='HOTEL' THEN bh.name " +
    "WHEN p.booking_type='CUSTOM_PACKAGE' THEN bc.place " +
    "ELSE 'Not Available' END AS booking_details " +

    "FROM payment p " +

    "LEFT JOIN bookpackage bp " +
    "ON p.booking_type='PACKAGE' " +
    "AND p.booking_id=bp.booking_id " +

    "LEFT JOIN bookhotel bh " +
    "ON p.booking_type='HOTEL' " +
    "AND p.booking_id=bh.booking_id " +

    "LEFT JOIN bookcustompackage bc " +
    "ON p.booking_type='CUSTOM_PACKAGE' " +
    "AND p.booking_id=bc.id " +

    "ORDER BY p.id DESC";

boolean found = false;

try(PreparedStatement ps = con.prepareStatement(paymentSql);
    ResultSet rs = ps.executeQuery()){

    while(rs.next()){

        found = true;

        String paymentStatus = rs.getString("payment_status");
        String bookingType = rs.getString("booking_type");
        String paymentDate = rs.getString("created_at");

        if(bookingType == null || bookingType.trim().isEmpty()){
            bookingType = "Unknown";
        }
%>

<tr>

    <td><%=rs.getInt("id")%></td>

    <td><%=rs.getString("username")%></td>

    <td><%=bookingType%></td>

    <td><%=rs.getObject("booking_id")%></td>

    <td><%=rs.getString("booking_details")%></td>

    <td>₹ <%=rs.getString("amount")%></td>

    <td><%=rs.getString("razorpay_order_id")%></td>

    <td><%=rs.getString("razorpay_payment_id")%></td>

    <td>
        <%
        if("PAID".equalsIgnoreCase(paymentStatus)){
        %>
            <span class="paid">PAID</span>
        <%
        }else if("PENDING".equalsIgnoreCase(paymentStatus)){
        %>
            <span class="pending">PENDING</span>
        <%
        }else{
        %>
            <span><%=paymentStatus%></span>
        <%
        }
        %>
    </td>

    <td><%=paymentDate%></td>

</tr>

<%
    }
}

if(!found){
%>

<tr>
    <td colspan="10" class="no-data">
        No Payment Records Found.
    </td>
</tr>

<%
}
%>

</table>
</div>

<%
    }

}catch(Exception e){

    errorMessage = e.getMessage();
}
%>

<%
if(errorMessage != null){
%>
    <p class="error">Database Error: <%=errorMessage%></p>
<%
}
%>

</body>
</html>
