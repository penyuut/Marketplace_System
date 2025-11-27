<%-- 
    Document   : addToCart
    Created on : Nov 25, 2025, 2:43:19 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    String studentID = (String) session.getAttribute("studentID");
    if (studentID == null) {
        response.sendRedirect("login.html");
        return;
    }

    int itemID = Integer.parseInt(request.getParameter("itemID"));
    int quantity = Integer.parseInt(request.getParameter("quantity"));

    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    int cartID = 0;

    try {
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

        // 1. Check if cart exists
        String sqlCart = "SELECT cartID FROM CART WHERE studentID=?";
        stmt = conn.prepareStatement(sqlCart);
        stmt.setString(1, studentID);
        rs = stmt.executeQuery();

        if (rs.next()) {
            cartID = rs.getInt("cartID");
        } else {
            // create new cart
            stmt.close();
            String insertCart = "INSERT INTO CART(studentID) VALUES(?)";
            stmt = conn.prepareStatement(insertCart, Statement.RETURN_GENERATED_KEYS);
            stmt.setString(1, studentID);
            stmt.executeUpdate();
            rs = stmt.getGeneratedKeys();
            if (rs.next()) {
                cartID = rs.getInt(1);
            }
        }
        rs.close();
        stmt.close();

        // 2. Check if item already in cart
        String sqlCartItem = "SELECT cartItemID, quantity FROM CART_ITEMS WHERE cartID=? AND itemID=?";
        stmt = conn.prepareStatement(sqlCartItem);
        stmt.setInt(1, cartID);
        stmt.setInt(2, itemID);
        rs = stmt.executeQuery();

        if (rs.next()) {
            // update quantity
            int cartItemID = rs.getInt("cartItemID");
            int oldQty = rs.getInt("quantity");
            stmt.close();
            String updateQty = "UPDATE CART_ITEMS SET quantity=? WHERE cartItemID=?";
            stmt = conn.prepareStatement(updateQty);
            stmt.setInt(1, oldQty + quantity);
            stmt.setInt(2, cartItemID);
            stmt.executeUpdate();
        } else {
            // insert new cart item
            stmt.close();
            String insertItem = "INSERT INTO CART_ITEMS(cartID, itemID, quantity) VALUES(?,?,?)";
            stmt = conn.prepareStatement(insertItem);
            stmt.setInt(1, cartID);
            stmt.setInt(2, itemID);
            stmt.setInt(3, quantity);
            stmt.executeUpdate();
        }

        out.println("<h2>Item added to cart successfully!</h2>");
        out.println("<p><a href='buyerDashboard.jsp'>Continue Shopping</a> | <a href='viewCart.jsp'>View Cart</a></p>");

    } catch (Exception e) {
        e.printStackTrace();
        out.println("Error adding to cart: " + e.getMessage());
    } finally {
        if (rs != null) {
            try {
                rs.close();
            } catch (Exception e) {
            }
        }
        if (stmt != null) {
            try {
                stmt.close();
            } catch (Exception e) {
            }
        }
        if (conn != null) {
            try {
                conn.close();
            } catch (Exception e) {
            }
        }
    }
%>







