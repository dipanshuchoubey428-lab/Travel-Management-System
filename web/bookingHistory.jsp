
<%@ page import="java.sql.*" %>

<%
String username = (String) session.getAttribute("username");

if (username == null) {
    response.sendRedirect(request.getContextPath() + "/login.html");
    return;
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Booking History | Travel Management</title>

<link rel="stylesheet"
 href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<style>
:root {
    --navy: #10213f;
    --navy-light: #1b345b;
    --blue: #3478f6;
    --page: #edf1f7;
    --white: #ffffff;
    --text: #1c2b43;
    --muted: #78869b;
    --border: #e1e7f0;
    --green: #13865c;
    --shadow: 0 8px 26px rgba(16, 33, 63, 0.07);
}

* {
    box-sizing: border-box;
}

body {
    margin: 0;
    padding: 28px 34px;
    font-family: "Segoe UI", Arial, sans-serif;
    color: var(--text);
    background: var(--page);
}

.page-container {
    max-width: 1450px;
    margin: auto;
}

/* Top header */
.topbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 20px;
    flex-wrap: wrap;
    padding: 19px 24px;
    margin-bottom: 24px;
    border-radius: 15px;
    background: var(--navy);
    color: white;
    box-shadow: var(--shadow);
}

.brand {
    display: flex;
    align-items: center;
    gap: 14px;
}

.brand-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 49px;
    height: 49px;
    border-radius: 13px;
    color: white;
    background: var(--blue);
    font-size: 21px;
}

.brand h1 {
    margin: 0;
    color: white;
    font-size: 22px;
    font-weight: 700;
}

.brand p {
    margin: 5px 0 0;
    color: #b8c8e2;
    font-size: 10px;
    letter-spacing: 1.5px;
}

.top-actions {
    display: flex;
    align-items: center;
    gap: 12px;
}

.user-chip {
    display: flex;
    align-items: center;
    gap: 9px;
    padding: 10px 14px;
    border: 1px solid #354968;
    border-radius: 9px;
    background: var(--navy-light);
    color: #f1f5fb;
    font-size: 13px;
}

.user-chip i {
    color: #8db7ff;
    font-size: 17px;
}

.back {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 9px;
    padding: 11px 16px;
    border-radius: 9px;
    background: var(--blue);
    color: white;
    font-size: 13px;
    font-weight: 650;
    text-decoration: none;
    transition: background .2s;
}

.back:hover {
    background: #2464d5;
}

/* Page introduction */
.page-intro {
    position: relative;
    overflow: hidden;
    padding: 29px 32px;
    margin-bottom: 24px;
    border: 1px solid #dce4f0;
    border-radius: 15px;
    background: linear-gradient(115deg, #ffffff 55%, #e1ebfb);
    box-shadow: var(--shadow);
}

.page-intro::after {
    content: "";
    position: absolute;
    top: -48px;
    right: -22px;
    width: 190px;
    height: 190px;
    border: 28px solid rgba(52, 120, 246, .08);
    border-radius: 50%;
}

.page-intro .eyebrow {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 10px;
    color: var(--blue);
    font-size: 10px;
    font-weight: 800;
    letter-spacing: 1.6px;
}

.page-intro h2 {
    margin: 0 0 9px;
    color: var(--navy);
    font-size: 29px;
    font-weight: 750;
}

.page-intro p {
    max-width: 650px;
    margin: 0;
    color: #66758c;
    font-size: 14px;
    line-height: 1.8;
}

/* Summary cards */
.summary {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 20px;
    margin-bottom: 30px;
}

.card {
    display: flex;
    align-items: center;
    gap: 17px;
    min-width: 0;
    padding: 23px;
    border: 1px solid var(--border);
    border-radius: 13px;
    border-top: 3px solid var(--blue);
    background: var(--white);
    box-shadow: var(--shadow);
    transition: transform .2s, box-shadow .2s;
}

.card:hover {
    transform: translateY(-3px);
    box-shadow: 0 12px 28px rgba(16, 33, 63, .11);
}

.card-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 54px;
    height: 54px;
    flex-shrink: 0;
    border-radius: 12px;
    background: #eaf1ff;
    color: #2868dc;
    font-size: 22px;
}

.card:nth-child(2) {
    border-top-color: #0e9b83;
}

.card:nth-child(2) .card-icon {
    background: #e3f7f1;
    color: #0e8b75;
}

.card:nth-child(3) {
    border-top-color: #8056d9;
}

.card:nth-child(3) .card-icon {
    background: #f0eaff;
    color: #8056d9;
}

.card h3 {
    margin: 0 0 7px;
    color: var(--muted);
    font-size: 12px;
    font-weight: 600;
}

.card .number {
    margin: 0;
    color: var(--navy);
    font-size: 31px;
    font-weight: 800;
    line-height: 1.2;
}

/* Booking sections */
.section {
    overflow: hidden;
    margin-bottom: 26px;
    border: 1px solid var(--border);
    border-radius: 14px;
    background: white;
    box-shadow: var(--shadow);
}

.section-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 14px;
    flex-wrap: wrap;
    padding: 20px 24px;
    border-bottom: 1px solid var(--border);
    background: #fff;
}

.section-title {
    display: flex;
    align-items: center;
    gap: 13px;
}

.section-title-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 43px;
    height: 43px;
    border-radius: 11px;
    background: var(--navy);
    color: white;
    font-size: 17px;
}

.section-title h3 {
    margin: 0 0 5px;
    color: var(--navy);
    font-size: 16px;
    font-weight: 750;
}

.section-title p {
    margin: 0;
    color: var(--muted);
    font-size: 12px;
}

.section-tag {
    padding: 8px 12px;
    border: 1px solid #dce7fb;
    border-radius: 7px;
    background: #edf4ff;
    color: #2859a7;
    font-size: 10px;
    font-weight: 800;
    letter-spacing: .5px;
}

/* Tables */
.table-wrapper {
    width: 100%;
    overflow-x: auto;
}

table {
    width: 100%;
    min-width: 680px;
    border-collapse: collapse;
    background: white;
}

th {
    padding: 15px 17px;
    border-bottom: 1px solid #dce4ef;
    background: #f0f4fa;
    color: #50627d;
    font-size: 10px;
    font-weight: 800;
    letter-spacing: .8px;
    text-align: left;
    text-transform: uppercase;
    white-space: nowrap;
}

td {
    padding: 16px 17px;
    border-bottom: 1px solid #edf1f6;
    color: #4c5b70;
    font-size: 13px;
    text-align: left;
    vertical-align: middle;
    white-space: nowrap;
}

tbody tr {
    transition: background .15s;
}

tbody tr:hover {
    background: #f5f8fd;
}

tbody tr:last-child td {
    border-bottom: none;
}

td:first-child {
    color: #203654;
    font-weight: 650;
}

td[colspan] {
    padding: 30px 16px;
    color: var(--muted);
    text-align: center;
    font-weight: 500;
    white-space: normal;
}

.price {
    color: var(--green);
    font-weight: 800;
    white-space: nowrap;
}

.status {
    display: inline-block;
    padding: 6px 11px;
    border: 1px solid #bcebd6;
    border-radius: 6px;
    background: #e8f8f0;
    color: #08784f;
    font-size: 11px;
    font-weight: 750;
}

/* Footer */
.page-footer {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 12px;
    padding: 19px 22px;
    border-radius: 11px;
    background: var(--navy);
    color: #c0cde0;
    font-size: 12px;
}

.page-footer i {
    margin-right: 7px;
    color: #8db7ff;
}

/* Responsive layout */
@media (max-width: 850px) {
    body {
        padding: 18px;
    }

    .summary {
        grid-template-columns: 1fr;
        gap: 13px;
    }

    .card {
        padding: 18px;
    }
}

@media (max-width: 520px) {
    body {
        padding: 10px;
    }

    .topbar {
        padding: 17px;
    }

    .brand h1 {
        font-size: 18px;
    }

    .top-actions {
        width: 100%;
        flex-wrap: wrap;
    }

    .page-intro {
        padding: 22px;
    }

    .page-intro h2 {
        font-size: 23px;
    }

    .section-header {
        padding: 16px;
    }

    .section-title h3 {
        font-size: 14px;
    }

    .card .number {
        font-size: 27px;
    }

    .page-footer {
        align-items: flex-start;
        flex-direction: column;
    }
}
</style>
</head>

<body>

<div class="page-container">

    <header class="topbar">
        <div class="brand">
            <div class="brand-icon">
                <i class="fa-solid fa-plane-departure"></i>
            </div>
            <div>
                <h1>Travel Management</h1>
                <p>BOOKINGS &amp; TRAVEL ACTIVITY</p>
            </div>
        </div>

        <div class="top-actions">
            <div class="user-chip">
                <i class="fa-solid fa-circle-user"></i>
                <span><%= username %></span>
            </div>

            <a href="<%=request.getContextPath()%>/dashboard.jsp" class="back">
                <i class="fa-solid fa-arrow-left"></i>
                Dashboard
            </a>
        </div>
    </header>

    <section class="page-intro">
        <div class="eyebrow">
            <i class="fa-solid fa-clock-rotate-left"></i>
            YOUR TRAVEL ACTIVITY
        </div>

        <h2>My Booking History</h2>

        <p>
            View your package reservations, hotel bookings and custom
            travel arrangements in one place.
        </p>
    </section>

<%
int packageCount = 0;
int hotelCount = 0;
int customPackageCount = 0;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    PreparedStatement ps1 = con.prepareStatement(
        "SELECT COUNT(*) FROM bookpackage WHERE username=?"
    );
    ps1.setString(1, username);
    ResultSet countPackage = ps1.executeQuery();

    if (countPackage.next()) {
        packageCount = countPackage.getInt(1);
    }
    countPackage.close();
    ps1.close();

    PreparedStatement ps2 = con.prepareStatement(
        "SELECT COUNT(*) FROM bookhotel WHERE username=?"
    );
    ps2.setString(1, username);
    ResultSet countHotel = ps2.executeQuery();

    if (countHotel.next()) {
        hotelCount = countHotel.getInt(1);
    }
    countHotel.close();
    ps2.close();

    PreparedStatement psCustom = con.prepareStatement(
        "SELECT COUNT(*) FROM bookcustompackage WHERE username=?"
    );
    psCustom.setString(1, username);
    ResultSet countCustom = psCustom.executeQuery();

    if (countCustom.next()) {
        customPackageCount = countCustom.getInt(1);
    }
    countCustom.close();
    psCustom.close();
%>

    <section class="summary">

        <div class="card">
            <div class="card-icon">
                <i class="fa-solid fa-suitcase-rolling"></i>
            </div>
            <div>
                <h3>Package Bookings</h3>
                <p class="number"><%= packageCount %></p>
            </div>
        </div>

        <div class="card">
            <div class="card-icon">
                <i class="fa-solid fa-hotel"></i>
            </div>
            <div>
                <h3>Hotel Bookings</h3>
                <p class="number"><%= hotelCount %></p>
            </div>
        </div>

        <div class="card">
            <div class="card-icon">
                <i class="fa-solid fa-calendar-check"></i>
            </div>
            <div>
                <h3>Total Bookings</h3>
                <p class="number">
                    <%= packageCount + hotelCount + customPackageCount %>
                </p>
            </div>
        </div>

    </section>

    <!-- Package booking history -->
    <section class="section">

        <div class="section-header">
            <div class="section-title">
                <div class="section-title-icon">
                    <i class="fa-solid fa-suitcase-rolling"></i>
                </div>
                <div>
                    <h3>Package Booking History</h3>
                    <p>Your booked travel packages</p>
                </div>
            </div>

            <span class="section-tag"><%= packageCount %> BOOKINGS</span>
        </div>

        <div class="table-wrapper">
        <table>
            <thead>
                <tr>
                    <th>Package</th>
                    <th>Persons</th>
                    <th>ID Type</th>
                    <th>ID Number</th>
                    <th>Phone</th>
                    <th>Price</th>
                </tr>
            </thead>
            <tbody>
<%
    PreparedStatement ps3 = con.prepareStatement(
        "SELECT * FROM bookpackage WHERE username=?"
    );
    ps3.setString(1, username);
    ResultSet rs1 = ps3.executeQuery();

    boolean packageFound = false;

    while (rs1.next()) {
        packageFound = true;
%>
                <tr>
                    <td><%= rs1.getString("package") %></td>
                    <td><%= rs1.getString("persons") %></td>
                    <td><%= rs1.getString("id") %></td>
                    <td><%= rs1.getString("number") %></td>
                    <td><%= rs1.getString("phone") %></td>
                    <td class="price">?<%= rs1.getString("price") %></td>
                </tr>
<%
    }

    if (!packageFound) {
%>
                <tr>
                    <td colspan="6">
                        <i class="fa-regular fa-folder-open"></i>
                        No package booking found.
                    </td>
                </tr>
<%
    }

    rs1.close();
    ps3.close();
%>
            </tbody>
        </table>
        </div>
    </section>

    <!-- Hotel booking history -->
    <section class="section">

        <div class="section-header">
            <div class="section-title">
                <div class="section-title-icon">
                    <i class="fa-solid fa-hotel"></i>
                </div>
                <div>
                    <h3>Hotel Booking History</h3>
                    <p>Your hotel reservations</p>
                </div>
            </div>

            <span class="section-tag"><%= hotelCount %> BOOKINGS</span>
        </div>

        <div class="table-wrapper">
        <table>
            <thead>
                <tr>
                    <th>Hotel Name</th>
                    <th>Persons</th>
                    <th>Days</th>
                    <th>AC</th>
                    <th>Food</th>
                    <th>ID Type</th>
                    <th>ID Number</th>
                    <th>Phone</th>
                    <th>Price</th>
                </tr>
            </thead>
            <tbody>
<%
    PreparedStatement ps4 = con.prepareStatement(
        "SELECT * FROM bookhotel WHERE username=?"
    );
    ps4.setString(1, username);
    ResultSet rs2 = ps4.executeQuery();

    boolean hotelFound = false;

    while (rs2.next()) {
        hotelFound = true;
%>
                <tr>
                    <td><%= rs2.getString("name") %></td>
                    <td><%= rs2.getString("persons") %></td>
                    <td><%= rs2.getString("days") %></td>
                    <td><%= rs2.getString("ac") %></td>
                    <td><%= rs2.getString("food") %></td>
                    <td><%= rs2.getString("id") %></td>
                    <td><%= rs2.getString("number") %></td>
                    <td><%= rs2.getString("phone") %></td>
                    <td class="price">?<%= rs2.getString("price") %></td>
                </tr>
<%
    }

    if (!hotelFound) {
%>
                <tr>
                    <td colspan="9">
                        <i class="fa-regular fa-folder-open"></i>
                        No hotel booking found.
                    </td>
                </tr>
<%
    }

    rs2.close();
    ps4.close();
    con.close();

} catch (Exception e) {
    out.println("<tr><td colspan='9' style='color:#b42318;padding:15px;'>"
        + "Unable to load booking summary: "
        + e.getMessage()
        + "</td></tr>");
}
%>
            </tbody>
        </table>
        </div>
    </section>

    <!-- Custom package booking history -->
    <section class="section">

        <div class="section-header">
            <div class="section-title">
                <div class="section-title-icon">
                    <i class="fa-solid fa-map-location-dot"></i>
                </div>
                <div>
                    <h3>Custom Package Booking History</h3>
                    <p>Your personalized travel arrangements</p>
                </div>
            </div>

            <span class="section-tag"><%= customPackageCount %> BOOKINGS</span>
        </div>

        <div class="table-wrapper">
        <table>
            <thead>
                <tr>
                    <th>Place</th>
                    <th>Hotel</th>
                    <th>Cab</th>
                    <th>Guide</th>
                    <th>Food</th>
                    <th>Ticket</th>
                    <th>Price</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
<%
Connection conCustom = null;
PreparedStatement ps5 = null;
ResultSet rs3 = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    conCustom = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    ps5 = conCustom.prepareStatement(
        "SELECT * FROM bookcustompackage WHERE username=?"
    );
    ps5.setString(1, username);

    rs3 = ps5.executeQuery();

    boolean customFound = false;

    while (rs3.next()) {
        customFound = true;
%>
                <tr>
                    <td><%= rs3.getString("place") %></td>
                    <td>?<%= rs3.getString("hotel") %></td>
                    <td>?<%= rs3.getString("cab") %></td>
                    <td>?<%= rs3.getString("guide") %></td>
                    <td>?<%= rs3.getString("food") %></td>
                    <td>?<%= rs3.getString("ticket") %></td>
                    <td class="price">?<%= rs3.getString("price") %></td>
                    <td><span class="status"><%= rs3.getString("status") %></span></td>
                </tr>
<%
    }

    if (!customFound) {
%>
                <tr>
                    <td colspan="8">
                        <i class="fa-regular fa-folder-open"></i>
                        No custom package booking found.
                    </td>
                </tr>
<%
    }

} catch (Exception e) {
    out.println("<tr><td colspan='8' style='color:#b42318;padding:15px;'>"
        + "Unable to load custom package history: "
        + e.getMessage()
        + "</td></tr>");
} finally {
    try {
        if (rs3 != null) rs3.close();
        if (ps5 != null) ps5.close();
        if (conCustom != null) conCustom.close();
    } catch (Exception ignored) {
    }
}
%>
            </tbody>
        </table>
        </div>
    </section>

    <footer class="page-footer">
        <span>
            <i class="fa-solid fa-shield-halved"></i>
            Your travel booking information is private to your account.
        </span>
        <span>© 2026 Travel Management System</span>
    </footer>

</div>

</body>
</html>
