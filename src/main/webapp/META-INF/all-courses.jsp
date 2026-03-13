<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("login.jsp");return;}
  if(!"student".equals(session.getAttribute("role"))){response.sendRedirect("dashboard.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");
  String msg="",mtype="";

  // Enroll action
  if("POST".equals(request.getMethod())){
    String cidStr=request.getParameter("course_id");
    if(cidStr!=null){
      Connection con=null;
      try{
        con=DBConnection.getConnection();
        PreparedStatement ps=con.prepareStatement(
          "INSERT IGNORE INTO enrollments(user_id,course_id) VALUES(?,?)");
        ps.setInt(1,uid); ps.setInt(2,Integer.parseInt(cidStr));
        int rows=ps.executeUpdate();
        msg=rows>0?"ลงทะเบียนวิชาสำเร็จ!":"คุณลงทะเบียนวิชานี้ไปแล้ว";
        mtype=rows>0?"al-ok":"al-inf";
      }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
      finally{if(con!=null)try{con.close();}catch(Exception x){}}
    }
  }

  // Fetch all courses + enrolled flag
  List<String[]> courses=new ArrayList<>();
  Set<Integer> enrolled=new HashSet<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet re=con.prepareStatement("SELECT course_id FROM enrollments WHERE user_id="+uid).executeQuery();
    while(re.next()) enrolled.add(re.getInt(1));

    ResultSet rc=con.prepareStatement(
      "SELECT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname,"+
      "(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) lc "+
      "FROM courses c JOIN users u ON c.teacher_id=u.user_id WHERE c.is_active=1 ORDER BY c.course_id").executeQuery();
    while(rc.next()) courses.add(new String[]{
      rc.getString("course_id"),rc.getString("course_name"),rc.getString("cover_emoji"),
      rc.getString("description"),rc.getString("fullname"),rc.getString("lc")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}

  String[] GRADS={"linear-gradient(135deg,#0EA5E9,#6366F1)","linear-gradient(135deg,#F59E0B,#F97316)",
    "linear-gradient(135deg,#10B981,#0EA5E9)","linear-gradient(135deg,#8B5CF6,#EC4899)",
    "linear-gradient(135deg,#F43F5E,#F97316)","linear-gradient(135deg,#14B8A6,#6366F1)"};
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>ค้นหาวิชา — eLearning</title>
<link rel="stylesheet" href="css/style.css">
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>🔍 ค้นหาวิชาเรียน</h1><p>เลือกวิชาที่ต้องการแล้วกดลงทะเบียน</p></div>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <div class="sh"><h2>วิชาทั้งหมด (<%=courses.size()%> วิชา)</h2></div>
    <% if(courses.isEmpty()){ %>
    <div class="empty"><div class="ei">📭</div><p>ยังไม่มีวิชาในระบบ</p></div>
    <% } else { %>
    <div class="cgrid">
      <% int bi=0; for(String[] c:courses){
        int cid=Integer.parseInt(c[0]);
        boolean isEnrolled=enrolled.contains(cid);
        String g=GRADS[bi%GRADS.length]; bi++; %>
      <div class="ccard fu" style="animation-delay:<%=(bi*0.05)%>s">
        <div class="ccard-banner" style="background:<%=g%>"><%=c[2]%></div>
        <div class="ccard-body">
          <div class="ccard-name"><%=c[1]%></div>
          <div class="ccard-desc"><%=c[3]!=null&&!c[3].isEmpty()?c[3]:"ไม่มีคำอธิบาย"%></div>
          <div class="ccard-meta">👨‍🏫 <%=c[4]%> &nbsp;|&nbsp; 📝 <%=c[5]%> บทเรียน</div>
          <% if(isEnrolled){ %>
          <a href="classroom.jsp?cid=<%=c[0]%>" class="btn btn-green btn-sm" style="width:100%;justify-content:center">✅ เข้าห้องเรียน →</a>
          <% } else { %>
          <form method="POST">
            <input type="hidden" name="course_id" value="<%=c[0]%>">
            <button type="submit" class="btn btn-teal btn-sm" style="width:100%;justify-content:center">+ ลงทะเบียน</button>
          </form>
          <% } %>
        </div>
      </div>
      <% } %>
    </div>
    <% } %>
  </div>
</div></div>
</body></html>
