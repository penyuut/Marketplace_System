<%-- 
    Document   : chooseRole
    Created on : Nov 25, 2025, 7:54:36 AM
    Author     : USER
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Choose Role</title>
        <style>
            /* Reset & font */
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body {
                font-family: 'Roboto', sans-serif;
                background: linear-gradient(135deg, #89f7fe 0%, #66a6ff 100%);
                min-height: 100vh;
                display: flex;
                justify-content: center;
                align-items: center;
            }

            .container {
                background: #fff;
                padding: 60px 40px;
                border-radius: 20px;
                box-shadow: 0 20px 40px rgba(0,0,0,0.2);
                text-align: center;
                max-width: 500px;
                width: 90%;
            }

            h2 {
                font-size: 28px;
                color: #333;
                margin-bottom: 40px;
            }

            .role-card {
                display: flex;
                justify-content: space-around;
                gap: 20px;
                flex-wrap: wrap;
            }

            .btn {
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                width: 150px;
                height: 150px;
                border-radius: 20px;
                background: linear-gradient(135deg, #667eea, #764ba2);
                color: #fff;
                font-size: 18px;
                text-decoration: none;
                transition: all 0.3s ease;
                box-shadow: 0 10px 20px rgba(0,0,0,0.2);
            }

            .btn:hover {
                transform: translateY(-5px);
                box-shadow: 0 15px 25px rgba(0,0,0,0.3);
                background: linear-gradient(135deg, #764ba2, #667eea);
            }

            .btn img {
                width: 60px;
                height: 60px;
                margin-bottom: 10px;
            }

            @media (max-width: 500px) {
                .role-card {
                    flex-direction: column;
                }
            }
        </style>
    </head>
    <body>


        <div class="container">
            <h2>Welcome! Choose Your Role</h2>
            <div class="role-card">
                <a href="buyerDashboard.jsp" class="btn">
                    <img src="images/buyer.png" alt="Buyer Icon">
                    Buyer
                </a>
                <a href="sellerDashboard.jsp" class="btn">
                    <img src="images/seller.png" alt="Seller Icon">
                    Seller
                </a>
            </div>
        </div>

    </body>
</html>
