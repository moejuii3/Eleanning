<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("login.jsp");return;}
  if(!"student".equals(session.getAttribute("role"))){response.sendRedirect("dashboard.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");

  List<String[]> courses=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    PreparedStatement ps=con.prepareStatement(
      "SELECT DISTINCT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname,"+
      "(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) lc,"+
      "(SELECT COUNT(*) FROM quizzes WHERE course_id=c.course_id) qc "+
      "FROM enrollments e JOIN courses c ON e.course_id=c.course_id "+
      "JOIN users u ON c.teacher_id=u.user_id WHERE e.user_id=? ORDER BY e.enrolled_at DESC");
    ps.setInt(1,uid); ResultSet rs=ps.executeQuery();
    while(rs.next()) courses.add(new String[]{
      rs.getString("course_id"),rs.getString("course_name"),rs.getString("cover_emoji"),
      rs.getString("description"),rs.getString("fullname"),rs.getString("lc"),rs.getString("qc")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}

  String[] GRADS={"linear-gradient(135deg,#0EA5E9,#6366F1)","linear-gradient(135deg,#F59E0B,#F97316)",
    "linear-gradient(135deg,#10B981,#0EA5E9)","linear-gradient(135deg,#8B5CF6,#EC4899)",
    "linear-gradient(135deg,#F43F5E,#F97316)","linear-gradient(135deg,#14B8A6,#6366F1)"};
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>วิชาของฉัน — eLearning</title>
<link rel="stylesheet" href="css/style.css">
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📖 วิชาของฉัน</h1><p>วิชาที่ลงทะเบียนเรียนทั้งหมด</p></div>
    <a href="all-courses.jsp" class="btn btn-teal btn-sm">+ ลงทะเบียนวิชาเพิ่ม</a>
  </div>
  <div class="page">
    <div class="sh"><h2>วิชาที่ลงทะเบียน (<%=courses.size()%> วิชา)</h2></div>
    <% if(courses.isEmpty()){ %>
    <div class="empty"><div class="ei">📚</div>
      <p>คุณยังไม่ได้ลงทะเบียนวิชาใด<br><a href="all-courses.jsp" style="color:var(--teal);font-weight:700">ค้นหาวิชา →</a></p>
    </div>
    <% } else { %>
    <div class="cgrid">
      <% int bi=0; for(String[] c:courses){ String g=GRADS[bi%GRADS.length]; bi++; %>
      <div class="ccard fu" style="animation-delay:<%=(bi*0.06)%>s">
        <div class="ccard-banner" style="background:<%=g%>"><%=c[2]%></div>
        <div class="ccard-body">
          <div class="ccard-name"><%=c[1]%></div>
          <div class="ccard-desc"><%=c[3]!=null&&!c[3].isEmpty()?c[3]:"ไม่มีคำอธิบาย"%></div>
          <div class="ccard-meta">👨‍🏫 <%=c[4]%> &nbsp;|&nbsp; 📝 <%=c[5]%> บท &nbsp;|&nbsp; ❓ <%=c[6]%> quiz</div>
          <a href="classroom.jsp?cid=<%=c[0]%>" class="btn btn-teal btn-sm" style="width:100%;justify-content:center">เข้าห้องเรียน →</a>
        </div>
      </div>
      <% } %>
    </div>
    <% } %>
  </div>
</div></div>
</body></html>
