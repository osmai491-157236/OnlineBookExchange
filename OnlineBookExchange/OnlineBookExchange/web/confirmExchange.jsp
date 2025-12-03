<%-- 
    Document   : confirmExchange
    Created on : Dec 3, 2025, 3:35:09 AM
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
        "SELECT TARGET_LISTING_ID, OFFER_LISTING_ID, REQUESTER_ID, OWNER_ID, STATUS, " +
        "       OWNER_CONFIRMED, REQUESTER_CONFIRMED " +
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
        String ownerC  = rs.getString("OWNER_CONFIRMED");
        String reqC    = rs.getString("REQUESTER_CONFIRMED");

        if (!"ACCEPTED".equalsIgnoreCase(status)) {
            error = "Request is not in ACCEPTED status.";
        } else if (userId != ownerId && userId != requesterId) {
            error = "You are not part of this exchange.";
        } else {
            
            int rowsUpdate = 0;
            if (userId == ownerId && !"Y".equalsIgnoreCase(ownerC)) {
                PreparedStatement psUpd = con.prepareStatement(
                    "UPDATE EXCHANGE_REQUESTS " +
                    "SET OWNER_CONFIRMED = 'Y' " +
                    "WHERE ID = ? AND OWNER_ID = ? AND OWNER_CONFIRMED = 'N'"
                );
                psUpd.setInt(1, reqId);
                psUpd.setInt(2, ownerId);
                rowsUpdate = psUpd.executeUpdate();
                psUpd.close();
            } else if (userId == requesterId && !"Y".equalsIgnoreCase(reqC)) {
                PreparedStatement psUpd = con.prepareStatement(
                    "UPDATE EXCHANGE_REQUESTS " +
                    "SET REQUESTER_CONFIRMED = 'Y' " +
                    "WHERE ID = ? AND REQUESTER_ID = ? AND REQUESTER_CONFIRMED = 'N'"
                );
                psUpd.setInt(1, reqId);
                psUpd.setInt(2, requesterId);
                rowsUpdate = psUpd.executeUpdate();
                psUpd.close();
            } else {
                error = "You have already confirmed.";
            }

            if (error == null && rowsUpdate == 0) {
                error = "Could not update confirmation flag.";
            }

            
            if (error == null) {
                PreparedStatement psRe = con.prepareStatement(
                    "SELECT OWNER_CONFIRMED, REQUESTER_CONFIRMED " +
                    "FROM EXCHANGE_REQUESTS WHERE ID = ?"
                );
                psRe.setInt(1, reqId);
                ResultSet rs2 = psRe.executeQuery();
                String oc = null;
                String rc = null;
                if (rs2.next()) {
                    oc = rs2.getString("OWNER_CONFIRMED");
                    rc = rs2.getString("REQUESTER_CONFIRMED");
                }
                rs2.close();
                psRe.close();

                
                if ("Y".equalsIgnoreCase(oc) && "Y".equalsIgnoreCase(rc)) {
                    PreparedStatement psL1 = con.prepareStatement(
                        "UPDATE LISTINGS SET STATUS = 'EXCHANGED' " +
                        "WHERE ID = ? AND STATUS = 'RESERVED'"
                    );
                    psL1.setInt(1, targetId);
                    int r1 = psL1.executeUpdate();
                    psL1.close();

                    PreparedStatement psL2 = con.prepareStatement(
                        "UPDATE LISTINGS SET STATUS = 'EXCHANGED' " +
                        "WHERE ID = ? AND STATUS = 'RESERVED'"
                    );
                    psL2.setInt(1, offerId);
                    int r2 = psL2.executeUpdate();
                    psL2.close();

                    if (r1 == 1 && r2 == 1) {
                        PreparedStatement psReq = con.prepareStatement(
                            "UPDATE EXCHANGE_REQUESTS SET STATUS = 'COMPLETED' WHERE ID = ?"
                        );
                        psReq.setInt(1, reqId);
                        psReq.executeUpdate();
                        psReq.close();
                    } else {
                        error = "Could not update listings to EXCHANGED.";
                    }
                }
            }

            if (error == null) {
                con.commit();
                ok = true;
            } else {
                con.rollback();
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
    <title>Confirm Exchange</title>
  </head>
  <body>
    <h2>Confirm Exchange</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>
    <%
      if (ok) {
    %>
      <p style="color:green;">Your confirmation has been recorded.
     
      </p>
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

