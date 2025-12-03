<%-- 
    Document   : editListing
    Created on : Dec 1, 2025, 7:58:30 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    String userName  = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    Integer userIdObj = (Integer) session.getAttribute("userId");

    if (userName == null || userEmail == null || userIdObj == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = userIdObj;

    String idParam = request.getParameter("id");
    if (idParam == null) {
        response.sendRedirect("myListings.jsp");
        return;
    }

    int listingId = Integer.parseInt(idParam);

    String title = null;
    String author = null;
    String edition = null;
    String courseCode = null;
    String department = null;
    String category = null;
    String bookCondition = null;
    String listingType = null;
    Double price = null;
    java.sql.Date expiryDate = null;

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

        String sql =
            "SELECT TITLE, AUTHOR, EDITION, COURSE_CODE, DEPARTMENT, " +
            "       CATEGORY, BOOK_CONDITION, LISTING_TYPE, PRICE, EXPIRY_DATE " +
            "FROM LISTINGS " +
            "WHERE ID = ? AND USER_ID = ?";

        ps = con.prepareStatement(sql);
        ps.setInt(1, listingId);
        ps.setInt(2, userId);
        rs = ps.executeQuery();

        if (rs.next()) {
            title         = rs.getString("TITLE");
            author        = rs.getString("AUTHOR");
            edition       = rs.getString("EDITION");
            courseCode    = rs.getString("COURSE_CODE");
            department    = rs.getString("DEPARTMENT");
            category      = rs.getString("CATEGORY");
            bookCondition = rs.getString("BOOK_CONDITION");
            listingType   = rs.getString("LISTING_TYPE");
            price         = rs.getDouble("PRICE");
            if (rs.wasNull()) {
                price = null;
            }
            expiryDate    = rs.getDate("EXPIRY_DATE");
        } else {
            error = "Listing not found or you are not the owner.";
        }

    } catch (Exception e) {
        error = e.getMessage();
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Edit Listing</title>
  </head>
  <body>
    <h2>Edit Listing</h2>

    <p>
      Logged in as:
      <b><%= userName %></b>
      ( <%= userEmail %> )
    </p>

    <p>
      <a href="myListings.jsp">Back to My Listings</a> |
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="logout.jsp">Logout</a>
    </p>

    <hr/>

    <%
      if (error != null) {
    %>
      <p style="color:red;"><b><%= error %></b></p>
    <%
      } else {
    %>

    <form action="updateListing.jsp" method="post">
      <input type="hidden" name="id" value="<%= listingId %>"/>

      <p>Title:
        <input type="text" name="title" value="<%= title %>" />
      </p>

      <p>Author:
        <input type="text" name="author" value="<%= author %>" />
      </p>

      <p>Edition:
        <input type="text" name="edition" value="<%= edition %>" />
      </p>

      <p>Course Code:
        <input type="text" name="courseCode" value="<%= courseCode %>" />
      </p>

      <p>Department:
        <input type="text" name="department" value="<%= department %>" />
      </p>

      <p>Category:
        <select name="category">
          <option value="">-- Select --</option>
          <option value="Programming" <%= "Programming".equals(category) ? "selected" : "" %>>Programming</option>
          <option value="Math"        <%= "Math".equals(category) ? "selected" : "" %>>Math</option>
          <option value="Science"     <%= "Science".equals(category) ? "selected" : "" %>>Science</option>
          <option value="Other"       <%= "Other".equals(category) ? "selected" : "" %>>Other</option>
        </select>
      </p>

      <p>Book Condition:
        <select name="bookCondition">
          <option value="New"       <%= "New".equals(bookCondition) ? "selected" : "" %>>New</option>
          <option value="Like New"  <%= "Like New".equals(bookCondition) ? "selected" : "" %>>Like New</option>
          <option value="Used"      <%= "Used".equals(bookCondition) ? "selected" : "" %>>Used</option>
          <option value="Damaged"   <%= "Damaged".equals(bookCondition) ? "selected" : "" %>>Damaged</option>
        </select>
      </p>

      <p>Type:
        <select name="listingType">
          <option value="sell"     <%= "sell".equalsIgnoreCase(listingType) ? "selected" : "" %>>Sell</option>
          <option value="exchange" <%= "exchange".equalsIgnoreCase(listingType) ? "selected" : "" %>>Exchange</option>
        </select>
      </p>

      <p>Price (for sell):
        <input type="text" name="price"
               value="<%= (price != null ? price.toString() : "") %>" />
      </p>

      <p>Expiry Date (YYYY-MM-DD):
        <input type="text" name="expiryDate"
               value="<%= (expiryDate != null ? expiryDate.toString() : "") %>" />
      </p>

      <p>
        <input type="submit" value="Save Changes" />
      </p>
    </form>

    <%
      }
    %>
  </body>
</html>
