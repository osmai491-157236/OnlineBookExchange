<%-- 
    Document   : sendMessage
    Created on : Dec 1, 2025, 4:23:04 PM
    Author     : USER
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userIdObj = (Integer) session.getAttribute("userId");
    String userName   = (String) session.getAttribute("userName");
    String userEmail  = (String) session.getAttribute("userEmail");

    if (userIdObj == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = userIdObj.intValue();

    String method = request.getMethod();
    boolean sent  = false;
    String error  = null;

    if ("POST".equalsIgnoreCase(method)) {
        String toEmail = request.getParameter("toEmail");
        String subject = request.getParameter("subject");
        String body    = request.getParameter("body");

        if (toEmail != null && toEmail.trim().length() > 0 &&
            body    != null && body.trim().length()    > 0) {

            Connection con = null;
            PreparedStatement psUser = null;
            PreparedStatement psMsg  = null;
            ResultSet rsUser = null;

            try {
                Class.forName("oracle.jdbc.driver.OracleDriver");
                con = DriverManager.getConnection(
                        "jdbc:oracle:thin:@localhost:1521:XE",
                        "BOOK_EXCHANGE",
                        "157236"
                );

                psUser = con.prepareStatement(
                        "SELECT ID FROM USERS WHERE EMAIL = ?"
                );
                psUser.setString(1, toEmail);
                rsUser = psUser.executeQuery();

                if (rsUser.next()) {
                    int receiverId = rsUser.getInt("ID");

                    psMsg = con.prepareStatement(
                            "INSERT INTO MESSAGES " +
                            "(ID, SENDER_ID, RECEIVER_ID, SUBJECT, BODY) " +
                            "VALUES (MESSAGES_SEQ.NEXTVAL, ?, ?, ?, ?)"
                    );
                    psMsg.setInt(1, userId);
                    psMsg.setInt(2, receiverId);
                    psMsg.setString(3, subject);
                    psMsg.setString(4, body);

                    int rows = psMsg.executeUpdate();
                    if (rows == 1) {
                        sent = true;
                    } else {
                        error = "Could not send message.";
                    }
                } else {
                    error = "No user found with this email.";
                }
            } catch (Exception e) {
                error = "Error: " + e.getMessage();
            } finally {
                if (rsUser != null) try { rsUser.close(); } catch (Exception ex) {}
                if (psUser != null) try { psUser.close(); } catch (Exception ex) {}
                if (psMsg  != null) try { psMsg.close();  } catch (Exception ex) {}
                if (con    != null) try { con.close();    } catch (Exception ex) {}
            }
        } else {
            error = "Please fill required fields (To, Body).";
        }
    }
%>

<!DOCTYPE html>
<html>
  <head>
      <meta charset="UTF-8">
      <title>Send Message</title>
  </head>
  <body>

  <h2>Send Message</h2>
  <p>Logged in as: <b><%= userName %></b> ( <%= userEmail %> )</p>
  <hr/>

  <%
      if (sent) {
  %>
          <h3>Message sent successfully ✅</h3>
          <p><a href="sendMessage.jsp">Send another message</a> |
             <a href="inbox.jsp">Go to Inbox</a> |
             <a href="dashboard.jsp">Back to Dashboard</a></p>
  <%
      } else {
          if (error != null) {
  %>
              <p style="color:red;"><%= error %></p>
  <%
          }
  %>

          <form action="sendMessage.jsp" method="post">
              <p>To (email):<br/>
                 <input type="email" name="toEmail" size="40" required /></p>

              <p>Subject:<br/>
                 <input type="text" name="subject" size="60" /></p>

              <p>Message:<br/>
                 <textarea name="body" rows="5" cols="60" required></textarea></p>

              <p><input type="submit" value="Send" /></p>
          </form>

          <p><a href="inbox.jsp">Inbox</a> | <a href="dashboard.jsp">Back to Dashboard</a></p>
  <%
      }
  %>

  </body>
</html>
