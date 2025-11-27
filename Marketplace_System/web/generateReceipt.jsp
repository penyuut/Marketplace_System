<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page session="true" %>
<%
    String studentID = request.getParameter("studentID");
    int itemID = Integer.parseInt(request.getParameter("itemID"));
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Payment Receipt</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f7f7f7;
            margin: 0;
            padding: 20px;
        }
        .receipt-container {
            max-width: 600px;
            margin: 50px auto;
            background-color: #fff;
            border-radius: 10px;
            padding: 30px;
            box-shadow: 0px 0px 15px rgba(0,0,0,0.1);
        }
        h2 {
            text-align: center;
            color: #333;
        }
        .receipt-details {
            margin-top: 20px;
        }
        .receipt-details p {
            font-size: 16px;
            line-height: 1.5;
        }
        .status {
            margin-top: 20px;
            font-weight: bold;
            color: #d35400; /* Pending color */
        }
        .btn-back {
            display: inline-block;
            margin-top: 30px;
            padding: 10px 20px;
            background-color: #3498db;
            color: #fff;
            text-decoration: none;
            border-radius: 5px;
        }
        .btn-back:hover {
            background-color: #2980b9;
        }
    </style>
</head>
<body>
    <div class="receipt-container">
        <%
            try {
                Class.forName("org.apache.derby.jdbc.ClientDriver");
                conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");
                String sql = "SELECT P.amount, P.paymentDate, I.title FROM PAYMENT P JOIN ITEMS I ON P.itemID=I.itemID WHERE P.studentID=? AND P.itemID=? ORDER BY P.paymentDate DESC FETCH FIRST 1 ROWS ONLY";
                ps = conn.prepareStatement(sql);
                ps.setString(1, studentID);
                ps.setInt(2, itemID);
                rs = ps.executeQuery();
                if (rs.next()) {
                    double amount = rs.getDouble("amount");
                    Timestamp date = rs.getTimestamp("paymentDate");
                    String title = rs.getString("title");
        %>
        <h2>Payment Receipt</h2>
        <div class="receipt-details">
            <p><strong>Student ID:</strong> <%= studentID %></p>
            <p><strong>Product:</strong> <%= title %></p>
            <p><strong>Amount:</strong> RM <%= amount %></p>
            <p><strong>Payment Date:</strong> <%= new SimpleDateFormat("dd/MM/yyyy HH:mm").format(date) %></p>
            <p class="status">Status: PENDING</p>
        </div>
        <a href="buyerDashboard.jsp" class="btn-back">Back to Dashboard</a>
        <%
                } else {
        %>
        <p>No payment record found.</p>
        <a href="buyerDashboard.jsp" class="btn-back">Back to Dashboard</a>
        <%
                }
            } catch (Exception e) {
                e.printStackTrace();
        %>
        <p>Error loading receipt. Please try again later.</p>
        <a href="buyerDashboard.jsp" class="btn-back">Back to Dashboard</a>
        <%
            } finally {
                if (rs != null) try { rs.close(); } catch(Exception e) {}
                if (ps != null) try { ps.close(); } catch(Exception e) {}
                if (conn != null) try { conn.close(); } catch(Exception e) {}
            }
        %>
    </div>
</body>
</html>
