<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("login.jsp");return;}
  if(!"student".equals(session.getAttribute("role"))){response.sendRedirect("dashboard.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");

  List<String[]> results=new ArrayList<>();
  int totalQuizzes=0, totalPass=0;
  // [cid, cname, emoji, totalL, viewedL, preScore, preTot, postScore, postTot]
  List<String[]> courseProgress=new ArrayList<>();
  boolean hasMigration=false; // ตรวจว่า migration รันแล้วหรือยัง

  Connection con=null;
  try{
    con=DBConnection.getConnection();

    // ตรวจว่า migration v2 รันแล้วหรือยัง (ตรวจ column quiz_type)
    try{
      con.prepareStatement("SELECT quiz_type FROM quizzes LIMIT 1").executeQuery();
      hasMigration=true;
    }catch(Exception ex){ hasMigration=false; }

    // ดึง progress แต่ละวิชา
    for(String cid_check : new String[]{""}){ // dummy loop to allow break
      // ดึงวิชาที่ลงทะเบียน
      PreparedStatement cp=con.prepareStatement(
        "SELECT c.course_id,c.course_name,c.cover_emoji,"+
        "(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) totalL "+
        "FROM courses c JOIN enrollments e ON c.course_id=e.course_id WHERE e.user_id=?");
      cp.setInt(1,uid); ResultSet crs=cp.executeQuery();
      List<String[]> courseList=new ArrayList<>();
      while(crs.next()){
        courseList.add(new String[]{crs.getString("course_id"),crs.getString("course_name"),
          crs.getString("cover_emoji"),crs.getString("totalL")});
      }

      for(String[] cl : courseList){
        String cid=cl[0];
        // viewed lessons (ถ้า lesson_progress table มี)
        String viewedL="0";
        try{
          PreparedStatement vp=con.prepareStatement(
            "SELECT COUNT(*) FROM lesson_progress WHERE user_id=? AND course_id=?");
          vp.setInt(1,uid); vp.setInt(2,Integer.parseInt(cid));
          ResultSet vr=vp.executeQuery();
          if(vr.next()) viewedL=vr.getString(1);
        }catch(Exception ex){ viewedL="0"; }

        String preS="",preT="",postS="",postT="";
        if(hasMigration){
          // pre-test latest
          try{
            PreparedStatement pp=con.prepareStatement(
              "SELECT r.score,r.total FROM results r JOIN quizzes q ON r.quiz_id=q.quiz_id "+
              "WHERE r.user_id=? AND q.course_id=? AND q.quiz_type='pre' ORDER BY r.taken_at DESC LIMIT 1");
            pp.setInt(1,uid); pp.setInt(2,Integer.parseInt(cid)); ResultSet pr=pp.executeQuery();
            if(pr.next()){preS=pr.getString("score");preT=pr.getString("total");}
          }catch(Exception ex){}
          // post-test latest
          try{
            PreparedStatement qp=con.prepareStatement(
              "SELECT r.score,r.total FROM results r JOIN quizzes q ON r.quiz_id=q.quiz_id "+
              "WHERE r.user_id=? AND q.course_id=? AND q.quiz_type='post' ORDER BY r.taken_at DESC LIMIT 1");
            qp.setInt(1,uid); qp.setInt(2,Integer.parseInt(cid)); ResultSet qr=qp.executeQuery();
            if(qr.next()){postS=qr.getString("score");postT=qr.getString("total");}
          }catch(Exception ex){}
        } else {
          // fallback: ถ้า migration ยังไม่รัน ดึง quiz ใดก็ได้ของวิชานี้
          try{
            PreparedStatement pp=con.prepareStatement(
              "SELECT r.score,r.total FROM results r JOIN quizzes q ON r.quiz_id=q.quiz_id "+
              "WHERE r.user_id=? AND q.course_id=? ORDER BY r.taken_at DESC LIMIT 1");
            pp.setInt(1,uid); pp.setInt(2,Integer.parseInt(cid)); ResultSet pr=pp.executeQuery();
            if(pr.next()){preS=pr.getString("score");preT=pr.getString("total");}
          }catch(Exception ex){}
        }
        courseProgress.add(new String[]{cid,cl[1],cl[2],cl[3],viewedL,preS,preT,postS,postT});
      }
    }

    // ดึงผลคะแนนทั้งหมด
    String histQuery = hasMigration
      ? "SELECT q.quiz_title,q.quiz_type,c.course_name,r.score,r.total,r.taken_at "+
        "FROM results r JOIN quizzes q ON r.quiz_id=q.quiz_id JOIN courses c ON q.course_id=c.course_id "+
        "WHERE r.user_id=? ORDER BY r.taken_at DESC"
      : "SELECT q.quiz_title,'practice' AS quiz_type,c.course_name,r.score,r.total,r.taken_at "+
        "FROM results r JOIN quizzes q ON r.quiz_id=q.quiz_id JOIN courses c ON q.course_id=c.course_id "+
        "WHERE r.user_id=? ORDER BY r.taken_at DESC";
    PreparedStatement ps=con.prepareStatement(histQuery);
    ps.setInt(1,uid); ResultSet rs=ps.executeQuery();
    while(rs.next()){
      totalQuizzes++;
      int sc=rs.getInt("score"),tot=rs.getInt("total");
      int pct=tot>0?sc*100/tot:0;
      if(pct>=60) totalPass++;
      results.add(new String[]{rs.getString("quiz_title"),rs.getString("course_name"),
        String.valueOf(sc),String.valueOf(tot),String.valueOf(pct),rs.getString("taken_at"),
        rs.getString("quiz_type")});
    }
  }catch(Exception e){ e.printStackTrace(); }
  finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>ผลคะแนนและความคืบหน้า — eLearning</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .prog-bar-wrap{background:#E8EDF5;border-radius:99px;height:10px;overflow:hidden}
  .prog-bar-fill{height:100%;border-radius:99px;background:linear-gradient(90deg,#0EA5E9,#10B981);transition:width .6s ease}
  .course-prog-card{background:#fff;border:1.5px solid var(--line);border-radius:16px;padding:20px;margin-bottom:14px}
  .pre-post-grid{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:14px}
  .pp-box{border-radius:10px;padding:14px;text-align:center}
  .pp-box.pre{background:#FEF3C7;border:1px solid #FDE68A}
  .pp-box.post{background:#D1FAE5;border:1px solid #A7F3D0}
  .pp-label{font-size:11px;font-weight:700;letter-spacing:.5px;text-transform:uppercase;margin-bottom:6px}
  .pp-box.pre .pp-label{color:#D97706}
  .pp-box.post .pp-label{color:#059669}
  .pp-score{font-family:'Outfit',sans-serif;font-size:26px;font-weight:900}
  .pp-box.pre .pp-score{color:#D97706}
  .pp-box.post .pp-score{color:#059669}
  .pp-empty{font-size:12px;color:var(--muted);margin-top:4px}
  .qt-badge{padding:3px 8px;border-radius:20px;font-size:11px;font-weight:700}
  .qt-pre{background:#FEF3C7;color:#D97706}
  .qt-post{background:#D1FAE5;color:#059669}
  .qt-prac{background:#E0F2FE;color:#0284C7}
  .improve{font-size:11px;font-weight:700;padding:2px 8px;border-radius:8px;margin-top:4px;display:inline-block}
  .improve.up{background:#D1FAE5;color:#059669}
  .improve.down{background:#FFE4E6;color:#F43F5E}
  .improve.same{background:#F1F5F9;color:var(--slate)}
  .no-migrate-warn{background:#FEF3C7;border:1px solid #FDE68A;border-radius:10px;padding:12px 16px;font-size:13px;color:#92400E;margin-bottom:20px;display:flex;align-items:center;gap:8px}
</style>
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📊 ผลคะแนนและความคืบหน้า</h1><p>ติดตามการเรียนและผลทดสอบของคุณ</p></div>
  </div>
  <div class="page">

    <%if(!hasMigration){%>
    <div class="no-migrate-warn">
      ⚠️ <strong>แอดมินยังไม่ได้รัน migration_v2.sql</strong> — การแสดงผล pre/post test อาจไม่ครบถ้วน
    </div>
    <%}%>

    <!-- STAT SUMMARY -->
    <div class="stats">
      <div class="stat t fu"><div class="stat-ico">📖</div><div class="stat-n"><%=courseProgress.size()%></div><div class="stat-l">วิชาที่ลงทะเบียน</div></div>
      <div class="stat a fu d1"><div class="stat-ico">📝</div><div class="stat-n"><%=totalQuizzes%></div><div class="stat-l">ครั้งที่ทำทดสอบ</div></div>
      <div class="stat g fu d2"><div class="stat-ico">✅</div><div class="stat-n"><%=totalQuizzes>0?(totalPass*100/totalQuizzes):0%>%</div><div class="stat-l">อัตราผ่าน</div></div>
    </div>

    <!-- COURSE PROGRESS -->
    <div class="sh" style="margin-top:8px"><h2>📈 ความคืบหน้าแต่ละวิชา</h2></div>
    <%if(courseProgress.isEmpty()){%>
    <div class="empty"><div class="ei">📭</div><p>ยังไม่ได้ลงทะเบียนวิชาใด</p></div>
    <%}else{ for(String[] cp2:courseProgress){
      int tL=0,vL=0;
      try{tL=Integer.parseInt(cp2[3]);}catch(Exception ex){}
      try{vL=Integer.parseInt(cp2[4]);}catch(Exception ex){}
      // คำนวณ progress: ถ้าไม่มีบทเรียน ให้ดูจาก quiz แทน
      // ถ้ามีบทเรียน + ทำ quiz ครบ = 100%
      boolean hasPre=cp2[5]!=null&&!cp2[5].isEmpty();
      boolean hasPost=cp2[7]!=null&&!cp2[7].isEmpty();
      int pct;
      if(tL>0){
        pct=vL*100/tL;
      } else if(hasPre||hasPost){
        // ไม่มีบทเรียน ให้นับจาก quiz ที่ทำแล้ว
        int quizDone=(hasPre?1:0)+(hasPost?1:0);
        pct=quizDone*50; // pre=50%, post=100%
      } else {
        pct=0;
      }
      int preP=0,postP=0;
      if(hasPre){int s=Integer.parseInt(cp2[5]),t=Integer.parseInt(cp2[6]);preP=t>0?s*100/t:0;}
      if(hasPost){int s=Integer.parseInt(cp2[7]),t=Integer.parseInt(cp2[8]);postP=t>0?s*100/t:0;}
      int diff=hasPost&&hasPre?postP-preP:0;
    %>
    <div class="course-prog-card fu">
      <div style="display:flex;align-items:center;gap:12px;margin-bottom:12px">
        <span style="font-size:28px"><%=cp2[2]%></span>
        <div style="flex:1">
          <div style="font-weight:700;font-size:15px;color:var(--navy)"><%=cp2[1]%></div>
          <div style="font-size:12px;color:var(--slate);margin-top:2px">📚 เรียนแล้ว <%=vL%>/<%=tL%> บท</div>
        </div>
        <a href="classroom.jsp?cid=<%=cp2[0]%>" class="btn btn-ghost btn-sm">เข้าห้องเรียน →</a>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px">
        <span style="font-size:12px;font-weight:600;color:var(--navy)">ความคืบหน้า</span>
        <span style="font-size:12px;font-weight:700;color:<%=pct==100?"var(--emerald)":"var(--teal)"%>"><%=pct%>%</span>
      </div>
      <div class="prog-bar-wrap" style="margin-bottom:12px">
        <div class="prog-bar-fill" style="width:<%=pct%>%"></div>
      </div>
      <%if(hasMigration){%>
      <div class="pre-post-grid">
        <div class="pp-box pre">
          <div class="pp-label">📋 Pre-test</div>
          <%if(hasPre){%>
          <div class="pp-score"><%=preP%>%</div>
          <div style="font-size:11px;color:#92400E"><%=cp2[5]%>/<%=cp2[6]%> คะแนน</div>
          <%}else{%><div class="pp-score" style="font-size:14px;color:#D97706">-</div><div class="pp-empty">ยังไม่ได้ทำ</div><%}%>
        </div>
        <div class="pp-box post">
          <div class="pp-label">🏆 Post-test</div>
          <%if(hasPost){%>
          <div class="pp-score"><%=postP%>%</div>
          <div style="font-size:11px;color:#065F46"><%=cp2[7]%>/<%=cp2[8]%> คะแนน</div>
          <%if(hasPre){%>
          <span class="improve <%=diff>0?"up":diff<0?"down":"same"%>">
            <%=diff>0?"↑ +"+diff+"%":diff<0?"↓ "+diff+"%":"→ เท่าเดิม"%>
          </span>
          <%}%>
          <%}else{%><div class="pp-score" style="font-size:14px;color:#059669">-</div><div class="pp-empty">ยังไม่ได้ทำ</div><%}%>
        </div>
      </div>
      <%}else if(hasPre){%>
      <div style="font-size:13px;color:var(--slate)">คะแนนล่าสุด: <strong style="color:<%=preP>=60?"var(--emerald)":"var(--rose)"%>"><%=cp2[5]%>/<%=cp2[6]%> (<%=preP%>%)</strong></div>
      <%}%>
    </div>
    <%}}%>

    <!-- HISTORY TABLE -->
    <div class="sh" style="margin-top:8px"><h2>🕐 ประวัติการทดสอบทั้งหมด</h2></div>
    <%if(results.isEmpty()){%>
    <div class="empty"><div class="ei">📊</div><p>ยังไม่มีประวัติการทดสอบ</p></div>
    <%}else{%>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr>
            <th>แบบทดสอบ</th><th>ประเภท</th><th>วิชา</th><th>คะแนน</th><th>%</th><th>สถานะ</th><th>วันที่ทำ</th>
          </tr></thead>
          <tbody>
            <%for(String[] r:results){
              int pct=Integer.parseInt(r[4]); boolean pass=pct>=60;
              String qt=r[6]!=null?r[6]:"practice";
              String qtLabel="post".equals(qt)?"🏆 หลังเรียน":"pre".equals(qt)?"📋 ก่อนเรียน":"❓ ฝึกทำ";
              String qtClass="post".equals(qt)?"qt-post":"pre".equals(qt)?"qt-pre":"qt-prac";
            %>
            <tr>
              <td><strong><%=r[0]%></strong></td>
              <td><span class="qt-badge <%=qtClass%>"><%=qtLabel%></span></td>
              <td style="color:var(--slate)"><%=r[1]%></td>
              <td><strong><%=r[2]%>/<%=r[3]%></strong></td>
              <td>
                <div style="display:flex;align-items:center;gap:6px">
                  <div class="pbar" style="width:60px"><div class="pbar-fill" style="width:<%=pct%>%;background:<%=pass?"var(--emerald)":"var(--rose)"%>"></div></div>
                  <span style="font-size:12px;font-weight:700;color:<%=pass?"var(--emerald)":"var(--rose)"%>"><%=pct%>%</span>
                </div>
              </td>
              <td><span class="badge <%=pass?"bon":"bof"%>"><%=pass?"✅ ผ่าน":"❌ ไม่ผ่าน"%></span></td>
              <td style="color:var(--slate);font-size:12px"><%=r[5]!=null&&r[5].length()>=16?r[5].substring(0,16):"-"%></td>
            </tr>
            <%}%>
          </tbody>
        </table>
      </div>
    </div>
    <%}%>
  </div>
</div></div>
</body></html>
