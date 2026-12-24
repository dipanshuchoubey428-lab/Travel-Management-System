
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Email OTP Verification | Travel Management</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    background: linear-gradient(135deg, #071b36, #075985, #0ea5a4);
    padding: 20px;
}

.container {
    width: 100%;
    max-width: 430px;
    background: #ffffff;
    border-radius: 22px;
    padding: 40px 35px;
    text-align: center;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.25);
    animation: fadeIn 0.7s ease;
}

@keyframes fadeIn {
    from {
        opacity: 0;
        transform: translateY(25px);
    }
    to {
        opacity: 1;
        transform: translateY(0);
    }
}

.logo {
    width: 75px;
    height: 75px;
    margin: 0 auto 22px;
    border-radius: 50%;
    background: linear-gradient(135deg, #0284c7, #06b6d4);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 35px;
    color: white;
    box-shadow: 0 8px 20px rgba(2, 132, 199, 0.3);
}

h2 {
    color: #102a43;
    font-size: 27px;
    margin-bottom: 12px;
    font-weight: 700;
}

.subtitle {
    color: #64748b;
    font-size: 14px;
    line-height: 1.7;
    margin-bottom: 28px;
}

.otp-label {
    display: block;
    text-align: left;
    color: #334155;
    font-size: 14px;
    font-weight: 600;
    margin-bottom: 10px;
}

input {
    width: 100%;
    padding: 16px;
    border: 2px solid #dbeafe;
    border-radius: 12px;
    outline: none;
    font-size: 25px;
    font-weight: 700;
    letter-spacing: 12px;
    text-align: center;
    color: #075985;
    transition: 0.3s;
}

input:focus {
    border-color: #0284c7;
    box-shadow: 0 0 0 4px rgba(2, 132, 199, 0.12);
}

input::placeholder {
    color: #cbd5e1;
    letter-spacing: 8px;
}

.hint {
    color: #94a3b8;
    font-size: 12px;
    margin-top: 10px;
    margin-bottom: 25px;
}

button {
    width: 100%;
    padding: 15px;
    border: none;
    border-radius: 12px;
    background: linear-gradient(135deg, #0284c7, #06b6d4);
    color: white;
    font-size: 16px;
    font-weight: 700;
    cursor: pointer;
    transition: 0.3s;
    box-shadow: 0 7px 18px rgba(2, 132, 199, 0.25);
}

button:hover {
    transform: translateY(-3px);
    box-shadow: 0 10px 22px rgba(2, 132, 199, 0.35);
}

.footer {
    margin-top: 28px;
    padding-top: 18px;
    border-top: 1px solid #e2e8f0;
    color: #94a3b8;
    font-size: 12px;
}

.footer span {
    color: #0284c7;
    font-weight: 600;
}

@media (max-width: 480px) {
    .container {
        padding: 32px 22px;
    }

    h2 {
        font-size: 23px;
    }
}
</style>
</head>

<body>

<div class="container">

    <div class="logo">
        ✈
    </div>

    <h2>Verify Your Email</h2>

    <p class="subtitle">
        Almost there! We've sent a 6-digit verification code
        to your registered email address.
        Please enter the code below to confirm your booking.
    </p>

    <form action="VerifyOtpServlet" method="post">

        <label class="otp-label">Enter Your 6-Digit OTP</label>

        <input type="text"
               name="userOtp"
               placeholder="000000"
               inputmode="numeric"
               maxlength="6"
               pattern="[0-9]{6}"
               autocomplete="one-time-code"
               required>

        <p class="hint">
            Your verification code is valid for 5 minutes.
        </p>

        <button type="submit">
            Verify & Confirm Booking →
        </button>

    </form>

    <div class="footer">
        <span>✈ Travel Management System</span>
        <p style="margin-top: 7px;">
            Secure Booking • Safe Travel • Happy Journey
        </p>
    </div>

</div>

</body>
</html>
