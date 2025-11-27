package com.marketplace;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/addToCart")
public class AddToCartServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String studentID = (String) session.getAttribute("studentID");
        if (studentID == null) {
            response.sendRedirect("login.html");
            return;
        }

        int itemID = Integer.parseInt(request.getParameter("itemID"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

            // 1. Check if student already has a cart
            int cartID = -1;
            ps = conn.prepareStatement("SELECT cartID FROM CART WHERE studentID=?");
            ps.setString(1, studentID);
            rs = ps.executeQuery();
            if (rs.next()) {
                cartID = rs.getInt("cartID");
            } else {
                // Create cart if it doesn't exist
                ps = conn.prepareStatement("INSERT INTO CART(studentID) VALUES(?)", Statement.RETURN_GENERATED_KEYS);
                ps.setString(1, studentID);
                ps.executeUpdate();
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    cartID = rs.getInt(1);
                }
            }

            // 2. Check if item already exists in cart
            ps = conn.prepareStatement("SELECT quantity FROM CART_ITEMS WHERE cartID=? AND itemID=?");
            ps.setInt(1, cartID);
            ps.setInt(2, itemID);
            rs = ps.executeQuery();
            if (rs.next()) {
                // If item exists, update quantity
                int existingQty = rs.getInt("quantity");
                ps = conn.prepareStatement("UPDATE CART_ITEMS SET quantity=? WHERE cartID=? AND itemID=?");
                ps.setInt(1, existingQty + quantity);
                ps.setInt(2, cartID);
                ps.setInt(3, itemID);
                ps.executeUpdate();
            } else {
                // Insert new item
                ps = conn.prepareStatement("INSERT INTO CART_ITEMS(cartID,itemID,quantity) VALUES(?,?,?)");
                ps.setInt(1, cartID);
                ps.setInt(2, itemID);
                ps.setInt(3, quantity);
                ps.executeUpdate();
            }

            // Redirect to viewCart.jsp after adding
            response.sendRedirect("viewCart.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error adding to cart: " + e.getMessage());
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
            }
            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception e) {
            }
            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (Exception e) {
            }
        }
    }
}
