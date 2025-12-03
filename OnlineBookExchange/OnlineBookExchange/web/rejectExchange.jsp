<%-- 
    Document   : rejectExchange
    Created on : Dec 3, 2025, 3:34:27 AM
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
int reqId = Integer.parseInt(idParam);

Connection con = null;
PreparedStatement ps = null;
boolean ok = false;
String error = null;

try {
    Class.forName("oracle.jdbc.driver.OracleDriver");
    con = DriverManager.getConnection(
        "jdbc:oracle:thin:@localhost:1521:XE",
        "BOOK_EXCHANGE",
        "157236"
    );

    ps = con.prepareStatement(
        "UPDATE EXCHANGE_REQUESTS " +
        "SET STATUS = 'REJECTED' " +
        "WHERE ID = ? AND OWNER_ID = ? AND STATUS = 'PENDING'"
    );
    ps.setInt(1, reqId);
    ps.setInt(2, userId);
    int rows = ps.executeUpdate();

    ok = (rows == 1);
    if (!ok) {
        error = "Request not found or not pending.";
    }

} catch (Exception e) {
    error = e.getMessage();
} finally {
    try {
        if (ps != null) ps.close();
        if (con != null) con.close();
    } catch (Exception ex) {}
}
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Reject Exchange</title>
  </head>
  <body>
    <h2>Reject Exchange</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>
    <%
      if (ok) {
    %>
      <p style="color:green;">Exchange request rejected.</p>
    <%
      } else {
    %>
      <p style="color:red;">Error: <%= error %></p>
    <%
      }
    %>
    <p>
      <a href="exchangeRequests.jsp">Back to Exchange Requests</a> |
      <a href="dashboard.jsp">Dashboard</a>
    </p>
  </body>
</html>

