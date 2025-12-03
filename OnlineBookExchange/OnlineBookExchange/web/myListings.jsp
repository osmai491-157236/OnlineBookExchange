<%-- 
    Document   : myListings
    Created on : Dec 1, 2025, 3:36:48 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    String userName   = (String) session.getAttribute("userName");
    String userEmail  = (String) session.getAttribute("userEmail");
    Integer userIdObj = (Integer) session.getAttribute("userId");

    if (userName == null || userEmail == null || userIdObj == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = userIdObj.intValue();

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    String error = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

        String sql =
            "SELECT ID, TITLE, COURSE_CODE, LISTING_TYPE, " +
            "       BOOK_CONDITION, PRICE, CREATED_AT, STATUS " +
            "FROM   LISTINGS " +
            "WHERE  USER_ID = ? " +
            "  AND  EXPIRY_DATE >= SYSDATE " +
            "ORDER BY CREATED_AT DESC";

        ps = con.prepareStatement(sql);
        ps.setInt(1, userId);
        rs = ps.executeQuery();

    } catch (Exception e) {
        error = e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>My Listings</title>
  </head>
  <body>
    <h2>My Listings</h2>

    <p>
      Logged in as: <b><%= userName %></b>
      ( <%= userEmail %> )
    </p>

    <p>
      <a href="createListing.jsp">Create new listing</a> |
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="logout.jsp">Logout</a>
    </p>

    <%
      if (error != null) {
    %>
      <p style="color:red;">Error: <%= error %></p>
    <%
      } else {
    %>

    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Title</th>
        <th>Course</th>
        <th>Type</th>
        <th>Condition</th>
        <th>Price</th>
        <th>Created At</th>
        <th>Status</th>
        <th>Actions</th>
      </tr>

      <%
        boolean hasRows = false;
        if (rs != null) {
          while (rs.next()) {
            hasRows = true;
            int id          = rs.getInt("ID");
            String title    = rs.getString("TITLE");
            String course   = rs.getString("COURSE_CODE");
            String type     = rs.getString("LISTING_TYPE");
            String cond     = rs.getString("BOOK_CONDITION");
            double price    = rs.getDouble("PRICE");
            Timestamp createdAt = rs.getTimestamp("CREATED_AT");
            String status   = rs.getString("STATUS");
            if (status == null) {
                status = "AVAILABLE";
            }
      %>
        <tr>
          <td><%= id %></td>
          <td><%= title %></td>
          <td><%= course %></td>
          <td><%= type %></td>
          <td><%= cond %></td>
          <td><%= price %></td>
          <td><%= createdAt %></td>
          <td><%= status %></td>
          <td>
            <%
              
              if ("sell".equalsIgnoreCase(type)) {

                  if ("AVAILABLE".equalsIgnoreCase(status)) {
            %>
                    <a href="editListing.jsp?id=<%= id %>">Edit</a> |
                    <a href="deleteListing.jsp?id=<%= id %>"
                       onclick="return confirm('Delete this listing?');">
                      Delete
                    </a>
            <%
                  } else if ("RESERVED".equalsIgnoreCase(status)) {
            %>
                    <a href="completeSale.jsp?id=<%= id %>"
                       onclick="return confirm('Mark this listing as SOLD?');">
                      Complete Sale
                    </a>
                    |
                    <a href="cancelReservation.jsp?id=<%= id %>"
                       onclick="return confirm('Cancel this reservation and make it AVAILABLE again?');">
                      Cancel Reservation
                    </a>
            <%
                  } else if ("SOLD".equalsIgnoreCase(status)) {
            %>
                    Sold
            <%
                  } else {
                      out.print(status);
                  }

              } else {
                 
            %>
                  <a href="editListing.jsp?id=<%= id %>">Edit</a> |
                  <a href="deleteListing.jsp?id=<%= id %>"
                     onclick="return confirm('Delete this listing?');">
                    Delete
                  </a>
            <%
              }
            %>
          </td>
        </tr>
      <%
          }
        }

        if (!hasRows) {
      %>
        <tr>
          <td colspan="9">You have no listings yet.</td>
        </tr>
      <%
        }

        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
      %>
    </table>

    <%
      }
    %>
  </body>
</html>

