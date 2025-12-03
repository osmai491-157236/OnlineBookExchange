<%-- 
    Document   : logout
    Created on : Dec 1, 2025, 3:10:18 AM
    Author     : USER
--%>

<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%
    if (session != null) {
        session.invalidate();
    }
    response.sendRedirect("login.jsp");
%>



