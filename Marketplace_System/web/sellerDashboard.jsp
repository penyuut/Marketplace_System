<%@page import="java.sql.*"%>
<%@page import="javax.servlet.http.HttpSession"%>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <title>🛍️ Seller Dashboard</title>
        <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
        <style>
            :root {
                --primary-color: #4a4e69 ;  /* Darker Blue/Purple */
                --secondary-color: #ad79ff; /* Brighter accent */
                --background-color: #f7f7f7;
                --card-background: #ffffff;
                --text-color: #333333;
                --shadow-light: 0 4px 12px rgba(0, 0, 0, 0.08);
                --border-radius: 12px;
            }

            body {
                font-family: 'Poppins', sans-serif;
                background: var(--background-color);
                margin: 0;
                padding: 0;
                color: var(--text-color);
            }

            .header-bar {
                background: var(--primary-color);
                color: white;
                padding: 15px 0;
                box-shadow: var(--shadow-light);
                margin-bottom: 30px;
            }

            .container {
                max-width: 1200px;
                margin: 0 auto;
                padding: 20px;
            }

            .header-content {
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            h1 {
                font-weight: 700;
                color: white;
                margin: 0;
                font-size: 1.8rem;
            }

            h2 {
                color: var(--primary-color);
                border-bottom: 2px solid var(--secondary-color);
                padding-bottom: 5px;
                margin-top: 30px;
                margin-bottom: 20px;
                font-weight: 600;
            }

            .action-links {
                display: flex;
                gap: 15px;
            }

            .icon-btn {
                display: inline-flex;
                align-items: center;
                padding: 12px 20px;
                background: var(--secondary-color);
                color: #fff;
                text-decoration: none;
                border-radius: var(--border-radius);
                transition: all 0.3s ease;
                font-weight: 600;
                font-size: 0.95rem;
                box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
            }

            .icon-btn i {
                margin-right: 8px;
            }

            .icon-btn:hover {
                background: #a36cfc;
                transform: translateY(-3px);
                box-shadow: 0 6px 15px rgba(0, 0, 0, 0.2);
            }

            /* Specific Button Styles */
            .primary-action {
                background: var(--primary-color);
            }
            .primary-action:hover {
                background: #5e6484;
            }

            /* Table Styling */
            .product-table-wrapper {
                background: var(--card-background);
                border-radius: var(--border-radius);
                box-shadow: var(--shadow-light);
                overflow: hidden;
                margin-top: 20px;
            }

            table {
                width: 100%;
                border-collapse: collapse;
            }

            th, td {
                padding: 15px;
                text-align: left;
                border-bottom: 1px solid #eeeeee;
            }

            th {
                background: var(--primary-color);
                color: #fff;
                font-weight: 600;
                text-transform: uppercase;
                font-size: 0.85rem;
            }

            tr:nth-child(even) {
                background: #fcfcfc;
            }

            tr:hover {
                background: #eff3ff;
            }

            img.product-image {
                width: 60px;
                height: 60px;
                object-fit: cover;
                border-radius: 6px;
                border: 1px solid #ddd;
            }

            .action-links-cell a {
                color: var(--primary-color);
                text-decoration: none;
                margin-right: 10px;
                font-weight: 600;
                transition: color 0.2s;
            }

            .action-links-cell a:hover {
                color: var(--secondary-color);
            }

            .status-badge {
                display: inline-block;
                padding: 5px 10px;
                border-radius: 5px;
                font-size: 0.75rem;
                font-weight: 700;
            }
            .status-badge.Available {
                background-color: #d4edda;
                color: #155724;
            }
            .status-badge.SoldOut {
                background-color: #f8d7da;
                color: #721c24;
            }
            /* Add more status styles if needed */

            /* Responsive adjustments */
            @media (max-width: 992px) {
                .product-table-wrapper { overflow-x: auto; }
                table { min-width: 800px; }
                .header-content { flex-direction: column; align-items: flex-start; }
                .action-links { margin-top: 15px; flex-wrap: wrap; }
            }
        </style>
    </head>
    <body>
        <%
            // Session and Authorization Check (Logic remains the same, placed before HTML output)
            if (session == null) {
                session = request.getSession(false);
            }
            if (session == null || session.getAttribute("studentID") == null) {
                response.sendRedirect("login.html");
                return;
            }
            String sellerID = (String) session.getAttribute("studentID");
        %>

        <div class="header-bar">
            <div class="container header-content">
                <h1>Welcome Seller!</h1>
                <div class="action-links">
                    <a class="icon-btn" href="sellerPaymentDetail.jsp">
                        <i class="fas fa-credit-card"></i> Payment Details
                    </a>
                    <a class="icon-btn primary-action" href="checkNewPayments.jsp">
                        <i class="fas fa-bell"></i> Check New Orders
                    </a>
                </div>
            </div>
        </div>

        <div class="container">

            <h2><i class="fas fa-boxes"></i> Your Listed Products</h2>
            <a class="icon-btn primary-action" href="addProduct.jsp" style="margin-bottom: 20px;">
                <i class="fas fa-plus-circle"></i> Add New Product
            </a>

            <div class="product-table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>Image</th>
                            <th>Title</th>
                            <th>Price</th>
                            <th>Category</th>
                            <th>Condition</th>
                            <th>Qty</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Connection conn = null;
                            PreparedStatement ps = null;
                            ResultSet rs = null;
                            try {
                                // DB Connection details
                                Class.forName("org.apache.derby.jdbc.ClientDriver");
                                conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");
                                String query = "SELECT itemID, title, price, category, condition, quantity, status, image FROM ITEMS WHERE studentID = ?";
                                ps = conn.prepareStatement(query);
                                ps.setString(1, sellerID);
                                rs = ps.executeQuery();

                                while (rs.next()) {
                                    int id = rs.getInt("itemID");
                                    String status = rs.getString("status");
                        %>
                        <tr>
                            <td>
                                <%
                                    Blob blob = rs.getBlob("image");
                                    if (blob != null) {
                                %>
                                <img src="<%=request.getContextPath()%>/itemImage?itemID=<%=id%>" alt="Product Image" class="product-image"/>
                                <% } else {
                                        out.print("<i class='fas fa-image' style='font-size: 30px; color: #ccc;'></i>");
                                    }%>
                            </td>
                            <td><%= rs.getString("title")%></td>
                            <td>RM<%= rs.getBigDecimal("price")%></td>
                            <td><%= rs.getString("category")%></td>
                            <td><%= rs.getString("condition")%></td>
                            <td><%= rs.getInt("quantity")%></td>
                            <td><span class="status-badge <%= status.replaceAll("\\s+", "")%>"><%= status%></span></td>
                            <td class="action-links-cell">
                                <a href="editProduct.jsp?itemID=<%=id%>" title="Edit Product"><i class="fas fa-edit"></i> Edit</a>
                                <a href="deleteProduct.jsp?itemID=<%=id%>" onclick="return confirm('Are you sure you want to delete <%= rs.getString("title")%>?');" title="Delete Product" style="color: #dc3545;">
                                    <i class="fas fa-trash-alt"></i> Delete
                                </a>
                            </td>
                        </tr>
                        <%
                                }
                            } catch (Exception e) {
                                out.println("<tr><td colspan='8' style='color: red; text-align: center;'>Error loading products: " + e.getMessage() + "</td></tr>");
                            } finally {
                                // Clean up resources
                                try {
                                    if (rs != null) {
                                        rs.close();
                                    }
                                } catch (SQLException e) {
                                    /* ignore */ }
                                try {
                                    if (ps != null) {
                                        ps.close();
                                    }
                                } catch (SQLException e) {
                                    /* ignore */ }
                                try {
                                    if (conn != null) {
                                        conn.close();
                                    }
                                } catch (SQLException e) {
                                    /* ignore */ }
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>