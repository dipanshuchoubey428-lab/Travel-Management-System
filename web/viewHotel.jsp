
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%!
private String getHotelImage(String name) {
    if (name == null) return "";
    String n = name.toLowerCase();

    if (n.contains("taj palace hotel delhi")) return "taj-delhi.jpg";
   
    if (n.contains("rambagh palace")) return "rambagh-jaipur.jpg";
    if (n.contains("oberoi amarvilas")) return "oberoi-agra.jpg";
    if (n.contains("oberoi udaivilas")) return "oberoi-udaipur.jpg";
    if (n.contains("oberoi") && n.contains("bengaluru")) 
       {
         return "OberoiHotelBengaluru.jpg";
       }
    if (n.contains("itc grand chola")) 
      {
       return "GrandChennai.jpg";
      }
    if (n.contains("taj falaknuma palace")) 
     {
      return "TajFalaknumaPalaceHyderabad.jpg";
     }
    if (n.contains("taj hotel mumbai")) {
    return "mumbaitaj.jpg";
}

  
      return "";
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Find Your Stay | Travel Management System</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Inter', Arial, sans-serif;
    background: #f5f7fb;
    color: #172033;
}

a {
    text-decoration: none;
}

.topbar {
    background: #ffffff;
    border-bottom: 1px solid #e7eaf0;
    padding: 17px 5%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 18px;
}

.brand {
    color: #0756a5;
    font-size: 23px;
    font-weight: 800;
    letter-spacing: -.6px;
}

.brand i {
    color: #0b8bdb;
    margin-right: 8px;
}

.top-note {
    color: #64748b;
    font-size: 13px;
}

.hero {
    background: linear-gradient(110deg, #073b76, #0878b9);
    color: white;
    padding: 36px 5% 42px;
}

.hero h1 {
    font-size: clamp(25px, 3vw, 36px);
    margin-bottom: 10px;
    font-weight: 800;
}

.hero p {
    color: #dbeafe;
    font-size: 14px;
    line-height: 1.7;
}

.search-panel {
    max-width: 1400px;
    margin: 24px auto 0;
    padding: 18px;
    border-radius: 12px;
    background: white;
    box-shadow: 0 8px 25px rgba(0,0,0,.13);
    display: flex;
    align-items: end;
    gap: 14px;
    flex-wrap: wrap;
    color: #172033;
}

.field {
    flex: 1;
    min-width: 190px;
}

.field label {
    display: block;
    font-size: 12px;
    color: #64748b;
    margin-bottom: 8px;
    font-weight: 700;
}

.field select {
    width: 100%;
    height: 45px;
    border: 1px solid #d9e0e9;
    border-radius: 7px;
    background: white;
    padding: 0 12px;
    font-size: 14px;
    color: #172033;
    outline: none;
}

.field select:focus {
    border-color: #1684ce;
}

.search-btn {
    height: 45px;
    padding: 0 23px;
    border: none;
    border-radius: 7px;
    background: #0879c9;
    color: white;
    font-weight: 700;
    font-size: 14px;
    cursor: pointer;
}

.search-btn:hover {
    background: #075fa2;
}

.page-container {
    width: 90%;
    max-width: 1400px;
    margin: 30px auto 50px;
}

.breadcrumb {
    color: #64748b;
    font-size: 12px;
    margin-bottom: 22px;
}

.breadcrumb i {
    margin: 0 8px;
    font-size: 10px;
}

.results-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 12px;
    margin-bottom: 18px;
}

.results-heading h2 {
    font-size: 23px;
    color: #172033;
    margin-bottom: 6px;
}

.results-heading p {
    color: #64748b;
    font-size: 13px;
}

.secure-label {
    color: #087b54;
    background: #e5f7ef;
    padding: 9px 12px;
    border-radius: 6px;
    font-size: 12px;
    font-weight: 700;
}

.results-layout {
    display: grid;
    grid-template-columns: 245px minmax(0, 1fr);
    gap: 22px;
    align-items: start;
}

.filters {
    background: white;
    border: 1px solid #e3e8ef;
    border-radius: 10px;
    padding: 20px;
    position: sticky;
    top: 18px;
}

.filters h3 {
    font-size: 17px;
    margin-bottom: 18px;
}

.filter-heading {
    font-size: 13px;
    font-weight: 700;
    margin: 18px 0 10px;
}

.filter-text {
    color: #64748b;
    font-size: 12px;
    line-height: 1.7;
}

.filter-line {
    border: none;
    border-top: 1px solid #edf0f5;
    margin: 16px 0;
}

.clear-link {
    color: #0879c9;
    font-size: 12px;
    font-weight: 700;
}

.hotel-list {
    display: flex;
    flex-direction: column;
    gap: 18px;
    min-width: 0;
}

.hotel-card {
    background: white;
    border: 1px solid #e1e7ef;
    border-radius: 11px;
    display: grid;
    grid-template-columns: 245px minmax(0, 1fr) 190px;
    overflow: hidden;
    transition: box-shadow .2s, border-color .2s;
}

.hotel-card:hover {
    border-color: #b6d9f2;
    box-shadow: 0 7px 24px rgba(27, 61, 94, .09);
}

.hotel-photo {
    position: relative;
    min-height: 275px;
    background: #e8f1f8;
    overflow: hidden;
}

.hotel-photo img {
    width: 100%;
    height: 100%;
    min-height: 275px;
    object-fit: cover;
    display: block;
}

.photo-fallback {
    height: 100%;
    min-height: 275px;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #0879c9;
    font-size: 54px;
}

.photo-label {
    position: absolute;
    top: 12px;
    left: 12px;
    background: white;
    color: #0756a5;
    font-size: 10px;
    font-weight: 800;
    padding: 7px 9px;
    border-radius: 5px;
}

.hotel-details {
    padding: 21px 20px;
    min-width: 0;
}

.hotel-title-row {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: 10px;
}

.hotel-title {
    font-size: 19px;
    line-height: 1.45;
    color: #172033;
    font-weight: 800;
}

.hotel-location {
    margin-top: 8px;
    color: #64748b;
    font-size: 12px;
    line-height: 1.6;
}

.hotel-location i {
    color: #0879c9;
    margin-right: 5px;
}

.rating {
    white-space: nowrap;
    background: #0756a5;
    color: white;
    border-radius: 6px 6px 6px 0;
    padding: 8px 9px;
    font-size: 12px;
    font-weight: 800;
}

.rating small {
    display: block;
    font-size: 9px;
    font-weight: 500;
    margin-top: 3px;
}

.hotel-description {
    color: #64748b;
    font-size: 12px;
    line-height: 1.7;
    margin-top: 15px;
}

.facilities-title {
    margin-top: 19px;
    margin-bottom: 10px;
    font-size: 12px;
    font-weight: 800;
    color: #334155;
}

.facilities {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
}

.facility {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 7px 9px;
    background: #f3f8fc;
    border: 1px solid #e1edf7;
    color: #3b5268;
    border-radius: 5px;
    font-size: 10px;
    font-weight: 600;
}

.facility i {
    color: #0879c9;
}

.price-panel {
    border-left: 1px solid #edf0f5;
    padding: 22px 16px;
    display: flex;
    flex-direction: column;
    align-items: stretch;
    justify-content: flex-end;
    text-align: right;
}

.availability {
    color: #087b54;
    background: #e5f7ef;
    border-radius: 5px;
    padding: 7px 8px;
    font-size: 10px;
    text-align: center;
    font-weight: 800;
    margin-bottom: auto;
}

.unavailable {
    color: #b42318;
    background: #fff0ef;
}

.price-caption {
    margin-top: 25px;
    font-size: 11px;
    color: #64748b;
}

.price {
    margin-top: 5px;
    font-size: 25px;
    font-weight: 800;
    color: #172033;
    letter-spacing: -.7px;
    overflow-wrap: anywhere;
}

.price-subtitle {
    margin-top: 5px;
    font-size: 10px;
    color: #64748b;
    line-height: 1.6;
}

.price-note {
    font-size: 10px;
    color: #64748b;
    margin-top: 7px;
}

.book-btn {
    margin-top: 17px;
    width: 100%;
    display: inline-flex;
    justify-content: center;
    align-items: center;
    gap: 7px;
    padding: 12px 10px;
    border-radius: 6px;
    background: #0879c9;
    color: white;
    font-size: 12px;
    font-weight: 800;
    transition: background .2s;
}

.book-btn:hover {
    background: #075fa2;
}

.book-btn.disabled {
    background: #e2e8f0;
    color: #64748b;
    cursor: not-allowed;
}

.no-results {
    background: white;
    padding: 50px 20px;
    border: 1px solid #e1e7ef;
    border-radius: 10px;
    text-align: center;
    color: #64748b;
    grid-column: 1 / -1;
}

.no-results i {
    color: #0879c9;
    font-size: 35px;
    margin-bottom: 15px;
}

.no-results h3 {
    color: #172033;
    margin-bottom: 8px;
}

.back-area {
    text-align: center;
    margin-top: 32px;
}

.back-btn {
    border: 1px solid #cbd5e1;
    background: white;
    color: #334155;
    border-radius: 7px;
    padding: 12px 22px;
    cursor: pointer;
    font-weight: 700;
}

.back-btn:hover {
    background: #f1f5f9;
}

.footer {
    background: #10243a;
    color: #d7e3f0;
    text-align: center;
    padding: 24px 15px;
    font-size: 12px;
    line-height: 1.8;
}

@media (max-width: 1150px) {
    .hotel-card {
        grid-template-columns: 210px minmax(0, 1fr) 165px;
    }

    .hotel-photo,
    .hotel-photo img,
    .photo-fallback {
        min-height: 260px;
    }

    .hotel-details {
        padding: 17px;
    }

    .price-panel {
        padding: 17px 12px;
    }

    .hotel-title {
        font-size: 17px;
    }

    .price {
        font-size: 22px;
    }
}

@media (max-width: 900px) {
    .results-layout {
        grid-template-columns: 1fr;
    }

    .filters {
        position: static;
    }

    .filters .filter-line,
    .filters .filter-heading,
    .filters .filter-text {
        display: none;
    }

    .filters h3 {
        margin-bottom: 8px;
    }

    .hotel-card {
        grid-template-columns: 220px minmax(0, 1fr);
    }

    .price-panel {
        grid-column: 1 / -1;
        border-left: none;
        border-top: 1px solid #edf0f5;
        display: grid;
        grid-template-columns: 1fr 1fr;
        align-items: center;
        gap: 8px 16px;
        text-align: left;
    }

    .availability {
        grid-column: 1 / -1;
        margin-bottom: 0;
    }

    .price-caption {
        margin-top: 0;
    }

    .price {
        grid-column: 1;
        margin-top: 0;
    }

    .price-subtitle,
    .price-note {
        grid-column: 1;
    }

    .book-btn {
        grid-column: 2;
        grid-row: 2 / span 3;
        align-self: center;
        margin-top: 0;
    }
}

@media (max-width: 600px) {
    .topbar {
        padding: 15px 5%;
    }

    .brand {
        font-size: 20px;
    }

    .top-note {
        display: none;
    }

    .hero {
        padding: 28px 5% 34px;
    }

    .search-panel {
        margin-top: 20px;
        padding: 14px;
        gap: 12px;
    }

    .field {
        min-width: 100%;
    }

    .search-btn {
        width: 100%;
    }

    .page-container {
        width: 92%;
        margin-top: 24px;
    }

    .results-heading h2 {
        font-size: 20px;
    }

    .hotel-card {
        grid-template-columns: 1fr;
    }

    .hotel-photo,
    .hotel-photo img {
        height: 220px;
        min-height: 220px;
    }

    .photo-fallback {
        min-height: 220px;
    }

    .hotel-details {
        padding: 18px;
    }

    .price-panel {
        grid-column: auto;
        grid-template-columns: 1fr 1fr;
        padding: 16px 18px;
    }

    .hotel-title {
        font-size: 18px;
    }
}
</style>
</head>

<body>

<%@ include file="backButton.jsp" %>

<header class="topbar">
    <a class="brand" href="viewHotel.jsp">
        <i class="fa-solid fa-hotel"></i> StayFinder
    </a>
    <div class="top-note">
        <i class="fa-solid fa-shield-halved"></i>
        Find a stay that suits your trip
    </div>
</header>

<section class="hero">
    <h1>Find your perfect stay</h1>
    <p>Explore hotels, compare room prices and choose a stay for your next trip.</p>

    <form class="search-panel" method="get" action="viewHotel.jsp">
        <div class="field">
            <label for="city">
                <i class="fa-solid fa-location-dot"></i> DESTINATION
            </label>

            <select name="city" id="city">
                <option value="">All Cities</option>

                <%
                String selectedCity = request.getParameter("city");

                String[] cities = {
                    "Agra", "Bengaluru", "Chennai", "Delhi", "Goa",
                    "Hyderabad", "Jaipur", "Kochi", "Kolkata", "Manali",
                    "Mumbai", "Pune", "Shimla", "Udaipur", "Varanasi"
                };

                for (String cityOption : cities) {
                    boolean selected = cityOption.equals(selectedCity);
                %>

                <option value="<%= cityOption %>" <%= selected ? "selected" : "" %>>
                    <%= cityOption %>
                </option>

                <%
                }
                %>
            </select>
        </div>

        <button class="search-btn" type="submit">
            <i class="fa-solid fa-magnifying-glass"></i>
            Search hotels
        </button>
    </form>
</section>

<main class="page-container">

    <div class="breadcrumb">
        Home <i class="fa-solid fa-chevron-right"></i>
        Hotels <i class="fa-solid fa-chevron-right"></i>
        <%= (selectedCity == null || selectedCity.trim().isEmpty())
            ? "All destinations" : selectedCity %>
    </div>

    <div class="results-heading">
        <div>
            <h2>
                <%= (selectedCity == null || selectedCity.trim().isEmpty())
                    ? "Hotels across India" : "Hotels in " + selectedCity %>
            </h2>
            <p>Compare your options and choose the right hotel for your trip.</p>
        </div>

        <div class="secure-label">
            <i class="fa-solid fa-check-circle"></i>
            Easy hotel booking
        </div>
    </div>

    <div class="results-layout">

        <aside class="filters">
            <h3><i class="fa-solid fa-sliders"></i> Search filters</h3>

            <div class="filter-heading">Destination</div>
            <p class="filter-text">
                Use the destination selector above to view hotels in your chosen city.
            </p>

            <hr class="filter-line">

            <div class="filter-heading">Room availability</div>
            <p class="filter-text">
                Availability is displayed on each hotel card. Only hotels with available
                rooms show the active Book Now button.
            </p>

            <hr class="filter-line">

            <div class="filter-heading">Price information</div>
            <p class="filter-text">
                Prices are displayed using the values stored in your hotel database.
                Confirm the final booking amount on the booking page.
            </p>

            <hr class="filter-line">

            <a class="clear-link" href="viewHotel.jsp">
                <i class="fa-solid fa-rotate-left"></i> Clear destination
            </a>
        </aside>

        <section class="hotel-list">

<%
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/travelmanagementsystem",
        "root",
        "Mysql@1234"
    );

    String sql = "SELECT * FROM hotel";

    boolean citySelected =
        selectedCity != null && !selectedCity.trim().isEmpty();

    if (citySelected) {
        sql += " WHERE city = ?";
    }

    sql += " ORDER BY city, name";

    ps = con.prepareStatement(sql);

    if (citySelected) {
        ps.setString(1, selectedCity.trim());
    }

    rs = ps.executeQuery();

    boolean found = false;

    while (rs.next()) {
        found = true;

        String hotelName = rs.getString("name");
        String hotelCity = rs.getString("city");
        String imageName = getHotelImage(hotelName);
        int rooms = rs.getInt("available_rooms");
        int pricePerPerson = rs.getInt("costperperson");
        int acCharge = rs.getInt("acroom");
        int foodCharge = rs.getInt("foodinclude");
%>

            <article class="hotel-card">

                <div class="hotel-photo">

                    <% if (!imageName.isEmpty()) { %>

                        <img
                            src="<%= request.getContextPath() %>/images/<%= imageName %>"
                            alt="<%= hotelName %>"
                            onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">

                        <div class="photo-fallback" style="display:none;">
                            <i class="fa-solid fa-hotel"></i>
                        </div>

                    <% } else { %>

                        <div class="photo-fallback">
                            <i class="fa-solid fa-hotel"></i>
                        </div>

                    <% } %>

                    <div class="photo-label">HOTEL</div>
                </div>

                <div class="hotel-details">

                    <div class="hotel-title-row">
                        <div>
                            <h3 class="hotel-title"><%= hotelName %></h3>

                            <div class="hotel-location">
                                <i class="fa-solid fa-location-dot"></i>
                                <%= hotelCity == null ? "City not specified" : hotelCity %>
                            </div>
                        </div>
                    </div>

                    <p class="hotel-description">
                        Explore this property and review the available room options,
                        pricing and facilities before booking.
                    </p>

                    <div class="facilities-title">
                        Room and property information
                    </div>

                    <div class="facilities">

                        <span class="facility">
                            <i class="fa-solid fa-snowflake"></i>
                            AC: ₹<%= acCharge %>
                        </span>

                        <span class="facility">
                            <i class="fa-solid fa-utensils"></i>
                            Food: ₹<%= foodCharge %>
                        </span>

                        <span class="facility">
                            <i class="fa-solid fa-bed"></i>
                            <%= rooms %> rooms available
                        </span>

                        <span class="facility">
                            <i class="fa-solid fa-indian-rupee-sign"></i>
                            Base price per person
                        </span>

                    </div>

                </div>

                <div class="price-panel">

                    <% if (rooms > 0) { %>

                        <div class="availability">
                            <i class="fa-solid fa-circle-check"></i>
                            Rooms available
                        </div>

                    <% } else { %>

                        <div class="availability unavailable">
                            <i class="fa-solid fa-circle-xmark"></i>
                            Sold out
                        </div>

                    <% } %>

                    <div class="price-caption">Starting price</div>

                    <div class="price">
                        ₹<%= pricePerPerson %>
                    </div>

                    <div class="price-subtitle">
                        Per person
                    </div>

                    <div class="price-note">
                        AC and food charges may be additional.
                    </div>

                    <% if (rooms > 0) { %>

                        <a class="book-btn"
                           href="bookHotel.jsp?hotelName=<%= URLEncoder.encode(hotelName, "UTF-8") %>">
                            Select room
                            <i class="fa-solid fa-arrow-right"></i>
                        </a>

                    <% } else { %>

                        <span class="book-btn disabled">
                            Sold out
                        </span>

                    <% } %>

                </div>

            </article>

<%
    }

    if (!found) {
%>

            <div class="no-results">
                <i class="fa-solid fa-hotel"></i>
                <h3>No hotels found</h3>
                <p>Try selecting another city to see available hotels.</p>
            </div>

<%
    }

} catch (Exception e) {
    application.log("Error loading hotel listings", e);
%>

            <div class="no-results">
                <i class="fa-solid fa-triangle-exclamation"></i>
                <h3>Hotels could not be loaded</h3>
                <p>Check the MySQL connection and hotel table, then try again.</p>
            </div>

<%
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>

        </section>
    </div>

    <div class="back-area">
        <button class="back-btn" type="button" onclick="history.back()">
            <i class="fa-solid fa-arrow-left"></i> Go Back
        </button>
    </div>

</main>

<footer class="footer">
    <strong>StayFinder</strong>
    <p>Find a stay for your next journey.</p>
</footer>

</body>
</html>
