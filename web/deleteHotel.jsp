<%@ page import="java.sql.*" %>

<%
String id = request.getParameter("id");

try{
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = new dao.Conn().c;

    PreparedStatement ps = con.prepareStatement("DELETE FROM bookhotel WHERE id=?");
    ps.setString(1, id);

    ps.executeUpdate();

    response.sendRedirect("viewBookedHotel.jsp");

}catch(Exception e){
    out.println(e);
}
%>
