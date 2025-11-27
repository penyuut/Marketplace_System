<%-- 
    Document   : buyerOrders
    Created on : Nov 27, 2025, 10:15:09 AM
    Author     : USER
--%>

<%@page import="java.sql.*"%>
<%@page import="java.util.Base64"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>My Orders</title>
        <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap" rel="stylesheet">
        <style>
            body {
                font-family: 'Roboto', sans-serif;
                background-color: #f4f7f6;
                padding: 20px;
                margin: 0;
            }

            .container {
                max-width: 1100px;
                margin: 20px auto;
                background: #fff;
                padding: 30px;
                border-radius: 12px;
                box-shadow: 0 10px 30px rgba(0,0,0,0.08);
            }

            h2 {
                margin: 0 0 20px;
                color: #333;
                font-size: 28px;
            }

            /* Order Card */
            .order-card {
                display: flex;
                gap: 20px;
                border: 1px solid #e0e0e0;
                border-radius: 10px;
                padding: 15px;
                margin-bottom: 20px;
                background: #fff;
                transition: box-shadow 0.3s;
            }

            .order-card:hover {
                box-shadow: 0 6px 14px rgba(0,0,0,0.08);
            }

            .order-image img {
                width: 140px;
                height: 140px;
                border-radius: 10px;
                object-fit: cover;
                border: 1px solid #ddd;
            }

            .order-details {
                flex: 1;
            }

            .order-details h3 {
                margin: 0;
                font-size: 20px;
                color: #444;
            }

            .order-details p {
                margin: 6px 0;
                color: #666;
            }

            /* Status Styling */
            .status {
                display: inline-block;
                padding: 6px 12px;
                font-weight: bold;
                border-radius: 20px;
                color: #fff;
                font-size: 14px;
            }

            .PREPARING { background: #f1c40f; }
            .DELIVERING { background: #3498db; }
            .DELIVERED { background: #2ecc71; }

            /* Back Button */
            .back-btn {
                display: inline-block;
                padding: 10px 20px;
                background: #4a4e69;
                color: white;
                text-decoration: none;
                border-radius: 25px;
                font-weight: bold;
                margin-bottom: 20px;
                transition: background 0.3s;
            }

            .back-btn:hover {
                background: #3b3e56;
            }
        </style>
    </head>
    <body>

        <div class="container">
            <a href="buyerDashboard.jsp" class="back-btn">⬅ Back to Dashboard</a>
            <h2>📦 My Orders</h2>

            <%
                String studentID = (String) session.getAttribute("studentID");
                if (studentID == null) {
                    out.println("<p style='color:red;'>Session expired. Please log in again.</p>");
                    return;
                }

                Connection conn = null;
                PreparedStatement ps = null;
                ResultSet rs = null;

                try {
                    Class.forName("org.apache.derby.jdbc.ClientDriver");
                    conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

                    // JOIN ORDERS + ITEMS
                    String sql
                            = "SELECT O.ORDERID, O.ORDERDATE, O.ORDERSTATUS, O.TOTALAMOUNT, "
                            + "I.TITLE, I.PRICE, I.IMAGE "
                            + "FROM ORDERS O "
                            + "JOIN ITEMS I ON O.ITEMID = I.ITEMID "
                            + "WHERE O.BUYERID = ? "
                            + "ORDER BY O.ORDERDATE DESC";

                    ps = conn.prepareStatement(sql);
                    ps.setString(1, studentID);
                    rs = ps.executeQuery();

                    boolean hasOrders = false;

                    while (rs.next()) {
                        hasOrders = true;

                        int orderID = rs.getInt("ORDERID");
                        String title = rs.getString("TITLE");
                        double price = rs.getDouble("PRICE");
                        String date = rs.getString("ORDERDATE");
                        String status = rs.getString("ORDERSTATUS");

                        String imgData = "images/no-image.jpg";
                        byte[] imgBytes = rs.getBytes("IMAGE");

                        if (imgBytes != null) {
                            imgData = "data:image/jpeg;base64,"
                                    + Base64.getEncoder().encodeToString(imgBytes);
                        }
            %>

            <!-- Order Card -->
            <div class="order-card">
                <div class="order-image">
                    <img src="<%= imgData%>">
                </div>
                <div class="order-details">
                    <h3><%= title%></h3>
                    <p><strong>Order ID:</strong> <%= orderID%></p>
                    <p><strong>Price:</strong> RM <%= String.format("%.2f", price)%></p>
                    <p><strong>Date:</strong> <%= date%></p>
                    <p><strong>Status:</strong>
                        <span class="status <%= status%>"><%= status%></span>
                    </p>
                </div>
            </div>

            <%
                    } // end while loop

                    if (!hasOrders) {
                        out.println("<p>You have no orders yet.</p>");
                    }

                } catch (Exception e) {
                    out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
                } finally {
                    if (rs != null) {
                        try {
                            rs.close();
                        } catch (Exception ex) {
                        }
                    }
                    if (ps != null) {
                        try {
                            ps.close();
                        } catch (Exception ex) {
                        }
                    }
                    if (conn != null) {
                        try {
                            conn.close();
                        } catch (Exception ex) {
                        }
                    }
                }
            %>

        </div>

    </body>
</html>
