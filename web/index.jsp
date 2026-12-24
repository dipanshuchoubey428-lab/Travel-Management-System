
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bookings Management | Explore the World</title>

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html { scroll-behavior: smooth; }

        body {
            font-family: Arial, sans-serif;
            color: #17345c;
            background: #f5f9ff;
        }

        a { text-decoration: none; }

        /* NAVBAR */
        .navbar {
            min-height: 78px;
            padding: 14px 7%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            background: #fff;
            box-shadow: 0 3px 20px rgba(20, 60, 110, .08);
            position: relative;
            z-index: 5;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 12px;
            color: #10366e;
        }

        .logo-icon {
            width: 46px;
            height: 46px;
            display: grid;
            place-items: center;
            color: white;
            background: #087cff;
            border-radius: 14px;
            font-size: 23px;
            flex-shrink: 0;
        }

        .logo strong {
            display: block;
            font-size: 19px;
        }

        .logo small {
            display: block;
            margin-top: 5px;
            color: #087cff;
            letter-spacing: 2px;
            font-size: 10px;
        }

        .nav-links {
            display: flex;
            align-items: center;
            gap: 25px;
            flex-wrap: wrap;
        }

        .nav-links a {
            color: #304c70;
            font-size: 14px;
            font-weight: 600;
        }

        .nav-links a:hover { color: #087cff; }

        .nav-links .login-btn {
            padding: 11px 21px;
            border: 1px solid #087cff;
            border-radius: 25px;
            color: #087cff;
        }

        .nav-links .signup-btn {
            padding: 12px 22px;
            border-radius: 25px;
            background: #087cff;
            color: white;
        }

        .nav-links .signup-btn:hover {
            color: white;
            background: #0064d7;
        }

        /* HERO BANNER */
        .hero {
            min-height: 570px;
            padding: 70px 7%;
            display: flex;
            align-items: center;
            position: relative;
            overflow: hidden;
            background:
                linear-gradient(90deg,
                    rgba(3, 25, 57, .94) 0%,
                    rgba(3, 40, 78, .78) 48%,
                    rgba(3, 40, 78, .12) 100%),
                url("https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=2000&q=85")
                center/cover no-repeat;
        }

        .hero-content {
            max-width: 660px;
            color: white;
            position: relative;
            z-index: 1;
        }

        .eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            padding: 10px 16px;
            margin-bottom: 24px;
            border: 1px solid rgba(255,255,255,.25);
            border-radius: 30px;
            background: rgba(255,255,255,.12);
            color: #d8ebff;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1px;
        }

        .hero h1 {
            font-size: clamp(38px, 5vw, 66px);
            line-height: 1.12;
            margin-bottom: 22px;
        }

        .hero h1 span { color: #48a4ff; }

        .hero p {
            max-width: 550px;
            color: #e4efff;
            font-size: 17px;
            line-height: 1.8;
            margin-bottom: 30px;
        }

        .hero-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 14px;
        }

        .primary-btn,
        .secondary-btn {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            gap: 11px;
            padding: 15px 24px;
            border-radius: 30px;
            font-size: 14px;
            font-weight: 700;
            transition: .25s;
        }

        .primary-btn {
            background: #087cff;
            color: white;
        }

        .primary-btn:hover {
            background: #0064d7;
            transform: translateY(-2px);
        }

        .secondary-btn {
            color: white;
            border: 1px solid rgba(255,255,255,.65);
            background: rgba(255,255,255,.08);
        }

        .secondary-btn:hover {
            background: rgba(255,255,255,.2);
        }

        /* SHARED SECTION STYLES */
        .features { padding: 65px 7%; }

        .section-heading {
            text-align: center;
            margin-bottom: 35px;
        }

        .section-heading > span {
            color: #087cff;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
        }

        .section-heading h2 {
            margin: 12px 0;
            color: #10366e;
            font-size: clamp(27px, 3vw, 36px);
        }

        .section-heading p {
            color: #6b7f99;
            font-size: 15px;
            line-height: 1.7;
        }

        /* SERVICE CARDS */
        .feature-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 23px;
        }

        .feature-card {
            padding: 30px 25px;
            background: white;
            border: 1px solid #e2ecf9;
            border-radius: 18px;
            box-shadow: 0 8px 25px rgba(24, 77, 135, .06);
            transition: transform .25s, box-shadow .25s;
        }

        .feature-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 14px 32px rgba(24, 77, 135, .12);
        }

        .feature-icon {
            width: 58px;
            height: 58px;
            display: grid;
            place-items: center;
            margin-bottom: 20px;
            border-radius: 16px;
            background: #e5f1ff;
            color: #087cff;
            font-size: 25px;
        }

        .feature-card:nth-child(2) .feature-icon {
            background: #ddf8ef;
            color: #079b7f;
        }

        .feature-card:nth-child(3) .feature-icon {
            background: #eee7ff;
            color: #7748e8;
        }

        .feature-card h3 {
            margin-bottom: 12px;
            color: #10366e;
            font-size: 19px;
        }

        .feature-card p {
            color: #687e99;
            font-size: 14px;
            line-height: 1.8;
        }

        /* POPULAR DESTINATIONS */
        .destinations {
            padding: 65px 7%;
            background: #eaf3ff;
        }

        .destination-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 22px;
        }

        .destination-card {
            overflow: hidden;
            border-radius: 16px;
            background: white;
            border: 1px solid #e2ecf9;
            box-shadow: 0 8px 25px rgba(24, 77, 135, .07);
            transition: transform .25s, box-shadow .25s;
        }

        .destination-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 14px 32px rgba(24, 77, 135, .14);
        }

        .destination-card img {
            display: block;
            width: 100%;
            height: 190px;
            object-fit: cover;
        }

        .destination-info { padding: 18px; }

        .destination-info h3 {
            margin-bottom: 9px;
            color: #10366e;
            font-size: 19px;
        }

        .destination-info p {
            color: #687e99;
            font-size: 12px;
            line-height: 1.6;
        }

        .destination-info i {
            color: #087cff;
            margin-right: 5px;
        }

        .destination-description {
            margin-top: 10px;
            min-height: 38px;
        }

        .destination-actions { margin-top: 16px; }

        .destination-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 10px 16px;
            border-radius: 24px;
            background: #087cff;
            color: white;
            font-size: 13px;
            font-weight: 700;
            transition: .25s;
        }

        .destination-btn:hover {
            background: #0064d7;
            transform: translateY(-2px);
        }

        .destination-footer {
            display: flex;
            justify-content: center;
            flex-wrap: wrap;
            gap: 14px;
            margin-top: 32px;
        }

        .destination-btn.secondary {
            background: white;
            color: #087cff;
            border: 1px solid #087cff;
        }

        .destination-btn.secondary:hover { background: #e5f1ff; }

        .destination-message {
            grid-column: 1 / -1;
            text-align: center;
            padding: 24px;
            color: #687e99;
            background: white;
            border-radius: 14px;
        }

        /* CALL TO ACTION */
        .cta {
            margin: 60px 7%;
            padding: 38px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 25px;
            border-radius: 20px;
            color: white;
            background: linear-gradient(120deg, #07356e, #087cff);
        }

        .cta h2 {
            margin-bottom: 10px;
            font-size: 27px;
        }

        .cta p {
            color: #dceaff;
            line-height: 1.7;
            font-size: 14px;
        }

        .cta .primary-btn {
            flex-shrink: 0;
            color: #0756a8;
            background: white;
        }

        .cta .primary-btn:hover { background: #eaf3ff; }

        /* FOOTER */
        footer {
            padding: 25px 7%;
            display: flex;
            justify-content: space-between;
            gap: 15px;
            flex-wrap: wrap;
            background: #09264a;
            color: #c6d9f1;
            font-size: 13px;
        }

        /* RESPONSIVE DESIGN */
        @media (max-width: 1000px) {
            .navbar {
                padding-left: 5%;
                padding-right: 5%;
            }

            .nav-links { gap: 15px; }

            .destination-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 800px) {
            .navbar { height: auto; flex-wrap: wrap; }

            .nav-links {
                width: 100%;
                padding: 5px 0;
            }

            .hero {
                min-height: 500px;
                padding: 55px 6%;
            }

            .feature-grid { grid-template-columns: 1fr; }

            .cta {
                margin-left: 5%;
                margin-right: 5%;
                padding: 28px;
                align-items: flex-start;
                flex-direction: column;
            }
        }

        @media (max-width: 480px) {
            .logo strong { font-size: 17px; }

            .nav-links { gap: 12px; }

            .nav-links a { font-size: 12px; }

            .hero h1 { font-size: 38px; }

            .hero p { font-size: 15px; }

            .features,
            .destinations { padding: 45px 5%; }

            .destination-grid { grid-template-columns: 1fr; }

            .destination-card img { height: 210px; }

            .cta h2 { font-size: 23px; }

            footer { flex-direction: column; }
        }
    </style>
</head>

<body>

<!-- NAVBAR -->
<header class="navbar">
    <a href="<%=request.getContextPath()%>/index.jsp" class="logo">
        <span class="logo-icon">
            <i class="fa-solid fa-plane-departure"></i>
        </span>
        <span>
            <strong>Travel Management</strong>
            <small>EXPLORE THE WORLD</small>
        </span>
    </a>

    <nav class="nav-links">
        <a href="#home">Home</a>
        <a href="#services">Services</a>
        <a href="#destinations">Destinations</a>
        <a href="#about">About</a>
        <a class="login-btn"
           href="<%=request.getContextPath()%>/login.html">Login</a>
        <a class="signup-btn"
           href="<%=request.getContextPath()%>/signup.jsp">Sign Up</a>
    </nav>
</header>

<main>

    <!-- HERO SECTION -->
    <section class="hero" id="home">
        <div class="hero-content">

            <div class="eyebrow">
                <i class="fa-solid fa-earth-americas"></i>
                YOUR JOURNEY STARTS HERE
            </div>

            <h1>
                Explore the World.<br>
                <span>Live the Journey.</span>
            </h1>

            <p>
                Discover amazing destinations, find comfortable hotels
                and explore holiday packages — all in one place.
                Your next memorable adventure begins with us.
            </p>

            <div class="hero-buttons">
                <a class="primary-btn"
                   href="<%=request.getContextPath()%>/signup.jsp">
                    Get Started
                    <i class="fa-solid fa-arrow-right"></i>
                </a>

                <a class="secondary-btn" href="#services">
                    <i class="fa-solid fa-compass"></i>
                    Explore Services
                </a>
            </div>
        </div>
    </section>

    <!-- SERVICES SECTION -->
    <section class="features" id="services">

        <div class="section-heading">
            <span>DISCOVER MORE</span>
            <h2>Everything for Your Journey</h2>
            <p>
                Plan your next trip with convenient travel services
                designed to make your journey easier.
            </p>
        </div>

        <div class="feature-grid">

            <article class="feature-card">
                <div class="feature-icon">
                    <i class="fa-solid fa-hotel"></i>
                </div>
                <h3>Discover Hotels</h3>
                <p>
                    Explore available hotels and find a comfortable
                    stay that matches your travel needs.
                </p>
            </article>

            <article class="feature-card">
                <div class="feature-icon">
                    <i class="fa-solid fa-suitcase-rolling"></i>
                </div>
                <h3>Holiday Packages</h3>
                <p>
                    Discover exciting travel packages and choose
                    destinations for your next holiday.
                </p>
            </article>

            <article class="feature-card" id="about">
                <div class="feature-icon">
                    <i class="fa-solid fa-map-location-dot"></i>
                </div>
                <h3>Plan Your Journey</h3>
                <p>
                    Keep your travel plans organized and manage
                    your bookings through your account.
                </p>
            </article>

        </div>
    </section>

    <!-- POPULAR DESTINATIONS: DATABASE CONNECTED -->
    <section class="destinations" id="destinations">

        <div class="section-heading">
            <span>POPULAR PLACES</span>
            <h2>Explore Popular Destinations</h2>
            <p>
                Discover beautiful places for your next memorable journey.
            </p>
        </div>

        <div class="destination-grid">

            <%
                boolean placesFound = false;

                String dbUrl =
                    "jdbc:mysql://localhost:3306/travelmanagementsystem";

                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");

                    try (
                        Connection con = DriverManager.getConnection(
                            dbUrl, "root", "Mysql@1234"
                        );

                        PreparedStatement ps = con.prepareStatement(
                            "SELECT id, city, place_name, image, famous_for, location " +
                            "FROM places ORDER BY city, id"
                        );

                        ResultSet rs = ps.executeQuery()
                    ) {
                        while (rs.next()) {
                            placesFound = true;

                            int placeId = rs.getInt("id");
                            String city = rs.getString("city");
                            String placeName = rs.getString("place_name");
                            String image = rs.getString("image");
                            String famousFor = rs.getString("famous_for");
                            String location = rs.getString("location");

                            if (city == null) city = "";
                            if (placeName == null) placeName = "Tourist Place";
                            if (image == null) image = "";
                            if (famousFor == null) famousFor = "";
                            if (location == null) location = "";

                            String contextPath = request.getContextPath();
            %>

            <article class="destination-card">

                <img
                    src="<%= contextPath %>/images/<%= URLEncoder.encode(image, "UTF-8") %>"
                    alt="<%= placeName %>"
                    loading="lazy"
                    onerror="this.style.display='none';">

                <div class="destination-info">

                    <h3><%= placeName %></h3>

                    <p>
                        <i class="fa-solid fa-location-dot"></i>
                        <%= location %>
                    </p>

                    <p class="destination-description">
                        <%= famousFor %>
                    </p>

                    <div class="destination-actions">
                        <a class="destination-btn"
                           href="<%= contextPath %>/placeDetails.jsp?id=<%= placeId %>">
                            View Details
                            <i class="fa-solid fa-arrow-right"></i>
                        </a>
                    </div>

                </div>
            </article>

            <%
                        }
                    }

                } catch (Exception e) {
                    application.log(
                        "Unable to load tourist destinations.",
                        e
                    );
            %>

            <div class="destination-message">
                <p>
                    Destinations are temporarily unavailable.
                    Please check the database connection.
                </p>
            </div>

            <%
                }

                if (!placesFound) {
            %>

            <div class="destination-message">
                <p>No destinations are available right now.</p>
            </div>

            <%
                }
            %>

        </div>

        <div class="destination-footer">

            <a class="destination-btn"
               href="<%=request.getContextPath()%>/touristGuide.jsp">
                <i class="fa-solid fa-compass"></i>
                Explore All Places
            </a>

            <a class="destination-btn secondary"
               href="<%=request.getContextPath()%>/viewPackage.jsp">
                <i class="fa-solid fa-suitcase-rolling"></i>
                View Packages
            </a>

        </div>
    </section>

    <!-- CALL TO ACTION -->
    <section class="cta">
        <div>
            <h2>Ready for Your Next Adventure?</h2>
            <p>
                Create your account and start exploring your travel options.
            </p>
        </div>

        <a class="primary-btn"
           href="<%=request.getContextPath()%>/signup.jsp">
            Create Account
            <i class="fa-solid fa-arrow-right"></i>
        </a>
    </section>

</main>

<!-- FOOTER -->
<footer>
    <span>
        <i class="fa-solid fa-plane-departure"></i>
        Bookings Management — Explore the World
    </span>

    <span>&copy; 2026 Bookings Management System</span>
</footer>

</body>
</html>
