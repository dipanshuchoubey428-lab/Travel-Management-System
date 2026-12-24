
<%@ page import="java.sql.*" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.temporal.ChronoUnit" %>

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
request.setCharacterEncoding("UTF-8");

String username = (String)session.getAttribute("username");
String id = (String)session.getAttribute("id");
String number = (String)session.getAttribute("number");
String phone = (String)session.getAttribute("phone");

String hotel = request.getParameter("hotel");
String personsText = request.getParameter("persons");
String checkInText = request.getParameter("check_in_date");
String checkOutText = request.getParameter("check_out_date");
String ac = request.getParameter("ac");
String food = request.getParameter("food");

String message = "";

Connection con = null;

try {

    // Login validation
    if(username == null) {
        response.sendRedirect("login.html");
        return;
    }

    // Required fields validation
    if(hotel == null || hotel.trim().isEmpty() ||
       personsText == null || checkInText == null ||
       checkOutText == null || ac == null || food == null) {

        throw new Exception("Missing booking information.");
    }

    hotel = hotel.trim();

    int persons = Integer.parseInt(personsText);

    if(persons < 1 || persons > 20) {
        throw new Exception("Persons must be between 1 and 20.");
    }

    // Date validation
    LocalDate checkIn = LocalDate.parse(checkInText);
    LocalDate checkOut = LocalDate.parse(checkOutText);
    LocalDate today = LocalDate.now();

    if(checkIn.isBefore(today)) {
        throw new Exception("Check-in date cannot be in the past.");
    }

    if(!checkOut.isAfter(checkIn)) {
        throw new Exception("Check-out must be after Check-in.");
    }

    long nights = ChronoUnit.DAYS.between(checkIn, checkOut);

    if(nights > 365) {
        throw new Exception("Booking duration cannot exceed 365 nights.");
    }

    if(!ac.equals("AC") && !ac.equals("Non-AC")) {
        throw new Exception("Invalid AC selection.");
    }

    if(!food.equals("Yes") && !food.equals("No")) {
        throw new Exception("Invalid Food selection.");
    }

    Class.forName("com.mysql.cj.jdbc.Driver");

    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    con.setAutoCommit(false);

    // Get actual hotel price and availability
    PreparedStatement checkRoom = con.prepareStatement(
        "SELECT MAX(costperperson) AS costperperson, " +
        "MAX(acroom) AS acroom, " +
        "MAX(foodinclude) AS foodinclude, " +
        "MAX(available_rooms) AS available_rooms " +
        "FROM hotel WHERE name = ?"
    );

    checkRoom.setString(1, hotel);

    ResultSet rs = checkRoom.executeQuery();

    if(!rs.next() || rs.getString("costperperson") == null) {
        throw new Exception("Selected hotel not found.");
    }

    int roomPrice = Integer.parseInt(rs.getString("costperperson"));
    int acCharge = Integer.parseInt(rs.getString("acroom"));
    int foodCharge = Integer.parseInt(rs.getString("foodinclude"));
    int availableRooms = rs.getInt("available_rooms");

    rs.close();
    checkRoom.close();

    if(availableRooms <= 0) {
        throw new Exception("Room Not Available!");
    }

    // Server-side price calculation
    int finalAcCharge = ac.equals("AC") ? acCharge : 0;
    int finalFoodCharge = food.equals("Yes") ? foodCharge : 0;

    long perPersonPerNight =
        (long)roomPrice + finalAcCharge + finalFoodCharge;

    long totalPrice = Math.multiplyExact(
        Math.multiplyExact(perPersonPerNight, (long)persons),
        nights
    );

    String price = "Rs " + totalPrice;

    // Save booking with Check-in and Check-out dates
    PreparedStatement ps = con.prepareStatement(
        "INSERT INTO bookhotel " +
        "(username, name, persons, days, ac, food, id, number, phone, price, check_in_date, check_out_date) " +
        "VALUES (?,?,?,?,?,?,?,?,?,?,?,?)"
    );

    ps.setString(1, username);
    ps.setString(2, hotel);
    ps.setInt(3, persons);
    ps.setString(4, String.valueOf(nights));
    ps.setString(5, ac);
    ps.setString(6, food);
    ps.setString(7, id);
    ps.setString(8, number);
    ps.setString(9, phone);
    ps.setString(10, price);
    ps.setDate(11, java.sql.Date.valueOf(checkIn));
    ps.setDate(12, java.sql.Date.valueOf(checkOut));

    int result = ps.executeUpdate();
    ps.close();

    if(result <= 0) {
        throw new Exception("Booking Failed!");
    }

    // Decrease available room count
    PreparedStatement ps2 = con.prepareStatement(
        "UPDATE hotel SET available_rooms = available_rooms - 1 " +
        "WHERE name = ? AND available_rooms > 0"
    );

    ps2.setString(1, hotel);

    int updated = ps2.executeUpdate();
    ps2.close();

    if(updated == 0) {
        throw new Exception("Room Not Available!");
    }

    // Commit transaction
    con.commit();

    session.setAttribute("hotelBooked", "true");
    session.setAttribute("hotelPrice", price);

    message = "Hotel Booking Submitted. Waiting for Admin Approval.";

} catch(Exception e) {

    try {
        if(con != null) {
            con.rollback();
        }
    } catch(Exception ex) {}

    message = "Booking Failed: " + e.getMessage();

} finally {

    try {
        if(con != null) {
            con.setAutoCommit(true);
            con.close();
        }
    } catch(Exception e) {}
}
%>

<!DOCTYPE html>
<html>
<head>
<title>Booking Status</title>

<style>
body {
    font-family: Arial;
    background: linear-gradient(to right, #36d1dc, #5b86e5);
}

.box {
    width: 400px;
    max-width: 90%;
    margin: 100px auto;
    background: white;
    padding: 30px;
    border-radius: 10px;
    text-align: center;
    box-shadow: 0px 0px 10px gray;
}

h2 {
    color: #333;
}

a {
    display: inline-block;
    margin-top: 20px;
    padding: 10px 20px;
    background: #5b86e5;
    color: white;
    text-decoration: none;
    border-radius: 5px;
}

a:hover {
    background: #3a6edc;
}
</style>
</head>

<body>

<%@ include file="backButton.jsp" %>

<div class="box">

<h2><%=escapeHtml(message)%></h2>

<!--<a href="viewHotel.jsp">Book Again</a>
<br><br>-->

<a href="viewBookedHotel.jsp">View Booked Hotel</a>
<br><br>

<!--<a href="viewHotel.jsp">View Hotel Availability</a>
<br><br>-->

<a href="dashboard.jsp">Go to Dashboard</a>

</div>

</body>
</html>
