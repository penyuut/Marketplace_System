package com.marketplace;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet("/updatePaymentInfo")
@MultipartConfig
public class UpdatePaymentInfoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("studentID") == null) {
            response.sendRedirect("login.html");
            return;
        }

        String sellerID = (String) session.getAttribute("studentID");
        String sellerName = request.getParameter("sellerName");
        String bankName = request.getParameter("bankName");
        Part qrPart = request.getPart("bankQR");

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");

            Connection conn = DriverManager.getConnection(
                    "jdbc:derby://localhost:1527/MarketDB", "app", "app");

            // 1. CHECK IF ROW EXISTS
            PreparedStatement check = conn.prepareStatement(
                    "SELECT sellerID FROM SELLER_PAYMENT_INFO WHERE sellerID=?");
            check.setString(1, sellerID);

            ResultSet rs = check.executeQuery();
            boolean exists = rs.next();
            rs.close();
            check.close();

            PreparedStatement ps;

            // If QR uploaded
            if (qrPart != null && qrPart.getSize() > 0) {

                InputStream qrStream = qrPart.getInputStream();

                if (exists) {
                    // UPDATE with QR
                    ps = conn.prepareStatement(
                            "UPDATE SELLER_PAYMENT_INFO SET sellerName=?, bankName=?, bankQR=? WHERE sellerID=?");
                    ps.setString(1, sellerName);
                    ps.setString(2, bankName);
                    ps.setBinaryStream(3, qrStream);
                    ps.setString(4, sellerID);

                } else {
                    // INSERT with QR
                    ps = conn.prepareStatement(
                            "INSERT INTO SELLER_PAYMENT_INFO (sellerID, sellerName, bankName, bankQR) VALUES (?,?,?,?)");
                    ps.setString(1, sellerID);
                    ps.setString(2, sellerName);
                    ps.setString(3, bankName);
                    ps.setBinaryStream(4, qrStream);
                }

            } else {
                // No QR uploaded
                if (exists) {
                    // UPDATE without QR
                    ps = conn.prepareStatement(
                            "UPDATE SELLER_PAYMENT_INFO SET sellerName=?, bankName=? WHERE sellerID=?");
                    ps.setString(1, sellerName);
                    ps.setString(2, bankName);
                    ps.setString(3, sellerID);

                } else {
                    // INSERT without QR (QR NULL)
                    ps = conn.prepareStatement(
                            "INSERT INTO SELLER_PAYMENT_INFO (sellerID, sellerName, bankName) VALUES (?,?,?)");
                    ps.setString(1, sellerID);
                    ps.setString(2, sellerName);
                    ps.setString(3, bankName);
                }
            }

            ps.executeUpdate();
            ps.close();
            conn.close();

            session.setAttribute("msg", "Payment info updated successfully!");
            response.sendRedirect("sellerPaymentDetail.jsp");

        } catch (Exception e) {
            response.setContentType("text/html");
            response.getWriter().println("<h2>Error Updating Payment Info</h2>");
            response.getWriter().println("<pre>" + e.getMessage() + "</pre>");
            e.printStackTrace();
        }
    }
}
