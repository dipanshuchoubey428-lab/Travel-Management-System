
<header class="header">

    <a href="<%=request.getContextPath()%>/dashboard.jsp" class="logo">
        <span class="logo-icon">
            <i class="fa-solid fa-plane-departure"></i>
        </span>

        <span class="logo-text">
            <strong>Bookings Management</strong>
            <small>EXPLORE THE WORLD</small>
        </span>
    </a>

    <div class="header-search">
        <i class="fa-solid fa-magnifying-glass"></i>
        <input
            type="search"
            class="search"
            placeholder="Search your travel options..."
            aria-label="Search your travel options">
        <span class="search-shortcut">Travel</span>
    </div>

    <div class="right-section">

        <span class="panel-label">
            <i class="fa-solid fa-gauge-high"></i>
            <span>Dashboard</span>
        </span>

        <span class="user-badge">
            <i class="fa-solid fa-circle-user"></i>
            <span><%= username %></span>
        </span>

        <span id="datetime" class="header-datetime"></span>

        <a href="<%=request.getContextPath()%>/logout.jsp"
           class="logout-btn">
            <i class="fa-solid fa-right-from-bracket"></i>
            <span>Logout</span>
        </a>

    </div>

</header>
