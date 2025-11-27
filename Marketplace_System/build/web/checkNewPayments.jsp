<%-- 
    Document   : checkNewPayments
    Created on : Nov 25, 2025, 11:44:00 PM
    Author     : USER
--%>

<%@page import="java.sql.*"%>
<%@page session="true"%>
<%@page contentType="text/html;charset=UTF-8" language="java"%>
<!DOCTYPE html>
<html>
    <head>
        <title>🛍️ Check New Payments</title>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
        <style>
            body { font-family: Arial, sans-serif; background: #f7f7f7; margin: 0; padding: 20px; }
            table { width: 100%; border-collapse: collapse; margin-top: 20px; background: #fff; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }
            th, td { padding: 12px 15px; text-align: left; border-bottom: 1px solid #eee; }
            th { background-color: #4a4e69; color: #fff; }
            tr:hover { background-color: #f1f1f1; }
            a.btn { padding: 6px 12px; background: #ad79ff; color: #fff; text-decoration: none; border-radius: 5px; font-weight: 600; }
            a.btn:hover { background: #9254e5; }
            h1 { color: #4a4e69; }
        </style>
    </head>
    <body>
        <%
            // Session check
            if (session == null || session.getAttribute("studentID") == null) {
                response.sendRedirect("login.html");
                return;
            }
            String sellerID = (String) session.getAttribute("studentID");
            int newPayments = 0;

            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                Class.forName("org.apache.derby.jdbc.ClientDriver");
                conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

                String sql = "SELECT o.orderID, o.itemID, o.buyerID, o.quantity, o.totalAmount, i.title "
                        + "FROM ORDERS o JOIN ITEMS i ON o.itemID=i.itemID "
                        + "WHERE o.sellerID=? AND o.paymentStatus='PAID' AND o.orderStatus='PENDING'";
                ps = conn.prepareStatement(sql);
                ps.setString(1, sellerID);
                rs = ps.executeQuery();

        %>
        <h1>New Payments Received</h1>
        <table>
            <tr>
                <th>Order ID</th>
                <th>Item</th>
                <th>Buyer</th>
                <th>Qty</th>
                <th>Total (RM)</th>
                <th>Action</th>
            </tr>
            <%    while (rs.next()) {
                    int orderID = rs.getInt("orderID");
                    int itemID = rs.getInt("itemID");
                    newPayments++;
            %>
            <tr>
                <td><%=orderID%></td>
                <td><%=rs.getString("title")%></td>
                <td><%=rs.getString("buyerID")%></td>
                <td><%=rs.getInt("quantity")%></td>
                <td><%=rs.getDouble("totalAmount")%></td>
                <td>
                    <a class="btn" href="processOrder.jsp?orderID=<%=orderID%>&itemID=<%=itemID%>">
                        Mark as Preparing
                    </a>
                </td>
            </tr>
            <%
                } // end while
            %>
        </table>
        <%
            } catch (Exception e) {
                out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
            } finally {
                if (rs != null) {
                    try {
                        rs.close();
                    } catch (SQLException e) {
                    }
                }
                if (ps != null) {
                    try {
                        ps.close();
                    } catch (SQLException e) {
                    }
                }
                if (conn != null) {
                    try {
                        conn.close();
                    } catch (SQLException e) {
                    }
                }
            }
        %>
        <a href="sellerDashboard.jsp" style="display:block; margin-top:20px;">Back to Dashboard</a>
    </body>
</html>


