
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
String id = (String)session.getAttribute("id");
String phone = (String)session.getAttribute("phone");
String number = (String)session.getAttribute("number");

String selectedHotel = request.getParameter("hotelName");

if(username == null){
    response.sendRedirect("login.html");
    return;
}

if(selectedHotel == null || selectedHotel.trim().isEmpty()){
    out.println("Please select a hotel first.");
    return;
}

selectedHotel = selectedHotel.trim();

int roomPrice = 0;
int acCharge = 0;
int foodCharge = 0;
boolean hotelFound = false;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    PreparedStatement ps = con.prepareStatement(
        "SELECT MAX(costperperson) AS costperperson, " +
        "MAX(acroom) AS acroom, " +
        "MAX(foodinclude) AS foodinclude " +
        "FROM hotel WHERE name = ?"
    );

    ps.setString(1, selectedHotel);
    ResultSet rs = ps.executeQuery();

    if(rs.next() && rs.getString("costperperson") != null){
        roomPrice = Integer.parseInt(rs.getString("costperperson"));
        acCharge = Integer.parseInt(rs.getString("acroom"));
        foodCharge = Integer.parseInt(rs.getString("foodinclude"));
        hotelFound = true;
    }

    rs.close();
    ps.close();
    con.close();

} catch(Exception e) {
    out.println("Database Error: " + escapeHtml(e.getMessage()));
    return;
}

if(!hotelFound){
    out.println("Selected hotel not found.");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
<title>Book Hotel</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

<style>
*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

body{
    font-family:'Poppins',sans-serif;
    background:
    linear-gradient(rgba(0,0,0,0.45),rgba(0,0,0,0.45)),
    url('images/bookedhotel.jpg');
    background-size:cover;
    background-position:center;
    background-repeat:no-repeat;
    background-attachment:fixed;
    min-height:100vh;
    display:flex;
    justify-content:center;
    align-items:center;
    padding:40px 20px;
}

.container{
    width:100%;
    max-width:480px;
    padding:38px;
    background:rgba(255,255,255,0.12);
    backdrop-filter:blur(14px);
    -webkit-backdrop-filter:blur(14px);
    border:1px solid rgba(255,255,255,0.18);
    border-radius:28px;
    box-shadow:0 15px 40px rgba(0,0,0,0.45);
}

h2{
    text-align:center;
    color:white;
    font-size:34px;
    font-weight:700;
    margin-bottom:30px;
    letter-spacing:1px;
}

label{
    display:block;
    color:#ecfeff;
    margin-bottom:8px;
    font-size:14px;
    font-weight:500;
}

input,select{
    width:100%;
    padding:14px 16px;
    margin-bottom:18px;
    border:none;
    outline:none;
    border-radius:14px;
    background:rgba(255,255,255,0.94);
    color:#0f172a;
    font-size:14px;
    transition:0.3s;
    box-shadow:inset 0 2px 6px rgba(0,0,0,0.12);
}

input[readonly]{
    background:#f1f5f9;
}

input:focus,select:focus{
    transform:scale(1.01);
    box-shadow:0 0 0 3px rgba(103,232,249,0.35);
}

.price-box{
    background:#e2e8f0;
    font-weight:600;
}

button,.submit-btn{
    width:100%;
    padding:15px;
    border:none;
    border-radius:14px;
    color:white;
    font-size:15px;
    font-weight:600;
    cursor:pointer;
    transition:0.3s;
}

button{
    background:linear-gradient(135deg,#06b6d4,#0891b2);
    margin-bottom:15px;
}

.submit-btn{
    background:linear-gradient(135deg,#14b8a6,#0f766e);
}

button:hover,.submit-btn:hover{
    transform:translateY(-3px);
    box-shadow:0 10px 22px rgba(0,0,0,0.35);
}

.note{
    color:#ecfeff;
    font-size:12px;
    margin-top:-12px;
    margin-bottom:15px;
}

@media(max-width:600px){
    .container{
        padding:28px;
    }
    h2{
        font-size:28px;
    }
}
</style>

<script>
var roomPrice = <%=roomPrice%>;
var acCharge = <%=acCharge%>;
var foodCharge = <%=foodCharge%>;

function localDateString(date){
    var year = date.getFullYear();
    var month = String(date.getMonth()+1).padStart(2,'0');
    var day = String(date.getDate()).padStart(2,'0');
    return year + "-" + month + "-" + day;
}

function getNights(checkIn, checkOut){
    var a = checkIn.split("-");
    var b = checkOut.split("-");

    var start = Date.UTC(Number(a[0]), Number(a[1])-1, Number(a[2]));
    var end = Date.UTC(Number(b[0]), Number(b[1])-1, Number(b[2]));

    return (end-start) / 86400000;
}

function updateCheckoutMinimum(){
    var checkIn = document.getElementById("checkIn").value;
    var checkOut = document.getElementById("checkOut");

    if(checkIn){
        var parts = checkIn.split("-");
        var date = new Date(
            Number(parts[0]),
            Number(parts[1])-1,
            Number(parts[2])
        );

        date.setDate(date.getDate()+1);

        checkOut.min = localDateString(date);

        if(checkOut.value && checkOut.value <= checkIn){
            checkOut.value = "";
        }
    } else {
        checkOut.min = document.getElementById("checkIn").min;
        checkOut.value = "";
    }

    calculatePrice();
}

function calculatePrice(){
    var persons = parseInt(document.getElementById("persons").value);
    var checkIn = document.getElementById("checkIn").value;
    var checkOut = document.getElementById("checkOut").value;

    var daysField = document.getElementById("days");
    var priceField = document.getElementById("price");

    daysField.value = "";
    priceField.value = "";

    if(!checkIn || !checkOut){
        return;
    }

    if(checkOut <= checkIn){
        return;
    }

    var days = getNights(checkIn, checkOut);

    if(!Number.isInteger(persons) || persons < 1 || days < 1){
        return;
    }

    var ac = document.getElementById("ac").value;
    var food = document.getElementById("food").value;

    var finalAcCharge = (ac === "AC") ? acCharge : 0;
    var finalFoodCharge = (food === "Yes") ? foodCharge : 0;

    var perPersonPerNight = roomPrice + finalAcCharge + finalFoodCharge;

    var total = perPersonPerNight * persons * days;

    daysField.value = days;
    priceField.value = "Rs " + total;
}

function validateBooking(){
    var checkIn = document.getElementById("checkIn").value;
    var checkOut = document.getElementById("checkOut").value;

    if(!checkIn || !checkOut){
        alert("Please select Check-in and Check-out dates.");
        return false;
    }

    if(checkOut <= checkIn){
        alert("Check-out date must be after Check-in date.");
        return false;
    }

    calculatePrice();

    if(!document.getElementById("days").value ||
       !document.getElementById("price").value){
        alert("Please enter valid booking details.");
        return false;
    }

    return true;
}

window.onload = function(){
    var today = localDateString(new Date());
    document.getElementById("checkIn").min = today;
    document.getElementById("checkOut").min = today;
};
</script>

</head>

<body>

<%@ include file="backButton.jsp" %>

<div class="container">

<h2>Book Hotel</h2>

<form action="bookHotelAction.jsp"
      method="post"
      onsubmit="return validateBooking();">

<label>Username</label>
<input type="text" name="username"
       value="<%=escapeHtml(username)%>" readonly>

<label>ID</label>
<input type="text" name="id"
       value="<%=escapeHtml(id)%>" readonly>

<label>Number</label>
<input type="text" name="number"
       value="<%=escapeHtml(number)%>" readonly>

<label>Phone</label>
<input type="text" name="phone"
       value="<%=escapeHtml(phone)%>" readonly>

<label>Selected Hotel</label>
<input type="text" name="hotel" id="hotel"
       value="<%=escapeHtml(selectedHotel)%>" readonly>

<label>Persons</label>
<input type="number" id="persons" name="persons"
       value="1" min="1" required
       oninput="calculatePrice()">

<label>Check-in Date</label>
<input type="date" id="checkIn" name="check_in_date"
       required onchange="updateCheckoutMinimum()">

<label>Check-out Date</label>
<input type="date" id="checkOut" name="check_out_date"
       required onchange="calculatePrice()">

<label>Total Nights</label>
<input type="number" id="days" name="days"
       readonly required placeholder="Automatically calculated">

<p class="note">Nights are calculated automatically from your dates.</p>

<label>AC</label>
<select name="ac" id="ac" onchange="calculatePrice()">
    <option value="AC">AC</option>
    <option value="Non-AC">Non-AC</option>
</select>

<label>Food</label>
<select name="food" id="food" onchange="calculatePrice()">
    <option value="Yes">Yes</option>
    <option value="No">No</option>
</select>

<label>Total Price</label>
<input type="text" id="price" name="price"
       class="price-box" readonly required
       placeholder="Select dates to calculate price">

<!--<button type="button" onclick="calculatePrice()">
    Check Price
</button>-->

<input type="submit" value="Book Hotel" class="submit-btn">

</form>
</div>

</body>
</html>
