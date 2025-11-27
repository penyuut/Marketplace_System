/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.marketplace;

import java.io.IOException;
import java.io.OutputStream;
import java.io.PrintWriter;
import java.sql.Blob;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 *
 * @author USER
 */
@WebServlet("/itemImage")
public class ItemImageServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String itemIDStr = request.getParameter("itemID");
        if(itemIDStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        int itemID = Integer.parseInt(itemIDStr);

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver"); // or MySQL driver
            try (Connection conn = DriverManager.getConnection(
                    "jdbc:derby://localhost:1527/MarketDB","app","app")) {

                String sql = "SELECT image FROM ITEMS WHERE itemID = ?";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, itemID);
                    try (ResultSet rs = ps.executeQuery()) {
                        if(rs.next()) {
                            Blob blob = rs.getBlob("image");
                            if(blob != null) {
                                response.setContentType("image/jpeg"); // or image/png
                                try (OutputStream os = response.getOutputStream()) {
                                    os.write(blob.getBytes(1, (int) blob.length()));
                                }
                            } else {
                                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                            }
                        } else {
                            response.sendError(HttpServletResponse.SC_NOT_FOUND);
                        }
                    }
                }
            }
        } catch(Exception e) {
            throw new ServletException(e);
        }
    }
}
