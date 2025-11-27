<%-- 
    Document   : checkout
    Created on : Nov 26, 2025, 7:21:59 AM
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

    String action = request.getParameter("action");
    String[] quantities = request.getParameterValues("quantity[]");
    String[] cartItemIDs = request.getParameterValues("cartItemID[]"); // CRITICAL FIX: Array name

    Connection conn = null;
    PreparedStatement ps = null, ps2 = null, psDisplay = null;
    ResultSet rs = null, rs2 = null, rsDisplay = null;
    double grandTotal = 0;

    try {
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB", "app", "app");

        // ===== Step 0: Handle Quantity Update (Only if 'update' action is submitted) =====
        if ("update".equals(action) && quantities != null && cartItemIDs != null) {
            String updateSQL = "UPDATE CART_ITEMS SET quantity=? WHERE cartItemID=?";
            PreparedStatement psUpdate = conn.prepareStatement(updateSQL);

            for (int i = 0; i < quantities.length; i++) {
                int qty = Integer.parseInt(quantities[i]);
                int cartItemID = Integer.parseInt(cartItemIDs[i]);
                psUpdate.setInt(1, qty);
                psUpdate.setInt(2, cartItemID);
                psUpdate.addBatch();
            }
            psUpdate.executeBatch();
            psUpdate.close();

            // Redirect to itself to clear parameters and show updated quantities/total
            response.sendRedirect("checkout.jsp");
            return;
        }

        // =================================================================================
        // STEP 1: Fetch cart items for display (Runs if no update was performed or after update)
        // =================================================================================
        String sqlCartDisplay = "SELECT CI.cartItemID, CI.itemID, CI.quantity, I.title, I.price, I.image, "
                + "I.studentID AS sellerID "
                + "FROM CART C "
                + "JOIN CART_ITEMS CI ON C.cartID = CI.cartID "
                + "JOIN ITEMS I ON CI.itemID = I.itemID "
                + "WHERE C.studentID=? AND CI.isActive=TRUE";

        psDisplay = conn.prepareStatement(sqlCartDisplay, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
        psDisplay.setString(1, studentID);
        rsDisplay = psDisplay.executeQuery();

    } catch (Exception e) {
        out.println("<p style='color:red;'>Error in Java Block: " + e.getMessage() + "</p>");
        // Set rsDisplay to null to skip rendering if an error occurred
        rsDisplay = null;
    }
%>


<!DOCTYPE html>
<html>
    <head>
        <title>Checkout</title>
        <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
        <style>
            body { font-family:'Poppins',sans-serif; background:#f2f4f8; padding:20px; }
            .container { max-width:900px; margin:auto; background:#fff; padding:30px; border-radius:12px; box-shadow:0 5px 20px rgba(0,0,0,0.1); }
            table { width:100%; border-collapse:collapse; margin-top:20px; }
            th,td { padding:12px; border-bottom:1px solid #ddd; text-align:center; }
            th { background:#4a6cf7; color:#fff; }
            img { border-radius:8px; }
            .qr-box { margin-top:20px; padding:20px; border:1px dashed #aaa; border-radius:12px; background:#fafafa; text-align:center; }
            .qr-box img { width:180px; border-radius:12px; border:3px solid #4a6cf7; }
            .btn { padding:12px 20px; background:#4CAF50; color:#fff; border:none; text-decoration:none; border-radius:10px; font-weight:600; cursor:pointer; }
            .btn:hover { background:#3e8e41; }
            /* Minor style to make quantity input look better */
            .qty-input { width: 60px; text-align: center; border: 1px solid #ccc; border-radius: 5px; padding: 5px 2px;}
        </style>
    </head>
    <body>

        <div class="container">
            <h2>🛒 Checkout</h2>

            <%
                boolean hasItems = false;
                String sellerID = "";

                if (rsDisplay == null) {
                    // Error message already printed in the try-catch block above
                } else if (!rsDisplay.isBeforeFirst()) {
                    out.println("<p>Your cart is empty.</p>");
                } else {
                    // Start the form
            %>

            <form action="checkout.jsp" method="post" enctype="multipart/form-data">
                <table>
                    <tr>
                        <th>Item</th>
                        <th>Image</th>
                        <th>Price</th>
                        <th>Quantity</th> <%-- Quantity Header --%>
                        <th>Total</th>
                    </tr>

                    <%
                        // Loop through items for display
                        while (rsDisplay.next()) {
                            hasItems = true;
                            sellerID = rsDisplay.getString("sellerID");
                            int cartItemID = rsDisplay.getInt("cartItemID"); // Get the correct ID!
                            int qty = rsDisplay.getInt("quantity");
                            double price = rsDisplay.getDouble("price");
                            double total = price * qty;
                            grandTotal += total;

                            byte[] imgBytes = rsDisplay.getBytes("image");
                            String imgSrc = imgBytes != null
                                    ? "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(imgBytes)
                                    : "images/no-image.png";
                    %>
                    <tr>
                        <td><%= rsDisplay.getString("title")%></td>
                        <td><img src="<%= imgSrc%>" style="width:80px;height:80px;object-fit:cover;"></td>
                        <td>RM <%= String.format("%.2f", price)%></td>

                        >
                        <td>
                            <%= qty%> <!-- Display quantity as plain text -->

                            <input type="hidden" name="cartItemID[]" value="<%= cartItemID%>"> <!-- Keep hidden ID for processing -->
                        </td>


                        <td>RM <%= String.format("%.2f", total)%></td>
                    </tr>

                    <%
                        } // end while
                    %>

                    <tr>
                        <th colspan="4">Grand Total</th>
                        <th>RM <%= String.format("%.2f", grandTotal)%></th>
                    </tr>
                </table>

                <%
                    // ===================
                    // STEP 2: GET SELLER PAYMENT DETAILS (Requires conn to be open)
                    // ===================
                    String sellerName = "";
                    String bankName = "";

                    // Re-fetch seller info (only possible if hasItems is true)
                    if (hasItems && conn != null) {
                        String sqlSeller = "SELECT sellerName, bankName FROM SELLER_PAYMENT_INFO WHERE sellerID=?";
                        ps2 = conn.prepareStatement(sqlSeller);
                        ps2.setString(1, sellerID);
                        rs2 = ps2.executeQuery();

                        if (rs2.next()) {
                            sellerName = rs2.getString("sellerName");
                            bankName = rs2.getString("bankName");
                        }
                    }
                %>

                <h3>💳 Payment Information</h3>

                <div class="qr-box">
                    <p><strong>Seller:</strong> <%= sellerName%></p>
                    <p><strong>Bank / E-Wallet:</strong> <%= bankName%></p>
                    <p><strong>Scan to Pay:</strong></p>

                    <img src="getQR?sellerID=<%= sellerID%>" alt="QR Code">
                </div>

                <input type="hidden" name="grandTotal" value="<%= grandTotal%>">

                <label><b>Upload Transfer Receipt:</b></label><br>
                <input type="file" name="paymentProof" accept="image/*,application/pdf" required><br><br>

                <button type="submit" name="action" value="submitPayment" class="btn">Submit Payment</button>
            </form>
            <% } // End of main display block %>

            <br>
            <a href="buyerDashboard.jsp" class="btn" style="background:#888;">Cancel</a>

            <%
                // FINAL BLOCK: CLOSE RESOURCES
                try {
                    if (rsDisplay != null) {
                        rsDisplay.close();
                    }
                    if (rs2 != null) {
                        rs2.close();
                    }
                    if (psDisplay != null) {
                        psDisplay.close();
                    }
                    if (ps2 != null) {
                        ps2.close();
                    }
                    if (conn != null) {
                        conn.close();
                    }
                } catch (Exception e) {
                }
            %>

        </div>
    </body>
</html>