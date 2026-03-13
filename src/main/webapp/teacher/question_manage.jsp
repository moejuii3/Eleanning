<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String id = request.getParameter("id");
    if (id==null) id = request.getParameter("lesson_id");
    response.sendRedirect(request.getContextPath()+"/teacher/questions.jsp"+(id!=null?"?id="+id:""));
%>
