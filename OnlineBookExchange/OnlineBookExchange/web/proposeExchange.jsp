<%-- 
    Document   : proposeExchange
    Created on : Dec 3, 2025, 2:51:39 AM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String  userName  = (String)  session.getAttribute("userName");
    String  userEmail = (String)  session.getAttribute("userEmail");

    if (userIdObj == null || userName == null || userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = userIdObj.intValue();

    String method      = request.getMethod();
    String targetParam = request.getParameter("targetId");   
    String offerParam  = request.getParameter("offerId");    

    String msg = null;
    String err = null;

    Connection con = null;
    PreparedStatement psTarget = null;
    PreparedStatement psMine   = null;
    ResultSet rsTarget = null;
    ResultSet rsMine   = null;

    
    Integer targetId      = null;
    String  tTitle        = null;
    String  tCourse       = null;
    String  tCondition    = null;
    double  tPrice        = 0.0;
    String  tStatus       = null;
    String  ownerName     = null;
    String  ownerEmail    = null;
    Integer ownerId       = null;

    try {
        if (targetParam == null) {
            err = "Missing target listing id.";
        } else {
            targetId = Integer.parseInt(targetParam);

            Class.forName("oracle.jdbc.driver.OracleDriver");
            con = DriverManager.getConnection(
                    "jdbc:oracle:thin:@localhost:1521:XE",
                    "BOOK_EXCHANGE",
                    "157236"
            );

            
            String sqlTarget =
                "SELECT L.ID, L.TITLE, L.COURSE_CODE, L.BOOK_CONDITION, " +
                "       L.PRICE, L.STATUS, U.ID AS OWNER_ID, " +
                "       U.NAME AS OWNER_NAME, U.EMAIL AS OWNER_EMAIL " +
                "FROM   LISTINGS L " +
                "JOIN   USERS U ON L.USER_ID = U.ID " +
                "WHERE  L.ID = ? " +
                "  AND  UPPER(L.LISTING_TYPE) = 'EXCHANGE'";

            psTarget = con.prepareStatement(sqlTarget);
            psTarget.setInt(1, targetId);
            rsTarget = psTarget.executeQuery();

            if (rsTarget.next()) {
                tTitle     = rsTarget.getString("TITLE");
                tCourse    = rsTarget.getString("COURSE_CODE");
                tCondition = rsTarget.getString("BOOK_CONDITION");
                tPrice     = rsTarget.getDouble("PRICE");
                tStatus    = rsTarget.getString("STATUS");
                ownerId    = rsTarget.getInt("OWNER_ID");
                ownerName  = rsTarget.getString("OWNER_NAME");
                ownerEmail = rsTarget.getString("OWNER_EMAIL");
            } else {
                err = "Target listing not found.";
            }

           
            if (err == null && (
                    "RESERVED".equalsIgnoreCase(tStatus) ||
                    "SOLD".equalsIgnoreCase(tStatus) ||
                    "EXCHANGED".equalsIgnoreCase(tStatus))) {
                err = "Target listing is not available for exchange.";
            }

          
            if (err == null && "POST".equalsIgnoreCase(method)) {
                if (offerParam == null || offerParam.trim().isEmpty()) {
                    err = "You must select one of your exchange listings.";
                } else {
                    int offerId = Integer.parseInt(offerParam);

                    con.setAutoCommit(false);

                    
                    PreparedStatement psCheckMine = con.prepareStatement(
                        "SELECT ID, STATUS FROM LISTINGS " +
                        "WHERE ID = ? AND USER_ID = ? " +
                        "  AND UPPER(LISTING_TYPE) = 'EXCHANGE' FOR UPDATE"
                    );
                    psCheckMine.setInt(1, offerId);
                    psCheckMine.setInt(2, userId);
                    ResultSet rsCheckMine = psCheckMine.executeQuery();

                    boolean okMine = false;
                    if (rsCheckMine.next()) {
                        String s = rsCheckMine.getString("STATUS");
                        if ("AVAILABLE".equalsIgnoreCase(s)) {
                            okMine = true;
                        }
                    }
                    rsCheckMine.close();
                    psCheckMine.close();

                    
                    PreparedStatement psCheckTarget = con.prepareStatement(
                        "SELECT ID, STATUS FROM LISTINGS " +
                        "WHERE ID = ? FOR UPDATE"
                    );
                    psCheckTarget.setInt(1, targetId);
                    ResultSet rsCheckTarget = psCheckTarget.executeQuery();

                    boolean okTarget = false;
                    if (rsCheckTarget.next()) {
                        String s = rsCheckTarget.getString("STATUS");
                        if ("AVAILABLE".equalsIgnoreCase(s)) {
                            okTarget = true;
                        }
                    }
                    rsCheckTarget.close();
                    psCheckTarget.close();

                    if (!okMine || !okTarget) {
                        err = "One of the books is no longer available.";
                        con.rollback();
                    } else {
                        
                        PreparedStatement psIns = con.prepareStatement(
                            "INSERT INTO EXCHANGE_PROPOSALS " +
                            " (ID, TARGET_LISTING_ID, OFFER_LISTING_ID, " +
                            "  OWNER_ID, PROPOSER_ID, STATUS, " +
                            "  CREATED_AT, OWNER_CONFIRMED, PROPOSER_CONFIRMED) " +
                            "VALUES (EXCHANGE_PROPOSALS_SEQ.NEXTVAL, ?, ?, ?, ?, " +
                            "        'PENDING', SYSDATE, 'N', 'N')"
                        );
                        psIns.setInt(1, targetId);    
                        psIns.setInt(2, offerId);     
                        psIns.setInt(3, ownerId);     
                        psIns.setInt(4, userId);      
                        int rows = psIns.executeUpdate();
                        psIns.close();

                        if (rows == 1) {
                            con.commit();
                            msg = "Exchange request sent successfully.";
                        } else {
                            err = "Could not create exchange proposal.";
                            con.rollback();
                        }
                    }

                    con.setAutoCommit(true);
                }
            }

            
            String sqlMine =
                "SELECT ID, TITLE, COURSE_CODE, BOOK_CONDITION " +
                "FROM   LISTINGS " +
                "WHERE  USER_ID = ? " +
                "  AND  UPPER(LISTING_TYPE) = 'EXCHANGE' " +
                "  AND  UPPER(STATUS) = 'AVAILABLE' " +
                "  AND  ID <> ? " +
                "ORDER BY CREATED_AT DESC";

            psMine = con.prepareStatement(sqlMine);
            psMine.setInt(1, userId);
            psMine.setInt(2, targetId);
            rsMine = psMine.executeQuery();
        }
%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Propose Exchange</title>
  </head>
  <body>
    <h2>Propose Exchange</h2>

    <p>
      Logged in as: <b><%= userName %></b> ( <%= userEmail %> )
    </p>
    <hr/>

    <% if (msg != null) { %>
      <p style="color:green;"><%= msg %></p>
    <% } %>
    <% if (err != null) { %>
      <p style="color:red;"><%= err %></p>
    <% } %>

    <% if (targetId != null && err == null) { %>
      <h3>Target Listing (Owner's Book)</h3>
      <ul>
        <li><b>Title:</b> <%= tTitle %></li>
        <li><b>Course:</b> <%= tCourse %></li>
        <li><b>Condition:</b> <%= tCondition %></li>
        <li><b>Price:</b> <%= tPrice %></li>
        <li><b>Status:</b> <%= tStatus %></li>
        <li><b>Owner:</b> <%= ownerName %> ( <%= ownerEmail %> )</li>
      </ul>

      <h3>Your Exchange Listings (Available)</h3>

      <form method="post" action="proposeExchange.jsp?targetId=<%= targetId %>">
        <p>
          Select one of your books to offer in exchange:
          <select name="offerId">
            <option value="">-- Select --</option>
            <%
              boolean hasMine = false;
              while (rsMine.next()) {
                  hasMine = true;
            %>
            <option value="<%= rsMine.getInt("ID") %>">
              [ID <%= rsMine.getInt("ID") %>] 
              <%= rsMine.getString("TITLE") %> - 
              <%= rsMine.getString("COURSE_CODE") %> - 
              <%= rsMine.getString("BOOK_CONDITION") %>
            </option>
            <% }
               if (!hasMine) { %>
            </select>
            <br/>
            <span style="color:red;">You don't have any available exchange listings.</span>
            <% } else { %>
            </select>
            <input type="submit" value="Send Exchange Request" />
            <% } %>
        </p>
      </form>
    <% } %>

    <p><a href="browseListings.jsp">Back to Browse Listings</a></p>
  </body>
</html>

<%
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        try { if (con != null) con.rollback(); } catch (Exception ex) {}
    } finally {
        if (rsTarget != null) try { rsTarget.close(); } catch (Exception ex) {}
        if (rsMine   != null) try { rsMine.close();   } catch (Exception ex) {}
        if (psTarget != null) try { psTarget.close(); } catch (Exception ex) {}
        if (psMine   != null) try { psMine.close();   } catch (Exception ex) {}
        if (con      != null) try { con.close();      } catch (Exception ex) {}
    }
%>
