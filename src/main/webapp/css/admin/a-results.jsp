<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("../login.jsp");return;}
  if(!"admin".equals(session.getAttribute("role"))){response.sendRedirect("../dashboard.jsp");return;}

  List<String[]> results=new ArrayList<>();
  int totalAll=0,totalPass=0;
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet rs=con.prepareStatement(
      "SELECT u.fullname,u.username,q.quiz_title,c.course_name,r.score,r.total,r.taken_at "+
      "FROM results r JOIN users u ON r.user_id=u.user_id JOIN quizzes q ON r.quiz_id=q.quiz_id "+
      "JOIN courses c ON q.course_id=c.course_id ORDER BY r.taken_at DESC").executeQuery();
    while(rs.next()){
      totalAll++;
      int sc=rs.getInt("score"),tot=rs.getInt("total");
      int pct=tot>0?sc*100/tot:0;
      if(pct>=60) totalPass++;
      results.add(new String[]{rs.getString("fullname"),rs.getString("username"),
        rs.getString("quiz_title"),rs.getString("course_name"),
        String.valueOf(sc),String.valueOf(tot),String.valueOf(pct),rs.getString("taken_at")});
    }
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>ผลคะแนนทั้งหมด — eLearning</title>
<link rel="stylesheet" href="../css/style.css">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&display=swap" rel="stylesheet">
<style>
*{font-family:'Nunito',sans-serif!important;}
body{background:#f0f2f5;}
.navbar{background:linear-gradient(135deg,#4361ee,#7b8ef5)!important;height:60px!important;box-shadow:0 3px 15px rgba(67,97,238,.3)!important;}
.navbar .brand{font-size:1.2rem!important;font-weight:900!important;}
.navbar a{font-weight:700!important;}
.navbar a:hover,.navbar a.active{background:rgba(255,255,255,.2)!important;}
.container{max-width:1200px;}
.page-title{font-weight:900!important;font-size:1.5rem!important;}
.card{border-radius:14px!important;border:1px solid #e8ecf0!important;}
table th{font-family:'Nunito',sans-serif!important;}
table td{font-family:'Nunito',sans-serif!important;}
.btn{border-radius:8px!important;font-weight:700!important;font-family:'Nunito',sans-serif!important;}
</style>
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📊 ผลคะแนนทั้งหมด</h1><p>รายงานผลการสอบในระบบทั้งหมด</p></div>
  </div>
  <div class="page">
    <div class="stats">
      <div class="stat t fu"><div class="stat-ico">📝</div><div class="stat-n"><%=totalAll%></div><div class="stat-l">ครั้งที่ทำทดสอบ</div></div>
      <div class="stat g fu d1"><div class="stat-ico">✅</div><div class="stat-n"><%=totalPass%></div><div class="stat-l">ผ่านทั้งหมด</div></div>
      <div class="stat a fu d2"><div class="stat-ico">❌</div><div class="stat-n"><%=totalAll-totalPass%></div><div class="stat-l">ไม่ผ่านทั้งหมด</div></div>
      <div class="stat v fu d3"><div class="stat-ico">📈</div>
        <div class="stat-n"><%=totalAll>0?Math.round((float)totalPass/totalAll*100):0%>%</div>
        <div class="stat-l">อัตราผ่าน</div>
      </div>
    </div>
    <div class="sh"><h2>รายงานคะแนน (<%=results.size()%> รายการ)</h2></div>
    <% if(results.isEmpty()){ %>
    <div class="empty"><div class="ei">📊</div><p>ยังไม่มีผลคะแนนในระบบ</p></div>
    <% } else { %>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr><th>นักเรียน</th><th>วิชา</th><th>แบบทดสอบ</th><th>คะแนน</th><th>%</th><th>สถานะ</th><th>วันที่</th></tr></thead>
          <tbody>
            <% for(String[] r:results){ int pct=Integer.parseInt(r[6]); boolean pass=pct>=60; %>
            <tr>
              <td><strong><%=r[0]%></strong><br><span style="font-size:11px;color:var(--slate)">@<%=r[1]%></span></td>
              <td><%=r[3]%></td>
              <td><%=r[2]%></td>
              <td><strong style="color:<%=pass?"var(--emerald)":"var(--rose)"%>"><%=r[4]%>/<%=r[5]%></strong></td>
              <td>
                <div style="display:flex;align-items:center;gap:7px">
                  <div class="pbar" style="width:60px"><div class="pbar-fill" style="width:<%=pct%>%;background:<%=pass?"var(--emerald)":"var(--rose)"%>"></div></div>
                  <span style="font-size:11px;font-weight:700;color:<%=pass?"var(--emerald)":"var(--rose)"%>"><%=pct%>%</span>
                </div>
              </td>
              <td><span class="badge <%=pass?"bon":"bof"%>"><%=pass?"✅ ผ่าน":"❌ ไม่ผ่าน"%></span></td>
              <td style="font-size:11px;color:var(--slate)"><%=r[7]!=null?r[7].substring(0,16):"-"%></td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </div>
    <% } %>
  </div>
</div></div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
