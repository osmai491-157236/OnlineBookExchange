<%-- 
    Document   : handleExchangeRequest
    Created on : Dec 3, 2025, 4:16:31 AM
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

    String action = request.getParameter("action");   
    String idParam = request.getParameter("id");      

    String msg = null;
    String err = null;

    if (idParam == null || action == null) {
        err = "Missing request parameters.";
    } else {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            con = DriverManager.getConnection(
                    "jdbc:oracle:thin:@localhost:1521:XE",
                    "BOOK_EXCHANGE",
                    "157236"
            );
            con.setAutoCommit(false);   

            int proposalId = Integer.parseInt(idParam);

            
            String selectSql =
                "SELECT p.ID, p.TARGET_LISTING_ID, p.OFFER_LISTING_ID, " +
                "       p.TARGET_OWNER_ID, p.OFFER_OWNER_ID, " +
                "       p.STATUS, p.OWNER_CONFIRMED, p.OFFER_CONFIRMED, " +
                "       lt.STATUS AS TARGET_STATUS, " +
                "       lo.STATUS AS OFFER_STATUS " +
                "FROM   EXCHANGE_PROPOSALS p " +
                "JOIN   LISTINGS lt ON p.TARGET_LISTING_ID = lt.ID " +
                "JOIN   LISTINGS lo ON p.OFFER_LISTING_ID = lo.ID " +
                "WHERE  p.ID = ? " +
                "FOR UPDATE";

            ps = con.prepareStatement(selectSql);
            ps.setInt(1, proposalId);
            rs = ps.executeQuery();

            if (!rs.next()) {
                err = "Exchange proposal not found.";
            } else {
                int targetListingId = rs.getInt("TARGET_LISTING_ID");
                int offerListingId  = rs.getInt("OFFER_LISTING_ID");
                int targetOwnerId   = rs.getInt("TARGET_OWNER_ID");
                int offerOwnerId    = rs.getInt("OFFER_OWNER_ID");
                String status       = rs.getString("STATUS");
                String targetStatus = rs.getString("TARGET_STATUS");
                String offerStatus  = rs.getString("OFFER_STATUS");
                String ownerConf    = rs.getString("OWNER_CONFIRMED");
                String offerConf    = rs.getString("OFFER_CONFIRMED");

                
                if ("accept".equalsIgnoreCase(action)) {

                    if (userId != targetOwnerId) {
                        err = "Only the owner of the target listing can accept.";
                    } else if (!"PENDING".equalsIgnoreCase(status)) {
                        err = "Only pending requests can be accepted.";
                    } else if (!"AVAILABLE".equalsIgnoreCase(targetStatus)
                            || !"AVAILABLE".equalsIgnoreCase(offerStatus)) {
                        err = "Listings are not available anymore.";
                    } else {
                      
                        PreparedStatement psL =
                            con.prepareStatement(
                                "UPDATE LISTINGS SET STATUS = 'RESERVED' " +
                                "WHERE ID = ? AND STATUS = 'AVAILABLE'"
                            );
                        psL.setInt(1, targetListingId);
                        int r1 = psL.executeUpdate();

                        psL.setInt(1, offerListingId);
                        int r2 = psL.executeUpdate();
                        psL.close();

                        if (r1 == 1 && r2 == 1) {
                            PreparedStatement psP =
                                con.prepareStatement(
                                    "UPDATE EXCHANGE_PROPOSALS " +
                                    "SET STATUS = 'ACCEPTED' " +
                                    "WHERE ID = ? AND STATUS = 'PENDING'"
                                );
                            psP.setInt(1, proposalId);
                            psP.executeUpdate();
                            psP.close();
                            con.commit();
                            msg = "Exchange request accepted. Both listings are now RESERVED.";
                        } else {
                            con.rollback();
                            err = "Could not reserve listings. They may have changed.";
                        }
                    }

               
                } else if ("reject".equalsIgnoreCase(action)) {

                    if (userId != targetOwnerId) {
                        err = "Only the owner of the target listing can reject.";
                    } else if (!"PENDING".equalsIgnoreCase(status)) {
                        err = "Only pending requests can be rejected.";
                    } else {
                        PreparedStatement psP =
                            con.prepareStatement(
                                "UPDATE EXCHANGE_PROPOSALS " +
                                "SET STATUS = 'REJECTED' " +
                                "WHERE ID = ? AND STATUS = 'PENDING'"
                            );
                        psP.setInt(1, proposalId);
                        psP.executeUpdate();
                        psP.close();
                        con.commit();
                        msg = "Exchange request rejected.";
                    }

               
                } else if ("cancel".equalsIgnoreCase(action)) {

                    if (userId != offerOwnerId) {
                        err = "Only the proposer can cancel this request.";
                    } else if (!"PENDING".equalsIgnoreCase(status)
                            && !"ACCEPTED".equalsIgnoreCase(status)) {
                        err = "Only pending or accepted requests can be cancelled.";
                    } else {
                       
                        if ("ACCEPTED".equalsIgnoreCase(status)) {
                            PreparedStatement psL =
                                con.prepareStatement(
                                    "UPDATE LISTINGS SET STATUS = 'AVAILABLE', RESERVED_BY = NULL " +
                                    "WHERE ID = ? AND STATUS = 'RESERVED'"
                                );
                            psL.setInt(1, targetListingId);
                            psL.executeUpdate();
                            psL.setInt(1, offerListingId);
                            psL.executeUpdate();
                            psL.close();
                        }

                        PreparedStatement psP =
                            con.prepareStatement(
                                "UPDATE EXCHANGE_PROPOSALS " +
                                "SET STATUS = 'CANCELLED' " +
                                "WHERE ID = ?"
                            );
                        psP.setInt(1, proposalId);
                        psP.executeUpdate();
                        psP.close();
                        con.commit();
                        msg = "Exchange request cancelled.";
                    }

               
                } else if ("confirm".equalsIgnoreCase(action)) {

                    boolean isTargetOwner = (userId == targetOwnerId);
                    boolean isOfferOwner  = (userId == offerOwnerId);

                    if (!isTargetOwner && !isOfferOwner) {
                        err = "You are not part of this exchange.";
                    } else if (!"ACCEPTED".equalsIgnoreCase(status)) {
                        err = "Only accepted requests can be confirmed.";
                    } else {
                       
                        if (isTargetOwner && !"Y".equalsIgnoreCase(ownerConf)) {
                            PreparedStatement psC =
                                con.prepareStatement(
                                    "UPDATE EXCHANGE_PROPOSALS " +
                                    "SET OWNER_CONFIRMED = 'Y' " +
                                    "WHERE ID = ?"
                                );
                            psC.setInt(1, proposalId);
                            psC.executeUpdate();
                            psC.close();
                            ownerConf = "Y";
                        }
                        if (isOfferOwner && !"Y".equalsIgnoreCase(offerConf)) {
                            PreparedStatement psC =
                                con.prepareStatement(
                                    "UPDATE EXCHANGE_PROPOSALS " +
                                    "SET OFFER_CONFIRMED = 'Y' " +
                                    "WHERE ID = ?"
                                );
                            psC.setInt(1, proposalId);
                            psC.executeUpdate();
                            psC.close();
                            offerConf = "Y";
                        }

                       
                        if ("Y".equalsIgnoreCase(ownerConf)
                                && "Y".equalsIgnoreCase(offerConf)) {

                            PreparedStatement psL =
                                con.prepareStatement(
                                    "UPDATE LISTINGS SET STATUS = 'EXCHANGED' " +
                                    "WHERE ID IN (?, ?)"
                                );
                            psL.setInt(1, targetListingId);
                            psL.setInt(2, offerListingId);
                            psL.executeUpdate();
                            psL.close();

                            PreparedStatement psP =
                                con.prepareStatement(
                                    "UPDATE EXCHANGE_PROPOSALS " +
                                    "SET STATUS = 'COMPLETED' " +
                                    "WHERE ID = ?"
                                );
                            psP.setInt(1, proposalId);
                            psP.executeUpdate();
                            psP.close();

                            con.commit();
                            msg = "Exchange completed. Both listings marked as EXCHANGED.";
                        } else {
                            con.commit();
                            msg = "Your confirmation is saved. Waiting for the other user.";
                        }
                    }

                } else {
                    err = "Unknown action.";
                }
            }

        } catch (Exception e) {
            if (e != null) e.printStackTrace();
            err = "Error: " + e.getMessage();
            try { if (con != null) con.rollback(); } catch (Exception ex) {}
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ex) {}
            try { if (ps != null) ps.close(); } catch (Exception ex) {}
            try { if (con != null) con.close(); } catch (Exception ex) {}
        }
    }
%>

<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Exchange Request Action</title>
  </head>
  <body>
    <h2>Exchange Request</h2>
    <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
    <hr/>

    <% if (msg != null) { %>
      <p style="color:green;"><%= msg %></p>
    <% } %>

    <% if (err != null) { %>
      <p style="color:red;"><%= err %></p>
    <% } %>

    <p>
      <a href="exchangeRequests.jsp">Back to Exchange Requests</a> |
      <a href="dashboard.jsp">Dashboard</a>
    </p>
  </body>
</html>
