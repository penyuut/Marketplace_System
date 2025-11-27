<%-- 
    Document   : deleteProduct
    Created on : Nov 25, 2025, 10:59:48 AM
    Author     : USER
--%>
<%@page import="javax.servlet.http.HttpSession"%>
<%@page import="java.sql.Connection, java.sql.DriverManager, java.sql.PreparedStatement"%>
<%@page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // Session check
    if (session == null) {
        session = request.getSession(false);
    }
    if (session == null || session.getAttribute("studentID") == null) {
        response.sendRedirect(request.getContextPath() + "/login.html");
        return;
    }

    // Define sellerID first
    String sellerID = (String) session.getAttribute("studentID");

    // Get itemID
    String itemIDStr = request.getParameter("itemID");
    if (itemIDStr == null) {
        response.sendRedirect(request.getContextPath() + "/sellerDashboard.jsp");
        return;
    }
    int itemID = Integer.parseInt(itemIDStr);

    // Handle POST to delete the product
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

            String sql = "DELETE FROM ITEMS WHERE itemID = ? AND studentID = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, itemID);
            ps.setString(2, sellerID); // now it is defined!
            int rows = ps.executeUpdate();

            if (rows > 0) {
                response.sendRedirect("sellerDashboard.jsp");
            } else {
                out.println("<p style='color:red;'>Failed to delete product. It may belong to another seller or does not exist.</p>");
            }

        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        } finally {
            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception e) {
            }
            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (Exception e) {
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Delete Product</title>
        <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap" rel="stylesheet">
        <style>
            body {
                font-family: 'Roboto', sans-serif;
                background: #f0f4f8;
                margin: 0;
                padding: 0;
            }

            .container {
                max-width: 500px;
                margin: 100px auto;
                padding: 30px 40px;
                background: #fff;
                border-radius: 15px;
                box-shadow: 0 10px 25px rgba(0,0,0,0.1);
                text-align: center;
            }

            h1 {
                color: #e53935;
                margin-bottom: 20px;
            }

            p {
                color: #555;
                font-size: 16px;
            }

            form {
                margin-top: 30px;
            }

            .btn {
                display: inline-block;
                padding: 12px 25px;
                margin: 10px 5px;
                border-radius: 10px;
                border: none;
                font-size: 16px;
                cursor: pointer;
                transition: all 0.3s ease;
                text-decoration: none;
                color: #fff;
            }

            .btn-delete {
                background: linear-gradient(135deg, #e53935, #d32f2f);
            }

            .btn-delete:hover {
                background: linear-gradient(135deg, #d32f2f, #e53935);
                transform: translateY(-2px);
            }

            .btn-cancel {
                background: linear-gradient(135deg, #667eea, #764ba2);
            }

            .btn-cancel:hover {
                background: linear-gradient(135deg, #764ba2, #667eea);
                transform: translateY(-2px);
            }

            @media (max-width: 500px) {
                .container {
                    margin: 50px 20px;
                    padding: 20px;
                }

                .btn {
                    width: 100%;
                    margin: 10px 0;
                }
            }
        </style>
    </head>
    <body>

        <div class="container">
            <h1>Delete Product</h1>
            <p>Are you sure you want to delete this product?</p>

            <form method="post" action="<%=request.getContextPath()%>/deleteProduct">
                <input type="hidden" name="itemID" value="<%=itemID%>">
                <button type="submit" class="btn btn-delete">Yes, Delete</button>
                <a href="<%=request.getContextPath()%>/sellerDashboard.jsp" class="btn btn-cancel">Cancel</a>
            </form>
        </div>
    </body>
</html>
