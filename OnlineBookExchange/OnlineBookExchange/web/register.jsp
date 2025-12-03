<%-- 
    Document   : register
    Created on : Dec 1, 2025, 1:57:10 AM
    Author     : USER
--%>

<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>User Register</title>
  </head>
  <body>
    <h2>Register New User</h2>

    <form action="RegisterUser.jsp" method="post">
        Name: <input type="text"   name="uName"  /><br/>
        Email: <input type="email" name="uEmail" /><br/>
        Year:  <input type="number" name="uYear" /><br/>
        Password: <input type="password" name="uPass" /><br/>
        <input type="submit" value="Register" />
    </form>

    <p>Already have an account? <a href="login.jsp">Login here</a></p>
  </body>
</html>
