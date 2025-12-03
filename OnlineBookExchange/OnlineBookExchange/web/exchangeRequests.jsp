<%-- 
    Document   : exchangeRequests
    Created on : Dec 3, 2025, 3:31:29 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String userName   = (String) session.getAttribute("userName");
    String userEmail  = (String) session.getAttribute("userEmail");
    String userRole   = (String) session.getAttribute("userRole");

    if (userIdObj == null || userName == null || userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = userIdObj.intValue();

    String action = request.getParameter("action");
    String idParam = request.getParameter("id");

    String msg = null;
    String err = null;

    Connection con = null;
    PreparedStatement psIn = null;
    PreparedStatement psOut = null;
    ResultSet rsIn = null;
    ResultSet rsOut = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(
                "jdbc:oracle:thin:@localhost:1521:XE",
                "BOOK_EXCHANGE",
                "157236"
        );

        
        if (action != null && idParam != null) {
            int propId = Integer.parseInt(idParam);
            con.setAutoCommit(false);

                       if ("accept".equals(action)) {

                PreparedStatement psLock = con.prepareStatement(
                    "SELECT p.ID, p.TARGET_LISTING_ID, p.OFFER_LISTING_ID, " +
                    "       p.OWNER_ID, p.PROPOSER_ID, p.STATUS, " +
                    "       t.STATUS AS TARGET_STATUS, " +
                    "       o.STATUS AS OFFER_STATUS " +
                    "FROM   EXCHANGE_PROPOSALS p " +
                    "JOIN   LISTINGS t ON p.TARGET_LISTING_ID = t.ID " +
                    "JOIN   LISTINGS o ON p.OFFER_LISTING_ID  = o.ID " +
                    "WHERE  p.ID = ? FOR UPDATE"
                );
                psLock.setInt(1, propId);
                ResultSet rsLock = psLock.executeQuery();

                if (rsLock.next()) {
                    String status       = rsLock.getString("STATUS");
                    int ownerIdDb       = rsLock.getInt("OWNER_ID");
                    int proposerId      = rsLock.getInt("PROPOSER_ID");
                    int targetId        = rsLock.getInt("TARGET_LISTING_ID");
                    int offerId         = rsLock.getInt("OFFER_LISTING_ID");
                    String targetStatus = rsLock.getString("TARGET_STATUS");
                    String offerStatus  = rsLock.getString("OFFer_STATUS"); // انتبه لحالة الحروف حسب العمود

                    if (!"PENDING".equalsIgnoreCase(status) || ownerIdDb != userId) {
                        err = "Cannot accept this proposal (status changed or not your book).";
                        con.rollback();

                    } else if (!"AVAILABLE".equalsIgnoreCase(targetStatus) ||
                               !"AVAILABLE".equalsIgnoreCase(offerStatus)) {

                        err = "One of the books is no longer available.";
                        con.rollback();

                    } else {
                        
                        PreparedStatement psL = con.prepareStatement(
                            "UPDATE LISTINGS SET STATUS = 'RESERVED', RESERVED_BY = ? " +
                            "WHERE ID = ?"
                        );

                        
                        psL.setInt(1, proposerId);
                        psL.setInt(2, targetId);
                        psL.executeUpdate();

                        
                        psL.setInt(1, ownerIdDb);
                        psL.setInt(2, offerId);
                        psL.executeUpdate();

                        psL.close();

                        PreparedStatement psAcc = con.prepareStatement(
                            "UPDATE EXCHANGE_PROPOSALS " +
                            "SET STATUS = 'ACCEPTED', UPDATED_AT = SYSDATE " +
                            "WHERE ID = ?"
                        );
                        psAcc.setInt(1, propId);
                        psAcc.executeUpdate();
                        psAcc.close();

                        con.commit();
                        msg = "Exchange proposal accepted. Both books are now RESERVED.";
                    }
                } else {
                    err = "Proposal not found.";
                    con.rollback();
                }

                rsLock.close();
                psLock.close();


            } else if ("reject".equals(action)) {
                PreparedStatement psR = con.prepareStatement(
                    "UPDATE EXCHANGE_PROPOSALS " +
                    "SET STATUS = 'REJECTED', UPDATED_AT = SYSDATE " +
                    "WHERE ID = ? AND OWNER_ID = ? AND STATUS = 'PENDING'"
                );
                psR.setInt(1, propId);
                psR.setInt(2, userId);
                int rows = psR.executeUpdate();
                psR.close();
                if (rows > 0) {
                    con.commit();
                    msg = "Proposal rejected.";
                } else {
                    con.rollback();
                    err = "Cannot reject this proposal (maybe not pending or not yours).";
                }

            } else if ("cancel".equals(action)) {
                PreparedStatement psC = con.prepareStatement(
                    "UPDATE EXCHANGE_PROPOSALS " +
                    "SET STATUS = 'CANCELLED', UPDATED_AT = SYSDATE " +
                    "WHERE ID = ? AND PROPOSER_ID = ? AND STATUS = 'PENDING'"
                );
                psC.setInt(1, propId);
                psC.setInt(2, userId);
                int rows = psC.executeUpdate();
                psC.close();
                if (rows > 0) {
                    con.commit();
                    msg = "Proposal cancelled.";
                } else {
                    con.rollback();
                    err = "Cannot cancel this proposal (maybe not pending or not yours).";
                }

            } else if ("confirm".equals(action)) {
                
                PreparedStatement psLock = con.prepareStatement(
                    "SELECT ID, TARGET_LISTING_ID, OFFER_LISTING_ID, OWNER_ID, PROPOSER_ID, " +
                    "       STATUS, OWNER_CONFIRMED, PROPOSER_CONFIRMED " +
                    "FROM EXCHANGE_PROPOSALS WHERE ID = ? FOR UPDATE"
                );
                psLock.setInt(1, propId);
                ResultSet rsLock = psLock.executeQuery();
                if (rsLock.next()) {
                    String status = rsLock.getString("STATUS");
                    int ownerId   = rsLock.getInt("OWNER_ID");
                    int proposerId= rsLock.getInt("PROPOSER_ID");
                    int targetId  = rsLock.getInt("TARGET_LISTING_ID");
                    int offerId   = rsLock.getInt("OFFER_LISTING_ID");
                    String ownerConf   = rsLock.getString("OWNER_CONFIRMED");
                    String proposerConf= rsLock.getString("PROPOSER_CONFIRMED");

                    if (!"ACCEPTED".equalsIgnoreCase(status)) {
                        err = "Cannot confirm. Proposal is not ACCEPTED.";
                        con.rollback();
                    } else {
                        if (userId == ownerId && !"Y".equalsIgnoreCase(ownerConf)) {
                            PreparedStatement psU = con.prepareStatement(
                                "UPDATE EXCHANGE_PROPOSALS " +
                                "SET OWNER_CONFIRMED = 'Y', UPDATED_AT = SYSDATE " +
                                "WHERE ID = ?"
                            );
                            psU.setInt(1, propId);
                            psU.executeUpdate();
                            psU.close();
                            ownerConf = "Y";
                            msg = "You confirmed the exchange.";
                        } else if (userId == proposerId && !"Y".equalsIgnoreCase(proposerConf)) {
                            PreparedStatement psU = con.prepareStatement(
                                "UPDATE EXCHANGE_PROPOSALS " +
                                "SET PROPOSER_CONFIRMED = 'Y', UPDATED_AT = SYSDATE " +
                                "WHERE ID = ?"
                            );
                            psU.setInt(1, propId);
                            psU.executeUpdate();
                            psU.close();
                            proposerConf = "Y";
                            msg = "You confirmed the exchange.";
                        } else {
                            err = "You have already confirmed (or this is not your proposal).";
                        }

                        
                        if ("Y".equalsIgnoreCase(ownerConf) &&
                            "Y".equalsIgnoreCase(proposerConf)) {

                            PreparedStatement psL = con.prepareStatement(
                                "UPDATE LISTINGS " +
                                "SET STATUS = 'EXCHANGED', RESERVED_BY = NULL " +
                                "WHERE ID IN (?, ?)"
                            );
                            psL.setInt(1, targetId);
                            psL.setInt(2, offerId);
                            psL.executeUpdate();
                            psL.close();

                            PreparedStatement psP = con.prepareStatement(
                                "UPDATE EXCHANGE_PROPOSALS " +
                                "SET STATUS = 'COMPLETED', UPDATED_AT = SYSDATE " +
                                "WHERE ID = ?"
                            );
                            psP.setInt(1, propId);
                            psP.executeUpdate();
                            psP.close();

                            msg = "Exchange completed. Both books are marked as EXCHANGED.";
                        }
                        con.commit();
                    }
                } else {
                    err = "Proposal not found.";
                    con.rollback();
                }
                rsLock.close();
                psLock.close();
            }

            con.setAutoCommit(true);
        }

        
       
        String sqlIn =
            "SELECT p.ID, p.STATUS, p.CREATED_AT, p.OWNER_CONFIRMED, p.PROPOSER_CONFIRMED, " +
            "       t.TITLE  AS TARGET_TITLE, t.COURSE_CODE AS TARGET_COURSE, t.STATUS AS TARGET_STATUS, " +
            "       o.TITLE  AS OFFER_TITLE,  o.COURSE_CODE AS OFFER_COURSE,  o.STATUS AS OFFER_STATUS, " +
            "       u.NAME   AS PROPOSER_NAME, u.EMAIL AS PROPOSER_EMAIL " +
            "FROM   EXCHANGE_PROPOSALS p " +
            "JOIN   LISTINGS t ON p.TARGET_LISTING_ID = t.ID " +
            "JOIN   LISTINGS o ON p.OFFER_LISTING_ID  = o.ID " +
            "JOIN   USERS   u ON p.PROPOSER_ID        = u.ID " +
            "WHERE  p.OWNER_ID = ? " +
            "ORDER BY p.CREATED_AT DESC";

        psIn = con.prepareStatement(sqlIn);
        psIn.setInt(1, userId);
        rsIn = psIn.executeQuery();

        
        String sqlOut =
            "SELECT p.ID, p.STATUS, p.CREATED_AT, p.OWNER_CONFIRMED, p.PROPOSER_CONFIRMED, " +
            "       t.TITLE  AS TARGET_TITLE, t.COURSE_CODE AS TARGET_COURSE, t.STATUS AS TARGET_STATUS, " +
            "       o.TITLE  AS OFFER_TITLE,  o.COURSE_CODE AS OFFER_COURSE,  o.STATUS AS OFFER_STATUS, " +
            "       u.NAME   AS OWNER_NAME,   u.EMAIL AS OWNER_EMAIL " +
            "FROM   EXCHANGE_PROPOSALS p " +
            "JOIN   LISTINGS t ON p.TARGET_LISTING_ID = t.ID " +
            "JOIN   LISTINGS o ON p.OFFER_LISTING_ID  = o.ID " +
            "JOIN   USERS   u ON p.OWNER_ID          = u.ID " +
            "WHERE  p.PROPOSER_ID = ? " +
            "ORDER BY p.CREATED_AT DESC";

        psOut = con.prepareStatement(sqlOut);
        psOut.setInt(1, userId);
        rsOut = psOut.executeQuery();

%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Exchange Requests</title>
  </head>
  <body>
    <h2>Exchange Requests</h2>

    <p>
      Logged in as: <b><%= userName %></b> ( <%= userEmail %> ) – role: <%= userRole %>
    </p>

    <p>
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="browseListings.jsp">Browse Listings</a> |
      <a href="logout.jsp">Logout</a>
    </p>
    <hr/>

    <% if (msg != null) { %>
      <p style="color:green;"><%= msg %></p>
    <% } %>
    <% if (err != null) { %>
      <p style="color:red;"><%= err %></p>
    <% } %>

    <h3>Incoming Requests (for your books)</h3>
    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Your Book</th>
        <th>Offered Book</th>
        <th>Proposer</th>
        <th>Status</th>
        <th>Created</th>
        <th>Actions</th>
      </tr>
      <%
        boolean hasIn = false;
        while (rsIn.next()) {
            hasIn = true;
            String status = rsIn.getString("STATUS");
            String ownerConf = rsIn.getString("OWNER_CONFIRMED");
            String proposerConf = rsIn.getString("PROPOSER_CONFIRMED");
            int pid = rsIn.getInt("ID");
      %>
      <tr>
        <td><%= pid %></td>
        <td>
          <%= rsIn.getString("TARGET_TITLE") %> ( <%= rsIn.getString("TARGET_COURSE") %> )
          [<%= rsIn.getString("TARGET_STATUS") %>]
        </td>
        <td>
          <%= rsIn.getString("OFFER_TITLE") %> ( <%= rsIn.getString("OFFER_COURSE") %> )
          [<%= rsIn.getString("OFFER_STATUS") %>]
        </td>
        <td>
          <%= rsIn.getString("PROPOSER_NAME") %>
          ( <%= rsIn.getString("PROPOSER_EMAIL") %> )
        </td>
        <td><%= status %></td>
        <td><%= rsIn.getTimestamp("CREATED_AT") %></td>
        <td>
          <% if ("PENDING".equalsIgnoreCase(status)) { %>
            <a href="exchangeRequests.jsp?action=accept&id=<%= pid %>"
               onclick="return confirm('Accept this exchange?');">Accept</a> |
            <a href="exchangeRequests.jsp?action=reject&id=<%= pid %>"
               onclick="return confirm('Reject this exchange?');">Reject</a> |
            <a href="sendMessage.jsp?toEmail=<%= rsIn.getString("PROPOSER_EMAIL") %>">
              Message
            </a>
          <% } else if ("ACCEPTED".equalsIgnoreCase(status)
                     && !"Y".equalsIgnoreCase(ownerConf)) { %>
            <a href="exchangeRequests.jsp?action=confirm&id=<%= pid %>"
               onclick="return confirm('Confirm that exchange is completed?');">
              Confirm Done
            </a>
          <% } else { %>
            -
          <% } %>
        </td>
      </tr>
      <% } 

         if (!hasIn) { %>
      <tr>
        <td colspan="7">No incoming requests.</td>
      </tr>
      <% } %>
    </table>

    <hr/>

    <h3>Requests You Sent</h3>
    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Their Book</th>
        <th>Your Book (offer)</th>
        <th>Owner</th>
        <th>Status</th>
        <th>Created</th>
        <th>Actions</th>
      </tr>
      <%
        boolean hasOut = false;
        while (rsOut.next()) {
            hasOut = true;
            String status = rsOut.getString("STATUS");
            String ownerConf = rsOut.getString("OWNER_CONFIRMED");
            String proposerConf = rsOut.getString("PROPOSER_CONFIRMED");
            int pid = rsOut.getInt("ID");
      %>
      <tr>
        <td><%= pid %></td>
        <td>
          <%= rsOut.getString("TARGET_TITLE") %> ( <%= rsOut.getString("TARGET_COURSE") %> )
          [<%= rsOut.getString("TARGET_STATUS") %>]
        </td>
        <td>
          <%= rsOut.getString("OFFER_TITLE") %> ( <%= rsOut.getString("OFFER_COURSE") %> )
          [<%= rsOut.getString("OFFER_STATUS") %>]
        </td>
        <td>
          <%= rsOut.getString("OWNER_NAME") %>
          ( <%= rsOut.getString("OWNER_EMAIL") %> )
        </td>
        <td><%= status %></td>
        <td><%= rsOut.getTimestamp("CREATED_AT") %></td>
        <td>
          <% if ("PENDING".equalsIgnoreCase(status)) { %>
            <a href="exchangeRequests.jsp?action=cancel&id=<%= pid %>"
               onclick="return confirm('Cancel this proposal?');">Cancel</a> |
            <a href="sendMessage.jsp?toEmail=<%= rsOut.getString("OWNER_EMAIL") %>">
              Message
            </a>
          <% } else if ("ACCEPTED".equalsIgnoreCase(status)
                     && !"Y".equalsIgnoreCase(proposerConf)) { %>
            <a href="exchangeRequests.jsp?action=confirm&id=<%= pid %>"
               onclick="return confirm('Confirm that exchange is completed?');">
              Confirm Done
            </a>
          <% } else { %>
            -
          <% } %>
        </td>
      </tr>
      <% } 

         if (!hasOut) { %>
      <tr>
        <td colspan="7">You have not sent any exchange requests.</td>
      </tr>
      <% } %>
    </table>

  </body>
</html>

<%
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        try { if (con != null) con.rollback(); } catch (Exception ex) {}
    } finally {
        if (rsIn != null)  try { rsIn.close();  } catch (Exception ex) {}
        if (rsOut != null) try { rsOut.close(); } catch (Exception ex) {}
        if (psIn != null)  try { psIn.close();  } catch (Exception ex) {}
        if (psOut != null) try { psOut.close(); } catch (Exception ex) {}
        if (con != null)   try { con.close();   } catch (Exception ex) {}
    }
%>
