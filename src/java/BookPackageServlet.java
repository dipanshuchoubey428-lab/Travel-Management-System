//import java.io.*;
//import jakarta.servlet.*;
//import jakarta.servlet.http.*;
//import jakarta.servlet.annotation.WebServlet;
//import java.sql.*;
//
//
//@WebServlet("/BookPackageServlet")
//public class BookPackageServlet extends HttpServlet {
//
//    protected void doPost(HttpServletRequest request, HttpServletResponse response)
//    throws ServletException, IOException {
//
//        String username = request.getParameter("username");
//        String pack = request.getParameter("package");
//        String persons = request.getParameter("persons");
//        String id = request.getParameter("id");
//        String number = request.getParameter("number");
//        String phone = request.getParameter("phone");
//        String price = request.getParameter("price");
//
//        try {
//            Class.forName("com.mysql.cj.jdbc.Driver");
//            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/travelmanagementsystem","root","Mysql@1234");
//
//            Statement st = con.createStatement();
//
//            st.executeUpdate("INSERT INTO bookpackage VALUES('"+username+"','"+pack+"','"+persons+"','"+id+"','"+number+"','"+phone+"','"+price+"')");
//
//            response.sendRedirect("viewBookedPackage.jsp");
//
//        } catch(Exception e){
//            e.printStackTrace();
//        }
//    }
//}

//import java.io.*;
//import jakarta.servlet.*;
//import jakarta.servlet.http.*;
//import jakarta.servlet.annotation.WebServlet;
//
//@WebServlet("/BookPackageServlet")
//public class BookPackageServlet extends HttpServlet {
//
//    protected void doPost(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//
//        // 🔹 1. Form data lo
//        String username = request.getParameter("username");
//        String pack = request.getParameter("package");
//        String persons = request.getParameter("persons");
//        String id = request.getParameter("id");
//        String number = request.getParameter("number");
//        String phone = request.getParameter("phone");
//        String price = request.getParameter("price");
//
//        // 🔹 2. Session me store karo (temporary)
//        HttpSession session = request.getSession();
//        session.setAttribute("username", username);
//        session.setAttribute("package", pack);
//        session.setAttribute("persons", persons);
//        session.setAttribute("id", id);
//        session.setAttribute("number", number);
//        session.setAttribute("phone", phone);
//        session.setAttribute("price", price);
//        
//        session.setAttribute("packagePrice", price);
//
//        // 🔹 3. OTP generate karo (4 digit)
//        int otp = (int)(Math.random() * 9000) + 1000;
//        session.setAttribute("otp", otp);
//
//        // 🔹 4. Console me print (demo ke liye)
//        System.out.println("Generated OTP: " + otp);
//
//        // 🔹 5. OTP page pe redirect karo
//        response.sendRedirect("otp.jsp");
//    }
//}




//import java.io.*;
//import jakarta.servlet.*;
//import jakarta.servlet.http.*;
//import jakarta.servlet.annotation.WebServlet;
//
//@WebServlet("/BookPackageServlet")
//public class BookPackageServlet extends HttpServlet {
//
//    protected void doPost(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//
//        // 🔹 1. Get form data
//        String username = request.getParameter("username");
//        String pack = request.getParameter("package");
//        String persons = request.getParameter("persons");
//        String id = request.getParameter("id");
//        String number = request.getParameter("number");
//        String phone = request.getParameter("phone");
//        String price = request.getParameter("price");
//
//        // 🔥 DEBUG (important)
//        System.out.println("BOOKING STARTED");
//        System.out.println("USER: " + username);
//        System.out.println("PACKAGE: " + pack);
//        System.out.println("PRICE: " + price);
//
//        // 🔹 2. Session store
//        HttpSession session = request.getSession();
//        session.setAttribute("username", username);
//        session.setAttribute("package", pack);
//        session.setAttribute("persons", persons);
//        session.setAttribute("id", id);
//        session.setAttribute("number", number);
//        session.setAttribute("phone", phone);
//        session.setAttribute("price", price);
//        session.setAttribute("packagePrice", price);
//        session.setAttribute("packageBooked", "true");
//
//        // 🔹 3. OTP generate
//        int otp = (int)(Math.random() * 9000) + 1000;
//        session.setAttribute("otp", otp);
//
//        System.out.println("Generated OTP: " + otp);
//
//        // 🔹 4. Redirect
//        response.sendRedirect("otp.jsp");
//    }
//}



import java.io.IOException;
import java.security.SecureRandom;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/BookPackageServlet")
public class BookPackageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final int OTP_LENGTH = 6;
    private static final long OTP_VALIDITY = 5 * 60 * 1000;

    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        System.out.println("BookPackageServlet started.");

        // Get booking details
        String username = request.getParameter("username");
        String pack = request.getParameter("package");
        String persons = request.getParameter("persons");
        String id = request.getParameter("id");
        String number = request.getParameter("number");
        String phone = request.getParameter("phone");
        String price = request.getParameter("price");
        String email = request.getParameter("email");

        // Validate email
        if (email == null || email.trim().isEmpty()
                || !email.trim().matches(
                "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {

            response.getWriter().println(
                "Invalid email address. Please enter a valid email."
            );
            return;
        }

        email = email.trim();

        // Validate required booking details
        if (isEmpty(username) || isEmpty(pack)
                || isEmpty(persons) || isEmpty(id)
                || isEmpty(number) || isEmpty(phone)
                || isEmpty(price)) {

            response.getWriter().println(
                "Booking details are incomplete. Please try again."
            );
            return;
        }

        HttpSession session = request.getSession();

        // Store booking details in session
        session.setAttribute("username", username);
        session.setAttribute("package", pack);
        session.setAttribute("persons", persons);
        session.setAttribute("id", id);
        session.setAttribute("number", number);
        session.setAttribute("phone", phone);
        session.setAttribute("price", price);
        session.setAttribute("packagePrice", price);
        session.setAttribute("email", email);

        // Generate secure 6-digit OTP
        String otp = String.format("%06d",
                RANDOM.nextInt(1000000));

        // Store OTP and expiry time
        session.setAttribute("otp", otp);

        session.setAttribute(
                "otpExpiry",
                System.currentTimeMillis() + OTP_VALIDITY
        );

        // Send OTP to customer email
        try {

            EmailUtil.sendOtp(email, otp);

            System.out.println(
                "OTP email sent successfully to customer."
            );

            response.sendRedirect("otp.jsp");

        } catch (Exception e) {

            // Clear OTP if email sending fails
            session.removeAttribute("otp");
            session.removeAttribute("otpExpiry");

            System.err.println(
                "Failed to send package booking OTP."
            );

            e.printStackTrace();

            response.getWriter().println(
                "Unable to send verification email. "
                + "Please check your email address and try again."
            );
        }
    }

    // Check empty or null values
    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}
