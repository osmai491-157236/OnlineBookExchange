<%-- 
    Document   : reserveListing
    Created on : Dec 3, 2025, 1:41:52 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String userName   = (String) session.getAttribute("userName");
    String userEmail  = (String) session.getAttribute("userEmail");

    if (userIdObj == null || userName == null || userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = userIdObj.intValue();

    String idParam = request.getParameter("id");
    String error   = null;
    boolean ok     = false;

    if (idParam == null) {
        error = "Missing listing id.";
    } else {
        int listingId = Integer.parseInt(idParam);

        Connection con = null;
        PreparedStatement ps = null;

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            con = DriverManager.getConnection(
                    "jdbc:oracle:thin:@localhost:1521:XE",
                    "BOOK_EXCHANGE",
                    "157236"
            );

            String sql =
                "UPDATE LISTINGS " +
                "SET STATUS = 'RESERVED', RESERVED_BY = ? " +
                "WHERE ID = ? " +
                "  AND UPPER(STATUS) = 'AVAILABLE' " +   
                "  AND RESERVED_BY IS NULL " +            
                "  AND USER_ID <> ?";                     

            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);      
            ps.setInt(2, listingId);   
            ps.setInt(3, userId);     

            int rows = ps.executeUpdate();
            ok = (rows == 1);

        } catch (Exception e) {
            error = e.getMessage();
        } finally {
            if (ps != null) try { ps.close(); } catch (Exception ex) {}
            if (con != null) try { con.close(); } catch (Exception ex) {}
        }
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Reserve Listing</title>
  </head>
  <body>
    <h2>Reserve Listing</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>

    <%
      if (ok) {
    %>
        <p style="color:green;">
          Book reserved successfully ✅
        </p>
    <%
      } else {
    %>
        <p style="color:red;">
          Reservation failed. The listing may have been reserved by another user.
          <br/>
          <%= (error != null ? error : "") %>
        </p>
    <%
      }
    %>

    <p><a href="browseListings.jsp">Back to Browse List</a></p>
  </body>
</html>
