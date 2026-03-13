<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("login.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");
  String role=(String)session.getAttribute("role");
  String cidStr=request.getParameter("cid");
  if(cidStr==null){response.sendRedirect("dashboard.jsp");return;}
  int cid=Integer.parseInt(cidStr);

  String courseName="",coverEmoji="📚",desc="",teacherName="";
  List<String[]> lessons=new ArrayList<>();   // [lid, title, viewed(0/1)]
  List<String[]> preQuizzes=new ArrayList<>();
  List<String[]> postQuizzes=new ArrayList<>();
  List<String[]> practiceQuizzes=new ArrayList<>();
  int totalLessons=0, viewedLessons=0;
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    PreparedStatement cp=con.prepareStatement(
      "SELECT c.course_name,c.cover_emoji,c.description,u.fullname FROM courses c JOIN users u ON c.teacher_id=u.user_id WHERE c.course_id=?");
    cp.setInt(1,cid); ResultSet cr=cp.executeQuery();
    if(!cr.next()){response.sendRedirect("dashboard.jsp");return;}
    courseName=cr.getString("course_name"); coverEmoji=cr.getString("cover_emoji");
    desc=cr.getString("description"); teacherName=cr.getString("fullname");

    if("student".equals(role)){
      PreparedStatement ep=con.prepareStatement("SELECT enroll_id FROM enrollments WHERE user_id=? AND course_id=?");
      ep.setInt(1,uid); ep.setInt(2,cid); ResultSet er=ep.executeQuery();
      if(!er.next()){response.sendRedirect("all-courses.jsp");return;}
    }

    // lessons + viewed flag
    PreparedStatement lp=con.prepareStatement(
      "SELECT l.lesson_id,l.lesson_title,l.video_url, "+
      "(SELECT COUNT(*) FROM lesson_progress WHERE user_id=? AND lesson_id=l.lesson_id) viewed "+
      "FROM lessons l WHERE l.course_id=? ORDER BY l.sort_order");
    lp.setInt(1,uid); lp.setInt(2,cid); ResultSet lr=lp.executeQuery();
    while(lr.next()){
      totalLessons++;
      String viewed=lr.getString("viewed");
      if("1".equals(viewed)) viewedLessons++;
      String hasVid=lr.getString("video_url")!=null&&!lr.getString("video_url").isEmpty()?"1":"0";
      lessons.add(new String[]{lr.getString("lesson_id"),lr.getString("lesson_title"),viewed,hasVid});
    }

    // quizzes by type
    PreparedStatement qp=con.prepareStatement(
      "SELECT q.quiz_id,q.quiz_title,q.quiz_type,"+
      "(SELECT score FROM results WHERE user_id="+uid+" AND quiz_id=q.quiz_id ORDER BY taken_at DESC LIMIT 1) sc,"+
      "(SELECT total FROM results WHERE user_id="+uid+" AND quiz_id=q.quiz_id ORDER BY taken_at DESC LIMIT 1) tot "+
      "FROM quizzes q WHERE q.course_id=?");
    qp.setInt(1,cid); ResultSet qr=qp.executeQuery();
    while(qr.next()){
      String[] row={qr.getString("quiz_id"),qr.getString("quiz_title"),
                    qr.getString("quiz_type"),qr.getString("sc"),qr.getString("tot")};
      String qt=qr.getString("quiz_type");
      if("pre".equals(qt)) preQuizzes.add(row);
      else if("post".equals(qt)) postQuizzes.add(row);
      else practiceQuizzes.add(row);
    }
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}

  int progressPct = totalLessons>0 ? (viewedLessons*100/totalLessons) : 0;
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title><%=courseName%> — eLearning</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .prog-bar-wrap{background:#E8EDF5;border-radius:99px;height:12px;overflow:hidden}
  .prog-bar-fill{height:100%;border-radius:99px;background:linear-gradient(90deg,#0EA5E9,#10B981);transition:width .6s ease}
  .quiz-section-title{display:flex;align-items:center;gap:8px;font-family:'Outfit',sans-serif;font-size:13px;font-weight:700;letter-spacing:.5px;text-transform:uppercase;color:var(--slate);margin:16px 0 8px}
  .quiz-section-title .qt-badge{padding:3px 10px;border-radius:20px;font-size:11px}
  .pre-badge{background:#FEF3C7;color:#D97706}
  .post-badge{background:#D1FAE5;color:#059669}
  .prac-badge{background:#E0F2FE;color:#0284C7}
  .lesson-row{display:flex;align-items:center;gap:14px;padding:14px 16px;background:#fff;border:1.5px solid var(--line);border-radius:12px;margin-bottom:8px;transition:all .18s;text-decoration:none;color:var(--navy)}
  .lesson-row:hover{border-color:var(--teal);box-shadow:0 4px 16px rgba(14,165,233,.15)}
  .lesson-num{width:34px;height:34px;border-radius:9px;display:flex;align-items:center;justify-content:center;font-family:'Outfit',sans-serif;font-size:13px;font-weight:800;flex-shrink:0}
  .lesson-num.done{background:var(--emerald);color:#fff}
  .lesson-num.todo{background:var(--teal-lt);color:var(--teal)}
  .vid-tag{font-size:11px;background:#FEF3C7;color:#D97706;border-radius:6px;padding:2px 7px;font-weight:600;flex-shrink:0}
</style>
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1><%=coverEmoji%> <%=courseName%></h1><p>👨‍🏫 <%=teacherName%></p></div>
    <a href="my-courses.jsp" class="btn btn-ghost btn-sm">← กลับ</a>
  </div>
  <div class="page">

    <!-- Course Banner + Progress -->
    <div class="card" style="margin-bottom:24px;overflow:hidden">
      <div style="height:110px;background:linear-gradient(135deg,#0EA5E9,#6366F1);display:flex;align-items:center;padding:0 28px;gap:20px">
        <span style="font-size:52px"><%=coverEmoji%></span>
        <div style="flex:1">
          <div style="font-family:'Outfit',sans-serif;font-size:20px;font-weight:800;color:#fff"><%=courseName%></div>
          <div style="font-size:13px;color:rgba(255,255,255,.75);margin-top:3px"><%=desc!=null?desc:""%></div>
        </div>
      </div>
      <div style="padding:18px 24px">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">
          <span style="font-size:13px;font-weight:600;color:var(--navy)">📈 ความคืบหน้าการเรียน</span>
          <span style="font-size:13px;font-weight:700;color:<%= progressPct==100?"var(--emerald)":"var(--teal)" %>">
            <%=viewedLessons%>/<%=totalLessons%> บท (<%=progressPct%>%)
          </span>
        </div>
        <div class="prog-bar-wrap">
          <div class="prog-bar-fill" style="width:<%=progressPct%>%"></div>
        </div>
        <% if(progressPct==100){ %>
        <div style="margin-top:8px;font-size:12px;color:var(--emerald);font-weight:600">🎉 เรียนครบทุกบทแล้ว! อย่าลืมทำแบบทดสอบหลังเรียนด้วยนะ</div>
        <% } %>
      </div>
    </div>

    <div style="display:grid;grid-template-columns:1fr 320px;gap:20px;align-items:start">

      <!-- LESSONS -->
      <div>
        <div class="sh">
          <h2>📝 บทเรียน</h2>
          <span style="font-size:13px;color:var(--slate)"><%=viewedLessons%>/<%=lessons.size()%> บท</span>
        </div>
        <% if(lessons.isEmpty()){ %>
        <div class="empty" style="padding:30px"><div class="ei" style="font-size:36px">📭</div><p>ยังไม่มีบทเรียน</p></div>
        <% }else{ int li=0; for(String[] l:lessons){ li++;
             boolean isDone="1".equals(l[2]); boolean hasVid="1".equals(l[3]); %>
        <a href="lesson-view.jsp?lid=<%=l[0]%>&cid=<%=cid%>" class="lesson-row">
          <div class="lesson-num <%=isDone?"done":"todo"%>">
            <%=isDone?"✓":li%>
          </div>
          <div style="flex:1">
            <div style="font-weight:600;font-size:14px"><%=l[1]%></div>
            <div style="font-size:11px;color:var(--slate);margin-top:2px">
              <%=isDone?"<span style='color:var(--emerald)'>✅ เรียนแล้ว</span>":"<span style='color:var(--slate)'>⭕ ยังไม่ได้เรียน</span>"%>
            </div>
          </div>
          <%if(hasVid){%><span class="vid-tag">🎬 VDO</span><%}%>
          <span style="color:var(--teal);font-size:18px">→</span>
        </a>
        <% } } %>
      </div>

      <!-- QUIZZES -->
      <div>
        <!-- Pre-test -->
        <% if(!preQuizzes.isEmpty()){ %>
        <div class="quiz-section-title"><span class="qt-badge pre-badge">📋 ก่อนเรียน</span> Pre-test</div>
        <% for(String[] q:preQuizzes){ boolean done=q[3]!=null;
           int pct=0; if(done){int sc=Integer.parseInt(q[3]),tot=Integer.parseInt(q[4]);pct=tot>0?sc*100/tot:0;} %>
        <div class="card card-p" style="margin-bottom:10px;border-left:4px solid #F59E0B">
          <div style="font-weight:700;font-size:13px;margin-bottom:<%=done?"8px":"12px"%>">📋 <%=q[1]%></div>
          <%if(done){%>
          <div style="font-size:12px;color:var(--slate);margin-bottom:8px">
            คะแนน: <strong style="color:<%=pct>=60?"var(--emerald)":"var(--rose)"%>"><%=q[3]%>/<%=q[4]%> (<%=pct%>%)</strong>
          </div>
          <div class="pbar" style="margin-bottom:10px"><div class="pbar-fill" style="width:<%=pct%>%;background:<%=pct>=60?"var(--emerald)":"var(--rose)"%>"></div></div>
          <%}%>
          <a href="quiz.jsp?qid=<%=q[0]%>&cid=<%=cid%>" class="btn btn-sm <%=done?"btn-ghost":"btn-teal"%>" style="width:100%;justify-content:center">
            <%=done?"ทำซ้ำ 🔄":"เริ่มทำ Pre-test →"%>
          </a>
        </div>
        <%}%>
        <%}%>

        <!-- Practice -->
        <%if(!practiceQuizzes.isEmpty()){%>
        <div class="quiz-section-title"><span class="qt-badge prac-badge">❓ ฝึกทำ</span> แบบทดสอบ</div>
        <%for(String[] q:practiceQuizzes){ boolean done=q[3]!=null;
          int pct=0; if(done){int sc=Integer.parseInt(q[3]),tot=Integer.parseInt(q[4]);pct=tot>0?sc*100/tot:0;}%>
        <div class="card card-p" style="margin-bottom:10px">
          <div style="font-weight:700;font-size:13px;margin-bottom:<%=done?"8px":"12px"%>">❓ <%=q[1]%></div>
          <%if(done){%>
          <div style="font-size:12px;color:var(--slate);margin-bottom:8px">
            คะแนน: <strong style="color:<%=pct>=60?"var(--emerald)":"var(--rose)"%>"><%=q[3]%>/<%=q[4]%> (<%=pct%>%)</strong>
          </div>
          <div class="pbar" style="margin-bottom:10px"><div class="pbar-fill" style="width:<%=pct%>%"></div></div>
          <%}%>
          <a href="quiz.jsp?qid=<%=q[0]%>&cid=<%=cid%>" class="btn btn-sm <%=done?"btn-ghost":"btn-teal"%>" style="width:100%;justify-content:center">
            <%=done?"ทำซ้ำ 🔄":"เริ่มทำ →"%>
          </a>
        </div>
        <%}%>
        <%}%>

        <!-- Post-test -->
        <%if(!postQuizzes.isEmpty()){%>
        <div class="quiz-section-title"><span class="qt-badge post-badge">🏆 หลังเรียน</span> Post-test</div>
        <%for(String[] q:postQuizzes){ boolean done=q[3]!=null;
          int pct=0; if(done){int sc=Integer.parseInt(q[3]),tot=Integer.parseInt(q[4]);pct=tot>0?sc*100/tot:0;}
          boolean canTake = totalLessons==0 || progressPct>=50;%>
        <div class="card card-p" style="margin-bottom:10px;border-left:4px solid #10B981">
          <div style="font-weight:700;font-size:13px;margin-bottom:<%=done?"8px":"12px"%>">🏆 <%=q[1]%></div>
          <%if(done){%>
          <div style="font-size:12px;color:var(--slate);margin-bottom:8px">
            คะแนน: <strong style="color:<%=pct>=60?"var(--emerald)":"var(--rose)"%>"><%=q[3]%>/<%=q[4]%> (<%=pct%>%)</strong>
          </div>
          <div class="pbar" style="margin-bottom:10px"><div class="pbar-fill" style="width:<%=pct%>%;background:var(--emerald)"></div></div>
          <%}%>
          <%if(!canTake&&!done){%>
          <div style="font-size:11px;color:var(--slate);margin-bottom:8px;text-align:center">📌 เรียนอย่างน้อย 50% เพื่อปลดล็อก</div>
          <button disabled class="btn btn-sm btn-ghost" style="width:100%;justify-content:center;opacity:.5">🔒 ยังไม่สามารถทำได้</button>
          <%}else{%>
          <a href="quiz.jsp?qid=<%=q[0]%>&cid=<%=cid%>" class="btn btn-sm <%=done?"btn-ghost":"btn-green"%>" style="width:100%;justify-content:center">
            <%=done?"ทำซ้ำ 🔄":"เริ่มทำ Post-test →"%>
          </a>
          <%}%>
        </div>
        <%}%>
        <%}%>

        <%if(preQuizzes.isEmpty()&&postQuizzes.isEmpty()&&practiceQuizzes.isEmpty()){%>
        <div class="card card-p" style="text-align:center;color:var(--slate)">ยังไม่มีแบบทดสอบ</div>
        <%}%>
      </div>
    </div>
  </div>
</div></div>
</body></html>
