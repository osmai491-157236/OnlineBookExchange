<%-- 
    Document   : acceptExchange
    Created on : Dec 3, 2025, 3:32:36 AM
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
        error = "Exchange request not found.";
    } else {
        int targetId   = rs.getInt("TARGET_LISTING_ID");
        int offerId    = rs.getInt("OFFER_LISTING_ID");
        int requesterId= rs.getInt("REQUESTER_ID");
        int ownerId    = rs.getInt("OWNER_ID");
        String status  = rs.getString("STATUS");

        if (ownerId != userId) {
            error = "You are not the owner of this request.";
        } else if (!"PENDING".equalsIgnoreCase(status)) {
            error = "Request is not pending.";
        } else {
            
            PreparedStatement ps1 = con.prepareStatement(
                "UPDATE LISTINGS SET STATUS = 'RESERVED', RESERVED_BY = ? " +
                "WHERE ID = ? AND STATUS = 'AVAILABLE'"
            );
            ps1.setInt(1, requesterId);
            ps1.setInt(2, targetId);
            int rows1 = ps1.executeUpdate();
            ps1.close();

            PreparedStatement ps2 = con.prepareStatement(
                "UPDATE LISTINGS SET STATUS = 'RESERVED', RESERVED_BY = ? " +
                "WHERE ID = ? AND STATUS = 'AVAILABLE'"
            );
            ps2.setInt(1, ownerId);
            ps2.setInt(2, offerId);
            int rows2 = ps2.executeUpdate();
            ps2.close();

            if (rows1 == 1 && rows2 == 1) {
                PreparedStatement ps3 = con.prepareStatement(
                    "UPDATE EXCHANGE_REQUESTS " +
                    "SET STATUS = 'ACCEPTED' " +
                    "WHERE ID = ? AND STATUS = 'PENDING'"
                );
                ps3.setInt(1, reqId);
                int rows3 = ps3.executeUpdate();
                ps3.close();

                if (rows3 == 1) {
                    con.commit();
                    ok = true;
                } else {
                    con.rollback();
                    error = "Could not update request status.";
                }
            } else {
                con.rollback();
                error = "One of the books is no longer available.";
            }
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
    <title>Accept Exchange</title>
  </head>
  <body>
    <h2>Accept Exchange</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>
    <%
      if (ok) {
    %>
      <p style="color:green;">Exchange request accepted. Books are now RESERVED.</p>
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

