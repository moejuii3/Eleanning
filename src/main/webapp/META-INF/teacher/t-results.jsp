<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("../login.jsp");return;}
  String role=(String)session.getAttribute("role");
  if(!"teacher".equals(role)&&!"admin".equals(role)){response.sendRedirect("../dashboard.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");

  List<String[]> results=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    String sql="admin".equals(role)?
      "SELECT u.fullname,u.username,q.quiz_title,c.course_name,r.score,r.total,r.taken_at FROM results r JOIN users u ON r.user_id=u.user_id JOIN quizzes q ON r.quiz_id=q.quiz_id JOIN courses c ON q.course_id=c.course_id ORDER BY r.taken_at DESC":
      "SELECT u.fullname,u.username,q.quiz_title,c.course_name,r.score,r.total,r.taken_at FROM results r JOIN users u ON r.user_id=u.user_id JOIN quizzes q ON r.quiz_id=q.quiz_id JOIN courses c ON q.course_id=c.course_id WHERE c.teacher_id="+uid+" ORDER BY r.taken_at DESC";
    ResultSet rs=con.prepareStatement(sql).executeQuery();
    while(rs.next()) results.add(new String[]{
      rs.getString("fullname"),rs.getString("username"),rs.getString("quiz_title"),
      rs.getString("course_name"),rs.getString("score"),rs.getString("total"),rs.getString("taken_at")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>ผลคะแนนนักเรียน — eLearning</title>
<link rel="stylesheet" href="../css/style.css">
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📊 ผลคะแนนนักเรียน</h1><p>ผลการสอบแบบทดสอบทั้งหมด</p></div>
  </div>
  <div class="page">
    <div class="sh"><h2>ประวัติคะแนนทั้งหมด (<%=results.size()%> รายการ)</h2></div>
    <% if(results.isEmpty()){ %>
    <div class="empty"><div class="ei">📊</div><p>ยังไม่มีผลคะแนน</p></div>
    <% } else { %>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr><th>นักเรียน</th><th>วิชา</th><th>แบบทดสอบ</th><th>คะแนน</th><th>%</th><th>สถานะ</th><th>วันที่</th></tr></thead>
          <tbody>
            <% for(String[] r:results){
              int sc=Integer.parseInt(r[4]),tot=Integer.parseInt(r[5]);
              int pct=tot>0?sc*100/tot:0; boolean pass=pct>=60; %>
            <tr>
              <td><strong><%=r[0]%></strong><br><span style="font-size:11px;color:var(--slate)"><%=r[1]%></span></td>
              <td><%=r[3]%></td>
              <td><%=r[2]%></td>
              <td><strong style="color:<%=pass?"var(--emerald)":"var(--rose)"%>"><%=sc%>/<%=tot%></strong></td>
              <td>
                <div style="display:flex;align-items:center;gap:7px">
                  <div class="pbar" style="width:60px"><div class="pbar-fill" style="width:<%=pct%>%;background:<%=pass?"var(--emerald)":"var(--rose)"%>"></div></div>
                  <span style="font-size:11px;font-weight:700;color:<%=pass?"var(--emerald)":"var(--rose)"%>"><%=pct%>%</span>
                </div>
              </td>
              <td><span class="badge <%=pass?"bon":"bof"%>"><%=pass?"✅ ผ่าน":"❌ ไม่ผ่าน"%></span></td>
              <td style="font-size:11px;color:var(--slate)"><%=r[6]!=null?r[6].substring(0,16):"-"%></td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </div>
    <% } %>
  </div>
</div></div>
</body></html>
