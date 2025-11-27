<%-- 
    Document : sellerPaymentDetail
    Created on : Nov 25, 2025
    Author : USER
--%>

<%@page import="java.sql.*"%>
<%@page import="javax.servlet.http.HttpSession"%>
<%@page contentType="text/html;charset=UTF-8" language="java"%>
<!DOCTYPE html>
<html>
<head>
    <title>💳 Seller Payment Details</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        /* Same CSS as before... */
        body { font-family: 'Poppins', sans-serif; background: #f7f7f7; margin:0; padding:0; color:#333; }
        .container { max-width:650px; margin:50px auto; padding:40px; background:#fff; border-radius:12px; box-shadow:0 8px 20px rgba(0,0,0,0.1); }
        h1 { text-align:center; color:#4a4e69; margin-bottom:30px; font-weight:700; }
        form { display:flex; flex-direction:column; }
        .form-group { margin-bottom:20px; }
        label { display:block; font-weight:600; margin-bottom:8px; color:#4a4e69; }
        input[type="text"], input[type="file"] { padding:12px 15px; border-radius:8px; border:1px solid #ddd; width:100%; background:#fafafa; }
        input[type="submit"] { margin-top:25px; padding:14px; border:none; border-radius:10px; background:#ad79ff; color:#fff; font-weight:600; cursor:pointer; font-size:1.1rem; }
        .qr-display-area { margin-top:15px; padding:15px; border:1px dashed #ccc; border-radius:8px; text-align:center; background:#fcfcfc; }
        img.qr-preview { width:150px; height:150px; object-fit:contain; margin-top:10px; border:4px solid #4a4e69; border-radius:10px; }
        .back-link { display:inline-flex; align-items:center; margin-bottom:25px; text-decoration:none; color:#4a4e69; font-weight:600; }
        .back-link i { margin-right:5px; }
    </style>
</head>
<body>
<%
   
    if (session == null || session.getAttribute("studentID") == null) {
        response.sendRedirect("login.html");
        return;
    }
    String sellerID = (String) session.getAttribute("studentID");

    String sellerName = "";
    String bankName = "";
    boolean hasData = false;
    String message = "";

    if (session.getAttribute("msg") != null) {
        message = (String) session.getAttribute("msg");
        session.removeAttribute("msg");
    }

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

        ps = conn.prepareStatement("SELECT sellerName, bankName FROM SELLER_PAYMENT_INFO WHERE sellerID = ?");
        ps.setString(1, sellerID);
        rs = ps.executeQuery();

        if (rs.next()) {
            sellerName = rs.getString("sellerName");
            bankName = rs.getString("bankName");
            hasData = true;
        }
    } catch (Exception e) {
        out.println("<div class='container' style='color:red;'><h1>DB Error</h1><p>"+e.getMessage()+"</p></div>");
        return;
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(ps != null) ps.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>

<div class="container">
    <a class="back-link" href="sellerDashboard.jsp"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
    <h1><i class="fas fa-money-check-alt"></i> Payment Setup</h1>

    <% if(!message.isEmpty()) { %>
        <div style="text-align:center;padding:15px;margin-bottom:25px;background:#d4edda;color:#155724;border-radius:8px;border:1px solid #c3e6cb;">
            <i class="fas fa-check-circle"></i> <%= message %>
        </div>
    <% } %>

    <form action="updatePaymentInfo" method="post" enctype="multipart/form-data">
        <div class="form-group">
            <label for="sellerName">Account Holder Name</label>
            <input type="text" id="sellerName" name="sellerName" value="<%=sellerName%>" required>
        </div>

        <div class="form-group">
            <label for="bankName">Bank Name / E-Wallet Provider</label>
            <input type="text" id="bankName" name="bankName" value="<%=bankName%>" required>
        </div>

        <div class="form-group">
            <label for="bankQR">Upload Payment QR Code</label>
            <input type="file" id="bankQR" name="bankQR" accept="image/*" <%= hasData ? "" : "required" %>>
            <% if(hasData) { %>
                <div class="qr-display-area">
                    <p style="margin:0;font-weight:600;">Current QR Code:</p>
                    <img src="getQR?sellerID=<%= sellerID %>" 
     alt="Bank QR"
     style="width:200px; height:auto; border:1px solid #ccc; border-radius:10px;">

                </div>
            <% } %>
        </div>

        <input type="submit" value="<%= hasData ? "Update Details" : "Save Details" %>">
    </form>
</div>
</body>
</html>
