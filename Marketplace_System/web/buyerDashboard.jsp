<%-- 
    Document   : buyerDashboard
    Created on : Nov 25, 2025, 7:55:14 AM
    Author     : USER
--%>

<%-- 
    Document   : buyerDashboard
    Created on : Nov 25, 2025, 7:55:14 AM
    Author     : USER
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.Base64"%> <!DOCTYPE html>
<html>
    <head>
        <title>Buyer Dashboard</title>
        <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap" rel="stylesheet">
        <style>
            /* Reset for better consistency */
            * {
                box-sizing: border-box;
            }

            /* Enhanced styling for the dashboard */
            body {
                font-family: 'Roboto', sans-serif;
                background-color: #f4f7f6; /* Lighter, subtle background */
                padding: 20px;
                margin: 0;
            }

            .container {
                max-width: 1200px;
                margin: 20px auto;
                background: #fff;
                padding: 30px;
                border-radius: 12px;
                box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            }

            /* --- Header/Navigation Section for Cart Button --- */
            .dashboard-header {
                display: flex;
                justify-content: space-between; /* Puts elements on opposite ends */
                align-items: center;
                margin-bottom: 25px;
                padding-bottom: 10px;
                border-bottom: 2px solid #eee; /* Separator line */
            }

            .dashboard-header h2 {
                color: #333;
                margin: 0;
                font-size: 28px;
            }

            /* Cart Button Style */
            .go-to-cart {
                padding: 10px 20px;
                background: #ff6b6b; /* A more common 'action' color (like a shopping cart) */
                color: white;
                text-decoration: none;
                border-radius: 25px; /* Pill shape */
                font-weight: 700;
                transition: background 0.3s, transform 0.2s;
            }
            .go-to-cart:hover {
                background: #ff4757;
                transform: translateY(-2px);
                box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            }

            /* --- Product Grid Styling (using modern CSS Grid) --- */
            .products {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); /* Responsive 3-column+ grid */
                gap: 20px; /* Space between products */
            }

            .product {
                border: 1px solid #e0e0e0;
                border-radius: 8px;
                overflow: hidden; /* Ensures image corners match product card corners */
                box-shadow: 0 4px 12px rgba(0,0,0,0.05);
                transition: transform 0.3s, box-shadow 0.3s;
                background: #fff;
                display: flex;
                flex-direction: column;
            }

            .product:hover {
                transform: translateY(-5px); /* Lift effect on hover */
                box-shadow: 0 8px 16px rgba(0,0,0,0.1);
            }

            .product-content {
                padding: 15px;
                flex-grow: 1; /* Makes sure the content section takes available space */
                display: flex;
                flex-direction: column;
            }

            .product img {
                width: 100%;
                height: 200px; /* Fixed height for consistent image size */
                object-fit: cover; /* Ensures image fills the space without distortion */
                display: block;
                border-bottom: 1px solid #eee;
            }

            .product h3 {
                font-size: 1.2em;
                margin: 0 0 10px 0;
                color: #4a4a4a;
            }
            .product p {
                font-size: 1.1em;
                font-weight: 700;
                color: #2ecc71; /* Green color for price is commonly used */
                margin: 5px 0 15px 0;
            }

            /* Detail Button Style */
            .view-detail {
                display: block; /* Make button full width of the product card content */
                width: 100%;
                text-align: center;
                padding: 10px;
                background: #3498db; 
                color: white;
                text-decoration: none;
                border-radius: 5px;
                transition: background 0.3s;
                margin-top: auto; /* Pushes the button to the bottom of the card */
            }
            .view-detail:hover {
                background: #2980b9;
            }

            /* Orders / Delivery Status Button */
            .go-to-orders {
                padding: 10px 20px;
                background: #1e90ff; /* Blue color for delivery tracking */
                color: white;
                text-decoration: none;
                border-radius: 25px;
                font-weight: 700;
                margin-right: 10px;
                transition: background 0.3s, transform 0.2s;
            }
            .go-to-orders:hover {
                background: #187bcd;
                transform: translateY(-2px);
                box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            }

            h3.browse-header {
                font-size: 24px;
                color: #555;
                margin-top: 0;
                margin-bottom: 20px;
            }
        </style>
    </head>
    <body>

        <div class="container">

            <div class="dashboard-header">
                <h2>Buyer Dashboard</h2>
                <a href="buyerOrders.jsp" class="go-to-orders">📦 My Orders</a>
                <a href="viewCart.jsp" class="go-to-cart">🛒 Go to Cart</a>
            </div>

            <h3 class="browse-header">Browse Available Products</h3>

            <div class="products">
                <%
                    // Database connection setup for Derby
                    String url = "jdbc:derby://localhost:1527/MarketDB"; // Derby connection string
                    String user = "app"; // Database username
                    String password = "app"; // Database password

                    Connection conn = null;
                    PreparedStatement stmt = null;
                    ResultSet rs = null;

                    try {
                        Class.forName("org.apache.derby.jdbc.ClientDriver"); // Derby JDBC Driver
                        conn = DriverManager.getConnection(url, user, password);
                        String sql = "SELECT itemID, title, description, price, image FROM ITEMS WHERE status='AVAILABLE'";
                        stmt = conn.prepareStatement(sql);
                        rs = stmt.executeQuery();

                        while (rs.next()) {
                            int itemID = rs.getInt("itemID");
                            String title = rs.getString("title");
                            // Use Java 8 Base64 class for encoding
                            String imgSrc = "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(rs.getBytes("image"));
                            double price = rs.getDouble("price");
                %>
                <div class="product">
                    <img src="<%= imgSrc%>" alt="<%= title%>">
                    <div class="product-content">
                        <h3><%= title%></h3>
                        <p>Price: RM<%= String.format("%.2f", price)%></p>
                        <a href="productDetail.jsp?itemID=<%= itemID%>" class="view-detail">View Detail</a>
                    </div>
                </div>
                <%
                        }
                    } catch (SQLException e) {
                        e.printStackTrace(); // Print SQL exceptions
                        out.println("<p>Error retrieving products: " + e.getMessage() + "</p>");
                    } catch (Exception e) {
                        e.printStackTrace(); // Print other exceptions
                        out.println("<p>An unexpected error occurred: " + e.getMessage() + "</p>");
                    } finally {
                        // Close resources
                        if (rs != null) {
                            try {
                                rs.close();
                            } catch (SQLException e) {
                                e.printStackTrace();
                            }
                        }
                        if (stmt != null) {
                            try {
                                stmt.close();
                            } catch (SQLException e) {
                                e.printStackTrace();
                            }
                        }
                        if (conn != null) {
                            try {
                                conn.close();
                            } catch (SQLException e) {
                                e.printStackTrace();
                            }
                        }
                    }
                %>
            </div>
        </div>

    </body>
</html>




