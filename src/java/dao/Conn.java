package dao;

import java.sql.*;

public class Conn {
    public Connection c;
    public Statement s;

    public Conn() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            String host = System.getenv("DB_HOST");
            String port = System.getenv("DB_PORT");
            String db = System.getenv("DB_NAME");
            String user = System.getenv("DB_USER");
            String pass = System.getenv("DB_PASSWORD");

            String url = "jdbc:mysql://" + host + ":" + port + "/" + db
                    + "?sslMode=VERIFY_IDENTITY";

            c = DriverManager.getConnection(url, user, pass);
            s = c.createStatement();

            System.out.println("TiDB Database Connected Successfully!");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}