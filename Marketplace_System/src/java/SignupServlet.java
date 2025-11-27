/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 *
 * @author USER
 */
public class SignupServlet extends HttpServlet {

    private static final String JDBC_URL = "jdbc:derby://localhost:1527/MarketDB";
    private static final String JDBC_USER = "app";
    private static final String JDBC_PASS = "app";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Retrieve form values
        String studentID = request.getParameter("studentID");
        String name = request.getParameter("name");
        String studentEmail = request.getParameter("studentEmail");
        String noPhone = request.getParameter("noPhone");
        String password = request.getParameter("password");
        String programCode = request.getParameter("programCode");

        Connection conn = null;

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");

            conn = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS);

            String sql = "INSERT INTO STUDENT (studentID, name, studentEmail, noPhone, password, programCode) "
                    + "VALUES (?, ?, ?, ?, ?, ?)";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, studentID);
            ps.setString(2, name);
            ps.setString(3, studentEmail);
            ps.setString(4, noPhone);
            ps.setString(5, password);
            ps.setString(6, programCode);
            

            int result = ps.executeUpdate();

            if (result > 0) {
                 // Redirect to login page after successful signup
                response.sendRedirect("login.html?signup=success");
                } else {
                    response.sendRedirect("signup.html?error=1");
                }


            ps.close();
            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error: " + e.getMessage());
        }
    }
}


