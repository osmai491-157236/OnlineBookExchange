<%-- 
    Document   : adminConfig
    Created on : Dec 2, 2025, 11:56:02 PM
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

    
    if (userRole == null || !"admin".equalsIgnoreCase(userRole)) {
        response.sendRedirect("dashboard.jsp");
        return;
    }

    String action = request.getParameter("action");
    String target = request.getParameter("target"); 
    String msg = null;
    String err = null;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rsCat = null;
    ResultSet rsCourse = null;


    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(
                "jdbc:oracle:thin:@localhost:1521:XE",
                "BOOK_EXCHANGE",
                "157236"
        );

        
        if (action != null && target != null) {

            if ("add".equals(action)) {
                if ("category".equals(target)) {
                    String catName = request.getParameter("name");
                    if (catName != null && !catName.trim().isEmpty()) {
                        PreparedStatement psIns =
                            con.prepareStatement(
                                "INSERT INTO BOOK_CATEGORIES (ID, NAME) " +
                                "VALUES (BOOK_CATEGORIES_SEQ.NEXTVAL, ?)"
                            );
                        psIns.setString(1, catName.trim());
                        psIns.executeUpdate();
                        psIns.close();
                        msg = "Category added.";
                    } else {
                        err = "Category name cannot be empty.";
                    }
                } else if ("course".equals(target)) {
                    String code = request.getParameter("code");
                    String dept = request.getParameter("department");
                    if (code != null && !code.trim().isEmpty()) {
                        PreparedStatement psIns =
                            con.prepareStatement(
                                "INSERT INTO COURSE_CODES (ID, CODE, DEPARTMENT) " +
                                "VALUES (COURSE_CODES_SEQ.NEXTVAL, ?, ?)"
                            );
                        psIns.setString(1, code.trim());
                        psIns.setString(2, (dept != null ? dept.trim() : null));
                        psIns.executeUpdate();
                        psIns.close();
                        msg = "Course code added.";
                    } else {
                        err = "Course code cannot be empty.";
                    }
                }

            } else if ("delete".equals(action)) {
                String idParam = request.getParameter("id");
                if (idParam != null) {
                    int id = Integer.parseInt(idParam);
                    if ("category".equals(target)) {
                        PreparedStatement psDel =
                            con.prepareStatement("DELETE FROM BOOK_CATEGORIES WHERE ID = ?");
                        psDel.setInt(1, id);
                        psDel.executeUpdate();
                        psDel.close();
                        msg = "Category deleted.";
                    } else if ("course".equals(target)) {
                        PreparedStatement psDel =
                            con.prepareStatement("DELETE FROM COURSE_CODES WHERE ID = ?");
                        psDel.setInt(1, id);
                        psDel.executeUpdate();
                        psDel.close();
                        msg = "Course code deleted.";
                    }
                }
            }
        }

        
        ps = con.prepareStatement("SELECT ID, NAME FROM BOOK_CATEGORIES ORDER BY NAME");
        rsCat = ps.executeQuery();

        PreparedStatement ps2 =
            con.prepareStatement("SELECT ID, CODE, DEPARTMENT FROM COURSE_CODES ORDER BY CODE");
        rsCourse = ps2.executeQuery();

%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Admin - System Config</title>
  </head>
  <body>
    <h2>Admin Panel - System Configuration</h2>

    <p>
      Logged in as: <b><%= userName %></b> ( <%= userEmail %> ) [Admin]
    </p>
    <p>
      <a href="dashboard.jsp">Back to Dashboard</a> |
      <a href="adminUsers.jsp">Users</a> |
      <a href="adminListings.jsp">Listings</a> |
      <a href="adminConfig.jsp">System Config</a> |
      <a href="logout.jsp">Logout</a>
    </p>
    <hr/>

    <% if (msg != null) { %>
      <p style="color:green;"><%= msg %></p>
    <% } %>
    <% if (err != null) { %>
      <p style="color:red;"><%= err %></p>
    <% } %>

    <h3>Book Categories</h3>

    <form method="post" action="adminConfig.jsp">
      <input type="hidden" name="action" value="add" />
      <input type="hidden" name="target" value="category" />
      New Category:
      <input type="text" name="name" />
      <input type="submit" value="Add" />
    </form>

    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Name</th>
        <th>Action</th>
      </tr>
      <%
        boolean hasCat = false;
        while (rsCat.next()) {
            hasCat = true;
      %>
      <tr>
        <td><%= rsCat.getInt("ID") %></td>
        <td><%= rsCat.getString("NAME") %></td>
        <td>
          <a href="adminConfig.jsp?action=delete&target=category&id=<%= rsCat.getInt("ID") %>"
             onclick="return confirm('Delete this category?');">
            Delete
          </a>
        </td>
      </tr>
      <% }
         if (!hasCat) { %>
      <tr>
        <td colspan="3">No categories.</td>
      </tr>
      <% } %>
    </table>

    <hr/>

    <h3>Course Codes</h3>

    <form method="post" action="adminConfig.jsp">
      <input type="hidden" name="action" value="add" />
      <input type="hidden" name="target" value="course" />
      Code:
      <input type="text" name="code" />
      Department:
      <input type="text" name="department" />
      <input type="submit" value="Add" />
    </form>

    <table border="1" cellpadding="5" cellspacing="0">
      <tr>
        <th>ID</th>
        <th>Code</th>
        <th>Department</th>
        <th>Action</th>
      </tr>
      <%
        boolean hasCourse = false;
        while (rsCourse.next()) {
            hasCourse = true;
      %>
      <tr>
        <td><%= rsCourse.getInt("ID") %></td>
        <td><%= rsCourse.getString("CODE") %></td>
        <td><%= rsCourse.getString("DEPARTMENT") %></td>
        <td>
          <a href="adminConfig.jsp?action=delete&target=course&id=<%= rsCourse.getInt("ID") %>"
             onclick="return confirm('Delete this course code?');">
            Delete
          </a>
        </td>
      </tr>
      <% }
         if (!hasCourse) { %>
      <tr>
        <td colspan="4">No course codes.</td>
      </tr>
      <% } %>
    </table>

  </body>
</html>

<%
        rsCourse.close();
        ps2.close();
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    } finally {
        if (rsCat != null) try { rsCat.close(); } catch (Exception ex) {}
        if (rsCourse != null) try { rsCourse.close(); } catch (Exception ex) {}
        if (ps != null) try { ps.close(); } catch (Exception ex) {}
        if (con != null) try { con.close(); } catch (Exception ex) {}
    }
%>

