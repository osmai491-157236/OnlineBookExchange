<%-- 
    Document   : cancelExchange
    Created on : Dec 3, 2025, 3:36:04 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
request.setCharacterEncoding("UTF-8");

Integer userIdObj = (Integer) session.getAttribute("userId");
String userName   = (String) session.getAttribute("userName");
String userEmail  = (String) session.getAttribute("userEmail");

if (userIdObj == null || userName == null || userEmail == null) {
    response.sendRedirect("login.jsp");
    return;
}
int userId = userIdObj.intValue();

String idParam = request.getParameter("id");
int reqId = Integer.parseInt(idParam);

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
boolean ok = false;
String error = null;

try {
    Class.forName("oracle.jdbc.driver.OracleDriver");
    con = DriverManager.getConnection(
        "jdbc:oracle:thin:@localhost:1521:XE",
        "BOOK_EXCHANGE",
        "157236"
    );
    con.setAutoCommit(false);

    ps = con.prepareStatement(
        "SELECT TARGET_LISTING_ID, OFFER_LISTING_ID, REQUESTER_ID, OWNER_ID, STATUS " +
        "FROM EXCHANGE_REQUESTS WHERE ID = ? FOR UPDATE"
    );
    ps.setInt(1, reqId);
    rs = ps.executeQuery();

    if (!rs.next()) {
        error = "Request not found.";
    } else {
        int targetId   = rs.getInt("TARGET_LISTING_ID");
        int offerId    = rs.getInt("OFFER_LISTING_ID");
        int requesterId= rs.getInt("REQUESTER_ID");
        int ownerId    = rs.getInt("OWNER_ID");
        String status  = rs.getString("STATUS");

        if (userId != requesterId && userId != ownerId) {
            error = "You are not part of this request.";
        } else if (!"PENDING".equalsIgnoreCase(status) &&
                   !"ACCEPTED".equalsIgnoreCase(status)) {
            error = "Request cannot be cancelled in this status.";
        } else {
            
            if ("ACCEPTED".equalsIgnoreCase(status)) {
                PreparedStatement ps1 = con.prepareStatement(
                    "UPDATE LISTINGS SET STATUS = 'AVAILABLE', RESERVED_BY = NULL " +
                    "WHERE ID = ? AND STATUS = 'RESERVED'"
                );
                ps1.setInt(1, targetId);
                int r1 = ps1.executeUpdate();
                ps1.close();

                PreparedStatement ps2 = con.prepareStatement(
                    "UPDATE LISTINGS SET STATUS = 'AVAILABLE', RESERVED_BY = NULL " +
                    "WHERE ID = ? AND STATUS = 'RESERVED'"
                );
                ps2.setInt(1, offerId);
                int r2 = ps2.executeUpdate();
                ps2.close();

                
            }

            PreparedStatement psUpd = con.prepareStatement(
                "UPDATE EXCHANGE_REQUESTS SET STATUS = 'CANCELLED' WHERE ID = ?"
            );
            psUpd.setInt(1, reqId);
            psUpd.executeUpdate();
            psUpd.close();

            con.commit();
            ok = true;
        }
    }

} catch (Exception e) {
    error = e.getMessage();
    try { if (con != null) con.rollback(); } catch (Exception ex) {}
} finally {
    try {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    } catch (Exception ex) {}
}
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Cancel Exchange</title>
  </head>
  <body>
    <h2>Cancel Exchange</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>
    <%
      if (ok) {
    %>
      <p style="color:green;">Exchange request cancelled.</p>
    <%
      } else {
    %>
      <p style="color:red;">Error: <%= error %></p>
    <%
      }
    %>
    <p>
      <a href="exchangeRequests.jsp">Back to Exchange Requests</a> |
      <a href="dashboard.jsp">Dashboard</a>
    </p>
  </body>
</html>

