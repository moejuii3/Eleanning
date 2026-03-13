<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,java.util.*,util.DBConnection" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("login.jsp");return;}
  String lidStr=request.getParameter("lid"), cidStr=request.getParameter("cid");
  if(lidStr==null||cidStr==null){response.sendRedirect("dashboard.jsp");return;}
  String title="",content="",courseName="",coverEmoji="📚",videoUrl="";
  String prevId=null,nextId=null;
  int uid=(Integer)session.getAttribute("userId");
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    PreparedStatement lp=con.prepareStatement(
      "SELECT l.lesson_title,l.lesson_content,l.video_url,c.course_name,c.cover_emoji "+
      "FROM lessons l JOIN courses c ON l.course_id=c.course_id WHERE l.lesson_id=?");
    lp.setInt(1,Integer.parseInt(lidStr)); ResultSet lr=lp.executeQuery();
    if(lr.next()){
      title=lr.getString("lesson_title");
      content=lr.getString("lesson_content");
      String vu=lr.getString("video_url"); videoUrl=vu!=null?vu:"";
      courseName=lr.getString("course_name");
      coverEmoji=lr.getString("cover_emoji");
    }
    // บันทึก progress อัตโนมัติ
    PreparedStatement pp=con.prepareStatement(
      "INSERT IGNORE INTO lesson_progress(user_id,lesson_id,course_id) VALUES(?,?,?)");
    pp.setInt(1,uid); pp.setInt(2,Integer.parseInt(lidStr)); pp.setInt(3,Integer.parseInt(cidStr));
    pp.executeUpdate();
    // prev/next
    PreparedStatement np=con.prepareStatement(
      "SELECT lesson_id FROM lessons WHERE course_id=? ORDER BY sort_order");
    np.setInt(1,Integer.parseInt(cidStr)); ResultSet nr=np.executeQuery();
    List<String> ids=new ArrayList<>();
    while(nr.next()) ids.add(nr.getString("lesson_id"));
    for(int i=0;i<ids.size();i++){
      if(ids.get(i).equals(lidStr)){
        if(i>0) prevId=ids.get(i-1);
        if(i<ids.size()-1) nextId=ids.get(i+1);
        break;
      }
    }
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title><%=title%> — eLearning</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .video-wrap{position:relative;padding-bottom:56.25%;height:0;overflow:hidden;border-radius:14px;margin-bottom:0;background:#000;box-shadow:var(--sh-lg)}
  .video-wrap iframe{position:absolute;top:0;left:0;width:100%;height:100%;border:none;border-radius:14px}
  .lc h3{font-size:17px;font-weight:700;margin:18px 0 8px;color:var(--navy)}
  .lc p{margin-bottom:12px;line-height:1.8;color:#374151}
  .lc ul{margin:8px 0 12px 20px}
  .lc li{margin-bottom:6px;line-height:1.7}
  .lc strong{color:var(--navy)}
  .nav-bar{display:flex;justify-content:space-between;align-items:center;gap:12px;margin-top:20px}
  .done-banner{background:linear-gradient(135deg,#10B981,#059669);border-radius:12px;padding:12px 18px;display:flex;align-items:center;gap:10px;margin-bottom:20px;color:#fff;font-size:14px;font-weight:600}
</style>
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1><%=coverEmoji%> <%=title%></h1><p>📚 <%=courseName%></p></div>
    <a href="classroom.jsp?cid=<%=cidStr%>" class="btn btn-ghost btn-sm">← กลับห้องเรียน</a>
  </div>
  <div class="page" style="max-width:820px">
    <div class="done-banner fu"><span style="font-size:18px">✅</span> บทเรียนนี้ถูกบันทึกเป็น "เรียนแล้ว" เรียบร้อยแล้ว</div>
    <% if(!videoUrl.isEmpty()){ %>
    <div class="card" style="margin-bottom:24px;padding:20px">
      <div style="display:flex;align-items:center;gap:8px;margin-bottom:14px">
        <span style="font-size:20px">🎬</span>
        <span style="font-family:'Outfit',sans-serif;font-size:15px;font-weight:700;color:var(--navy)">วิดีโอประกอบบทเรียน</span>
      </div>
      <div class="video-wrap">
        <iframe src="https://www.youtube.com/embed/<%=videoUrl%>?rel=0&modestbranding=1"
          allow="accelerometer;autoplay;clipboard-write;encrypted-media;gyroscope;picture-in-picture"
          allowfullscreen></iframe>
      </div>
    </div>
    <% } %>
    <div class="card card-p" style="margin-bottom:20px">
      <div class="lc"><%=content!=null?content:"<p>ไม่มีเนื้อหา</p>"%></div>
    </div>
    <div class="nav-bar">
      <% if(prevId!=null){ %>
      <a href="lesson-view.jsp?lid=<%=prevId%>&cid=<%=cidStr%>" class="btn btn-ghost">← บทก่อนหน้า</a>
      <% }else{ %><div></div><% } %>
      <% if(nextId!=null){ %>
      <a href="lesson-view.jsp?lid=<%=nextId%>&cid=<%=cidStr%>" class="btn btn-teal">บทถัดไป →</a>
      <% }else{ %>
      <a href="classroom.jsp?cid=<%=cidStr%>" class="btn btn-green">✅ จบแล้ว — กลับห้องเรียน</a>
      <% } %>
    </div>
  </div>
</div></div>
</body></html>
