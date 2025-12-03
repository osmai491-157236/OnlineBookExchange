<%-- 
    Document   : deleteListing
    Created on : Dec 1, 2025, 7:59:58 PM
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
    int listingId  = Integer.parseInt(idParam);

    boolean ok = false;
    String errorMsg = null;

    Connection con = null;
    PreparedStatement psChild = null;
    PreparedStatement psDel   = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

        
        con.setAutoCommit(false);

        
        psChild = con.prepareStatement(
            "DELETE FROM EXCHANGE_PROPOSALS " +
            "WHERE TARGET_LISTING_ID = ? OR OFFER_LISTING_ID = ?"
        );
        psChild.setInt(1, listingId);
        psChild.setInt(2, listingId);
        psChild.executeUpdate();
        psChild.close();

        
        psDel = con.prepareStatement(
            "DELETE FROM LISTINGS WHERE ID = ? AND USER_ID = ?"
        );
        psDel.setInt(1, listingId);
        psDel.setInt(2, userId);
        int rows = psDel.executeUpdate();
        psDel.close();

        if (rows > 0) {
            ok = true;
            con.commit();
        } else {
            errorMsg = "Listing not found or you are not the owner.";
            con.rollback();
        }

        con.setAutoCommit(true);

    } catch (Exception e) {
        errorMsg = e.getMessage();
        try { if (con != null) con.rollback(); } catch (Exception ex) {}
    } finally {
        if (psChild != null) try { psChild.close(); } catch (Exception ex) {}
        if (psDel   != null) try { psDel.close();   } catch (Exception ex) {}
        if (con     != null) try { con.close();     } catch (Exception ex) {}
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Delete Listing</title>
  </head>
  <body>
    <% if (ok) { %>
      <h2>Listing deleted successfully ✅</h2>
      <p><a href="myListings.jsp">Back to My Listings</a></p>
      <p><a href="dashboard.jsp">Back to Dashboard</a></p>
    <% } else { %>
      <h2>Failed to delete listing ❌</h2>
      <p><%= (errorMsg != null ? errorMsg : "Unknown error") %></p>
      <p><a href="myListings.jsp">Back to My Listings</a></p>
      <p><a href="dashboard.jsp">Back to Dashboard</a></p>
    <% } %>
  </body>
</html>
