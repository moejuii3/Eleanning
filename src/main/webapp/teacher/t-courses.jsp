<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/common/db.jsp" %>
<%
    // t-courses.jsp redirects to canonical page
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String id = request.getParameter("id");
    String dest = "dashboard.jsp" + (id!=null?"?id="+id:"");
    response.sendRedirect(request.getContextPath()+"/teacher/"+dest);
%>
