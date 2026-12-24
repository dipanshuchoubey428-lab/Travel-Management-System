
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.razorpay.RazorpayClient;
import com.razorpay.Order;
import org.json.JSONObject;

@WebServlet("/CreateRazorpayOrderServlet")
public class CreateRazorpayOrderServlet extends HttpServlet {

    private BigDecimal parsePrice(String priceText) throws Exception {

        if (priceText == null || priceText.trim().isEmpty()) {
            throw new Exception("Booking price is missing.");
        }

        String numericPrice = priceText.replaceAll("[^0-9.]", "");

        if (numericPrice.isEmpty()) {
            throw new Exception("Invalid booking price.");
        }

        return new BigDecimal(numericPrice)
                .setScale(2, RoundingMode.HALF_UP);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.html");
            return;
        }

        String username = (String) session.getAttribute("username");
        String bookingType = request.getParameter("bookingType");
        String bookingIdText = request.getParameter("bookingId");

        String tableName;
        String idColumn;

        if ("PACKAGE".equals(bookingType)) {
            tableName = "bookpackage";
            idColumn = "booking_id";

        } else if ("HOTEL".equals(bookingType)) {
            tableName = "bookhotel";
            idColumn = "booking_id";

        } else if ("CUSTOM_PACKAGE".equals(bookingType)) {
            tableName = "bookcustompackage";
            idColumn = "id";

        } else {
            response.getWriter().println("Invalid booking type.");
            return;
        }

        int bookingId;

        try {
            bookingId = Integer.parseInt(bookingIdText);

            if (bookingId <= 0) {
                throw new NumberFormatException();
            }

        } catch (Exception e) {
            response.getWriter().println("Invalid booking ID.");
            return;
        }

        try {

            String keyId = RazorpayConfig.getKeyId();

            if (keyId == null || keyId.trim().isEmpty()) {
                throw new Exception("Razorpay Key ID not found.");
            }

            session.setAttribute("razorpayKeyId", keyId);

            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/travelmanagementsystem",
                    "root",
                    "Mysql@1234")) {

                // Check booking ownership and get its price
                String bookingSql =
                    "SELECT price, status FROM " + tableName
                    + " WHERE " + idColumn + " = ? AND username = ?";

                BigDecimal amount;

                try (PreparedStatement ps = con.prepareStatement(bookingSql)) {

                    ps.setInt(1, bookingId);
                    ps.setString(2, username);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            response.getWriter().println(
                                "Booking not found or access denied."
                            );
                            return;
                        }

                        String bookingStatus = rs.getString("status");

                        if ("Rejected".equalsIgnoreCase(bookingStatus)) {
                            response.getWriter().println(
                                "Payment is not allowed for a rejected booking."
                            );
                            return;
                        }

                        amount = parsePrice(rs.getString("price"));
                    }
                }

                if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                    throw new Exception("Invalid booking amount.");
                }

                // Do not create another order if already paid
                String paidSql =
                    "SELECT id FROM payment "
                    + "WHERE username = ? AND booking_type = ? "
                    + "AND booking_id = ? AND payment_status = 'PAID' "
                    + "LIMIT 1";

                try (PreparedStatement ps = con.prepareStatement(paidSql)) {

                    ps.setString(1, username);
                    ps.setString(2, bookingType);
                    ps.setInt(3, bookingId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {
                            response.sendRedirect("viewBookedPackage.jsp");
                            return;
                        }
                    }
                }

                // Convert rupees into paise
                long amountPaise = amount
                    .multiply(new BigDecimal("100"))
                    .setScale(0, RoundingMode.HALF_UP)
                    .longValueExact();

                // Create Razorpay order
                RazorpayClient client = RazorpayConfig.getClient();

                JSONObject options = new JSONObject();
                options.put("amount", amountPaise);
                options.put("currency", "INR");
                options.put("receipt",
                    bookingType.toLowerCase() + "_" + bookingId);

                Order order = client.orders.create(options);
                String orderId = order.get("id");

                // Save pending payment
                String paymentSql =
                    "INSERT INTO payment "
                    + "(username, mode, amount, booking_type, booking_id, "
                    + "razorpay_order_id, payment_status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?)";

                try (PreparedStatement ps = con.prepareStatement(paymentSql)) {

                    ps.setString(1, username);
                    ps.setString(2, "Razorpay");
                    ps.setString(3, amount.toPlainString());
                    ps.setString(4, bookingType);
                    ps.setInt(5, bookingId);
                    ps.setString(6, orderId);
                    ps.setString(7, "PENDING");

                    ps.executeUpdate();
                }

                // Store checkout details in session
                session.setAttribute("razorpayOrderId", orderId);
                session.setAttribute("razorpayAmount", amountPaise);
                session.setAttribute("razorpayBookingId", bookingId);
                session.setAttribute("razorpayBookingType", bookingType);

                response.sendRedirect("razorpayCheckout.jsp");
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.setContentType("text/plain;charset=UTF-8");
            response.getWriter().println(
                "Razorpay Order Error: " + e.getMessage()
            );
        }
    }
}
