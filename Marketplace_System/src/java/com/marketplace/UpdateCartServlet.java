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
import java.sql.ResultSet;
import java.util.Enumeration;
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
@WebServlet("/updateCart")
public class UpdateCartServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        if(session == null || session.getAttribute("studentID") == null){
            response.sendRedirect("login.html");
            return;
        }

        String studentID = (String) session.getAttribute("studentID");

        try (Connection conn = DBConnection.getConnection()) {

            // 1. Get cartID for the student
            int cartID = 0;
            PreparedStatement ps = conn.prepareStatement("SELECT cartID FROM CART WHERE studentID=?");
            ps.setString(1, studentID);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) cartID = rs.getInt("cartID");

            if(cartID != 0){
                // 2. Loop through request parameters to update quantities
                Enumeration<String> params = request.getParameterNames();
                while(params.hasMoreElements()){
                    String paramName = params.nextElement();
                    if(paramName.startsWith("quantity_")){
                        int cartItemID = Integer.parseInt(paramName.split("_")[1]);
                        int quantity = Integer.parseInt(request.getParameter(paramName));

                        if(quantity < 1) quantity = 1;

                        ps = conn.prepareStatement(
                            "UPDATE CART_ITEMS SET quantity=? WHERE cartItemID=? AND cartID=?"
                        );
                        ps.setInt(1, quantity);
                        ps.setInt(2, cartItemID);
                        ps.setInt(3, cartID);
                        ps.executeUpdate();
                    }
                }
            }

            response.sendRedirect("Cart.jsp?msg=updated");

        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect("Cart.jsp?error=1");
        }
    }
}