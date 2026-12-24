
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ApproveHotelServlet")
public class ApproveHotelServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String bookingId = request.getParameter("booking_id");

        if (bookingId == null || bookingId.trim().isEmpty()) {
            response.sendRedirect("pendingHotels.jsp");
            return;
        }

        String dbURL = "jdbc:mysql://localhost:3306/travelmanagementsystem";
        String dbUser = "root";
        String dbPassword = "Mysql@1234";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(
                        dbURL, dbUser, dbPassword);
                 PreparedStatement ps = con.prepareStatement(
                        "UPDATE bookhotel SET status='Approved' WHERE booking_id=?")) {

                ps.setInt(1, Integer.parseInt(bookingId));
                ps.executeUpdate();
            }

            response.sendRedirect("pendingHotels.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("pendingHotels.jsp?error=approve");
        }
    }
}
