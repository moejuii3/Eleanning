<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/common/db.jsp" %>
<% if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
   response.sendRedirect(request.getContextPath()+"/teacher/dashboard.jsp"); %>
