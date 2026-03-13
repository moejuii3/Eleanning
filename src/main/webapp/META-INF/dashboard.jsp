<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if (session.getAttribute("userId")==null){ response.sendRedirect("login.jsp"); return; }
  String role=(String)session.getAttribute("role");
  String full=(String)session.getAttribute("fullname");
  int uid=(Integer)session.getAttribute("userId");

  int s1=0,s2=0,s3=0;
  List<String[]> cards = new ArrayList<>();
  Connection con=null;
  try {
    con=DBConnection.getConnection();
    if("student".equals(role)){
      // enrolled courses distinct
      PreparedStatement ps=con.prepareStatement(
        "SELECT DISTINCT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname AS teacher "+
        "FROM enrollments e JOIN courses c ON e.course_id=c.course_id "+
        "JOIN users u ON c.teacher_id=u.user_id WHERE e.user_id=?");
      ps.setInt(1,uid); ResultSet rs=ps.executeQuery();
      while(rs.next()){
        cards.add(new String[]{rs.getString("course_id"),rs.getString("course_name"),
          rs.getString("cover_emoji"),rs.getString("description"),rs.getString("teacher")});
        s1++;
      }
      ResultSet r2=con.prepareStatement("SELECT COUNT(*) FROM results WHERE user_id="+uid).executeQuery();
      if(r2.next()) s2=r2.getInt(1);
      ResultSet r3=con.prepareStatement("SELECT IFNULL(ROUND(AVG(score*100/total)),0) FROM results WHERE user_id="+uid).executeQuery();
      if(r3.next()) s3=r3.getInt(1);

    } else if("teacher".equals(role)){
      PreparedStatement ps=con.prepareStatement(
        "SELECT c.course_id,c.course_name,c.cover_emoji,c.description,"+
        "(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) lc,"+
        "(SELECT COUNT(DISTINCT user_id) FROM enrollments WHERE course_id=c.course_id) ec "+
        "FROM courses c WHERE c.teacher_id=?");
      ps.setInt(1,uid); ResultSet rs=ps.executeQuery();
      while(rs.next()){
        cards.add(new String[]{rs.getString("course_id"),rs.getString("course_name"),
          rs.getString("cover_emoji"),rs.getString("description"),rs.getString("lc"),rs.getString("ec")});
        s1++;
      }
      ResultSet r2=con.prepareStatement("SELECT COUNT(DISTINCT user_id) FROM enrollments WHERE course_id IN (SELECT course_id FROM courses WHERE teacher_id="+uid+")").executeQuery();
      if(r2.next()) s2=r2.getInt(1);
      ResultSet r3=con.prepareStatement("SELECT COUNT(*) FROM quizzes WHERE course_id IN (SELECT course_id FROM courses WHERE teacher_id="+uid+")").executeQuery();
      if(r3.next()) s3=r3.getInt(1);

    } else {
      ResultSet r1=con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='student'").executeQuery();
      if(r1.next()) s1=r1.getInt(1);
      ResultSet r2=con.prepareStatement("SELECT COUNT(*) FROM courses").executeQuery();
      if(r2.next()) s2=r2.getInt(1);
      ResultSet r3=con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='teacher'").executeQuery();
      if(r3.next()) s3=r3.getInt(1);
      // recent courses for admin
      ResultSet rc=con.prepareStatement(
        "SELECT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname AS teacher FROM courses c "+
        "JOIN users u ON c.teacher_id=u.user_id ORDER BY c.created_at DESC LIMIT 6").executeQuery();
      while(rc.next()) cards.add(new String[]{rc.getString("course_id"),rc.getString("course_name"),
        rc.getString("cover_emoji"),rc.getString("description"),rc.getString("teacher")});
    }
  } catch(Exception e){} finally{ if(con!=null) try{con.close();}catch(Exception x){} }

  String[] GRADS={"linear-gradient(135deg,#0EA5E9,#6366F1)","linear-gradient(135deg,#F59E0B,#F97316)",
    "linear-gradient(135deg,#10B981,#0EA5E9)","linear-gradient(135deg,#8B5CF6,#EC4899)",
    "linear-gradient(135deg,#F43F5E,#F97316)","linear-gradient(135deg,#14B8A6,#6366F1)"};
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Dashboard — eLearning</title>
<link rel="stylesheet" href="css/style.css">
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l">
      <h1><%= "student".equals(role)?"🎓 Dashboard นักเรียน":"teacher".equals(role)?"👨‍🏫 Dashboard อาจารย์":"⚙️ Admin Dashboard" %></h1>
      <p>สวัสดี, <%= full %> 👋 วันนี้เรียนอะไรดี?</p>
    </div>
    <% if("student".equals(role)){ %>
    <a href="all-courses.jsp" class="btn btn-teal btn-sm">+ ลงทะเบียนวิชา</a>
    <% } else if("teacher".equals(role)){ %>
    <a href="teacher/t-courses.jsp" class="btn btn-teal btn-sm">+ สร้างวิชา</a>
    <% } %>
  </div>
  <div class="page">
    <!-- STATS -->
    <div class="stats">
      <% if("student".equals(role)){ %>
      <div class="stat t fu"><div class="stat-ico">📖</div><div class="stat-n"><%=s1%></div><div class="stat-l">วิชาที่ลงทะเบียน</div></div>
      <div class="stat a fu d1"><div class="stat-ico">✅</div><div class="stat-n"><%=s2%></div><div class="stat-l">แบบทดสอบที่ทำแล้ว</div></div>
      <div class="stat g fu d2"><div class="stat-ico">⭐</div><div class="stat-n"><%=s3%>%</div><div class="stat-l">คะแนนเฉลี่ย</div></div>
      <% } else if("teacher".equals(role)){ %>
      <div class="stat t fu"><div class="stat-ico">📚</div><div class="stat-n"><%=s1%></div><div class="stat-l">วิชาที่สอน</div></div>
      <div class="stat a fu d1"><div class="stat-ico">🎓</div><div class="stat-n"><%=s2%></div><div class="stat-l">นักเรียนทั้งหมด</div></div>
      <div class="stat g fu d2"><div class="stat-ico">❓</div><div class="stat-n"><%=s3%></div><div class="stat-l">แบบทดสอบ</div></div>
      <% } else { %>
      <div class="stat t fu"><div class="stat-ico">🎓</div><div class="stat-n"><%=s1%></div><div class="stat-l">นักเรียนทั้งหมด</div></div>
      <div class="stat a fu d1"><div class="stat-ico">📚</div><div class="stat-n"><%=s2%></div><div class="stat-l">วิชาทั้งหมด</div></div>
      <div class="stat g fu d2"><div class="stat-ico">👨‍🏫</div><div class="stat-n"><%=s3%></div><div class="stat-l">อาจารย์ทั้งหมด</div></div>
      <% } %>
    </div>
    <!-- COURSES -->
    <div class="sh">
      <h2><%= "student".equals(role)?"📖 วิชาที่กำลังเรียน":"teacher".equals(role)?"📚 วิชาที่สอน":"📚 วิชาล่าสุด" %></h2>
      <% if("student".equals(role)){%><a href="all-courses.jsp" class="btn btn-ghost btn-sm">ดูทั้งหมด →</a>
      <%}else if("teacher".equals(role)){%><a href="teacher/t-courses.jsp" class="btn btn-ghost btn-sm">จัดการ →</a>
      <%}else{%><a href="admin/a-courses.jsp" class="btn btn-ghost btn-sm">จัดการ →</a><%}%>
    </div>
    <% if(cards.isEmpty()){ %>
    <div class="empty"><div class="ei">📭</div>
      <p>ยังไม่มีวิชา <%= "student".equals(role)?"— <a href='all-courses.jsp' style='color:var(--teal)'>ค้นหาวิชา →</a>":"" %></p>
    </div>
    <% } else { %>
    <div class="cgrid">
      <% int bi=0; for(String[] c:cards){ String g=GRADS[bi%GRADS.length]; bi++; %>
      <div class="ccard fu" style="animation-delay:<%=(bi*0.06)%>s">
        <div class="ccard-banner" style="background:<%=g%>"><%=c[2]%></div>
        <div class="ccard-body">
          <div class="ccard-name"><%=c[1]%></div>
          <div class="ccard-desc"><%=c[3]!=null&&!c[3].isEmpty()?c[3]:"ไม่มีคำอธิบาย"%></div>
          <div class="ccard-meta">
            <% if("student".equals(role)){ %>👨‍🏫 <%=c[4]%>
            <% }else if("teacher".equals(role)){ %>📝 <%=c[4]%> บท &nbsp;|&nbsp; 🎓 <%=c[5]%> คน
            <% }else{ %>👨‍🏫 <%=c[4]%><% } %>
          </div>
          <% if("student".equals(role)){ %>
          <a href="classroom.jsp?cid=<%=c[0]%>" class="btn btn-teal btn-sm" style="width:100%;justify-content:center">เข้าห้องเรียน →</a>
          <% }else if("teacher".equals(role)){ %>
          <a href="teacher/t-lessons.jsp?cid=<%=c[0]%>" class="btn btn-ghost btn-sm" style="width:100%;justify-content:center">จัดการ →</a>
          <% }else{ %>
          <a href="admin/a-courses.jsp" class="btn btn-ghost btn-sm" style="width:100%;justify-content:center">ดูรายละเอียด →</a>
          <% } %>
        </div>
      </div>
      <% } %>
    </div>
    <% } %>
  </div>
</div></div>
</body></html>
