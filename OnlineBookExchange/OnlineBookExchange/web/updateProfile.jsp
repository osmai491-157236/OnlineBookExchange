<%-- 
    Document   : updateProfile
    Created on : Dec 1, 2025, 4:05:42 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%
    request.setCharacterEncoding("UTF-8");

    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("userEmail") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Integer userId = (Integer) sess.getAttribute("userId");
    String emailFromSession = (String) sess.getAttribute("userEmail");

    if (userId == null && emailFromSession == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String newName = request.getParameter("name");
    String yearStr = request.getParameter("year");
    String newPassword = request.getParameter("password");

    int newYear = 0;
    try {
        newYear = Integer.parseInt(yearStr);
    } catch (Exception ex) {
        newYear = 0;
    }

    int rows = 0;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        Connection con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

        PreparedStatement ps;

        if (newPassword != null && !newPassword.trim().isEmpty()) {
            if (userId != null) {
                ps = con.prepareStatement(
                    "UPDATE USERS SET NAME = ?, YEAR = ?, PASSWORD = ? WHERE ID = ?"
                );
                ps.setString(1, newName);
                ps.setInt(2, newYear);
                ps.setString(3, newPassword);
                ps.setInt(4, userId);
            } else {
                ps = con.prepareStatement(
                    "UPDATE USERS SET NAME = ?, YEAR = ?, PASSWORD = ? WHERE EMAIL = ?"
                );
                ps.setString(1, newName);
                ps.setInt(2, newYear);
                ps.setString(3, newPassword);
                ps.setString(4, emailFromSession);
            }
        } else {
            if (userId != null) {
                ps = con.prepareStatement(
                    "UPDATE USERS SET NAME = ?, YEAR = ? WHERE ID = ?"
                );
                ps.setString(1, newName);
                ps.setInt(2, newYear);
                ps.setInt(3, userId);
            } else {
                ps = con.prepareStatement(
                    "UPDATE USERS SET NAME = ?, YEAR = ? WHERE EMAIL = ?"
                );
                ps.setString(1, newName);
                ps.setInt(2, newYear);
                ps.setString(3, emailFromSession);
            }
        }

        rows = ps.executeUpdate();
        ps.close();
        con.close();
    } catch (Exception e) {
        e.printStackTrace();
    }

    if (rows == 1) {
        sess.setAttribute("userName", newName);
    }
%>
<!DOCTYPE html>
<html>
  <head>
      <meta charset="UTF-8">
      <title>Profile Updated</title>
  </head>
  <body>
  <%
      if (rows == 1) {
  %>
          <h2>Profile updated successfully ✅</h2>
          <p><a href="profile.jsp">Back to Profile</a></p>
          <p><a href="dashboard.jsp">Back to Dashboard</a></p>
  <%
      } else {
  %>
          <h2>Failed to update profile ❌</h2>
          <p><a href="profile.jsp">Back to Profile</a></p>
  <%
      }
  %>
  </body>
</html>

