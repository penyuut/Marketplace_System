<%-- 
    Document   : viewCart
    Created on : Nov 25, 2025
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page import="java.util.Base64" %>
<%@ page session="true" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    String studentID = (String) session.getAttribute("studentID");
    if (studentID == null) {
        response.sendRedirect("login.html");
        return;
    }

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html>
    <head>
        <title>My Cart</title>
        <style>
            body { font-family: 'Roboto', sans-serif; background: #f0f4f8; padding: 20px; }
            .container { max-width: 900px; margin: auto; background: #fff; padding: 20px; border-radius: 10px; }
            table { width: 100%; border-collapse: collapse; margin-top: 15px; }
            th, td { padding: 10px; border-bottom: 1px solid #ddd; text-align: center; }
            th { background: #2196F3; color: #fff; }
            .btn { padding: 8px 15px; background: #4CAF50; color: #fff; border: none; border-radius: 5px; text-decoration: none; margin-right: 10px; }
            .btn:hover { background: #388E3C; }
            img { border-radius: 5px; }
            .total-row td { font-weight: bold; }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>My Cart</h2>
            <%
                try {
                    Class.forName("org.apache.derby.jdbc.ClientDriver");
                    conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

                    String sql = "SELECT CI.cartItemID, I.title, I.price, CI.quantity, I.image "
                            + "FROM CART C JOIN CART_ITEMS CI ON C.cartID=CI.cartID "
                            + "JOIN ITEMS I ON CI.itemID=I.itemID "
                            + "WHERE C.studentID=? AND CI.isActive=TRUE";
                    ps = conn.prepareStatement(sql);
                    ps.setString(1, studentID);
                    rs = ps.executeQuery();

                    boolean hasItems = false;
                    double grandTotal = 0;
            %>
            <table>
                <tr>
                    <th>Item</th>
                    <th>Image</th>
                    <th>Price</th>
                    <th>Quantity</th>
                    <th>Total</th>
                </tr>
                <%
                    while (rs.next()) {
                        hasItems = true;
                        int cartItemID = rs.getInt("cartItemID");
                        String title = rs.getString("title");
                        double price = rs.getDouble("price");
                        int quantity = rs.getInt("quantity");
                        double total = price * quantity;
                        grandTotal += total;

                        byte[] imgBytes = rs.getBytes("image");
                        String imgSrc = imgBytes != null ? "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(imgBytes) : "images/no-image.png";
                %>
                <tr>
                    <td><%= title%></td>
                    <td><img src="<%= imgSrc%>" style="width:80px; height:80px; object-fit:cover;"></td>
                    <td>RM <%= String.format("%.2f", price)%></td>
                    <td>
                        <%= quantity%>  

                        <form action="deleteCartItem.jsp" method="post" style="margin-top:5px;">
                            <input type="hidden" name="cartItemID" value="<%= cartItemID%>">
                            <button type="submit" class="btn" style="background:#e53935;">Delete</button>
                        </form>
                    </td>


                    <td>RM <%= String.format("%.2f", total)%></td>
                </tr>
                <% } %>

                <% if (hasItems) {%>
                <tr class="total-row">
                    <td colspan="4">Grand Total</td>
                    <td>RM <%= String.format("%.2f", grandTotal)%></td>
                </tr>
                <% } %>
            </table>

            <%
                if (!hasItems) {
                    out.println("<p>Your cart is empty.</p>");
                }
            %>

            <br>
            <a href="buyerDashboard.jsp" class="btn">Continue Shopping</a>
            <% if (hasItems) { %>
            <a href="checkout.jsp" class="btn">Proceed to Checkout</a>
            <% } %>

            <%
                } catch (Exception e) {
                    e.printStackTrace();
                    out.println("<p>Error loading cart: " + e.getMessage() + "</p>");
                } finally {
                    if (rs != null) {
                        try {
                            rs.close();
                        } catch (Exception e) {
                        }
                    }
                    if (ps != null) {
                        try {
                            ps.close();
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
        </div>
    </body>
</html>
