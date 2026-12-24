
<%@ page import="java.sql.*" %>

<!DOCTYPE html>
<html>
<head>
<title>Pending Hotel Bookings</title>

<style>

body{
    font-family:Arial;
    background:#f4f4f4;
}

h2{
    text-align:center;
    margin-top:20px;
}

.table-container{
    width:95%;
    margin:20px auto;
    overflow-x:auto;
}

table{
    width:100%;
    border-collapse:collapse;
    background:white;
}

th,td{
    border:1px solid #ddd;
    padding:10px;
    text-align:center;
    white-space:nowrap;
}

th{
    background:#007bff;
    color:white;
}

.approve{
    background:green;
    color:white;
    padding:6px 12px;
    text-decoration:none;
    border-radius:5px;
}

.reject{
    background:red;
    color:white;
    padding:6px 12px;
    text-decoration:none;
    border-radius:5px;
}

</style>

</head>

<body>

<%@ include file="backButton.jsp" %>

<h2>Pending Hotel Bookings</h2>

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

try{

    Class.forName("com.mysql.cj.jdbc.Driver");

    Connection con=DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    PreparedStatement ps=con.prepareStatement(
        "SELECT * FROM bookhotel WHERE status='Pending' ORDER BY booking_id DESC"
    );

    ResultSet rs=ps.executeQuery();

    boolean found=false;

    while(rs.next()){

        found=true;

        int bookingId=rs.getInt("booking_id");

        Date checkIn=rs.getDate("check_in_date");
        Date checkOut=rs.getDate("check_out_date");

        String checkInDate=(checkIn!=null)
                ? checkIn.toString() : "Not Available";

        String checkOutDate=(checkOut!=null)
                ? checkOut.toString() : "Not Available";

        String nights=rs.getString("days");

%>

<tr>

    <td><%=bookingId%></td>

    <td><%=rs.getString("username")%></td>

    <td><%=rs.getString("name")%></td>

    <td><%=rs.getString("persons")%></td>

    <td><%=checkInDate%></td>

    <td><%=checkOutDate%></td>

    <td><%=nights%></td>

    <td><%=rs.getString("ac")%></td>

    <td><%=rs.getString("food")%></td>

    <td><%=rs.getString("price")%></td>

    <td><%=rs.getString("status")%></td>

    <td>

        <a class="approve"
           href="ApproveHotelServlet?booking_id=<%=bookingId%>">
           Approve
        </a>

        &nbsp;

        <a class="reject"
           href="RejectHotelServlet?booking_id=<%=bookingId%>">
           Reject
        </a>

    </td>

</tr>

<%

    }

    if(!found){

%>

<tr>
    <td colspan="12">No Pending Hotel Bookings Found</td>
</tr>

<%

    }

    rs.close();
    ps.close();
    con.close();

}catch(Exception e){

    out.println("Error: "+e.getMessage());

}

%>

</table>

</div>

</body>
</html>
