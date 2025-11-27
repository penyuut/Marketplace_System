<%-- 
    Document   : sellerQR
    Created on : Nov 25, 2025, 6:35:15 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.*" %>
<%@ page import="javax.servlet.http.*" %>
<%
    String sellerID = request.getParameter("sellerID");
    if(sellerID == null) return;

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try{
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        conn = DriverManager.getConnection("jdbc:derby://localhost:1527/MarketDB","app","app");

        ps = conn.prepareStatement("SELECT bankQR FROM SELLER_PAYMENT_INFO WHERE sellerID=?");
        ps.setString(1,sellerID);
        rs = ps.executeQuery();

        if(rs.next()){
            Blob qrBlob = rs.getBlob("bankQR");
            if(qrBlob != null){
                response.setContentType("image/png");
                InputStream in = qrBlob.getBinaryStream();
                OutputStream out = response.getOutputStream();
                byte[] buffer = new byte[1024];
                int len;
                while((len=in.read(buffer))!=-1){
                    out.write(buffer,0,len);
                }
                in.close();
                out.flush();
            }
        }
    }catch(Exception e){
        e.printStackTrace();
    }finally{
        try { if(rs!=null) rs.close(); } catch(Exception e){}
        try { if(ps!=null) ps.close(); } catch(Exception e){}
        try { if(conn!=null) conn.close(); } catch(Exception e){}
    }
%>

