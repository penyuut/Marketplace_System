<%-- 
    Document   : processOrder
    Created on : Nov 25, 2025, 11:44:33 PM
    Author     : USER
--%>

<%@page import="java.sql.*"%>
<%@page session="true"%>
<%@page contentType="text/html;charset=UTF-8" language="java"%>
<!DOCTYPE html>
<html>
    <head>
        <title>🛒 Process Order</title>
        <style>
            body { font-family: Arial, sans-serif; background: #f7f7f7; padding: 20px; }
            p { font-size: 1.1rem; }
            a.btn { display: inline-block; padding: 8px 15px; background: #4a4e69; color: #fff; text-decoration: none; border-radius: 5px; margin-top: 10px; }
            a.btn:hover { background: #3c3f57; }
        </style>
    </head>
    <body>
        <%
            String orderID = request.getParameter("orderID");
            String itemID = request.getParameter("itemID");

            if (orderID == null || itemID == null) {
                out.println("<p style='color:red;'>Invalid request!</p>");
                return;
            }

            Connection conn = null;
            PreparedStatement ps = null;
            try {
                Class.forName("org.apache.derby.jdbc.ClientDriver");
                conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

                // 1️⃣ Mark item as SoldOut
                String sql1 = "UPDATE ITEMS SET status='SOLD' WHERE itemID=?";
                ps = conn.prepareStatement(sql1);
                ps.setInt(1, Integer.parseInt(itemID));
                ps.executeUpdate();
                ps.close();

                // 2️⃣ Update order status to PREPARING
                String sql2 = "UPDATE ORDERS SET orderStatus='PREPARING' WHERE orderID=?";
                ps = conn.prepareStatement(sql2);
                ps.setInt(1, Integer.parseInt(orderID));
                ps.executeUpdate();

        %>
        <p>✅ Order ID <%=orderID%> processed successfully! <br/>
            Item marked as Sold Out and order status set to PREPARING.</p>
        <a class="btn" href="checkNewPayments.jsp">Back to New Payments</a>
        <%
            } catch (Exception e) {
                out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
            } finally {
                try {
                    if (ps != null) {
                        ps.close();
                    }
                } catch (SQLException e) {
                }
                try {
                    if (conn != null) {
                        conn.close();
                    }
                } catch (SQLException e) {
                }
            }
        %>
    </body>
</html>

