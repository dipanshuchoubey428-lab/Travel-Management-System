
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8"%>

<%!
private int getCount(Connection con, String sql) throws SQLException {
    try(Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(sql)) {
        if(rs.next()) return rs.getInt(1);
    }
    return 0;
}

private double getAmount(Connection con, String sql) throws SQLException {
    try(Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(sql)) {
        if(rs.next()) return rs.getDouble(1);
    }
    return 0;
}
%>

<%
String username = (String)session.getAttribute("username");

if(username == null){
    response.sendRedirect("login.html");
    return;
}

int totalUsers=0;
int totalPackageBookings=0;
int totalHotelBookings=0;

int pendingPackages=0;
int approvedPackages=0;

int pendingHotels=0;
int approvedHotels=0;

int totalPaidPayments=0;
int totalPendingPayments=0;

double totalRevenue=0;

int totalRatings=0;
double avgRating=0;

int touristGuideVisits=0;
int foreignVisits=0;
int currencyVisits=0;

String dbError = null;

try{
    Class.forName("com.mysql.cj.jdbc.Driver");

    try(Connection con=DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    )){

        totalUsers=getCount(con,
            "SELECT COUNT(*) FROM users");

        totalPackageBookings=getCount(con,
            "SELECT COUNT(*) FROM bookpackage");

        totalHotelBookings=getCount(con,
            "SELECT COUNT(*) FROM bookhotel");

        pendingPackages=getCount(con,
            "SELECT COUNT(*) FROM bookpackage WHERE status='Pending'");

        approvedPackages=getCount(con,
            "SELECT COUNT(*) FROM bookpackage WHERE status='Approved'");

        pendingHotels=getCount(con,
            "SELECT COUNT(*) FROM bookhotel WHERE status='Pending'");

        approvedHotels=getCount(con,
            "SELECT COUNT(*) FROM bookhotel WHERE status='Approved'");

        // Total successful Razorpay payments
        totalRevenue=getAmount(con,
            "SELECT COALESCE(SUM(CAST(amount AS DECIMAL(12,2))),0) " +
            "FROM payment WHERE payment_status='PAID' " +
            "AND booking_type IN ('PACKAGE','HOTEL','CUSTOM_PACKAGE')");

        totalPaidPayments=getCount(con,
            "SELECT COUNT(*) FROM payment WHERE payment_status='PAID' " +
            "AND booking_type IN ('PACKAGE','HOTEL','CUSTOM_PACKAGE')");

        totalPendingPayments=getCount(con,
            "SELECT COUNT(*) FROM payment WHERE payment_status='PENDING' " +
            "AND booking_type IN ('PACKAGE','HOTEL','CUSTOM_PACKAGE')");

        totalRatings=getCount(con,
            "SELECT COUNT(*) FROM rating");

        try(Statement st=con.createStatement();
            ResultSet rs=st.executeQuery(
                "SELECT AVG(CAST(LEFT(rating,1) AS DECIMAL(2,1))) FROM rating"
            )){
            if(rs.next()) avgRating=rs.getDouble(1);
        }

        touristGuideVisits=getCount(con,
            "SELECT COUNT(*) FROM page_visits WHERE page_name='Smart Tourist Guide'");

        foreignVisits=getCount(con,
            "SELECT COUNT(*) FROM page_visits WHERE page_name='Foreign Tourist Support'");

        currencyVisits=getCount(con,
            "SELECT COUNT(*) FROM page_visits WHERE page_name='Currency Converter'");
    }

}catch(Exception e){
    dbError=e.getMessage();
    e.printStackTrace();
}
%>

<!DOCTYPE html>
<html>
<head>

<title>Admin Dashboard</title>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>

*{
    box-sizing:border-box;
}

body{
    margin:0;
    font-family:Segoe UI,Arial,sans-serif;
    background:#f4f6f9;
    overflow:hidden;
    height:100vh;
}

.bg{
    display:flex;
    height:100vh;
}

.left{
    width:260px;
    min-height:100vh;
    background:#111;
    color:white;
    position:fixed;
    left:0;
    top:0;
    overflow-y:auto;
}

.logo{
    text-align:center;
    padding:25px;
    font-size:25px;
    font-weight:bold;
    background:#222;
}

.menu{
    display:block;
    padding:15px 20px;
    color:white;
    text-decoration:none;
    transition:.3s;
}

.menu:hover{
    background:#3498db;
}

.menu i{
    width:25px;
}

.right{
    flex:1;
    padding:25px;
    margin-left:260px;
    height:100vh;
    overflow-y:auto;
}

.logout{
    float:right;
    background:red;
    color:white;
    padding:10px 18px;
    border-radius:20px;
    text-decoration:none;
}

.cards{
    display:flex;
    flex-wrap:wrap;
    gap:20px;
    margin-top:30px;
}

.card{
    background:white;
    width:230px;
    padding:20px;
    border-radius:12px;
    box-shadow:0 5px 15px rgba(0,0,0,.15);
    font-size:18px;
    font-weight:bold;
    text-align:center;
    transition:.3s;
}

.card:hover{
    transform:translateY(-5px);
}

.card .number{
    font-size:25px;
    color:#3498db;
}

.table-container{
    width:100%;
    overflow-x:auto;
}

table{
    width:100%;
    min-width:650px;
    background:white;
    border-collapse:collapse;
    margin-top:15px;
}

th,td{
    border:1px solid #ddd;
    padding:12px;
    text-align:center;
}

th{
    color:white;
}

.section{
    margin-top:40px;
}

.view-btn{
    display:inline-block;
    color:white;
    padding:12px 20px;
    text-decoration:none;
    border-radius:6px;
    font-weight:bold;
    margin-top:15px;
}

.error{
    color:red;
    font-weight:bold;
    margin:15px 0;
}

@media(max-width:768px){
    .left{
        width:190px;
    }
    .right{
        margin-left:190px;
        padding:15px;
    }
    .card{
        width:100%;
    }
}

</style>
</head>

<body>

<div class="bg">

<!-- LEFT SIDEBAR -->

<div class="left">

<div class="logo">
👑 ADMIN PANEL
</div>

<a class="menu" href="viewCustomer.jsp">
<i class="fa fa-users"></i> Users
</a>

<a class="menu" href="pendingPackages.jsp">
<i class="fa fa-clock"></i> Pending Packages
</a>

<a class="menu" href="pendingHotels.jsp">
<i class="fa fa-hotel"></i> Pending Hotels
</a>

<a class="menu" href="adminBookedPackages.jsp">
<i class="fa fa-box"></i> Approved Packages
</a>

<a class="menu" href="adminBookedHotels.jsp">
<i class="fa fa-hotel"></i> Approved Hotels
</a>

<a class="menu" href="viewPayments.jsp">
<i class="fa fa-credit-card"></i> Payments
</a>

<a class="menu" href="customPackageBookings.jsp">
<i class="fa fa-suitcase"></i> Custom Package Bookings
</a>

</div>


<!-- RIGHT CONTENT -->

<div class="right">

<a href="logout.jsp" class="logout">Logout</a>

<h1>Welcome Admin 👑</h1>

<h3>Username : <%=username%></h3>

<%
if(dbError != null){
%>
<p class="error">Database Error: <%=dbError%></p>
<%
}
%>


<!-- DASHBOARD CARDS -->

<div class="cards">

<div class="card">
👤<br><br>
Total Users
<br><br>
<span class="number"><%=totalUsers%></span>
</div>

<div class="card">
📦<br><br>
Package Bookings
<br><br>
<span class="number"><%=totalPackageBookings%></span>
</div>

<div class="card">
🏨<br><br>
Hotel Bookings
<br><br>
<span class="number"><%=totalHotelBookings%></span>
</div>

<div class="card">
💰<br><br>
Total Revenue
<br><br>
<span class="number">₹ <%=String.format("%.2f",totalRevenue)%></span>
</div>

<div class="card">
💳<br><br>
Paid Payments
<br><br>
<span class="number"><%=totalPaidPayments%></span>
</div>

<div class="card">
⏳<br><br>
Pending Payments
<br><br>
<span class="number"><%=totalPendingPayments%></span>
</div>

<div class="card">
⏳<br><br>
Pending Packages
<br><br>
<span class="number"><%=pendingPackages%></span>
</div>

<div class="card">
✅<br><br>
Approved Packages
<br><br>
<span class="number"><%=approvedPackages%></span>
</div>

<div class="card">
🏨<br><br>
Pending Hotels
<br><br>
<span class="number"><%=pendingHotels%></span>
</div>

<div class="card">
✔<br><br>
Approved Hotels
<br><br>
<span class="number"><%=approvedHotels%></span>
</div>

<div class="card">
⭐<br><br>
Total Ratings
<br><br>
<span class="number"><%=totalRatings%></span>
</div>

<div class="card">
🌟<br><br>
Average Rating
<br><br>
<span class="number"><%=String.format("%.1f",avgRating)%></span>
</div>

<div class="card">
🧭<br><br>
Tourist Guide
<br><br>
<span class="number"><%=touristGuideVisits%></span>
</div>

<div class="card">
🌍<br><br>
Foreign Support
<br><br>
<span class="number"><%=foreignVisits%></span>
</div>

<div class="card">
💱<br><br>
Currency Converter
<br><br>
<span class="number"><%=currencyVisits%></span>
</div>

</div>


<!-- LATEST PACKAGE BOOKINGS -->

<div class="section">

<hr style="margin:40px 0;">

<h2>Latest Package Bookings</h2>

<div class="table-container">
<table>

<tr style="background:#3498db;">
<th>Username</th>
<th>Package</th>
<th>Persons</th>
<th>Price</th>
<th>Status</th>
</tr>

<%
try(Connection con=DriverManager.getConnection(
"jdbc:mysql://localhost:3306/travelmanagementsystem",
"root","Mysql@1234"
);
Statement st=con.createStatement();
ResultSet rs=st.executeQuery(
"SELECT username,package,persons,price,status " +
"FROM bookpackage ORDER BY booking_id DESC LIMIT 10"
)){

while(rs.next()){
%>

<tr>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("package")%></td>
<td><%=rs.getString("persons")%></td>
<td><%=rs.getString("price")%></td>
<td><%=rs.getString("status")%></td>
</tr>

<%
}

}catch(Exception e){
%>
<tr><td colspan="5"><%=e.getMessage()%></td></tr>
<%
}
%>

</table>
</div>

<a href="adminBookedPackages.jsp"
class="view-btn" style="background:#3498db;">
View All Package Bookings
</a>

</div>


<!-- LATEST HOTEL BOOKINGS -->

<div class="section">

<hr style="margin:40px 0;">

<h2>Latest Hotel Bookings</h2>

<div class="table-container">
<table>

<tr style="background:#16a085;">
<th>Username</th>
<th>Hotel</th>
<th>Persons</th>
<th>Price</th>
<th>Status</th>
</tr>

<%
try(Connection con=DriverManager.getConnection(
"jdbc:mysql://localhost:3306/travelmanagementsystem",
"root","Mysql@1234"
);
Statement st=con.createStatement();
ResultSet rs=st.executeQuery(
"SELECT username,name,persons,price,status " +
"FROM bookhotel ORDER BY booking_id DESC LIMIT 10"
)){

while(rs.next()){
%>

<tr>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("name")%></td>
<td><%=rs.getString("persons")%></td>
<td><%=rs.getString("price")%></td>
<td><%=rs.getString("status")%></td>
</tr>

<%
}

}catch(Exception e){
%>
<tr><td colspan="5"><%=e.getMessage()%></td></tr>
<%
}
%>

</table>
</div>

<a href="adminBookedHotels.jsp"
class="view-btn" style="background:#16a085;">
View All Hotel Bookings
</a>

</div>


<!-- LATEST USER RATINGS -->

<div class="section">

<hr style="margin:40px 0;">

<h2>Latest User Ratings</h2>

<div class="table-container">
<table>

<tr style="background:#9b59b6;">
<th>Username</th>
<th>Package</th>
<th>Rating</th>
<th>Comment</th>
</tr>

<%
try(Connection con=DriverManager.getConnection(
"jdbc:mysql://localhost:3306/travelmanagementsystem",
"root","Mysql@1234"
);
Statement st=con.createStatement();
ResultSet rs=st.executeQuery(
"SELECT username,package,rating,comment " +
"FROM rating ORDER BY id DESC LIMIT 10"
)){

while(rs.next()){
%>

<tr>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("package")%></td>
<td><%=rs.getString("rating")%></td>
<td><%=rs.getString("comment")%></td>
</tr>

<%
}

}catch(Exception e){
%>
<tr><td colspan="4"><%=e.getMessage()%></td></tr>
<%
}
%>

</table>
</div>

<a href="viewRatings.jsp"
class="view-btn" style="background:#9b59b6;">
View All Ratings
</a>

</div>


<!-- LATEST REGISTERED USERS -->

<div class="section">

<hr style="margin:40px 0;">

<h2>Latest Registered Users</h2>

<div class="table-container">
<table>

<tr style="background:#2ecc71;">
<th>Username</th>
<th>Email</th>
<th>Role</th>
</tr>

<%
try(Connection con=DriverManager.getConnection(
"jdbc:mysql://localhost:3306/travelmanagementsystem",
"root","Mysql@1234"
);
Statement st=con.createStatement();
ResultSet rs=st.executeQuery(
"SELECT username,email,role FROM users ORDER BY username LIMIT 10"
)){

while(rs.next()){
%>

<tr>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("email")%></td>
<td><%=rs.getString("role")%></td>
</tr>

<%
}

}catch(Exception e){
%>
<tr><td colspan="3"><%=e.getMessage()%></td></tr>
<%
}
%>

</table>
</div>

<a href="viewCustomer.jsp"
class="view-btn" style="background:#2ecc71;">
View All Users
</a>

</div>

</div>
</div>

</body>
</html>
