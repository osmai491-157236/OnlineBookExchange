<%-- 
    Document   : updateListing
    Created on : Dec 1, 2025, 7:59:06 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String userName  = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    if (userIdObj == null || userName == null || userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = userIdObj;

    String idParam      = request.getParameter("id");
    String title        = request.getParameter("title");
    String author       = request.getParameter("author");
    String edition      = request.getParameter("edition");
    String courseCode   = request.getParameter("courseCode");
    String department   = request.getParameter("department");
    String category     = request.getParameter("category");
    String bookCondition= request.getParameter("bookCondition");
    String listingType  = request.getParameter("listingType");
    String priceStr     = request.getParameter("price");
    String expiryStr    = request.getParameter("expiryDate");

    int listingId = Integer.parseInt(idParam);

    Double price = null;
    if (priceStr != null && !priceStr.trim().isEmpty()) {
        try {
            price = Double.parseDouble(priceStr);
        } catch (NumberFormatException ex) {
            price = null;
        }
    }

    java.sql.Date expiryDate = null;
    if (expiryStr != null && !expiryStr.trim().isEmpty()) {
        try {
            expiryDate = java.sql.Date.valueOf(expiryStr);
        } catch (IllegalArgumentException ex) {
            expiryDate = null;
        }
    } else {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_MONTH, 30);
        expiryDate = new java.sql.Date(cal.getTimeInMillis());
    }

    String errorMsg = null;
    boolean ok = false;

    if ("sell".equalsIgnoreCase(listingType) && price == null) {
        errorMsg = "Price is required for sell listings.";
    } else {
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
                "SET TITLE = ?, AUTHOR = ?, EDITION = ?, COURSE_CODE = ?, " +
                "    DEPARTMENT = ?, CATEGORY = ?, BOOK_CONDITION = ?, " +
                "    LISTING_TYPE = ?, PRICE = ?, EXPIRY_DATE = ? " +
                "WHERE ID = ? AND USER_ID = ? " +
                "  AND STATUS NOT IN ('RESERVED','SOLD','EXCHANGED')";


            ps = con.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, author);
            ps.setString(3, edition);
            ps.setString(4, courseCode);
            ps.setString(5, department);
            ps.setString(6, category);
            ps.setString(7, bookCondition);
            ps.setString(8, listingType);

            if (price != null) {
                ps.setDouble(9, price);
            } else {
                ps.setNull(9, java.sql.Types.NUMERIC);
            }

            ps.setDate(10, expiryDate);
            ps.setInt(11, listingId);
            ps.setInt(12, userId);

            int updated = ps.executeUpdate();
            ok = (updated > 0);

        } catch (Exception e) {
            errorMsg = e.getMessage();
        } finally {
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Update Listing</title>
  </head>
  <body>
    <%
      if (ok) {
    %>
      <h2>Listing updated successfully ✅</h2>
      <p><a href="myListings.jsp">Back to My Listings</a></p>
      <p><a href="dashboard.jsp">Back to Dashboard</a></p>
    <%
      } else {
    %>
      <h2>Error while updating listing ❌</h2>
      <p><b><%= (errorMsg != null ? errorMsg : "Listing not found or you are not the owner.") %></b></p>
      <p><a href="editListing.jsp?id=<%= listingId %>">Back to Edit</a></p>
      <p><a href="myListings.jsp">Back to My Listings</a></p>
    <%
      }
    %>
  </body>
</html>

