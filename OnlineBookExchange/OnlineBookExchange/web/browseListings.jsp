
<%-- 
    Document   : browseListings
    Created on : Dec 1, 2025, 4:46:54 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String  userName  = (String)  session.getAttribute("userName");
    String  userEmail = (String)  session.getAttribute("userEmail");

    if (userIdObj == null || userName == null || userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = userIdObj.intValue();

    
    String fTitle      = request.getParameter("title");
    String fCourse     = request.getParameter("courseCode");
    String fDept       = request.getParameter("department");
    String fCondition  = request.getParameter("bookCondition");
    String fType       = request.getParameter("listingType");

   
    String safeTitle     = (fTitle     == null) ? "" : fTitle;
    String safeCourse    = (fCourse    == null) ? "" : fCourse;
    String safeDept      = (fDept      == null) ? "" : fDept;
    String safeCondition = (fCondition == null) ? "" : fCondition;
    String safeType      = (fType      == null) ? "" : fType;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    String err = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(
                "jdbc:oracle:thin:@localhost:1521:XE",
                "BOOK_EXCHANGE",
                "157236"
        );

        
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT L.ID, L.TITLE, L.COURSE_CODE, L.LISTING_TYPE, ");
        sql.append("       L.BOOK_CONDITION, L.PRICE, L.STATUS, L.CREATED_AT, ");
        sql.append("       U.NAME AS OWNER_NAME, U.EMAIL AS OWNER_EMAIL ");
        sql.append("FROM   LISTINGS L ");
        sql.append("JOIN   USERS U ON L.USER_ID = U.ID ");
        sql.append("WHERE  L.EXPIRY_DATE >= SYSDATE ");

        
        List<Object> params = new ArrayList<Object>();

        if (fTitle != null && !fTitle.trim().isEmpty()) {
            sql.append(" AND LOWER(L.TITLE) LIKE ? ");
            params.add("%" + fTitle.toLowerCase() + "%");
        }

        if (fCourse != null && !fCourse.trim().isEmpty()) {
            sql.append(" AND LOWER(L.COURSE_CODE) LIKE ? ");
            params.add("%" + fCourse.toLowerCase() + "%");
        }

        if (fDept != null && !fDept.trim().isEmpty()) {
            sql.append(" AND LOWER(L.DEPARTMENT) LIKE ? ");
            params.add("%" + fDept.toLowerCase() + "%");
        }

        if (fCondition != null && !fCondition.trim().isEmpty()) {
            sql.append(" AND L.BOOK_CONDITION = ? ");
            params.add(fCondition);
        }

        if (fType != null && !fType.trim().isEmpty()) {
            sql.append(" AND L.LISTING_TYPE = ? ");
            params.add(fType);
        }

        sql.append(" ORDER BY L.CREATED_AT DESC");

        ps = con.prepareStatement(sql.toString());

        
        for (int i = 0; i < params.size(); i++) {
            Object p = params.get(i);
            if (p instanceof String) {
                ps.setString(i + 1, (String) p);
            } else if (p instanceof Integer) {
                ps.setInt(i + 1, (Integer) p);
            } else if (p instanceof Double) {
                ps.setDouble(i + 1, (Double) p);
            }
        }

        rs = ps.executeQuery();
%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Browse Listings</title>
  </head>
  <body>
    <h2>Browse Listings</h2>

    <p>
      Logged in as: <b><%= userName %></b> ( <%= userEmail %> )
    </p>
    <p>
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="logout.jsp">Logout</a>
    </p>
    <hr/>

    <% if (err != null) { %>
      <p style="color:red;"><%= err %></p>
    <% } %>

   
    <h3>Search & Filter</h3>
    <form method="get" action="browseListings.jsp">
      Title:
      <input type="text" name="title" value="<%= safeTitle %>" />
      Course Code:
      <input type="text" name="courseCode" value="<%= safeCourse %>" />
      Department:
      <input type="text" name="department" value="<%= safeDept %>" />
      Condition:
      <select name="bookCondition">
        <option value="">Any</option>
        <option value="New"      <%= "New".equals(safeCondition) ? "selected" : "" %>>New</option>
        <option value="Like New" <%= "Like New".equals(safeCondition) ? "selected" : "" %>>Like New</option>
        <option value="Used"     <%= "Used".equals(safeCondition) ? "selected" : "" %>>Used</option>
      </select>
      Type:
      <select name="listingType">
        <option value="">Any</option>
        <option value="sell"     <%= "sell".equals(safeType) ? "selected" : "" %>>Sell</option>
        <option value="exchange" <%= "exchange".equals(safeType) ? "selected" : "" %>>Exchange</option>
      </select>
      <input type="submit" value="Search" />
      <a href="browseListings.jsp">Reset</a>
    </form>

    <hr/>

    
    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Title</th>
        <th>Course</th>
        <th>Type</th>
        <th>Condition</th>
        <th>Price</th>
        <th>Status</th>
        <th>Owner</th>
        <th>Created At</th>
        <th>Action</th>
      </tr>

      <%
        boolean hasRows = false;
        while (rs.next()) {
          hasRows = true;
          int id = rs.getInt("ID");
          String listingType = rs.getString("LISTING_TYPE");
          String status      = rs.getString("STATUS");
          String ownerNameRow  = rs.getString("OWNER_NAME");
          String ownerEmailRow = rs.getString("OWNER_EMAIL");
      %>
      <tr>
        <td><%= id %></td>
        <td><%= rs.getString("TITLE") %></td>
        <td><%= rs.getString("COURSE_CODE") %></td>
        <td><%= listingType %></td>
        <td><%= rs.getString("BOOK_CONDITION") %></td>
        <td><%= rs.getDouble("PRICE") %></td>
        <td><%= status %></td>
        <td><%= ownerNameRow %> ( <%= ownerEmailRow %> )</td>
        <td><%= rs.getTimestamp("CREATED_AT") %></td>
        <td>
         
          <% if (!ownerEmailRow.equalsIgnoreCase(userEmail)) { %>
            <a href="sendMessage.jsp?toEmail=<%= ownerEmailRow %>">Message Seller</a>
            
            <% if ("sell".equalsIgnoreCase(listingType)
                   && "AVAILABLE".equalsIgnoreCase(status)) { %>
              | <a href="reserveListing.jsp?id=<%= id %>">Reserve</a>
            <% } %>
            
            <% if ("exchange".equalsIgnoreCase(listingType)
                   && "AVAILABLE".equalsIgnoreCase(status)) { %>
              | <a href="proposeExchange.jsp?targetId=<%= id %>">Propose Exchange</a>
            <% } %>
          <% } else { %>
            -
          <% } %>
        </td>
      </tr>
      <% }
         if (!hasRows) { %>
      <tr>
        <td colspan="10">No listings found.</td>
      </tr>
      <% } %>
    </table>

  </body>
</html>

<%
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ex) {}
        if (ps != null) try { ps.close(); } catch (Exception ex) {}
        if (con != null) try { con.close(); } catch (Exception ex) {}
    }
%>

