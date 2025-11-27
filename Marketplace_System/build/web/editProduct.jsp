<%-- 
    Document : editProduct
    Created on : Nov 25, 2025
    Author : USER
--%>

<%@page import="java.math.BigDecimal"%>
<%@page import="java.sql.*"%>
<%@page import="javax.servlet.http.HttpSession"%>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>📝 Edit Product Listing</title>
        <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
        <style>
            :root {
                --primary-color: #4a4e69; /* Darker Blue/Purple */
                --secondary-color: #ad79ff; /* Brighter accent */
                --background-color: #f7f7f7;
                --card-background: #ffffff;
                --text-color: #333333;
                --shadow-light: 0 8px 20px rgba(0, 0, 0, 0.1);
                --border-radius: 12px;
            }

            body {
                font-family: 'Poppins', sans-serif;
                background: var(--background-color);
                margin: 0;
                padding: 0;
                color: var(--text-color);
            }

            .container {
                max-width: 750px;
                margin: 50px auto;
                padding: 40px;
                background: var(--card-background);
                border-radius: var(--border-radius);
                box-shadow: var(--shadow-light);
            }

            h1 {
                text-align: center;
                color: var(--primary-color);
                margin-bottom: 30px;
                font-weight: 700;
                font-size: 2rem;
                display: flex;
                align-items: center;
                justify-content: center;
            }
            h1 i {
                margin-right: 10px;
                color: var(--secondary-color);
            }

            form .form-group {
                margin-bottom: 20px;
            }

            form label {
                display: block;
                font-weight: 600;
                margin-bottom: 8px;
                color: var(--primary-color);
                font-size: 0.95rem;
            }

            form input[type="text"],
            form input[type="number"],
            form textarea,
            form select,
            form input[type="file"] {
                width: 100%;
                padding: 12px 15px;
                border-radius: 8px;
                border: 1px solid #ddd;
                font-size: 1rem;
                box-sizing: border-box;
                transition: border-color 0.3s ease, box-shadow 0.3s ease;
                background-color: #fafafa;
            }

            form textarea {
                resize: vertical;
            }

            form input[type="number"]::-webkit-inner-spin-button, 
            form input[type="number"]::-webkit-outer-spin-button { 
                -webkit-appearance: none;
                margin: 0;
            }
            form input[type="number"] {
                -moz-appearance: textfield;
            }

            form input:focus,
            form textarea:focus,
            form select:focus {
                border-color: var(--secondary-color);
                box-shadow: 0 0 0 3px rgba(173, 121, 255, 0.3);
                outline: none;
                background-color: #fff;
            }

            form input[type="submit"] {
                margin-top: 30px;
                background: var(--secondary-color);
                color: #fff;
                font-size: 1.1rem;
                padding: 14px;
                border: none;
                border-radius: 10px;
                cursor: pointer;
                transition: all 0.3s ease;
                width: 100%;
                font-weight: 600;
                box-shadow: 0 4px 10px rgba(173, 121, 255, 0.4);
            }

            form input[type="submit"]:hover {
                background: #a36cfc;
                transform: translateY(-2px);
                box-shadow: 0 6px 15px rgba(173, 121, 255, 0.5);
            }

            .back-link {
                display: inline-flex;
                align-items: center;
                margin-top: 25px;
                text-decoration: none;
                color: var(--primary-color);
                font-weight: 600;
                transition: color 0.3s ease;
                font-size: 0.95rem;
            }
            .back-link i {
                margin-right: 5px;
            }

            .back-link:hover {
                color: var(--secondary-color);
                text-decoration: none;
            }

            .price-input-wrapper {
                position: relative;
            }
            .price-input-wrapper::before {
                content: 'RM';
                position: absolute;
                left: 15px;
                top: 50%;
                transform: translateY(-50%);
                color: #888;
                font-size: 1rem;
            }
            .price-input {
                padding-left: 30px !important;
            }

            @media (max-width: 768px) {
                .container {
                    margin: 20px;
                    padding: 20px;
                }
            }
        </style>
    </head>
    <body>
        <%
            // --- JSP Scriptlet: Authorization and Data Loading (Logic remains unchanged) ---
            if (session == null) {
                session = request.getSession(false);
            }
            if (session == null || session.getAttribute("studentID") == null) {
                response.sendRedirect(request.getContextPath() + "/login.html");
                return;
            }

            String sellerID = (String) session.getAttribute("studentID");
            String itemIDStr = request.getParameter("itemID");
            if (itemIDStr == null) {
                response.sendRedirect(request.getContextPath() + "/sellerDashboard.jsp");
                return;
            }

            int itemID = 0;
            try {
                itemID = Integer.parseInt(itemIDStr);
            } catch (NumberFormatException e) {
                response.sendRedirect(request.getContextPath() + "/sellerDashboard.jsp");
                return;
            }

            // Load product details
            String title = "", description = "", category = "", condition = "", status = "";
            BigDecimal price = BigDecimal.ZERO;
            int quantity = 0;

            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                Class.forName("org.apache.derby.jdbc.ClientDriver"); // or MySQL
                conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

                String query = "SELECT * FROM ITEMS WHERE itemID = ? AND studentID = ?";
                ps = conn.prepareStatement(query);
                ps.setInt(1, itemID);
                ps.setString(2, sellerID);
                rs = ps.executeQuery();

                if (rs.next()) {
                    title = rs.getString("title");
                    description = rs.getString("description");
                    price = rs.getBigDecimal("price");
                    category = rs.getString("category");
                    condition = rs.getString("condition");
                    quantity = rs.getInt("quantity");
                    status = rs.getString("status");
                } else {
                    // Item not found or doesn't belong to the seller
                    response.sendRedirect(request.getContextPath() + "/sellerDashboard.jsp?error=unauthorized");
                    return;
                }

            } catch (Exception e) {
                out.println("<div class='container' style='color: red;'><h1>Database Error</h1><p>Could not load product details: " + e.getMessage() + "</p></div>");
                return; // Stop processing the rest of the page on DB error
            } finally {
                // Ensure resources are closed safely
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
        <div class="container">
            <h1><i class="fas fa-pencil-alt"></i> Edit Product Listing</h1>
            <p style="text-align: center; color: #888; margin-top: -20px; margin-bottom: 30px;">Item ID: <%=itemID%></p>

            <form method="post" action="<%=request.getContextPath()%>/updateProduct" enctype="multipart/form-data">
                <input type="hidden" name="itemID" value="<%=itemID%>">

                <div class="form-group">
                    <label for="title">Title:</label>
                    <input type="text" id="title" name="title" value="<%=title%>" required>
                </div>

                <div class="form-group">
                    <label for="description">Description:</label>
                    <textarea id="description" name="description" rows="6"><%=description%></textarea>
                </div>

                <div class="form-group">
                    <label for="price">Price ($):</label>
                    <div class="price-input-wrapper">
                        <input type="number" id="price" name="price" value="<%=price%>" required step="0.01" min="0" class="price-input">
                    </div>
                </div>

                <div class="form-group">
                    <label for="category">Category:</label>
                    <input type="text" id="category" name="category" value="<%=category%>" required>
                </div>

                <div class="form-group">
                    <label for="condition">Condition:</label>
                    <select id="condition" name="condition" required>
                        <option value="NEW" <%= condition.equals("NEW") ? "selected" : ""%>>NEW (Unused, unopened)</option>
                        <option value="LIKE_NEW" <%= condition.equals("LIKE_NEW") ? "selected" : ""%>>LIKE NEW (Excellent condition, minor use)</option>
                        <option value="PRELOVED" <%= condition.equals("PRELOVED") ? "selected" : ""%>>PRELOVED (Good condition, typical wear)</option>
                        <option value="USED" <%= condition.equals("USED") ? "selected" : ""%>>USED (Acceptable condition, noticeable wear)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="quantity">Quantity:</label>
                    <input type="number" id="quantity" name="quantity" value="<%=quantity%>" required min="1">
                </div>

                <div class="form-group">
                    <label for="status">Listing Status:</label>
                    <select id="status" name="status" required>
                        <option value="AVAILABLE" <%= status.equals("AVAILABLE") ? "selected" : ""%>>AVAILABLE (For Sale)</option>
                        <option value="RESERVED" <%= status.equals("RESERVED") ? "selected" : ""%>>RESERVED (Hold for a buyer)</option>
                        <option value="SOLD" <%= status.equals("SOLD") ? "selected" : ""%>>SOLD (Off the market)</option>
                        <option value="EXPIRED" <%= status.equals("EXPIRED") ? "selected" : ""%>>EXPIRED (Listing ended)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="image">Replace Image (optional):</label>
                    <input type="file" id="image" name="image" accept="image/*">
                    <small style="color: #888;">Leave blank to keep the existing product image.</small>
                </div>

                <input type="submit" value="Save Changes">
            </form>

            <a class="back-link" href="<%=request.getContextPath()%>/sellerDashboard.jsp">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>

    </body>
</html>