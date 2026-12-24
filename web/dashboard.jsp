
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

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

    <title>Bookings Management System | Dashboard</title>

    <link rel="stylesheet"
          href="<%=request.getContextPath()%>/css/dashboardLayout.css">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        /* Dashboard layout */
        .container {
            display: flex;
            flex: 1 1 auto;
            width: 100%;
            height: calc(100vh - 164px);
            min-height: 0;
            overflow: hidden;
        }

        .dashboard-main {
            flex: 1;
            min-width: 0;
            overflow-y: auto;
            padding: 16px 24px;
            box-sizing: border-box;
            background: linear-gradient(135deg, #f8fbff, #edf6ff);
        }

        /* Welcome banner */
        .welcome-banner {
            position: relative;
            display: flex;
            align-items: center;
            min-height: 300px;
            padding: 30px 36px;
            margin-bottom: 19px;
            overflow: hidden;
            border-radius: 15px;
            color: white;
            background:
                linear-gradient(90deg,
                    rgba(3, 29, 66, .95) 0%,
                    rgba(3, 55, 104, .78) 42%,
                    rgba(3, 55, 104, .03) 100%),
                url("https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=1800&q=85")
                center 52% / cover no-repeat;
            box-sizing: border-box;
        }

        .banner-content {
            position: relative;
            z-index: 1;
            max-width: 510px;
        }

        .banner-label {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            padding: 10px 17px;
            margin-bottom: 15px;
            border: 1px solid rgba(255,255,255,.18);
            border-radius: 30px;
            background: rgba(16, 110, 213, .78);
            font-size: 13px;
            font-weight: 600;
        }

        .banner-content h1 {
            margin: 0 0 8px;
            color: #fff;
            font-size: clamp(30px, 3vw, 48px);
            font-weight: 800;
            line-height: 1.15;
        }

        .banner-content h1 span {
            color: #168bff;
        }

        .banner-content h2 {
            margin: 0 0 11px;
            color: white;
            font-size: 23px;
        }

        .banner-content p {
            margin: 0 0 16px;
            color: #f1f7ff;
            font-size: 14px;
            line-height: 1.7;
        }

        .banner-button {
            display: inline-flex;
            align-items: center;
            gap: 13px;
            padding: 13px 23px;
            border-radius: 28px;
            background: #087cff;
            color: white;
            font-size: 14px;
            font-weight: 700;
            text-decoration: none;
            transition: background .2s, transform .2s;
        }

        .banner-button:hover {
            background: #0064d7;
            transform: translateY(-2px);
        }

        /* Section heading */
        .section-heading {
            margin: 0 0 13px;
        }

        .section-eyebrow {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 5px;
            color: #087cff;
            font-size: 12px;
            font-weight: 800;
            text-transform: uppercase;
        }

        .section-eyebrow span {
            width: 30px;
            height: 4px;
            border-radius: 4px;
            background: #087cff;
        }

        .section-heading h2 {
            margin: 0 0 4px;
            color: #10366e;
            font-size: 27px;
            font-weight: 800;
        }

        .section-heading p {
            margin: 0;
            color: #53739e;
            font-size: 14px;
        }

        /* Two service cards */
        .service-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 20px;
        }

        .service-card {
            position: relative;
            display: flex;
            flex-direction: column;
            min-width: 0;
            overflow: hidden;
            border: 1px solid #e1edfb;
            border-bottom: 4px solid #0786ff;
            border-radius: 12px;
            background: white;
            box-shadow: 0 5px 18px rgba(24, 77, 135, .08);
            transition: transform .2s, box-shadow .2s;
        }

        .service-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(24, 77, 135, .14);
        }

        .service-card.package-card {
            border-bottom-color: #08ae91;
        }

        .service-image {
            display: block;
            width: calc(100% - 30px);
            height: 118px;
            margin: 13px 15px 0;
            border-radius: 9px;
            object-fit: cover;
        }

        .service-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 59px;
            height: 59px;
            margin: -29px 0 0 27px;
            position: relative;
            z-index: 1;
            border: 4px solid white;
            border-radius: 50%;
            background: #0786ff;
            color: white;
            font-size: 22px;
            box-sizing: border-box;
        }

        .package-card .service-icon {
            background: #08ae91;
        }

        .service-card-content {
            padding: 8px 28px 15px;
            flex: 1;
        }

        .service-card h3 {
            margin: 0 0 7px;
            color: #10366e;
            font-size: 19px;
            font-weight: 800;
        }

        .service-card p {
            margin: 0;
            color: #426a9e;
            font-size: 13px;
            line-height: 1.6;
        }

        .service-action {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            margin-top: 11px;
            color: #087cff;
            font-size: 13px;
            font-weight: 800;
            text-decoration: none;
        }

        .service-action:hover {
            text-decoration: underline;
        }

        .package-card .service-action {
            color: #079b7f;
        }

        /* Travel tip scenic banner */
        .travel-tip {
            position: relative;
            display: flex;
            align-items: center;
            gap: 20px;
            min-height: 115px;
            padding: 18px 24px;
            margin-bottom: 15px;
            overflow: hidden;
            border: 1px solid #d3eaff;
            border-radius: 13px;
            background:
                linear-gradient(90deg,
                    rgba(220, 241, 255, .98) 0%,
                    rgba(220, 241, 255, .96) 48%,
                    rgba(220, 241, 255, .15) 100%),
                url("https://images.unsplash.com/photo-1516483638261-f4dbaf036963?auto=format&fit=crop&w=1400&q=80")
                center 55% / cover no-repeat;
            box-sizing: border-box;
        }

        .travel-tip-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            width: 76px;
            height: 76px;
            border: 4px solid #fff;
            outline: 2px solid #81c4ff;
            border-radius: 50%;
            background: #087cff;
            color: white;
            font-size: 32px;
        }

        .travel-tip-content {
            position: relative;
            z-index: 1;
            max-width: 520px;
        }

        .travel-tip-label {
            margin-bottom: 3px;
            color: #087cff;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
        }

        .travel-tip h3 {
            margin: 0 0 5px;
            color: #10366e;
            font-size: 17px;
        }

        .travel-tip p {
            margin: 0;
            color: #315b8d;
            font-size: 12px;
            line-height: 1.65;
        }

        /* Header compatibility */
        .header-datetime {
            white-space: nowrap;
        }

        /* Responsive */
        @media (max-width: 1000px) {
            .dashboard-main {
                padding: 15px;
            }

            .welcome-banner {
                min-height: 260px;
                padding: 25px;
            }

            .service-card-content {
                padding-left: 20px;
                padding-right: 20px;
            }
        }

        @media (max-width: 700px) {
            .container {
                height: auto;
                min-height: 0;
                overflow: visible;
                flex-direction: column;
            }

            .dashboard-main {
                overflow: visible;
                padding: 14px;
            }

            .welcome-banner {
                min-height: 250px;
                padding: 20px;
                background-position: center;
            }

            .banner-content h1 {
                font-size: 31px;
            }

            .banner-content h2 {
                font-size: 20px;
            }

            .service-grid {
                grid-template-columns: 1fr;
            }

            .travel-tip {
                align-items: flex-start;
                padding: 16px;
            }

            .travel-tip-icon {
                width: 54px;
                height: 54px;
                font-size: 23px;
            }
        }

        @media (max-width: 430px) {
            .welcome-banner {
                min-height: 270px;
                padding: 17px;
            }

            .banner-content h1 {
                font-size: 27px;
            }

            .banner-content p {
                font-size: 13px;
            }

            .section-heading h2 {
                font-size: 23px;
            }

            .service-image {
                height: 135px;
            }

            .travel-tip {
                gap: 13px;
            }
        }
    </style>
</head>

<body>

    <%@ include file="layout/header.jsp" %>

    <div class="container">

        <%@ include file="layout/sidebar.jsp" %>

        <main class="right dashboard-main">

            <!-- Main travel banner -->
            <section class="welcome-banner">
                <div class="banner-content">

                    <div class="banner-label">
                        <i class="fa-solid fa-plane"></i>
                        Your Travel Dashboard
                    </div>

                    <h1>
                        Welcome,  👋
<!--                        Welcome, <span><%= username %>!</span> 👋-->
                    </h1>

                    <h2>Explore. Stay. Discover.</h2>

                    <p>
                        Discover comfortable hotels, explore exciting holiday
                        packages and plan your next memorable journey with us.
                    </p>

                    <a class="banner-button"
                       href="<%=request.getContextPath()%>/viewHotel.jsp">
                        <i class="fa-solid fa-bed"></i>
                        Explore Hotels
                        <i class="fa-solid fa-arrow-right"></i>
                    </a>

                </div>
            </section>

            <!-- Services -->
            <section>

                <div class="section-heading">
                    <div class="section-eyebrow">
                        <span></span>
                        OUR SERVICES
                    </div>

                    <h2>Explore Our Services</h2>

                    <p>Everything you need for your next trip, in one place.</p>
                </div>

                <div class="service-grid">

                    <!-- Discover Hotels -->
                    <article class="service-card">

                        <img
                            class="service-image"
                            src="https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=900&q=85"
                            alt="Comfortable luxury hotel room"
                            loading="lazy">

                        <div class="service-icon">
                            <i class="fa-solid fa-bed"></i>
                        </div>

                        <div class="service-card-content">
                            <h3>Discover Hotels</h3>

                            <p>
                                Explore hotels across popular Indian cities
                                and find accommodation that suits your
                                travel needs.
                            </p>

                            <a class="service-action"
                               href="<%=request.getContextPath()%>/viewHotel.jsp">
                                Explore Hotels
                                <i class="fa-solid fa-arrow-right"></i>
                            </a>
                        </div>

                    </article>

                    <!-- Holiday Packages -->
                    <article class="service-card package-card">

                        <img
                            class="service-image"
                            src="https://images.unsplash.com/photo-1514282401047-d79a71a590e8?auto=format&fit=crop&w=900&q=85"
                            alt="Tropical holiday resort"
                            loading="lazy">

                        <div class="service-icon">
                            <i class="fa-solid fa-suitcase-rolling"></i>
                        </div>

                        <div class="service-card-content">
                            <h3>Holiday Packages</h3>

                            <p>
                                Browse available travel packages and discover
                                destinations for your next holiday.
                            </p>

                            <a class="service-action"
                               href="<%=request.getContextPath()%>/viewPackage.jsp">
                                View Packages
                                <i class="fa-solid fa-arrow-right"></i>
                            </a>
                        </div>

                    </article>

                </div>
            </section>

            <!-- Scenic travel tip -->
            <section class="travel-tip">

                <div class="travel-tip-icon">
                    <i class="fa-regular fa-compass"></i>
                </div>

                <div class="travel-tip-content">

                    <div class="travel-tip-label">TRAVEL TIP</div>

                    <h3>Your next adventure starts here</h3>

                    <p>
                        Choose your destination, compare available stays
                        and packages, and prepare for a comfortable journey.
                        Check booking details before confirming your
                        reservation.
                    </p>

                </div>

            </section>

        </main>
    </div>

    <%@ include file="layout/footer.jsp" %>

    <script>
        // Update the existing header clock without creating duplicate IDs.
        function updateHeaderDateTime() {
            const clock = document.querySelector(".header-datetime");

            if (clock) {
                const now = new Date();

                clock.textContent = now.toLocaleDateString("en-IN", {
                    day: "2-digit",
                    month: "short",
                    year: "numeric"
                }) + "  " + now.toLocaleTimeString("en-IN", {
                    hour: "2-digit",
                    minute: "2-digit"
                });
            }
        }

        updateHeaderDateTime();
        setInterval(updateHeaderDateTime, 30000);
    </script>

</body>
</html>
