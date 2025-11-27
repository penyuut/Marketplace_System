<%-- 
    Document   : updateCartItem
    Created on : Nov 26, 2025, 7:18:31 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%
    int cartItemID = Integer.parseInt(request.getParameter("cartItemID"));
    int quantity = Integer.parseInt(request.getParameter("quantity"));

    try {
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        Connection conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

        String sql = "UPDATE CART_ITEMS SET quantity=? WHERE cartItemID=?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, quantity);
        ps.setInt(2, cartItemID);
        ps.executeUpdate();

        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }

    response.sendRedirect("viewCart.jsp");
%>

<!DOCTYPE html>

