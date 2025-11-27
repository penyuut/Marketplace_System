<%-- 
    Document : addProduct
    Created on : Nov 25, 2025
    Author : USER
--%>

<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>✨ List New Product</title>
        <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
        <style>
            :root {
                --primary-color: #4a4e69; /* Darker Blue/Purple */
                --secondary-color: #ad79ff; /* Brighter accent */
                --success-color: #28a745;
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

            .message {
                text-align: center;
                padding: 15px;
                background-color: #d4edda; /* Light green */
                color: #155724; /* Dark green */
                border: 1px solid #c3e6cb;
                border-radius: 8px;
                margin-bottom: 25px;
                font-weight: 600;
                font-size: 0.95rem;
            }
            .message.error {
                 background-color: #f8d7da; /* Light red */
                 color: #721c24; /* Dark red */
                 border-color: #f5c6cb;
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
                background: var(--success-color); /* Use a success color for creation */
                color: #fff;
                font-size: 1.1rem;
                padding: 14px;
                border: none;
                border-radius: 10px;
                cursor: pointer;
                transition: all 0.3s ease;
                width: 100%;
                font-weight: 600;
                box-shadow: 0 4px 10px rgba(40, 167, 69, 0.4);
            }

            form input[type="submit"]:hover {
                background: #218838;
                transform: translateY(-2px);
                box-shadow: 0 6px 15px rgba(40, 167, 69, 0.5);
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
            // --- JSP Scriptlet: Session Message Retrieval ---
            String message = "";
            String messageType = "success"; // Default to success
            
            // Assuming "msg" is for success/general and "error" is for errors
            if (session.getAttribute("msg") != null) {
                message = (String) session.getAttribute("msg");
                session.removeAttribute("msg");
            } else if (session.getAttribute("error") != null) {
                message = (String) session.getAttribute("error");
                messageType = "error";
                session.removeAttribute("error");
            }
        %>

        <div class="container">
            <h1><i class="fas fa-plus-circle"></i> Add New Product Listing</h1>

            <% if (!message.isEmpty()) {%>
            <div class="message <%= messageType %>"><%= message%></div>
            <% }%>

            <form method="post" action="addProduct" enctype="multipart/form-data">

                <div class="form-group">
                    <label for="title">Title (e.g., Calculus Textbook 4th Ed.):</label>
                    <input type="text" id="title" name="title" required placeholder="A clear and specific title">
                </div>

                <div class="form-group">
                    <label for="description">Description (Include details about wear, edition, etc.):</label>
                    <textarea id="description" name="description" rows="6" placeholder="Describe the item condition and key features"></textarea>
                </div>

                <div class="form-group">
                    <label for="price">Price ($):</label>
                    <div class="price-input-wrapper">
                        <input type="number" id="price" name="price" required step="0.01" min="0" class="price-input" placeholder="0.00">
                    </div>
                </div>

                <div class="form-group">
                    <label for="category">Category (e.g., Textbooks, Electronics, Furniture):</label>
                    <input type="text" id="category" name="category" required placeholder="Books, Dorm Items, Clothing, etc.">
                </div>

                <div class="form-group">
                    <label for="condition">Condition:</label>
                    <select id="condition" name="condition" required>
                        <option value="NEW">NEW (Unused, unopened)</option>
                        <option value="LIKE_NEW">LIKE NEW (Excellent condition, minor use)</option>
                        <option value="PRELOVED">PRELOVED (Good condition, typical wear)</option>
                        <option value="USED">USED (Acceptable condition, noticeable wear)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="quantity">Quantity:</label>
                    <input type="number" id="quantity" name="quantity" required min="1" value="1">
                </div>

                <div class="form-group">
                    <label for="image">Upload Image (Required for best results):</label>
                    <input type="file" id="image" name="image" accept="image/*">
                    <small style="color: #888;">Clear photos greatly increase the chances of a sale.</small>
                </div>

                <input type="submit" value="Add Product">
            </form>

            <a class="back-link" href="sellerDashboard.jsp">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
    </body>
</html>