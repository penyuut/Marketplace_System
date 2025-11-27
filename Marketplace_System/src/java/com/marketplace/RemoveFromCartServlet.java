/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.marketplace;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import util.DBConnection;

/**
 *
 * @author USER
 */
@WebServlet("/removeFromCart")
public class RemoveFromCartServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("studentID") == null){
            response.sendRedirect("login.html");
            return;
        }

        String cartItemIDStr = request.getParameter("cartItemID");
        if(cartItemIDStr == null || cartItemIDStr.isEmpty()){
            response.sendRedirect("cart.jsp");
            return;
        }

        int cartItemID = Integer.parseInt(cartItemIDStr);

        try (Connection conn = DBConnection.getConnection()) {
            // Option 1: Soft delete by setting isActive = false
            String sql = "UPDATE CART_ITEMS SET isActive=FALSE WHERE cartItemID=?";
            
            // Option 2: Hard delete from table
            // String sql = "DELETE FROM CART_ITEMS WHERE cartItemID=?";

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, cartItemID);
                ps.executeUpdate();
            }

        } catch(Exception e){
            e.printStackTrace();
        }

        // Redirect back to cart page
        response.sendRedirect("cart.jsp");
    }
}
