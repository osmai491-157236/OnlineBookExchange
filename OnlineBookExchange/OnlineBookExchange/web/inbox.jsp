<%-- 
    Document   : inbox
    Created on : Dec 1, 2025, 4:23:24 PM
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
            "SELECT m.ID, m.SUBJECT, m.BODY, m.SENT_AT, " +
            "       u.NAME AS SENDER_NAME, u.EMAIL AS SENDER_EMAIL " +
            "FROM   MESSAGES m " +
            "JOIN   USERS u ON m.SENDER_ID = u.ID " +
            "WHERE  m.RECEIVER_ID = ? " +
            "ORDER BY m.SENT_AT DESC";

        ps = con.prepareStatement(sql);
        ps.setInt(1, userId);
        rs = ps.executeQuery();

%>
<!DOCTYPE html>
<html>
  <head>
      <meta charset="UTF-8">
      <title>Inbox</title>
  </head>
  <body>
      <h2>Inbox</h2>
      <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
      <p>
          <a href="dashboard.jsp">Back to Dashboard</a> |
          <a href="sendMessage.jsp">Compose</a>
      </p>
      <hr/>

      <table border="1" cellspacing="0" cellpadding="5">
          <tr>
              <th>From</th>
              <th>Subject</th>
              <th>Snippet</th>
              <th>Date</th>
          </tr>

          <%
              boolean hasRows = false;
              while (rs.next()) {
                  hasRows = true;
                  String subj   = rs.getString("SUBJECT");
                  String body   = rs.getString("BODY");
                  String snippet = (body != null && body.length() > 50)
                                   ? body.substring(0, 50) + "..."
                                   : body;
          %>
          <tr>
              <td><%= rs.getString("SENDER_NAME") %> ( <%= rs.getString("SENDER_EMAIL") %> )</td>
              <td><%= subj %></td>
              <td><%= snippet %></td>
              <td><%= rs.getDate("SENT_AT") %></td>
          </tr>
          <%
              }
              if (!hasRows) {
          %>
          <tr>
              <td colspan="4">No messages yet.</td>
          </tr>
          <%
              }
          %>
      </table>
  </body>
</html>

<%
    } catch (Exception e) {
        error = e.getMessage();
%>
    <p style="color:red;">Error: <%= error %></p>
<%
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ex) {}
        if (ps != null) try { ps.close(); } catch (Exception ex) {}
        if (con != null) try { con.close(); } catch (Exception ex) {}
    }
%>


