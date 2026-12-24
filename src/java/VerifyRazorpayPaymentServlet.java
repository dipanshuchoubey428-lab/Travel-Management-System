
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
import com.razorpay.Payment;
import com.razorpay.Utils;

@WebServlet("/VerifyRazorpayPaymentServlet")
public class VerifyRazorpayPaymentServlet extends HttpServlet {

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

        response.setContentType("text/plain;charset=UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.html");
            return;
        }

        String username = (String) session.getAttribute("username");

        String paymentId = request.getParameter("razorpay_payment_id");
        String orderId = request.getParameter("razorpay_order_id");
        String signature = request.getParameter("razorpay_signature");

        if (paymentId == null || paymentId.trim().isEmpty()
                || orderId == null || orderId.trim().isEmpty()
                || signature == null || signature.trim().isEmpty()) {

            response.getWriter().println("Payment details missing.");
            return;
        }

        Object bookingObject = session.getAttribute("razorpayBookingId");
        Object sessionOrderObject = session.getAttribute("razorpayOrderId");
        Object typeObject = session.getAttribute("razorpayBookingType");

        if (bookingObject == null || sessionOrderObject == null
                || typeObject == null
                || !orderId.equals(sessionOrderObject.toString())) {

            response.getWriter().println("Invalid payment session.");
            return;
        }

        int bookingId;

        try {
            bookingId = Integer.parseInt(bookingObject.toString());
        } catch (NumberFormatException e) {
            response.getWriter().println("Invalid booking ID.");
            return;
        }

        String bookingType = typeObject.toString();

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

        String keySecret = System.getenv("RAZORPAY_KEY_SECRET");

        if (keySecret == null || keySecret.trim().isEmpty()) {
            response.getWriter().println(
                "Razorpay secret is not configured."
            );
            return;
        }

        try {
            // 1. Verify Razorpay signature
            String payload = orderId + "|" + paymentId;

            boolean verified = Utils.verifySignature(
                payload, signature, keySecret
            );

            if (!verified) {
                response.getWriter().println(
                    "Payment signature verification failed."
                );
                return;
            }

            // 2. Fetch payment from Razorpay
            RazorpayClient client = RazorpayConfig.getClient();

            Payment razorpayPayment = client.payments.fetch(paymentId);

            String fetchedOrderId = razorpayPayment.get("order_id");
            String razorpayStatus = razorpayPayment.get("status");

            if (!orderId.equals(fetchedOrderId)
                    || !"captured".equals(razorpayStatus)) {

                response.getWriter().println(
                    "Payment is not captured or order ID does not match."
                );
                return;
            }

            long razorpayAmount = Long.parseLong(
                razorpayPayment.get("amount").toString()
            );

            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/travelmanagementsystem",
                    "root",
                    "Mysql@1234")) {

                con.setAutoCommit(false);

                try {
                    // 3. Find exact pending payment and owned booking
                    String checkSql =
                        "SELECT p.id, b.price "
                        + "FROM payment p "
                        + "INNER JOIN " + tableName + " b "
                        + "ON p.booking_id = b." + idColumn + " "
                        + "WHERE p.username = ? "
                        + "AND p.booking_type = ? "
                        + "AND p.booking_id = ? "
                        + "AND p.razorpay_order_id = ? "
                        + "AND p.payment_status = 'PENDING' "
                        + "AND b.username = ? "
                        + "FOR UPDATE";

                    int paymentRecordId;
                    BigDecimal expectedAmount;

                    try (PreparedStatement ps = con.prepareStatement(checkSql)) {

                        ps.setString(1, username);
                        ps.setString(2, bookingType);
                        ps.setInt(3, bookingId);
                        ps.setString(4, orderId);
                        ps.setString(5, username);

                        try (ResultSet rs = ps.executeQuery()) {

                            if (!rs.next()) {
                                con.rollback();
                                response.getWriter().println(
                                    "Payment order not found or already processed."
                                );
                                return;
                            }

                            paymentRecordId = rs.getInt("id");
                            expectedAmount = parsePrice(rs.getString("price"));
                        }
                    }

                    // 4. Compare booking price with Razorpay amount
                    long expectedPaise = expectedAmount
                        .multiply(new BigDecimal("100"))
                        .setScale(0, RoundingMode.HALF_UP)
                        .longValueExact();

                    if (razorpayAmount != expectedPaise) {
                        con.rollback();
                        response.getWriter().println(
                            "Payment amount mismatch."
                        );
                        return;
                    }

                    // 5. Mark only this payment record as PAID
                    String updateSql =
                        "UPDATE payment SET "
                        + "razorpay_payment_id = ?, "
                        + "razorpay_signature = ?, "
                        + "payment_status = 'PAID' "
                        + "WHERE id = ? "
                        + "AND username = ? "
                        + "AND booking_type = ? "
                        + "AND booking_id = ? "
                        + "AND razorpay_order_id = ? "
                        + "AND payment_status = 'PENDING'";

                    try (PreparedStatement ps = con.prepareStatement(updateSql)) {

                        ps.setString(1, paymentId);
                        ps.setString(2, signature);
                        ps.setInt(3, paymentRecordId);
                        ps.setString(4, username);
                        ps.setString(5, bookingType);
                        ps.setInt(6, bookingId);
                        ps.setString(7, orderId);

                        int updated = ps.executeUpdate();

                        if (updated != 1) {
                            con.rollback();
                            response.getWriter().println(
                                "Payment database update failed."
                            );
                            return;
                        }
                    }

                    con.commit();

                    session.removeAttribute("razorpayOrderId");
                    session.removeAttribute("razorpayAmount");
                    session.removeAttribute("razorpayBookingId");
                    session.removeAttribute("razorpayBookingType");

                    response.sendRedirect("paymentSuccess.jsp");

                } catch (Exception e) {
                    con.rollback();
                    throw e;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();

            response.getWriter().println(
                "Payment Verification Error: " + e.getMessage()
            );
        }
    }
}
