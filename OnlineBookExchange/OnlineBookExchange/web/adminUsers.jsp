<%-- 
    Document   : adminUsers
    Created on : Dec 1, 2025, 4:46:54 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String userName   = (String) session.getAttribute("userName");
    String userEmail  = (String) session.getAttribute("userEmail");
    String userRole   = (String) session.getAttribute("userRole");  

    
    if (userIdObj == null || userName == null || userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }

   
    if (userRole == null || !"admin".equalsIgnoreCase(userRole)) {
        response.sendRedirect("dashboard.jsp");
        return;
    }

    int currentAdminId = userIdObj.intValue();

    String action      = request.getParameter("action");
    String userIdParam = request.getParameter("userId");
    String msg = null;
    String err = null;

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

        
        if (action != null && userIdParam != null) {
            int uid = Integer.parseInt(userIdParam);

            if (uid == currentAdminId) {
                err = "You cannot change your own status.";
            } else {
                String newStatus = null;
                if ("block".equals(action)) {
                    newStatus = "BLOCKED";
                } else if ("unblock".equals(action)) {
                    newStatus = "ACTIVE";
                }

                if (newStatus != null) {
                    PreparedStatement psUpd =
                        con.prepareStatement("UPDATE USERS SET STATUS = ? WHERE ID = ?");
                    psUpd.setString(1, newStatus);
                    psUpd.setInt(2, uid);
                    int rows = psUpd.executeUpdate();
                    if (rows > 0) {
                        msg = "User status updated to " + newStatus + ".";
                    } else {
                        err = "User not found or not updated.";
                    }
                    psUpd.close();
                }
            }
        }

        String sql =
            "SELECT ID, NAME, EMAIL, YEAR, STATUS " +
            "FROM   USERS " +
            "ORDER BY ID";
        ps = con.prepareStatement(sql);
        rs = ps.executeQuery();
%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Admin Panel - Users</title>
  </head>
  <body>
    <h2>Admin Panel - User Management</h2>

    <p>
      Logged in as: <b><%= userName %></b> ( <%= userEmail %> ) [Admin]
    </p>
    <p>
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="adminUsers.jsp">Users</a> |
      <a href="adminListings.jsp">Listings</a> |
      <a href="adminConfig.jsp">System Config</a> |
      <a href="logout.jsp">Logout</a>
    </p>
    <hr/>

    <% if (msg != null) { %>
      <p style="color:green;"><%= msg %></p>
    <% } %>
    <% if (err != null) { %>
      <p style="color:red;"><%= err %></p>
    <% } %>

    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Name</th>
        <th>Email</th>
        <th>Year</th>
        <th>Status</th>
        <th>Action</th>
      </tr>

      <%
        boolean hasRows = false;
        while (rs.next()) {
            hasRows = true;
            int id = rs.getInt("ID");
            String status = rs.getString("STATUS");
      %>
      <tr>
        <td><%= id %></td>
        <td><%= rs.getString("NAME") %></td>
        <td><%= rs.getString("EMAIL") %></td>
        <td><%= rs.getString("YEAR") %></td>
        <td><%= status %></td>
        <td>
          <% if (id == currentAdminId) { %>
            N/A
          <% } else if ("BLOCKED".equalsIgnoreCase(status)) { %>
            <a href="adminUsers.jsp?action=unblock&userId=<%= id %>">Unblock</a>
          <% } else { %>
            <a href="adminUsers.jsp?action=block&userId=<%= id %>">Block</a>
          <% } %>
        </td>
      </tr>
      <%
        }
        if (!hasRows) {
      %>
      <tr>
        <td colspan="6">No users found.</td>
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
