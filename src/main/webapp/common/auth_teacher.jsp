<%
Integer uid = (Integer) session.getAttribute("userId");
String role = (String) session.getAttribute("role");

if(uid == null || (!"teacher".equals(role) && !"admin".equals(role))){
    response.sendRedirect(request.getContextPath()+"/login.jsp");
    return;
}
%>