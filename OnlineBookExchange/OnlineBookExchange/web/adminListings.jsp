<%-- 
    Document   : adminListings
    Created on : Dec 1, 2025, 5:05:23 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    String userRole = (String) session.getAttribute("userRole");
    if (userRole == null || !"admin".equalsIgnoreCase(userRole)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String action = request.getParameter("action");
    String idParam = request.getParameter("id");

    String error = null;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

        
        if ("delete".equals(action) && idParam != null) {
            int listingId = Integer.parseInt(idParam);
            PreparedStatement psDel = con.prepareStatement(
                "DELETE FROM LISTINGS WHERE ID = ?"
            );
            psDel.setInt(1, listingId);
            psDel.executeUpdate();
            psDel.close();
        }

        
        String sql =
            "SELECT ID, TITLE, COURSE_CODE, " +
            "       BOOK_CONDITION, PRICE, CREATED_AT " +
            "FROM LISTINGS " +
            "ORDER BY CREATED_AT DESC";

        ps = con.prepareStatement(sql);
        rs = ps.executeQuery();

    } catch (Exception e) {
        error = e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Manage Listings</title>
  </head>
  <body>
    <h2>Manage Listings</h2>

    <p>
      Logged in as:
      <b><%= session.getAttribute("userName") %></b>
      ( <%= session.getAttribute("userEmail") %> ) – role: <b>admin</b>
    </p>

    <p>
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="logout.jsp">Logout</a>
    </p>

    <% if (error != null) { %>
      <p style="color:red;">Error: <%= error %></p>
    <% } %>

    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Title</th>
        <th>Course</th>
        <th>Condition</th>
        <th>Price</th>
        <th>Created At</th>
        <th>Action</th>
      </tr>

      <%
        if (rs != null) {
            while (rs.next()) {
                int id = rs.getInt("ID");
                String title = rs.getString("TITLE");
                String course = rs.getString("COURSE_CODE");
                String condition = rs.getString("BOOK_CONDITION");
                double price = rs.getDouble("PRICE");
                Timestamp createdAt = rs.getTimestamp("CREATED_AT");
      %>
        <tr>
          <td><%= id %></td>
          <td><%= title %></td>
          <td><%= course %></td>
          <td><%= condition %></td>
          <td><%= price %></td>
          <td><%= createdAt %></td>
          <td>
            <a href="adminListings.jsp?action=delete&id=<%= id %>"
               onclick="return confirm('Delete this listing?');">
              Delete
            </a>
          </td>
        </tr>
      <%
            }
        }

        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
      %>
    </table>
  </body>
</html>
