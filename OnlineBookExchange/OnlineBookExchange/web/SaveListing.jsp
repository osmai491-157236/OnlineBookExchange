<%-- 
    Document   : SaveListing
    Created on : Dec 1, 2025, 2:44:50 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="classes.Listing" %>
<%@ page import="classes.ListingFactory" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer ownerIdObj = (Integer) session.getAttribute("userId");
    String ownerEmail  = (String) session.getAttribute("userEmail");
    if (ownerIdObj == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int ownerId = ownerIdObj;

    String title       = request.getParameter("title");
    String author      = request.getParameter("author");
    String edition     = request.getParameter("edition");
    String courseCode  = request.getParameter("courseCode");
    String department  = request.getParameter("department");
    String category    = request.getParameter("category");
    String condition   = request.getParameter("bookCondition");
    String listingType = request.getParameter("type");
    String priceStr    = request.getParameter("price");
    String imageUrl    = request.getParameter("imageUrl");
    String expiryStr   = request.getParameter("expiryDate");

    Double price = null;
    if (priceStr != null && !priceStr.trim().isEmpty()) {
        try {
            price = Double.parseDouble(priceStr);
        } catch (NumberFormatException ex) {
            price = null;
        }
    }

    java.sql.Date expiryDate = null;
    if (expiryStr != null && !expiryStr.trim().isEmpty()) {
        expiryDate = java.sql.Date.valueOf(expiryStr);
    } else {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_MONTH, 30);
        expiryDate = new java.sql.Date(cal.getTimeInMillis());
    }

    boolean ok = false;
    String errorMsg = null;

    try {
        Listing listing = ListingFactory.createListing(
            listingType,
            ownerId,
            title,
            author,
            edition,
            courseCode,
            department,
            category,
            condition,
            price,
            imageUrl,
            expiryDate
        );

        Class.forName("oracle.jdbc.driver.OracleDriver");
        Connection con = DriverManager.getConnection(
            "jdbc:oracle:thin:@localhost:1521:XE",
            "BOOK_EXCHANGE",
            "157236"
        );

       PreparedStatement ps = con.prepareStatement(
       "INSERT INTO LISTINGS " +
       "(ID, USER_ID, TITLE, AUTHOR, EDITION, COURSE_CODE, DEPARTMENT, " +
       " CATEGORY, BOOK_CONDITION, LISTING_TYPE, PRICE, IMAGE_URL, EXPIRY_DATE, CREATED_AT) " +
       "VALUES (LISTINGS_SEQ.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATE)"
);


        ps.setInt(1, listing.getOwnerId());
        ps.setString(2, listing.getTitle());
        ps.setString(3, listing.getAuthor());
        ps.setString(4, listing.getEdition());
        ps.setString(5, listing.getCourseCode());
        ps.setString(6, listing.getDepartment());
        ps.setString(7, listing.getCategory());
        ps.setString(8, listing.getBookCondition());
        ps.setString(9, listing.getListingType());

        if (listing.getPrice() != null) {
            ps.setDouble(10, listing.getPrice());
        } else {
            ps.setNull(10, java.sql.Types.NUMERIC);
        }

        ps.setString(11, listing.getImageUrl());
        ps.setDate(12, listing.getExpiryDate());

        ps.executeUpdate();
        ps.close();
        con.close();

        ok = true;

    } catch (Exception e) {
        errorMsg = e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Save Listing</title>
  </head>
  <body>
  <%
      if (ok) {
  %>
        <h2>Listing saved successfully ✅</h2>
        <p><b>Title:</b> <%= title %></p>
        <p><b>Author:</b> <%= author %></p>
        <p><b>Type:</b> <%= listingType %></p>
        <p><b>Condition:</b> <%= condition %></p>

        <p>
          <a href="createListing.jsp">Create another listing</a> |
          <a href="myListings.jsp">My Listings</a> |
          <a href="dashboard.jsp">Back to Dashboard</a>
        </p>
  <%
      } else {
  %>
        <h2>Error while saving listing ❌</h2>
        <p><b><%= (errorMsg != null ? errorMsg : "Unknown error") %></b></p>
        <p><a href="createListing.jsp">Back to form</a></p>
  <%
      }
  %>
  </body>
</html>



