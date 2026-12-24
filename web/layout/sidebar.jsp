
<aside class="left">

    <div class="sidebar-heading">
        <span class="sidebar-label">MAIN MENU</span>
    </div>

    <a href="<%=request.getContextPath()%>/dashboard.jsp" class="menu">
        <i class="fa-solid fa-house"></i>
        <span>Dashboard</span>
    </a>

    <a href="<%=request.getContextPath()%>/addCustomer.jsp" class="menu">
        <i class="fa-solid fa-user-plus"></i>
        <span>Add Member</span>
    </a>

    <a href="<%=request.getContextPath()%>/viewHotel.jsp" class="menu">
        <i class="fa-solid fa-hotel"></i>
        <span>Explore Hotels</span>
    </a>

    <a href="<%=request.getContextPath()%>/viewPackage.jsp" class="menu">
        <i class="fa-solid fa-map-location-dot"></i>
        <span>Trending Destinations</span>
    </a>
<!--
    <a href="<%=request.getContextPath()%>/bookPackage.jsp" class="menu">
        <i class="fa-solid fa-suitcase-rolling"></i>
        <span>Book a Package</span>
    </a>-->

    <div class="sidebar-heading">
        <span class="sidebar-label">SMART TRAVEL SERVICES</span>
    </div>

    <a href="<%=request.getContextPath()%>/aiTravelAssistant.jsp" class="menu">
        <i class="fa-solid fa-robot"></i>
        <span>AI Travel Assistant</span>
    </a>

    <a href="<%=request.getContextPath()%>/touristGuide.jsp" class="menu">
        <i class="fa-solid fa-compass"></i>
        <span>Smart Tourist Guide</span>
    </a>

    <a href="<%=request.getContextPath()%>/foreignSupport.jsp" class="menu">
        <i class="fa-solid fa-language"></i>
        <span>Foreign Tourist Support</span>
    </a>

    <a href="<%=request.getContextPath()%>/currencyConverter.jsp" class="menu">
        <i class="fa-solid fa-money-bill-transfer"></i>
        <span>Currency Converter</span>
    </a>

    <div class="sidebar-heading">
        <span class="sidebar-label">MY ACCOUNT</span>
    </div>

    <a href="<%=request.getContextPath()%>/viewBookedPackage.jsp" class="menu">
        <i class="fa-solid fa-calendar-check"></i>
        <span>My Bookings</span>
    </a>

    <a href="<%=request.getContextPath()%>/bookingHistory.jsp" class="menu">
        <i class="fa-solid fa-clock-rotate-left"></i>
        <span>Booking History</span>
    </a>

    <a href="<%=request.getContextPath()%>/payments.jsp" class="menu">
        <i class="fa-solid fa-credit-card"></i>
        <span>Payments</span>
    </a>

    <div class="sidebar-bottom">
        <div class="support-icon">
            <i class="fa-solid fa-headset"></i>
        </div>

        <div class="support-content">
            <strong>Need Help?</strong>
            <p>We're here for your next journey.</p>
            <a href="mailto:support@example.com">Contact Support
                <i class="fa-solid fa-arrow-right"></i>
            </a>
        </div>
    </div>

</aside>
