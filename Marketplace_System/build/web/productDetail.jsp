<%-- 
    Document   : productDetail
    Created on : Nov 25, 2025, 4:07:49 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Map" %>
<%@ page session="true" %>
<%
    String studentID = (String) session.getAttribute("studentID");
    if (studentID == null) {
        response.sendRedirect("login.html");
        return;
    }

    String itemIDStr = request.getParameter("itemID");
    if (itemIDStr == null) {
        response.sendRedirect("buyerDashboard.jsp");
        return;
    }
    int itemID = Integer.parseInt(itemIDStr);

    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    Map item = new HashMap();

    String sellerIDQR = null;
    byte[] qrBytes = null;
    String sellerName = "";
    String bankName = "";

    try {
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

        // Fetch item
        stmt = conn.prepareStatement("SELECT * FROM ITEMS WHERE itemID=?");
        stmt.setInt(1, itemID);
        rs = stmt.executeQuery();
        if (rs.next()) {
            item.put("title", rs.getString("title"));
            item.put("description", rs.getString("description"));
            item.put("price", rs.getDouble("price"));
            item.put("category", rs.getString("category"));
            item.put("condition", rs.getString("condition"));
            item.put("quantity", rs.getInt("quantity"));
            item.put("image", rs.getBytes("image"));
            item.put("datePosted", rs.getTimestamp("datePosted"));
            item.put("status", rs.getString("status"));
            sellerIDQR = rs.getString("sellerID");
        } else {
            response.sendRedirect("buyerDashboard.jsp");
            return;
        }

        // Fetch seller QR
        if (sellerIDQR != null) {
            PreparedStatement stmtQR = null;
            ResultSet rsQR = null;
            try {
                stmtQR = conn.prepareStatement("SELECT SELLERNAME, BANKNAME, BANKQR FROM SELLER_PAYMENT_INFO WHERE SELLERID=?");
                stmtQR.setString(1, sellerIDQR);
                rsQR = stmtQR.executeQuery();
                if (rsQR.next()) {
                    sellerName = rsQR.getString("SELLERNAME");
                    bankName = rsQR.getString("BANKNAME");
                    qrBytes = rsQR.getBytes("BANKQR");
                }
            } catch (Exception e) {
                e.printStackTrace();
            } finally {
                if (rsQR != null) {
                    try {
                        rsQR.close();
                    } catch (Exception e) {
                    }
                }
                if (stmtQR != null) {
                    try {
                        stmtQR.close();
                    } catch (Exception e) {
                    }
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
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

    String qrBase64 = "";
    if (qrBytes != null) {
        qrBase64 = Base64.getEncoder().encodeToString(qrBytes);
    }
%>


<!DOCTYPE html>
<html>
    <head>
        <title><%= item.get("title")%> - Detail</title>
        <style>
            body { font-family: Arial; padding: 20px; background: #f5f5f5; }
            .container { max-width: 900px; margin: auto; background: #fff; padding: 20px; border-radius: 10px; }
            .product-detail { display: flex; gap: 30px; flex-wrap: wrap; }
            .product-detail img { width: 300px; height: 300px; object-fit: cover; border-radius: 10px; }
            .product-info { max-width: 500px; }
            .btn { padding: 10px 20px; background: #2196F3; color: #fff; text-decoration: none; border-radius: 5px; }
            .btn:hover { background: #1976D2; }
            .form-group { margin-bottom: 15px; }
            input[type="number"] { width: 60px; padding: 5px; }
            input[type="file"] { padding: 5px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Product Detail</h2>
            <div class="product-detail">
                <div class="product-image">
                    <%
                        byte[] imageBytes = (byte[]) item.get("image");
                        String base64Image = "";
                        if (imageBytes != null) {
                            base64Image = Base64.getEncoder().encodeToString(imageBytes);
                        }
                    %>
                    <% if (!base64Image.isEmpty()) {%>
                    <img src="data:image/jpeg;base64,<%= base64Image%>" alt="<%= item.get("title")%>">
                    <% } else { %>
                    <img src="images/no-image.png" alt="No Image">
                    <% }%>
                </div>

                <div class="product-info">
                    <h3><%= item.get("title")%></h3>
                    <p><strong>Category:</strong> <%= item.get("category")%></p>
                    <p><strong>Condition:</strong> <%= item.get("condition")%></p>
                    <p><strong>Quantity Available:</strong> <%= item.get("quantity")%></p>
                    <p><strong>Price:</strong> RM <%= item.get("price")%></p>
                    <p><strong>Date Posted:</strong> <%= item.get("datePosted")%></p>
                    <p><strong>Status:</strong> <%= item.get("status")%></p>
                    <p><strong>Description:</strong><br><%= item.get("description")%></p>

                    <!-- Add to Cart -->
                    <form action="addToCart" method="post">
                        <input type="hidden" name="itemID" value="<%= itemID%>">
                        <div class="form-group">
                            <label>Quantity:</label>
                            <input type="number" name="quantity" value="1" min="1" max="<%= item.get("quantity")%>">
                        </div>
                        <button type="submit" class="btn">Add to Cart</button>
                    </form>

                    <hr>
                    <!-- Payment Section -->
                    <form action="checkout.jsp" method="get">
                        <input type="hidden" name="itemID" value="<%= itemID%>">
                        <button type="submit" class="btn">Make Payment</button>
                    </form>



                    <br>
                    <a href="buyerDashboard.jsp" class="btn">Back to Dashboard</a>
                </div>
            </div>
        </div>
    </body>
</html>
