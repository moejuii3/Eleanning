<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    response.sendRedirect(request.getContextPath()+"/student/courses.jsp");
%>
