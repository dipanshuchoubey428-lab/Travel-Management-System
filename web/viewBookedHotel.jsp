
<%@ page import="java.sql.*" %>

<%!
private String escapeHtml(String value) {
    if(value == null) return "";
    return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
}
%>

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
<title>My Hotel Bookings</title>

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

.dashboard:hover{
    background:#21618c;
}

.table-container{
    width:100%;
    overflow-x:auto;
}

table{
    min-width:1250px;
    width:98%;
    margin:20px auto;
    border-collapse:collapse;
    background:white;
    box-shadow:0 5px 15px rgba(0,0,0,.15);
}

th,td{
    border:1px solid #ddd;
    padding:12px;
    text-align:center;
    white-space:nowrap;
}

th{
    background:#3498db;
    color:white;
}

tr:nth-child(even){
    background:#f9f9f9;
}

tr:hover{
    background:#eef7ff;
}

.rate-btn{
    background:orange;
    color:white;
    text-decoration:none;
    padding:7px 12px;
    border-radius:5px;
}

.rate-btn:hover{
    background:#e67e22;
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

<h2>My Hotel Bookings</h2>

<a href="dashboard.jsp" class="dashboard">
    Back to Dashboard
</a>

<div class="table-container">

<table>

<tr>
<th>ID</th>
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

try{

    Class.forName("com.mysql.cj.jdbc.Driver");

    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    PreparedStatement ps = con.prepareStatement(
        "SELECT * FROM bookhotel WHERE username=? ORDER BY booking_id DESC"
    );

    ps.setString(1, username);

    ResultSet rs = ps.executeQuery();

    while(rs.next()){

        found = true;

        String status = rs.getString("status");

        if(status == null){
            status = "Pending";
        }

        Date checkIn = rs.getDate("check_in_date");
        Date checkOut = rs.getDate("check_out_date");

%>

<tr>

<td><%=escapeHtml(rs.getString("id"))%></td>

<td><%=escapeHtml(rs.getString("username"))%></td>

<td><%=escapeHtml(rs.getString("name"))%></td>

<td><%=escapeHtml(rs.getString("persons"))%></td>

<td>
<%=checkIn != null ? checkIn.toString() : "Not Available"%>
</td>

<td>
<%=checkOut != null ? checkOut.toString() : "Not Available"%>
</td>

<td><%=escapeHtml(rs.getString("days"))%></td>

<td><%=escapeHtml(rs.getString("ac"))%></td>

<td><%=escapeHtml(rs.getString("food"))%></td>

<td><%=escapeHtml(rs.getString("price"))%></td>

<td>

<%
if(status.equalsIgnoreCase("Pending")){
%>
<span style="color:orange;font-weight:bold;">
Pending
</span>
<%
}
else if(status.equalsIgnoreCase("Approved")){
%>
<span style="color:green;font-weight:bold;">
Approved
</span>
<%
}
else{
%>
<span style="color:red;font-weight:bold;">
Rejected
</span>
<%
}
%>

</td>

<td>

<%
if(status.equalsIgnoreCase("Approved")){
%>

<a class="rate-btn"
href="rating.jsp?hotel=<%=java.net.URLEncoder.encode(rs.getString("name"), "UTF-8")%>">
Rate
</a>

<%
}
else{
%>
-
<%
}
%>

</td>

</tr>

<%
    }

    if(!found){
%>

<tr>
<td colspan="12" class="no-data">
No Hotel Booking Found.
</td>
</tr>

<%
    }

    rs.close();
    ps.close();
    con.close();

}catch(Exception e){
%>

<tr>
<td colspan="12" class="no-data">
<%=escapeHtml(e.getMessage())%>
</td>
</tr>

<%
}
%>

</table>
</div>

</body>
</html>
