<%-- 
    Document   : LoginUser
    Created on : Dec 1, 2025, 2:49:15 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    String email    = request.getParameter("email");
    String password = request.getParameter("password");

    boolean loginOk   = false;
    boolean isBlocked = false;
    String userName   = null;
    String userRole   = null;
    int    userId     = -1;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        Connection con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

        
        PreparedStatement ps = con.prepareStatement(
            "SELECT ID, NAME, USER_ROLE, STATUS " +
            "FROM   USERS " +
            "WHERE  EMAIL = ? AND PASSWORD = ?"
        );
        ps.setString(1, email);
        ps.setString(2, password);

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            String status = rs.getString("STATUS");
            isBlocked = "BLOCKED".equalsIgnoreCase(status);

            if (!isBlocked) {
                loginOk  = true;
                userId   = rs.getInt("ID");
                userName = rs.getString("NAME");
                userRole = rs.getString("USER_ROLE");

                session.setAttribute("userId",   userId);
                session.setAttribute("userEmail", email);
                session.setAttribute("userName", userName);
                session.setAttribute("userRole", userRole);
            }
        }

        rs.close();
        ps.close();
        con.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
  <head>
      <meta charset="UTF-8">
      <title>Login Result</title>
  </head>
  <body>
  <%
      if (loginOk) {
          response.sendRedirect("dashboard.jsp");
          return;
      } else if (isBlocked) {
  %>
          <h2>Your account is blocked ❌</h2>
          <p>Please contact the administrator.</p>
          <p><a href="login.jsp">Back to Login</a></p>
  <%
      } else {
  %>
          <h2>Invalid email or password ❗</h2>
          <p><a href="login.jsp">Try again</a></p>
  <%
      }
  %>
  </body>
</html>
