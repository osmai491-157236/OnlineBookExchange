<%-- 
    Document   : home
    Created on : Dec 1, 2025, 2:55:16 AM
    Author     : USER
--%>

<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Dashboard</title>
  </head>
  <body>
  <%
      String userName = (String) session.getAttribute("userName");
      String userEmail = (String) session.getAttribute("userEmail");
      String userRole = (String) session.getAttribute("userRole");

      if (userName == null || userEmail == null) {
          response.sendRedirect("login.jsp");
          return;
      }
  %>

    <h2>Welcome to Online Book Exchange 📚</h2>
    <p>Hello, <b><%= userName %></b> ( <%= userEmail %> )</p>
    <p>Your role: <b><%= userRole %></b></p>

    <p><a href="profile.jsp">My Profile</a></p>

    <hr/>

   <h3>Student actions</h3>
<ul>
     <li><a href="myListings.jsp">My Listings</a></li>
     <li><a href="createListing.jsp">Create New Listing (later)</a></li>
     <li><a href="inbox.jsp">Inbox</a></li>
     <li><a href="sendMessage.jsp">Send Message</a></li>
     <li><a href="exchangeRequests.jsp">Exchange Requests</a></li>
     <p><a href="browseListings.jsp">Browse All Listings</a></p>
</ul>


   <% if ("admin".equalsIgnoreCase(userRole)) { %>
    <h3>Admin actions</h3>
    <ul>
       <li><a href="adminUsers.jsp">Manage Users (later)</a></li>
       <li><a href="adminListings.jsp">Manage Listings</a></li>
       <li><a href="adminConfig.jsp">System Configuration</a></li>
       <p><a href="browseListings.jsp">Browse All Listings</a></p>

    </ul>
<% } %>


    <hr/>
    <p><a href="logout.jsp">Logout</a></p>

  </body>
</html>





