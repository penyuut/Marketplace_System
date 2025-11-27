package com.marketplace;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ProcessPaymentServlet")
@MultipartConfig
public class ProcessPaymentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String studentID = (String) session.getAttribute("studentID");

        if (studentID == null) {
            response.sendRedirect("login.html");
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            // ======================
            // Step 1: Get uploaded file
            // ======================
            Part filePart = request.getPart("paymentProof");
            InputStream fileContent = null;
            if (filePart != null) {
                fileContent = filePart.getInputStream();
            }

            // ======================
            // Step 2: Get item arrays
            // ======================
            String[] itemIDs = request.getParameterValues("itemID");
            String[] quantities = request.getParameterValues("quantity");
            String[] prices = request.getParameterValues("price");

            if (itemIDs == null || quantities == null || prices == null
                    || itemIDs.length != quantities.length || itemIDs.length != prices.length) {
                request.setAttribute("message", "Invalid cart data.");
                request.getRequestDispatcher("paymentResult.jsp").forward(request, response);
                return;
            }

            Class.forName("org.apache.derby.jdbc.ClientDriver");
            conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

            double grandTotal = 0;

            for (int i = 0; i < itemIDs.length; i++) {
                int itemID = Integer.parseInt(itemIDs[i]);
                int quantity = Integer.parseInt(quantities[i]);
                double price = Double.parseDouble(prices[i]);
                double amount = price * quantity;
                grandTotal += amount;

                // ======================
                // Step 3: Insert into PAYMENT
                // ======================
                ps = conn.prepareStatement(
                        "INSERT INTO PAYMENT (studentID, itemID, quantity, amount, paymentProof, status) VALUES (?, ?, ?, ?, ?, ?)");
                ps.setString(1, studentID);
                ps.setInt(2, itemID);
                ps.setInt(3, quantity);
                ps.setDouble(4, amount);

                if (fileContent != null) {
                    // Reset input stream for each item
                    filePart = request.getPart("paymentProof");
                    fileContent = filePart.getInputStream();
                    ps.setBinaryStream(5, fileContent);
                } else {
                    ps.setNull(5, java.sql.Types.BLOB);
                }

                ps.setString(6, "PAID");
                ps.executeUpdate();
                ps.close();

                // ======================
                // Step 4: Get sellerID for this item
                // ======================
                ps = conn.prepareStatement("SELECT studentID FROM ITEMS WHERE itemID=?");
                ps.setInt(1, itemID);
                rs = ps.executeQuery();
                String sellerID = null;
                if (rs.next()) {
                    sellerID = rs.getString("studentID");
                }
                rs.close();
                ps.close();

                // ======================
                // Step 5: Insert into ORDERS
                // ======================
                ps = conn.prepareStatement(
                        "INSERT INTO ORDERS (buyerID, sellerID, itemID, quantity, totalAmount, orderStatus, paymentStatus, deliveryMethod) "
                        + "VALUES (?, ?, ?, ?, ?, 'PENDING', 'PAID', 'COD')");
                ps.setString(1, studentID);
                ps.setString(2, sellerID);
                ps.setInt(3, itemID);
                ps.setInt(4, quantity);
                ps.setDouble(5, amount);
                ps.executeUpdate();
                ps.close();
            }

            // ======================
            // Step 6: Success
            // ======================
            request.setAttribute("grandTotal", grandTotal);
            request.setAttribute("message", "Payment submitted successfully!");
            request.getRequestDispatcher("paymentResult.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("message", "Error processing payment: " + e.getMessage());
            request.getRequestDispatcher("paymentResult.jsp").forward(request, response);
        } finally {
            try { if (rs != null) rs.close(); } catch(Exception e) {}
            try { if (ps != null) ps.close(); } catch(Exception e) {}
            try { if (conn != null) conn.close(); } catch(Exception e) {}
        }
    }
}
