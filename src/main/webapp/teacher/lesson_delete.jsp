<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role=getRole(session); boolean isAdmin="admin".equals(role);
    if (!"teacher".equals(role)&&!isAdmin) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid=(Integer)session.getAttribute("userId");
    int lid=0; try{lid=Integer.parseInt(request.getParameter("id"));}catch(Exception e){}
    if(lid==0){ response.sendRedirect("dashboard.jsp"); return; }

    Connection c=null;
    try {
        c=getConn();
        // Verify ownership first
        PreparedStatement chk=c.prepareStatement(
            isAdmin?"SELECT lesson_id FROM lesson WHERE lesson_id=?"
                   :"SELECT lesson_id FROM lesson WHERE lesson_id=? AND teacher_id=?");
        chk.setInt(1,lid); if(!isAdmin)chk.setInt(2,uid);
        if(!chk.executeQuery().next()){ response.sendRedirect("dashboard.jsp"); return; }

        // Delete dependent records (PreparedStatement — SQL-safe)
        PreparedStatement d1=c.prepareStatement("DELETE FROM user_wrong_question WHERE exam_id IN (SELECT exam_id FROM user_exam WHERE lesson_id=?)");
        d1.setInt(1,lid); d1.executeUpdate();
        PreparedStatement d2=c.prepareStatement("DELETE FROM user_exam WHERE lesson_id=?");
        d2.setInt(1,lid); d2.executeUpdate();
        PreparedStatement d3=c.prepareStatement("DELETE FROM user_progress WHERE lesson_id=?");
        d3.setInt(1,lid); d3.executeUpdate();
        PreparedStatement d4=c.prepareStatement("DELETE FROM user_enroll WHERE lesson_id=?");
        d4.setInt(1,lid); d4.executeUpdate();
        PreparedStatement d5=c.prepareStatement("DELETE FROM lesson_setting WHERE lesson_id=?");
        d5.setInt(1,lid); d5.executeUpdate();
        PreparedStatement d6=c.prepareStatement("DELETE FROM lesson WHERE lesson_id=?");
        d6.setInt(1,lid); d6.executeUpdate();
    } catch(Exception e){
        e.printStackTrace();
    } finally{ if(c!=null)try{c.close();}catch(Exception e){} }
    response.sendRedirect("dashboard.jsp");
%>
