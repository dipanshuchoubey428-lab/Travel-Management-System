
import java.io.IOException;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.Conn;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect("login.html");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || password == null) {
            response.sendRedirect("login.html");
            return;
        }

        username = username.trim();
        password = password.trim();

        try {
            Conn c = new Conn();

            String query = "SELECT * FROM users WHERE username=? AND password=?";
            PreparedStatement ps = c.c.prepareStatement(query);

            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                HttpSession session = request.getSession();
                session.setAttribute("username", username);

                String role = rs.getString("role");

                if (role == null || role.trim().isEmpty()) {
                    role = "user";
                }

                if ("admin".equalsIgnoreCase(role.trim())) {

                    response.sendRedirect("adminDashboard.jsp");

                } else {

                    String q2 = "SELECT * FROM customer WHERE username=?";
                    PreparedStatement ps2 = c.c.prepareStatement(q2);

                    ps2.setString(1, username);

                    ResultSet rs2 = ps2.executeQuery();

                    if (rs2.next()) {
                        session.setAttribute("id", rs2.getString("id"));
                        session.setAttribute("number", rs2.getString("number"));
                        session.setAttribute("phone", rs2.getString("phone"));
                    } else {
                        session.setAttribute("id", "");
                        session.setAttribute("number", "");
                        session.setAttribute("phone", "");
                    }

                    response.sendRedirect("dashboard.jsp");
                }

            } else {
                response.sendRedirect("login.html");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.html?error=1");
        }
    }
}
