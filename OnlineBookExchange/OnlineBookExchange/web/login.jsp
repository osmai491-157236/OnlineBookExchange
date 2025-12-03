<%-- 
    Document   : login
    Created on : Dec 1, 2025, 2:48:27 AM
    Author     : USER
--%>

<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Login</title>
  </head>
  <body>
    <h2>Login</h2>

    <form action="LoginUser.jsp" method="post">
        Email: <input type="email" name="email" required /><br/>
        Password: <input type="password" name="password" required /><br/>
        <input type="submit" value="Login" />
    </form>

    <p>
      Not registered yet?
      <a href="register.jsp">Create new account</a>
    </p>
  </body>
</html>



