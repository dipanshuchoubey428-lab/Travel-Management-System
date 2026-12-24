
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>

<%
String username = (String)session.getAttribute("username");

if(username == null){
    response.sendRedirect("login.html");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
<title>My Bookings</title>

<style>
body{
    font-family:Arial,sans-serif;
    background:#f4f4f4;
    margin:0;
    padding:20px;
}
h2{
    text-align:center;
    color:#2c3e50;
}
h3{
    color:#2c3e50;
    margin:30px 1% 10px;
}
.dashboard{
    display:block;
    width:180px;
    margin:20px auto;
    text-align:center;
    padding:10px;
    background:#3498db;
    color:white;
    text-decoration:none;
    border-radius:5px;
}
.table-container{
    width:100%;
    overflow-x:auto;
}
table{
    min-width:950px;
    width:98%;
    margin:15px auto 30px;
    border-collapse:collapse;
    background:white;
    box-shadow:0 5px 15px rgba(0,0,0,.15);
}
th,td{
    border:1px solid #ddd;
    padding:12px;
    text-align:center;
}
th{
    background:#3498db;
    color:white;
}
tr:nth-child(even){
    background:#f9f9f9;
}
.pay-btn{
    background:#27ae60;
    color:white;
    padding:8px 13px;
    border:none;
    border-radius:5px;
    cursor:pointer;
}
.paid{
    color:green;
    font-weight:bold;
}
.rate-btn{
    background:orange;
    color:white;
    padding:7px 12px;
    text-decoration:none;
    border-radius:5px;
}
.no-data{
    color:red;
    font-weight:bold;
    text-align:center;
}
</style>
</head>

<body>

<%@ include file="backButton.jsp" %>

<h2>My Bookings</h2>

<a href="dashboard.jsp" class="dashboard">
Back to Dashboard
</a>

<%
Class.forName("com.mysql.cj.jdbc.Driver");

try(Connection con = DriverManager.getConnection(
"jdbc:mysql://localhost:3306/travelmanagementsystem",
"root",
"Mysql@1234"
)){
%>

<!-- ================= PACKAGE BOOKINGS ================= -->

<h3>Package Bookings</h3>

<div class="table-container">
<table>
<tr>
<th>Booking ID</th>
<th>Username</th>
<th>Package</th>
<th>Persons</th>
<th>ID</th>
<th>Number</th>
<th>Phone</th>
<th>Price</th>
<th>Booking Status</th>
<th>Payment Status</th>
<th>Action</th>
</tr>

<%
boolean packageFound = false;

String packageSql =
"SELECT b.*, " +
"(SELECT p.payment_status FROM payment p " +
"WHERE p.booking_type='PACKAGE' " +
"AND p.booking_id=b.booking_id " +
"AND p.username=b.username " +
"ORDER BY p.id DESC LIMIT 1) AS payment_status " +
"FROM bookpackage b WHERE b.username=? " +
"ORDER BY b.booking_id DESC";

try(PreparedStatement ps = con.prepareStatement(packageSql)){

ps.setString(1,username);

try(ResultSet rs = ps.executeQuery()){

while(rs.next()){

packageFound = true;

int bookingId = rs.getInt("booking_id");
String status = rs.getString("status");
String paymentStatus = rs.getString("payment_status");
%>

<tr>
<td><%=bookingId%></td>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("package")%></td>
<td><%=rs.getString("persons")%></td>
<td><%=rs.getString("id")%></td>
<td><%=rs.getString("number")%></td>
<td><%=rs.getString("phone")%></td>
<td>Rs. <%=rs.getString("price")%></td>

<td>
<%
if("Pending".equalsIgnoreCase(status)){
%>
<span style="color:orange;font-weight:bold;">Pending</span>
<%
}else if("Approved".equalsIgnoreCase(status)){
%>
<span style="color:green;font-weight:bold;">Approved</span>
<%
}else{
%>
<span style="color:red;font-weight:bold;">Rejected</span>
<%
}
%>
</td>

<td>
<%
if("PAID".equalsIgnoreCase(paymentStatus)){
%>
<span class="paid">PAID</span>
<%
}else if("PENDING".equalsIgnoreCase(paymentStatus)){
%>
<span style="color:orange;">PAYMENT PENDING</span>
<%
}else{
%>
NOT PAID
<%
}
%>
</td>

<td>
<%
if("PAID".equalsIgnoreCase(paymentStatus)){
%>
<span class="paid">Payment Done</span>
<%
}else if(!"Rejected".equalsIgnoreCase(status)){
%>
<form action="CreateRazorpayOrderServlet" method="post">
<input type="hidden" name="bookingType" value="PACKAGE">
<input type="hidden" name="bookingId" value="<%=bookingId%>">
<button type="submit" class="pay-btn">Pay Now</button>
</form>
<%
}else{
%>
-
<%
}

if("Approved".equalsIgnoreCase(status)){
%>
<br><br>
<a class="rate-btn"
href="rating.jsp?package=<%=URLEncoder.encode(rs.getString("package"),"UTF-8")%>">
Rate
</a>
<%
}
%>
</td>
</tr>

<%
}
}
}

if(!packageFound){
%>
<tr><td colspan="11" class="no-data">No Package Booking Found.</td></tr>
<%
}
%>
</table>
</div>


<!-- ================= HOTEL BOOKINGS ================= -->

<h3>Hotel Bookings</h3>

<div class="table-container">
<table>
<tr>
<th>Booking ID</th>
<th>Username</th>
<th>Hotel</th>
<th>Persons</th>
<th>Days</th>
<th>AC</th>
<th>Food</th>
<th>ID</th>
<th>Number</th>
<th>Phone</th>
<th>Price</th>
<th>Booking Status</th>
<th>Payment Status</th>
<th>Action</th>
</tr>

<%
boolean hotelFound = false;

String hotelSql =
"SELECT b.*, " +
"(SELECT p.payment_status FROM payment p " +
"WHERE p.booking_type='HOTEL' " +
"AND p.booking_id=b.booking_id " +
"AND p.username=b.username " +
"ORDER BY p.id DESC LIMIT 1) AS payment_status " +
"FROM bookhotel b WHERE b.username=? " +
"ORDER BY b.booking_id DESC";

try(PreparedStatement ps = con.prepareStatement(hotelSql)){

ps.setString(1,username);

try(ResultSet rs = ps.executeQuery()){

while(rs.next()){

hotelFound = true;

int bookingId = rs.getInt("booking_id");
String status = rs.getString("status");
String paymentStatus = rs.getString("payment_status");
%>

<tr>
<td><%=bookingId%></td>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("name")%></td>
<td><%=rs.getString("persons")%></td>
<td><%=rs.getString("days")%></td>
<td><%=rs.getString("ac")%></td>
<td><%=rs.getString("food")%></td>
<td><%=rs.getString("id")%></td>
<td><%=rs.getString("number")%></td>
<td><%=rs.getString("phone")%></td>
<td>Rs. <%=rs.getString("price")%></td>

<td>
<%
if("Pending".equalsIgnoreCase(status)){
%>
<span style="color:orange;font-weight:bold;">Pending</span>
<%
}else if("Approved".equalsIgnoreCase(status)){
%>
<span style="color:green;font-weight:bold;">Approved</span>
<%
}else{
%>
<span style="color:red;font-weight:bold;">Rejected</span>
<%
}
%>
</td>

<td>
<%
if("PAID".equalsIgnoreCase(paymentStatus)){
%>
<span class="paid">PAID</span>
<%
}else if("PENDING".equalsIgnoreCase(paymentStatus)){
%>
<span style="color:orange;">PAYMENT PENDING</span>
<%
}else{
%>
NOT PAID
<%
}
%>
</td>

<td>
<%
if("PAID".equalsIgnoreCase(paymentStatus)){
%>
<span class="paid">Payment Done</span>
<%
}else if(!"Rejected".equalsIgnoreCase(status)){
%>
<form action="CreateRazorpayOrderServlet" method="post">
<input type="hidden" name="bookingType" value="HOTEL">
<input type="hidden" name="bookingId" value="<%=bookingId%>">
<button type="submit" class="pay-btn">Pay Now</button>
</form>
<%
}else{
%>
-
<%
}
%>
</td>
</tr>

<%
}
}
}

if(!hotelFound){
%>
<tr><td colspan="14" class="no-data">No Hotel Booking Found.</td></tr>
<%
}
%>
</table>
</div>


<!-- ================= CUSTOM PACKAGE BOOKINGS ================= -->

<h3>Custom Package Bookings</h3>

<div class="table-container">
<table>
<tr>
<th>Booking ID</th>
<th>Username</th>
<th>Place</th>
<th>Hotel</th>
<th>Cab</th>
<th>Guide</th>
<th>Food</th>
<th>Ticket</th>
<th>Price</th>
<th>Booking Status</th>
<th>Payment Status</th>
<th>Action</th>
</tr>

<%
boolean customFound = false;

String customSql =
"SELECT b.*, " +
"(SELECT p.payment_status FROM payment p " +
"WHERE p.booking_type='CUSTOM_PACKAGE' " +
"AND p.booking_id=b.id " +
"AND p.username=b.username " +
"ORDER BY p.id DESC LIMIT 1) AS payment_status " +
"FROM bookcustompackage b WHERE b.username=? " +
"ORDER BY b.id DESC";

try(PreparedStatement ps = con.prepareStatement(customSql)){

ps.setString(1,username);

try(ResultSet rs = ps.executeQuery()){

while(rs.next()){

customFound = true;

int bookingId = rs.getInt("id");
String status = rs.getString("status");
String paymentStatus = rs.getString("payment_status");
%>

<tr>
<td><%=bookingId%></td>
<td><%=rs.getString("username")%></td>
<td><%=rs.getString("place")%></td>
<td><%=rs.getString("hotel")%></td>
<td><%=rs.getString("cab")%></td>
<td><%=rs.getString("guide")%></td>
<td><%=rs.getString("food")%></td>
<td><%=rs.getString("ticket")%></td>
<td>Rs. <%=rs.getString("price")%></td>

<td>
<%
if("Pending".equalsIgnoreCase(status)){
%>
<span style="color:orange;font-weight:bold;">Pending</span>
<%
}else if("Approved".equalsIgnoreCase(status)){
%>
<span style="color:green;font-weight:bold;">Approved</span>
<%
}else{
%>
<span style="color:red;font-weight:bold;">Rejected</span>
<%
}
%>
</td>

<td>
<%
if("PAID".equalsIgnoreCase(paymentStatus)){
%>
<span class="paid">PAID</span>
<%
}else if("PENDING".equalsIgnoreCase(paymentStatus)){
%>
<span style="color:orange;">PAYMENT PENDING</span>
<%
}else{
%>
NOT PAID
<%
}
%>
</td>

<td>
<%
if("PAID".equalsIgnoreCase(paymentStatus)){
%>
<span class="paid">Payment Done</span>
<%
}else if(!"Rejected".equalsIgnoreCase(status)){
%>
<form action="CreateRazorpayOrderServlet" method="post">
<input type="hidden" name="bookingType" value="CUSTOM_PACKAGE">
<input type="hidden" name="bookingId" value="<%=bookingId%>">
<button type="submit" class="pay-btn">Pay Now</button>
</form>
<%
}else{
%>
-
<%
}
%>
</td>
</tr>

<%
}
}
}

if(!customFound){
%>
<tr><td colspan="12" class="no-data">No Custom Package Booking Found.</td></tr>
<%
}
%>
</table>
</div>

<%
}catch(Exception e){
%>
<p class="no-data">Error: <%=e.getMessage()%></p>
<%
}
%>

</body>
</html>
