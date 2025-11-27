/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.marketplace;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

/**
 *
 * @author USER
 */

@WebServlet("/updateProduct")
@MultipartConfig(
        fileSizeThreshold = 1024*1024,
        maxFileSize = 5*1024*1024,
        maxRequestSize = 10*1024*1024
)

public class UpdateProductServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("studentID") == null){
            response.sendRedirect(request.getContextPath() + "/login.html");
            return;
        }

        String sellerID = (String) session.getAttribute("studentID");
        int itemID = Integer.parseInt(request.getParameter("itemID"));
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        BigDecimal price = new BigDecimal(request.getParameter("price"));
        String category = request.getParameter("category");
        String condition = request.getParameter("condition");
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        String status = request.getParameter("status");
        Part imagePart = request.getPart("image");

        String message = "";

        try{
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            try(Connection conn = DriverManager.getConnection(
                    "jdbc:derby://localhost:1527/MarketDB","app","app")){

                String sql;
                if(imagePart != null && imagePart.getSize() > 0){
                    sql = "UPDATE ITEMS SET title=?, description=?, price=?, category=?, condition=?, quantity=?, status=?, image=? WHERE itemID=? AND studentID=?";
                } else {
                    sql = "UPDATE ITEMS SET title=?, description=?, price=?, category=?, condition=?, quantity=?, status=? WHERE itemID=? AND studentID=?";
                }

                try(PreparedStatement ps = conn.prepareStatement(sql)){
                    ps.setString(1, title);
                    ps.setString(2, description);
                    ps.setBigDecimal(3, price);
                    ps.setString(4, category);
                    ps.setString(5, condition);
                    ps.setInt(6, quantity);
                    ps.setString(7, status);

                    if(imagePart != null && imagePart.getSize() > 0){
                        ps.setBlob(8, imagePart.getInputStream());
                        ps.setInt(9, itemID);
                        ps.setString(10, sellerID);
                    } else {
                        ps.setInt(8, itemID);
                        ps.setString(9, sellerID);
                    }

                    int rows = ps.executeUpdate();
                    if(rows > 0){
                        message = "Product updated successfully!";
                    } else {
                        message = "Failed to update product.";
                    }
                }
            }

        } catch(Exception e){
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
