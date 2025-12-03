<%-- 
    Document   : createListing
    Created on : Dec 1, 2025, 2:44:23 PM
    Author     : USER
--%>

<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Create Listing</title>
  </head>
  <body>
  <%
      Integer userId = (Integer) session.getAttribute("userId");
      String userName = (String) session.getAttribute("userName");

      if (userId == null) {
          response.sendRedirect("login.jsp");
          return;
      }
  %>

    <h2>Create New Listing 📚</h2>
    <p>Logged in as: <b><%= userName %></b></p>
    <hr/>

    <form action="SaveListing.jsp" method="post">

      Title: <input type="text" name="title" required /> <br/><br/>

      Author: <input type="text" name="author" /> <br/><br/>

      Edition: <input type="text" name="edition" /> <br/><br/>

      Course Code: <input type="text" name="courseCode" /> <br/><br/>

      Department: <input type="text" name="department" /> <br/><br/>

      Category:
      <select name="category">
        <option value="">-- Select --</option>
        <option value="Programming">Programming</option>
        <option value="Math">Math</option>
        <option value="Science">Science</option>
        <option value="Other">Other</option>
      </select>
      <br/><br/>

      Book Condition:
      <select name="bookCondition">
        <option value="New">New</option>
        <option value="Like New">Like New</option>
        <option value="Used">Used</option>
        <option value="Damaged">Damaged</option>
      </select>
      <br/><br/>

      Type:
      <select name="type">
        <option value="sell">Sell</option>
        <option value="exchange">Exchange</option>
      </select>
      <br/><br/>

      Price (for sell): <input type="number" step="0.01" name="price" /> <br/><br/>

      Image URL (optional): <input type="text" name="imagePath" size="40" /> <br/><br/>

      Expiry Date (YYYY-MM-DD, optional):
      <input type="text" name="expiryDate" placeholder="2025-12-31" /> <br/><br/>

      <input type="submit" value="Save Listing" />
    </form>

    <hr/>
    <p><a href="dashboard.jsp">Back to Dashboard</a></p>

  </body>
</html>

