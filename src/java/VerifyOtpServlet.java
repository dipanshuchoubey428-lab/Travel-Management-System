
import java.io.IOException;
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

@WebServlet("/VerifyOtpServlet")
public class VerifyOtpServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String DB_URL =
            "jdbc:mysql://localhost:3306/travelmanagementsystem";

    private static final String DB_USER = "root";

  
    private static final String DB_PASSWORD = "Mysql@1234";

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);

        // Check session
        if (session == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().println(
                    "Session expired. Please book again."
            );
            return;
        }

        // Synchronize verification to prevent OTP reuse
        synchronized (session) {

            String userOtp = request.getParameter("userOtp");

            String sessionOtp =
                    (String) session.getAttribute("otp");

            Long otpExpiry =
                    (Long) session.getAttribute("otpExpiry");

            // Check OTP availability
            if (sessionOtp == null || otpExpiry == null) {

                response.getWriter().println(
                        "OTP not found. Please book again."
                );
                return;
            }

            // Check OTP format
            if (userOtp == null ||
                    !userOtp.trim().matches("[0-9]{6}")) {

                response.getWriter().println(
                        "Please enter a valid 6-digit OTP."
                );
                return;
            }

            // Check OTP expiry
            if (System.currentTimeMillis() > otpExpiry) {

                session.removeAttribute("otp");
                session.removeAttribute("otpExpiry");

                response.getWriter().println(
                        "OTP expired. Please book again."
                );
                return;
            }

            // Verify OTP
            if (!sessionOtp.equals(userOtp.trim())) {

                response.getWriter().println(
                        "Incorrect OTP. Please try again."
                );
                return;
            }

            // Get booking details
            String username =
                    (String) session.getAttribute("username");

            String pack =
                    (String) session.getAttribute("package");

            String persons =
                    (String) session.getAttribute("persons");

            String id =
                    (String) session.getAttribute("id");

            String number =
                    (String) session.getAttribute("number");

            String phone =
                    (String) session.getAttribute("phone");

            String price =
                    (String) session.getAttribute("price");

            // Validate booking details
            if (isEmpty(username) || isEmpty(pack)
                    || isEmpty(persons) || isEmpty(id)
                    || isEmpty(number) || isEmpty(phone)
                    || isEmpty(price)) {

                response.getWriter().println(
                        "Booking details missing. Please book again."
                );
                return;
            }

            // Save booking in database
            try {

                Class.forName("com.mysql.cj.jdbc.Driver");

                try (Connection con = DriverManager.getConnection(
                        DB_URL, DB_USER, DB_PASSWORD)) {

                    con.setAutoCommit(false);

                    String sql = "INSERT INTO bookpackage "
                            + "(username, package, persons, id, number, "
                            + "phone, price, status) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

                    try (PreparedStatement ps =
                            con.prepareStatement(
                                    sql,
                                    PreparedStatement.RETURN_GENERATED_KEYS
                            )) {

                        ps.setString(1, username);
                        ps.setString(2, pack);
                        ps.setString(3, persons);
                        ps.setString(4, id);
                        ps.setString(5, number);
                        ps.setString(6, phone);
                        ps.setString(7, price);
                        ps.setString(8, "Pending");

                        int result = ps.executeUpdate();

                        if (result > 0) {

                            try (ResultSet rs = ps.getGeneratedKeys()) {

                                if (rs.next()) {

                                    int bookingId = rs.getInt(1);

                                    // Commit database transaction
                                    con.commit();

                                    // Store booking ID
                                    session.setAttribute(
                                            "packageBookingId",
                                            bookingId
                                    );

                                    // Prevent OTP reuse
                                    session.removeAttribute("otp");
                                    session.removeAttribute("otpExpiry");

                                    System.out.println(
                                            "Package booking saved successfully. "
                                            + "Booking ID: " + bookingId
                                    );

                                    response.sendRedirect(
                                            "viewBookedPackage.jsp"
                                    );

                                    return;

                                } else {
                                    con.rollback();

                                    response.getWriter().println(
                                            "Booking ID could not be generated."
                                    );
                                    return;
                                }
                            }

                        } else {
                            con.rollback();

                            response.getWriter().println(
                                    "Booking could not be saved."
                            );
                            return;
                        }
                    }
                }

            } catch (Exception e) {

                e.printStackTrace();

                response.setStatus(
                        HttpServletResponse.SC_INTERNAL_SERVER_ERROR
                );

                response.getWriter().println(
                        "Unable to save booking. Please try again."
                );
            }
        }
    }

    // Reusable validation method
    private boolean isEmpty(String value) {

        return value == null || value.trim().isEmpty();
    }
}
