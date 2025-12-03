<%-- 
    Document   : RegisterUser
    Created on : Dec 1, 2025, 1:59:25 AM
    Author     : USER
--%>

<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.DriverManager"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<jsp:useBean id="user" class="classes.UserBean" scope="session" />
<jsp:setProperty name="user" property="name"   param="uName"  />
<jsp:setProperty name="user" property="email"  param="uEmail" />
<jsp:setProperty name="user" property="year"   param="uYear"  />
<jsp:setProperty name="user" property="password" param="uPass" />

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Register User</title>
    </head>
    <body>
<%
    Class.forName("oracle.jdbc.driver.OracleDriver");

    Connection con = DriverManager.getConnection(
        "jdbc:oracle:thin:@localhost:1521:XE",
        "BOOK_EXCHANGE",      
        "157236"
    );

    String sql = "INSERT INTO USERS " +
                 "(ID, NAME, EMAIL, PASSWORD, YEAR, USER_ROLE, IS_BLOCKED) " +
                 "VALUES (USERS_SEQ.NEXTVAL, ?, ?, ?, ?, 'student', 0)";

    PreparedStatement ps = con.prepareStatement(sql);
    ps.setString(1, user.getName());
    ps.setString(2, user.getEmail());
    ps.setString(3, user.getPassword());
    ps.setInt(4, user.getYear());

    int rows = ps.executeUpdate();
    ps.close();
    con.close();
%>

<% if (rows == 1) { %>
        <h3>User registered successfully 🎉</h3>
        <p>Name: <%= user.getName() %></p>
        <p>Email: <%= user.getEmail() %></p>

        <p>You will be redirected to the login page in 2 seconds...</p>
        <a href="login.jsp">Go to Login now</a>

       
        <%
            response.setHeader("Refresh", "2; URL=login.jsp");
        %>
<% } else { %>
        <h3>Error registering user!</h3>
        <a href="register.jsp">Back to form</a>
<% } %>

    </body>
</html>
