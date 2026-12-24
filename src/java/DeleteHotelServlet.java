//import java.io.*;
//import jakarta.servlet.*;
//import jakarta.servlet.http.*;
//import jakarta.servlet.annotation.WebServlet;
//import java.sql.*;
//
//@WebServlet("/DeleteHotelServlet")
//public class DeleteHotelServlet extends HttpServlet {
//
//    protected void doGet(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//
//        String id = request.getParameter("id");
//        String username = request.getParameter("username");
//        String name = request.getParameter("name");
//
//        try {
//            Class.forName("com.mysql.cj.jdbc.Driver");
//            Connection con = DriverManager.getConnection(
//                "jdbc:mysql://localhost:3306/travelmanagementsystem","root","Mysql@1234"
//            );
//
//            PreparedStatement ps = con.prepareStatement(
//                "DELETE FROM bookhotel WHERE id=? AND username=? AND name=? LIMIT 1"
//            );
//
//            ps.setString(1, id);
//            ps.setString(2, username);
//            ps.setString(3, name);
//
//            int i = ps.executeUpdate();
//
//            // 🔥 DEBUG
//            if(i > 0){
//                System.out.println("Delete Success");
//            } else {
//                System.out.println("Delete Failed");
//            }
//
//            response.sendRedirect("viewBookedHotel.jsp");
//
//        } catch(Exception e){
//            e.printStackTrace();
//        }
//    }
//}



import java.io.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.sql.*;

@WebServlet("/DeleteHotelServlet")
public class DeleteHotelServlet extends HttpServlet {

    // GET request
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        deleteHotelBooking(request, response);
    }

    // POST request
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        deleteHotelBooking(request, response);
    }

    // Common delete method
    private void deleteHotelBooking(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.html");
            return;
        }

        String bookingId = request.getParameter("booking_id");

        if (bookingId == null || bookingId.trim().isEmpty()) {
            response.sendRedirect("adminBookedHotels.jsp?message=notfound");
            return;
        }

        try {
            int id = Integer.parseInt(bookingId);

            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/travelmanagementsystem",
                    "root",
                    "Mysql@1234")) {

                String sql = "DELETE FROM bookhotel WHERE booking_id = ?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setInt(1, id);

                    int result = ps.executeUpdate();

                    if (result > 0) {
                        System.out.println("Deleted Booking ID: " + id);
                        System.out.println("Deleted Rows: " + result);

                        response.sendRedirect("adminBookedHotels.jsp?message=deleted");

                    } else {
                        System.out.println("Booking not found. ID: " + id);

                        response.sendRedirect("adminBookedHotels.jsp?message=notfound");
                    }
                }
            }

        } catch (NumberFormatException e) {

            response.sendRedirect("adminBookedHotels.jsp?message=notfound");

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect("adminBookedHotels.jsp?message=error");
        }
    }
}
