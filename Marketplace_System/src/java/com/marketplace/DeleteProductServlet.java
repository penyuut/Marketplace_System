/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.marketplace;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
 * @author USER
 */
@WebServlet("/deleteProduct")
public class DeleteProductServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("studentID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.html");
            return;
        }

        String sellerID = (String) session.getAttribute("studentID");
        int itemID = Integer.parseInt(request.getParameter("itemID"));
        String message = "";

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver"); // or MySQL
            try (Connection conn = DriverManager.getConnection(
                    "jdbc:derby://localhost:1527/MarketDB", "app", "app")) {

                String sql = "DELETE FROM ITEMS WHERE itemID=? AND studentID=?";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, itemID);
                    ps.setString(2, sellerID);

                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        message = "Product deleted successfully!";
                    } else {
                        message = "Failed to delete product.";
                    }
                }
            }
        } catch (Exception e) {
            message = "Error: " + e.getMessage();
        }

        session.setAttribute("msg", message);
        response.sendRedirect(request.getContextPath() + "/sellerDashboard.jsp");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/sellerDashboard.jsp");
    }
}
