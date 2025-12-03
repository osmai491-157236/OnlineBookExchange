<%-- 
    Document   : cancelReservation
    Created on : Dec 3, 2025, 1:43:56 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String userName   = (String) session.getAttribute("userName");
    String userEmail  = (String) session.getAttribute("userEmail");

    if (userIdObj == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = userIdObj.intValue();

    String idParam = request.getParameter("id");
    boolean ok   = false;
    String error = null;

    int listingId = -1;
    try {
        listingId = Integer.parseInt(idParam);
    } catch (Exception ex) {
        error = "Invalid listing ID.";
    }

    if (error == null) {
        Connection con = null;
        PreparedStatement ps = null;

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            con = DriverManager.getConnection(
                    "jdbc:oracle:thin:@localhost:1521:XE",
                    "BOOK_EXCHANGE",
                    "157236"
            );

            
            ps = con.prepareStatement(
                "UPDATE LISTINGS " +
                "SET STATUS = 'AVAILABLE', RESERVED_BY = NULL " +
                "WHERE ID = ? AND USER_ID = ? " +
                "  AND LISTING_TYPE = 'sell' " +
                "  AND STATUS = 'RESERVED'"
            );
            ps.setInt(1, listingId);
            ps.setInt(2, userId);

            int updated = ps.executeUpdate();
            ok = (updated == 1);

            if (!ok) {
                error = "Listing not found, not yours, or not in RESERVED status.";
            }

        } catch (Exception e) {
            error = "Error: " + e.getMessage();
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
    <title>Cancel Reservation</title>
  </head>
  <body>
    <h2>Cancel Reservation</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>

    <% if (ok) { %>
      <p style="color:green;">Reservation cancelled. Listing is AVAILABLE again.</p>
    <% } else { %>
      <p style="color:red;"><%= (error != null ? error : "Could not cancel reservation.") %></p>
    <% } %>

    <p>
      <a href="myListings.jsp">Back to My Listings</a> |
      <a href="dashboard.jsp">Dashboard</a>
    </p>
  </body>
</html>

