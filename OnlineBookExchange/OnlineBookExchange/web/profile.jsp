<%-- 
    Document   : profile
    Created on : Dec 1, 2025, 4:04:52 PM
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

    String name = null;
    Integer year = null;
    String role = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        Connection con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

        PreparedStatement ps;
        if (userId != null) {
            ps = con.prepareStatement(
                "SELECT NAME, EMAIL, YEAR, USER_ROLE FROM USERS WHERE ID = ?"
            );
            ps.setInt(1, userId);
        } else {
            ps = con.prepareStatement(
                "SELECT NAME, EMAIL, YEAR, USER_ROLE FROM USERS WHERE EMAIL = ?"
            );
            ps.setString(1, emailFromSession);
        }

        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            name = rs.getString("NAME");
            emailFromSession = rs.getString("EMAIL");
            year = rs.getInt("YEAR");
            role = rs.getString("USER_ROLE");
        }

        rs.close();
        ps.close();
        con.close();
    } catch (Exception e) {
        e.printStackTrace();
    }

    if (name == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
  <head>
      <meta charset="UTF-8">
      <title>My Profile</title>
  </head>
  <body>
      <h2>My Profile</h2>

      <p>Logged in as: <b><%= emailFromSession %></b></p>

      <form action="updateProfile.jsp" method="post">
          <table>
              <tr>
                  <td>Name:</td>
                  <td>
                      <input type="text" name="name"
                             value="<%= name %>" required/>
                  </td>
              </tr>

              <tr>
                  <td>Email:</td>
                  <td>
                      <input type="text" value="<%= emailFromSession %>"
                             disabled />
                  </td>
              </tr>

              <tr>
                  <td>Year:</td>
                  <td>
                      <input type="number" name="year"
                             value="<%= year %>" min="1" max="10" required/>
                  </td>
              </tr>

              <tr>
                  <td>Role:</td>
                  <td>
                      <input type="text" value="<%= role %>" disabled/>
                  </td>
              </tr>

              <tr>
                  <td>New Password:</td>
                  <td>
                      <input type="password" name="password"/>
                      <small>()</small>
                  </td>
              </tr>

              <tr>
                  <td></td>
                  <td>
                      <input type="submit" value="Save Changes"/>
                  </td>
              </tr>
          </table>
      </form>

      <p>
          <a href="dashboard.jsp">Back to Dashboard</a> |
          <a href="logout.jsp">Logout</a>
      </p>
  </body>
</html>

