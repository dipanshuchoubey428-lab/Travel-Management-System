
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>

<%!
    public static class Pack {
        public String name, hotel, city, description, price, image, days;
        public String[] features;

        public Pack(String name, String hotel, String city,
                    String description, String price, String image,
                    String days, String[] features) {
            this.name = name;
            this.hotel = hotel;
            this.city = city;
            this.description = description;
            this.price = price;
            this.image = image;
            this.days = days;
            this.features = features;
        }
    }

    public String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
String search = request.getParameter("search");
String filter = request.getParameter("filter");

if (search == null) search = "";
if (filter == null) filter = "";

String safeSearch = search.trim();
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Explore Travel Packages | Travel Management System</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">

<style>
:root {
    --primary: #087f8c;
    --primary-dark: #06636d;
    --navy: #102a43;
    --text: #243447;
    --muted: #64748b;
    --background: #f5f7fa;
    --border: #e6ebf1;
    --success: #16845b;
}

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

html { scroll-behavior: smooth; }

body {
    font-family: 'Inter', sans-serif;
    background: var(--background);
    color: var(--text);
    overflow-x: hidden;
}

a { text-decoration: none; }

button, input, select { font: inherit; }

.hero {
    min-height: 440px;
    margin: 20px 24px 0;
    border-radius: 24px;
    position: relative;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: center;
    text-align: center;
    color: white;
    background:
        linear-gradient(90deg, rgba(7,24,39,.78), rgba(7,24,39,.28)),
        linear-gradient(rgba(7,24,39,.12), rgba(7,24,39,.4)),
        url('images/package1.jpg') center/cover no-repeat;
    box-shadow: 0 18px 45px rgba(15, 35, 55, .15);
}

.hero-content {
    max-width: 900px;
    padding: 45px 24px 90px;
    position: relative;
    z-index: 1;
}

.hero-tag {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 10px 16px;
    margin-bottom: 22px;
    border: 1px solid rgba(255,255,255,.38);
    border-radius: 30px;
    background: rgba(255,255,255,.13);
    font-size: 13px;
    font-weight: 700;
    letter-spacing: .4px;
    backdrop-filter: blur(8px);
}

.hero h1 {
    font-family: 'Poppins', sans-serif;
    font-size: clamp(34px, 5vw, 58px);
    line-height: 1.2;
    letter-spacing: -.8px;
    margin-bottom: 20px;
    font-weight: 800;
}

.hero p {
    max-width: 720px;
    margin: auto;
    font-size: 16px;
    line-height: 1.9;
    color: #edf5fb;
}

.hero-stats {
    display: flex;
    justify-content: center;
    flex-wrap: wrap;
    gap: 28px;
    margin-top: 28px;
    font-size: 13px;
    color: #fff;
}

.hero-stats span {
    display: inline-flex;
    align-items: center;
    gap: 8px;
}

.hero-stats i { color: #83e5d5; }

.search-panel {
    width: min(1120px, calc(100% - 48px));
    margin: -54px auto 65px;
    padding: 24px;
    position: relative;
    z-index: 3;
    background: white;
    border: 1px solid var(--border);
    border-radius: 18px;
    box-shadow: 0 18px 45px rgba(15, 35, 55, .10);
}

.search-heading {
    font-size: 16px;
    font-weight: 700;
    margin-bottom: 16px;
    color: var(--navy);
}

.search-panel form {
    display: grid;
    grid-template-columns: minmax(200px, 1fr) 245px auto;
    gap: 14px;
}

.input-wrap { position: relative; }

.input-wrap i {
    position: absolute;
    left: 16px;
    top: 50%;
    transform: translateY(-50%);
    color: #8391a2;
}

.search-panel input,
.search-panel select {
    width: 100%;
    min-height: 52px;
    border: 1px solid #dce4ec;
    border-radius: 10px;
    padding: 0 15px;
    color: var(--text);
    background: #fff;
    outline: none;
    transition: border-color .2s, box-shadow .2s;
}

.search-panel input { padding-left: 44px; }

.search-panel input:focus,
.search-panel select:focus {
    border-color: var(--primary);
    box-shadow: 0 0 0 3px rgba(8,127,140,.12);
}

.search-btn {
    min-height: 52px;
    padding: 0 26px;
    border: none;
    border-radius: 10px;
    color: white;
    background: var(--primary);
    cursor: pointer;
    font-weight: 700;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 9px;
    transition: background .2s, transform .2s;
}

.search-btn:hover {
    background: var(--primary-dark);
    transform: translateY(-1px);
}

.container {
    width: min(1400px, calc(100% - 48px));
    margin: 0 auto;
}

.section-heading {
    display: flex;
    justify-content: space-between;
    align-items: end;
    gap: 20px;
    margin-bottom: 28px;
}

.eyebrow {
    color: var(--primary);
    font-size: 12px;
    text-transform: uppercase;
    letter-spacing: 2px;
    font-weight: 800;
    margin-bottom: 10px;
}

.section-heading h2 {
    font-family: 'Poppins', sans-serif;
    color: var(--navy);
    font-size: clamp(27px, 3vw, 36px);
    line-height: 1.3;
    margin-bottom: 9px;
}

.section-heading p {
    color: var(--muted);
    line-height: 1.7;
    font-size: 14px;
}

.result-count {
    white-space: nowrap;
    color: var(--muted);
    font-size: 13px;
    padding-bottom: 5px;
}

.packages {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 26px;
    margin-bottom: 70px;
}

.card {
    min-width: 0;
    display: flex;
    flex-direction: column;
    background: white;
    border: 1px solid var(--border);
    border-radius: 17px;
    overflow: hidden;
    box-shadow: 0 7px 22px rgba(15, 35, 55, .045);
    transition: transform .25s ease, box-shadow .25s ease;
}

.card:hover {
    transform: translateY(-6px);
    box-shadow: 0 18px 38px rgba(15, 35, 55, .12);
}

.card-image {
    height: 225px;
    position: relative;
    overflow: hidden;
    background: #dfe8ef;
}

.card-image img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform .5s ease;
}

.card:hover .card-image img { transform: scale(1.055); }

.offer {
    position: absolute;
    left: 15px;
    top: 15px;
    background: #fff;
    color: #b54727;
    border-radius: 7px;
    padding: 8px 11px;
    font-size: 11px;
    font-weight: 800;
    box-shadow: 0 3px 12px rgba(0,0,0,.12);
}

.rating {
    position: absolute;
    right: 15px;
    top: 15px;
    background: rgba(255,255,255,.96);
    color: #263746;
    border-radius: 7px;
    padding: 8px 10px;
    font-size: 12px;
    font-weight: 800;
}

.rating i { color: #f4a623; margin-right: 4px; }

.card-content {
    padding: 22px;
    display: flex;
    flex-direction: column;
    flex: 1;
}

.card-content h3 {
    color: var(--navy);
    font-family: 'Poppins', sans-serif;
    font-size: 20px;
    line-height: 1.45;
    margin-bottom: 12px;
}

.hotel-name {
    display: flex;
    align-items: flex-start;
    gap: 9px;
    color: #526579;
    font-size: 12px;
    line-height: 1.7;
    margin-bottom: 8px;
}

.hotel-name i {
    color: var(--primary);
    margin-top: 4px;
}

.location {
    display: flex;
    align-items: center;
    gap: 8px;
    color: var(--primary);
    font-size: 13px;
    font-weight: 700;
    margin-bottom: 14px;
}

.description {
    color: #64748b;
    font-size: 13px;
    line-height: 1.85;
    margin-bottom: 19px;
}

.features {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 9px;
    margin-bottom: 20px;
}

.features div {
    min-width: 0;
    padding: 10px 9px;
    border-radius: 8px;
    background: #f5f8fa;
    border: 1px solid #edf1f5;
    color: #43566a;
    font-size: 11px;
    line-height: 1.5;
}

.duration {
    display: flex;
    align-items: center;
    gap: 9px;
    color: #526579;
    font-size: 12px;
    font-weight: 600;
    padding: 13px 0;
    border-top: 1px solid #edf1f5;
    margin-top: auto;
}

.duration i { color: var(--primary); }

.price-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding-top: 16px;
    border-top: 1px solid #edf1f5;
}

.price-label {
    color: #7b8998;
    font-size: 11px;
    margin-bottom: 4px;
}

.price {
    color: var(--navy);
    font-size: 25px;
    font-weight: 800;
    letter-spacing: -.5px;
}

.price small {
    font-size: 11px;
    font-weight: 500;
    color: #718096;
    letter-spacing: 0;
}

.book-btn {
    flex-shrink: 0;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    background: var(--primary);
    color: white;
    padding: 13px 15px;
    border-radius: 9px;
    font-size: 12px;
    font-weight: 800;
    transition: background .2s, transform .2s;
}

.book-btn:hover {
    background: var(--primary-dark);
    transform: translateY(-2px);
}

.no-results {
    grid-column: 1 / -1;
    text-align: center;
    padding: 65px 20px;
    background: white;
    border: 1px solid var(--border);
    border-radius: 16px;
}

.no-results i {
    font-size: 42px;
    color: #94a3b8;
    margin-bottom: 18px;
}

.no-results h3 {
    color: var(--navy);
    font-size: 22px;
    margin-bottom: 9px;
}

.no-results p {
    color: var(--muted);
    font-size: 14px;
    margin-bottom: 22px;
}

.reset-btn {
    display: inline-block;
    padding: 11px 20px;
    border-radius: 9px;
    background: var(--primary);
    color: white;
    font-size: 13px;
    font-weight: 700;
}

.footer {
    background: #102a43;
    color: #d4e0eb;
    text-align: center;
    padding: 36px 20px;
}

.footer h3 {
    color: white;
    font-family: 'Poppins', sans-serif;
    font-size: 19px;
    margin-bottom: 10px;
}

.footer p {
    color: #bdcbd9;
    font-size: 12px;
    line-height: 1.9;
    margin-top: 5px;
}

.footer .copyright {
    margin-top: 18px;
    padding-top: 17px;
    border-top: 1px solid rgba(255,255,255,.12);
}

@media (max-width: 1100px) {
    .packages { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    .search-panel form { grid-template-columns: 1fr 220px auto; }
}

@media (max-width: 760px) {
    .hero { min-height: 370px; margin: 12px 12px 0; border-radius: 17px; }
    .hero-content { padding: 35px 18px 75px; }
    .hero p { font-size: 14px; }
    .hero-stats { gap: 13px 20px; }
    .search-panel { width: calc(100% - 28px); margin-top: -45px; padding: 19px; margin-bottom: 48px; }
    .search-panel form { grid-template-columns: 1fr; }
    .container { width: calc(100% - 28px); }
    .section-heading { align-items: flex-start; flex-direction: column; gap: 10px; }
    .packages { grid-template-columns: 1fr; gap: 20px; }
    .card-image { height: 235px; }
}

@media (prefers-reduced-motion: reduce) {
    *, *::before, *::after {
        animation-duration: .01ms !important;
        transition-duration: .01ms !important;
        scroll-behavior: auto !important;
    }
}
</style>
</head>

<body>

<%@ include file="backButton.jsp" %>

<section class="hero">
    <div class="hero-content">
        <div class="hero-tag">
            <i class="fa-solid fa-compass"></i>
            YOUR NEXT JOURNEY STARTS HERE
        </div>

        <h1>Discover India.<br>Travel Beautifully.</h1>

        <p>
            Explore handpicked destinations, discover memorable experiences
            and find the right travel package for your next holiday.
        </p>

        <div class="hero-stats">
            <span><i class="fa-solid fa-location-dot"></i> Incredible destinations</span>
            <span><i class="fa-solid fa-hotel"></i> Premium stays</span>
            <span><i class="fa-solid fa-route"></i> Memorable journeys</span>
        </div>
    </div>
</section>

<section class="search-panel">
    <div class="search-heading">
        <i class="fa-solid fa-magnifying-glass"></i>
        Find your perfect package
    </div>

    <form method="get" action="viewPackage.jsp">
        <div class="input-wrap">
            <i class="fa-solid fa-location-dot"></i>
            <input
                type="search"
                name="search"
                placeholder="Search package, hotel or city"
                value="<%=escapeHtml(safeSearch)%>"
                aria-label="Search package, hotel or city">
        </div>

        <select name="filter" aria-label="Sort packages by price">
            <option value="">Sort by price</option>
            <option value="low" <%= "low".equals(filter) ? "selected" : "" %>>
                Price: Low to High
            </option>
            <option value="high" <%= "high".equals(filter) ? "selected" : "" %>>
                Price: High to Low
            </option>
        </select>

        <button class="search-btn" type="submit">
            <i class="fa-solid fa-magnifying-glass"></i> Search
        </button>
    </form>
</section>

<main class="container">

<%
Pack[] packs = {
    new Pack("Delhi Royal Package", "Taj Palace Hotel Delhi", "Delhi",
        "Luxury stay at Taj Palace Delhi with city sightseeing, premium rooms, breakfast and airport pickup facility.",
        "10500", "package1.jpg", "6 Days / 5 Nights",
        new String[]{"🏨 5-Star Luxury Hotel","🚖 Airport Pickup","🍽 Complimentary Breakfast","📶 Free WiFi","🕌 India Gate Tour","🏛 Red Fort Visit","🛍 Chandni Chowk Shopping"}),

    new Pack("Mumbai Luxury Package", "Taj Hotel Mumbai", "Mumbai",
        "Experience Mumbai luxury stay with Marine Drive visit, premium dining and beautiful city tour.",
        "12600", "package2.jpg", "4 Days / 3 Nights",
        new String[]{"🏨 Sea View Hotel","🚖 Airport Pickup","🍽 Buffet Breakfast","📶 Free WiFi","🌊 Marine Drive","🚢 Gateway of India","🛍 Colaba Shopping"}),

    new Pack("Udaipur Palace Package", "The Oberoi Udaivilas Hotel Udaipur", "Udaipur",
        "Royal palace experience with lake view rooms, heritage sightseeing and luxury services.",
        "5000", "package3.jpg", "6 Days / 5 Nights",
        new String[]{"🏰 Palace Stay","🚖 Pickup Service","🍽 Royal Dinner","📶 Free WiFi","🚤 Lake Pichola Ride","📸 City Palace Tour","🌅 Sunset Point"}),

    new Pack("Jaipur Heritage Package", "Rambagh Palace Hotel Jaipur", "Jaipur",
        "Explore Rajasthan culture with palace stay, forts, local sightseeing and royal hospitality.",
        "12090", "package2.jpg", "5 Days / 4 Nights",
        new String[]{"🏰 Heritage Palace","🚖 Pickup Service","🍽 Breakfast Include","📶 Free WiFi","🏯 Amer Fort","🌬 Hawa Mahal","🛍 Bapu Bazaar"}),

    new Pack("Agra Taj View Package", "The Oberoi Amarvilas Hotel Agra", "Agra",
        "Enjoy Taj Mahal view luxury room, heritage places and unforgettable Agra experience.",
        "9000", "package3.jpg", "8 Days / 7 Nights",
        new String[]{"🏨 Taj View Room","🚖 Pickup Service","🍽 Breakfast Included","📶 Free WiFi","🕌 Taj Mahal","🏰 Agra Fort","🌇 Mehtab Bagh"}),

    new Pack("Bengaluru Business Package", "The Oberoi Hotel Bengaluru", "Bengaluru",
        "Premium business class stay with city tour and luxury hotel facilities.",
        "17000", "package1.jpg", "9 Days / 8 Nights",
        new String[]{"🏨 Business Lounge","🚖 Airport Pickup","🍽 Breakfast Buffet","📶 High Speed WiFi","🌳 Lalbagh Garden","🏛 Bangalore Palace","🛍 UB City Mall"}),

    new Pack("Kolkata Heritage Package", "The Oberoi Grand Hotel Kolkata", "Kolkata",
        "Discover Kolkata heritage locations with luxury stay and premium hospitality.",
        "8500", "package3.jpg", "3 Days / 2 Nights",
        new String[]{"🏨 Heritage Hotel","🚖 Pickup Service","🍽 Complimentary Breakfast","📶 Free WiFi","🏛 Victoria Memorial","🌉 Howrah Bridge","🛍 New Market"}),

    new Pack("Chennai Luxury Package", "ITC Grand Chola Hotel Chennai", "Chennai",
        "Luxury Chennai tour with beach visit, cultural places and premium hotel services.",
        "11000", "package1.jpg", "12 Days / 11 Nights",
        new String[]{"🏨 Premium Stay","🚖 Pickup Service","🍽 South Indian Breakfast","📶 Free WiFi","🏖 Marina Beach","🛕 Kapaleeshwar Temple","🛍 Phoenix Mall"}),

    new Pack("Hyderabad Palace Package", "Taj Falaknuma Palace Hotel Hyderabad", "Hyderabad",
        "Royal palace stay with Charminar visit, food tour and historical sightseeing.",
        "11800", "package2.jpg", "3 Days / 2 Nights",
        new String[]{"🏰 Palace Stay","🚖 Pickup Service","🍽 Hyderabadi Breakfast","📶 Free WiFi","🕌 Charminar","🏯 Golconda Fort","🍛 Famous Biryani"}),

    new Pack("Kochi Backwater Package", "Brunton Boatyard Hotel Kochi", "Kochi",
        "Beautiful Kerala experience with backwater cruise, luxury stay and local sightseeing.",
        "13000", "package1.jpg", "7 Days / 6 Nights",
        new String[]{"🏨 Waterfront Hotel","🚖 Pickup Service","🍽 Kerala Breakfast","📶 Free WiFi","🚤 Backwater Cruise","🌴 Fort Kochi","🐘 Cultural Show"})
};

if ("low".equals(filter)) {
    Arrays.sort(packs, (a, b) ->
        Integer.compare(Integer.parseInt(a.price), Integer.parseInt(b.price)));
} else if ("high".equals(filter)) {
    Arrays.sort(packs, (a, b) ->
        Integer.compare(Integer.parseInt(b.price), Integer.parseInt(a.price)));
}

List<Pack> filteredPacks = new ArrayList<Pack>();
String searchLower = safeSearch.toLowerCase(Locale.ROOT);

for (Pack p : packs) {
    if (searchLower.isEmpty()
        || p.name.toLowerCase(Locale.ROOT).contains(searchLower)
        || p.city.toLowerCase(Locale.ROOT).contains(searchLower)
        || p.hotel.toLowerCase(Locale.ROOT).contains(searchLower)) {
        filteredPacks.add(p);
    }
}
%>

<div class="section-heading">
    <div>
        <div class="eyebrow">Curated travel experiences</div>
        <h2>Explore Our Packages</h2>
        <p>Find a destination that matches your travel style.</p>
    </div>

    <div class="result-count">
        <i class="fa-solid fa-suitcase-rolling"></i>
        <%=filteredPacks.size()%> package(s) found
    </div>
</div>

<div class="packages">

<% if (filteredPacks.isEmpty()) { %>

    <div class="no-results">
        <i class="fa-solid fa-map-location-dot"></i>
        <h3>No packages found</h3>
        <p>Try another city, hotel name or package keyword.</p>
        <a class="reset-btn" href="viewPackage.jsp">
            <i class="fa-solid fa-rotate-left"></i> View All Packages
        </a>
    </div>

<% } else {
    for (Pack p : filteredPacks) {
        String bookingUrl = "bookPackage.jsp?package="
            + java.net.URLEncoder.encode(p.name, "UTF-8")
            + "&price=" + java.net.URLEncoder.encode(p.price, "UTF-8");
%>

    <article class="card">

        <div class="card-image">
            <img
                src="<%=request.getContextPath()%>/images/<%=p.image%>"
                alt="<%=escapeHtml(p.name)%>"
                loading="lazy">

            <div class="offer">
                <i class="fa-solid fa-tag"></i> 20% OFF
            </div>

            <div class="rating">
                <i class="fa-solid fa-star"></i> 4.8
            </div>
        </div>

        <div class="card-content">

            <h3><%=escapeHtml(p.name)%></h3>

            <div class="hotel-name">
                <i class="fa-solid fa-hotel"></i>
                <span><%=escapeHtml(p.hotel)%></span>
            </div>

            <div class="location">
                <i class="fa-solid fa-location-dot"></i>
                <%=escapeHtml(p.city)%>, India
            </div>

            <p class="description"><%=escapeHtml(p.description)%></p>

            <div class="features">
                <% for (String feature : p.features) { %>
                    <div><%=escapeHtml(feature)%></div>
                <% } %>
            </div>

            <div class="duration">
                <i class="fa-regular fa-calendar"></i>
                <%=escapeHtml(p.days)%>
            </div>

            <div class="price-row">
                <div>
                    <div class="price-label">Package price</div>
                    <div class="price">
                        ₹<%=escapeHtml(p.price)%>
                        <small>/ person</small>
                    </div>
                </div>

                <a class="book-btn" href="<%=bookingUrl%>">
                    BOOK NOW <i class="fa-solid fa-arrow-right"></i>
                </a>
            </div>

        </div>
    </article>

<%
    }
}
%>

</div>
</main>

<footer class="footer">
    <h3><i class="fa-solid fa-compass"></i> Travel Management System</h3>
    <p>Discover new places. Create unforgettable memories.</p>
    <p class="copyright">
        &copy; 2026 Travel Management System. All rights reserved.
    </p>
</footer>

</body>
</html>
