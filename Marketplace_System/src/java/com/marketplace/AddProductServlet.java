/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

package com.marketplace;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.http.Part; 
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
 * @author USER
 */
@WebServlet("/addProduct")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 5 * 1024 * 1024, // 5MB
        maxRequestSize = 10 * 1024 * 1024 // 10MB
)
public class AddProductServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("studentID") == null) {
            response.sendRedirect("login.html");
            return;
        }

        String sellerID = (String) session.getAttribute("studentID");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String priceStr = request.getParameter("price");
        String category = request.getParameter("category");
        String condition = request.getParameter("condition");
        String quantityStr = request.getParameter("quantity");
        Part imagePart = request.getPart("image");

        String message = "";

        try {
            BigDecimal price = new BigDecimal(priceStr);
            int quantity = Integer.parseInt(quantityStr);

            Class.forName("org.apache.derby.jdbc.ClientDriver"); // Change driver if using MySQL
            try (Connection conn = DriverManager.getConnection(
                    "jdbc:derby://localhost:1527/MarketDB", "app", "app")) {

                String sql = "INSERT INTO ITEMS (studentID, title, description, price, category, condition, quantity, image) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, sellerID);
                    ps.setString(2, title);
                    ps.setString(3, description);
                    ps.setBigDecimal(4, price);
                    ps.setString(5, category);
                    ps.setString(6, condition);
                    ps.setInt(7, quantity);

                    if (imagePart != null && imagePart.getSize() > 0) {
                        ps.setBlob(8, imagePart.getInputStream());
                    } else {
                        ps.setNull(8, java.sql.Types.BLOB);
                    }

                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        message = "Product added successfully!";
                    } else {
                        message = "Failed to add product.";
                    }
                }
            }

        } catch (NumberFormatException nfe) {
            message = "Price and Quantity must be numbers.";
        } catch (Exception e) {
            message = "Error: " + e.getMessage();
        }

        // Save message in session and redirect back to addProduct page
        session.setAttribute("msg", message);
        response.sendRedirect("addProduct.jsp");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect to form
        response.sendRedirect("addProduct.jsp");
    }
}
