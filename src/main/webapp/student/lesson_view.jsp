<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int uid=(Integer)session.getAttribute("userId");
    int lid=0;
    try{ lid=Integer.parseInt(request.getParameter("id")); }catch(Exception e){}
    if(lid==0){ try{ lid=Integer.parseInt(request.getParameter("lesson_id")); }catch(Exception e){} }
    if(lid==0){ response.sendRedirect("dashboard.jsp"); return; }

    Connection con=null;
    String lessonTitle="", lessonDesc="";
    List<Map<String,Object>> contents=new ArrayList<>();
    int preQ=0, duringQ=0, postQ=0;
    int preAttempts=0, duringAttempts=0, postAttempts=0;
    int passScore=60; boolean allowRetake=true;
    boolean prereqOk=true; String prereqMsg="";

    try{
        con=getConn();
        PreparedStatement psL=con.prepareStatement("SELECT title,description FROM lesson WHERE lesson_id=? AND is_active=1");
        psL.setInt(1,lid); ResultSet rsL=psL.executeQuery();
        if(!rsL.next()){ response.sendRedirect("courses.jsp"); return; }
        lessonTitle=rsL.getString("title");
        lessonDesc=rsL.getString("description")!=null?rsL.getString("description"):"";

        PreparedStatement psE=con.prepareStatement("SELECT enroll_id FROM user_enroll WHERE user_id=? AND lesson_id=?");
        psE.setInt(1,uid); psE.setInt(2,lid); ResultSet rsE=psE.executeQuery();
        if(!rsE.next()){ response.sendRedirect("courses.jsp"); return; }

        PreparedStatement psC=con.prepareStatement("SELECT * FROM lesson_content WHERE lesson_id=? ORDER BY sort_order,content_id");
        psC.setInt(1,lid); ResultSet rsC=psC.executeQuery();
        while(rsC.next()){
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("content_type", rsC.getString("content_type"));
            row.put("title",        rsC.getString("title"));
            row.put("content_url",  rsC.getString("content_url")!=null?rsC.getString("content_url"):"");
            row.put("content_text", rsC.getString("content_text")!=null?rsC.getString("content_text"):"");
            contents.add(row);
        }

        PreparedStatement psSet=con.prepareStatement("SELECT * FROM lesson_setting WHERE lesson_id=?");
        psSet.setInt(1,lid); ResultSet rsSet=psSet.executeQuery();
        if(rsSet.next()){
            passScore=rsSet.getInt("passing_score"); if(passScore==0)passScore=60;
            preQ=rsSet.getInt("pre_test_count"); if(preQ==0)preQ=5;
            duringQ=rsSet.getInt("during_test_count"); if(duringQ==0)duringQ=5;
            postQ=rsSet.getInt("post_test_count"); if(postQ==0)postQ=5;
            allowRetake=rsSet.getInt("allow_retake")==1;
        }

        PreparedStatement psAt=con.prepareStatement("SELECT exam_type,COUNT(*) as cnt FROM user_exam WHERE user_id=? AND lesson_id=? GROUP BY exam_type");
        psAt.setInt(1,uid); psAt.setInt(2,lid); ResultSet rsAt=psAt.executeQuery();
        while(rsAt.next()){
            String et=rsAt.getString("exam_type"); int cnt=rsAt.getInt("cnt");
            if("pre".equals(et))preAttempts=cnt;
            else if("during".equals(et))duringAttempts=cnt;
            else if("post".equals(et))postAttempts=cnt;
        }

        PreparedStatement psPR=con.prepareStatement(
            "SELECT l.title FROM lesson_prereq lp JOIN lesson l ON lp.prereq_lesson_id=l.lesson_id " +
            "WHERE lp.lesson_id=? AND lp.prereq_lesson_id NOT IN (" +
            "  SELECT ue.lesson_id FROM user_exam ue " +
            "  JOIN lesson_setting ls ON ls.lesson_id=ue.lesson_id " +
            "  WHERE ue.user_id=? AND ue.exam_type='post' AND ue.score*100/ue.total_questions>=ls.passing_score) LIMIT 1");
        psPR.setInt(1,lid); psPR.setInt(2,uid); ResultSet rsPR=psPR.executeQuery();
        if(rsPR.next()){ prereqOk=false; prereqMsg="ต้องผ่าน Post-test ของ \""+rsPR.getString("title")+"\" ก่อน"; }

        con.prepareStatement(
            "INSERT INTO user_progress (user_id,lesson_id,start_time,status) VALUES ("+uid+","+lid+",NOW(),'in_progress') " +
            "ON DUPLICATE KEY UPDATE status=IF(is_completed=1,'completed','in_progress')").executeUpdate();

    }catch(Exception ex){out.print("Error: "+ex.getMessage());}
    finally{if(con!=null)try{con.close();}catch(Exception e){}}

    String pageTitle=lessonTitle;
%>
<%@ include file="/common/header.jsp" %>
<style>
.video-wrap { position:relative;padding-bottom:56.25%;height:0;overflow:hidden;border-radius:var(--r);background:#000;margin-bottom:.5rem; }
.video-wrap iframe { position:absolute;top:0;left:0;width:100%;height:100%;border:none;border-radius:var(--r); }
.text-content { font-size:.92rem;line-height:1.8;color:var(--sub); }
.text-content p { margin-bottom:.75rem; }
.exam-grid { display:grid;grid-template-columns:repeat(3,1fr);gap:.75rem;margin-top:1rem; }
@media(max-width:620px){ .exam-grid{grid-template-columns:1fr;} }
.exam-card {
  border:1.5px solid var(--border);border-radius:var(--r-lg);padding:1.1rem;
  display:flex;flex-direction:column;gap:.4rem;background:var(--panel);
}
.exam-card.post { border-color:rgba(124,95,245,.3); }
.exam-et { font-family:var(--font-ui);font-size:.62rem;font-weight:800;text-transform:uppercase;letter-spacing:.1em;color:var(--muted); }
.exam-card h6 { font-size:.9rem;font-weight:700;color:var(--ink);margin:0; }
.exam-meta { font-size:.75rem;color:var(--muted);margin-bottom:.25rem; }
</style>

<div class="app-layout">
<main class="app-main" style="max-width:820px;">
    <div style="display:flex;align-items:center;gap:.5rem;font-size:.77rem;color:var(--muted);margin-bottom:1rem;">
      <a href="courses.jsp" style="color:var(--muted);">บทเรียนทั้งหมด</a>
      <span>/</span>
      <span style="color:var(--ink);font-weight:600;"><%= esc(lessonTitle) %></span>
    </div>

    <div class="page-hd">
      <div class="page-hd-eyebrow">Learning</div>
      <h2><%= esc(lessonTitle) %></h2>
      <% if(!lessonDesc.isEmpty()){ %><p><%= esc(lessonDesc) %></p><% } %>
    </div>

    <% if(!prereqOk){ %>
      <div class="alert alert-danger" style="margin-bottom:1rem;">
        <strong>ยังไม่สามารถเข้าเรียนได้</strong> — <%= esc(prereqMsg) %>
      </div>
    <% } %>

    <%-- CONTENT --%>
    <div id="content-section">
      <% if(contents.isEmpty()){ %>
        <div class="panel"><div class="empty-state"><p>ยังไม่มีสื่อการเรียนรู้ในบทเรียนนี้</p></div></div>
      <% } %>
      <% for(Map<String,Object> c : contents){
           String ctype=(String)c.get("content_type");
           String curl=(String)c.get("content_url");
           String ctext=(String)c.get("content_text");
      %>
      <div class="panel" style="margin-bottom:.85rem;">
        <div class="panel-head">
          <h6 style="font-size:.9rem;font-weight:700;"><%= esc(c.get("title")) %></h6>
          <span style="font-size:.68rem;font-weight:700;text-transform:uppercase;letter-spacing:.06em;color:var(--muted);background:var(--panel-2);border:1px solid var(--border);border-radius:4px;padding:1px 7px;">
            <%= "video".equals(ctype)?"วิดีโอ":"pdf".equals(ctype)?"PDF":"link".equals(ctype)?"ลิงก์":"บทความ" %>
          </span>
        </div>
        <div class="panel-body">
          <% if("video".equals(ctype)&&!curl.isEmpty()){ %>
            <div class="video-wrap">
              <iframe src="<%= esc(curl) %>" allow="accelerometer;autoplay;clipboard-write;encrypted-media;gyroscope;picture-in-picture" allowfullscreen></iframe>
            </div>
          <% } else if("pdf".equals(ctype)&&!curl.isEmpty()){ %>
            <div style="text-align:center;padding:1.5rem 0;">
              <div style="font-size:2.5rem;color:var(--red);margin-bottom:.5rem;font-weight:900;font-family:var(--font-ui);">PDF</div>
              <a href="<%= esc(curl) %>" target="_blank" class="btn btn-primary">เปิดเอกสาร PDF</a>
            </div>
          <% } else if("link".equals(ctype)&&!curl.isEmpty()){ %>
            <div style="display:flex;align-items:center;gap:.75rem;flex-wrap:wrap;">
              <a href="<%= esc(curl) %>" target="_blank" class="btn btn-outline-primary btn-sm">เปิดลิงก์ภายนอก</a>
              <span style="font-size:.78rem;color:var(--muted);word-break:break-all;"><%= esc(curl) %></span>
            </div>
          <% } else if("text".equals(ctype)&&!ctext.isEmpty()){ %>
            <div class="text-content"><%= ctext %></div>
          <% } else if(curl.isEmpty()&&ctext.isEmpty()){ %>
            <div style="color:var(--muted);font-size:.84rem;">ไม่มีเนื้อหา</div>
          <% } %>
        </div>
      </div>
      <% } %>
    </div>

    <%-- EXAM SECTION --%>
    <div id="exam-section" style="margin-top:1.75rem;">
      <div style="border-left:3px solid var(--black);padding-left:.9rem;margin-bottom:1rem;">
        <h5 style="font-size:1rem;font-weight:800;margin:0;color:var(--ink);">แบบทดสอบ</h5>
        <div style="font-size:.8rem;color:var(--muted);margin-top:1px;">เกณฑ์ผ่าน <%= passScore %>%</div>
      </div>

      <div class="exam-grid">
        <%-- Pre-test --%>
        <div class="exam-card">
          <div class="exam-et">ก่อนเรียน</div>
          <h6>Pre-test</h6>
          <div class="exam-meta"><%= preQ %> ข้อ &middot; ทำแล้ว <%= preAttempts %> ครั้ง</div>
          <% if(prereqOk){ %>
            <% if(preAttempts==0||allowRetake){ %>
              <a href="exam.jsp?lesson_id=<%= lid %>&type=pre" class="btn btn-outline btn-sm" style="margin-top:auto;">
                <%= preAttempts==0?"เริ่มทำ":"ทำซ้ำ" %>
              </a>
            <% }else{ %><span class="chip done" style="margin-top:auto;text-align:center;">ทำแล้ว</span><% } %>
            <% if(preAttempts>0){ %><a href="results.jsp" style="font-size:.73rem;color:var(--black);text-align:center;">ดูผลคะแนน</a><% } %>
          <% }else{ %><span class="chip locked" style="margin-top:auto;">ล็อค</span><% } %>
        </div>
        <%-- During --%>
        <div class="exam-card">
          <div class="exam-et">ระหว่างเรียน</div>
          <h6>During</h6>
          <div class="exam-meta"><%= duringQ %> ข้อ &middot; ทำแล้ว <%= duringAttempts %> ครั้ง</div>
          <% if(prereqOk){ %>
            <% if(duringAttempts==0||allowRetake){ %>
              <a href="exam.jsp?lesson_id=<%= lid %>&type=during" class="btn btn-outline btn-sm" style="margin-top:auto;">
                <%= duringAttempts==0?"เริ่มทำ":"ทำซ้ำ" %>
              </a>
            <% }else{ %><span class="chip done" style="margin-top:auto;text-align:center;">ทำแล้ว</span><% } %>
          <% }else{ %><span class="chip locked" style="margin-top:auto;">ล็อค</span><% } %>
        </div>
        <%-- Post --%>
        <div class="exam-card post">
          <div class="exam-et">หลังเรียน</div>
          <h6>Post-test</h6>
          <div class="exam-meta"><%= postQ %> ข้อ &middot; ทำแล้ว <%= postAttempts %> ครั้ง</div>
          <% if(prereqOk){ %>
            <% if(postAttempts==0||allowRetake){ %>
              <a href="exam.jsp?lesson_id=<%= lid %>&type=post" class="btn btn-primary btn-sm" style="margin-top:auto;">
                <%= postAttempts==0?"เริ่มทำ":"ทำซ้ำ" %>
              </a>
            <% }else{ %><span class="chip done" style="margin-top:auto;text-align:center;">ทำแล้ว</span><% } %>
            <% if(postAttempts>0){ %><a href="results.jsp" style="font-size:.73rem;color:var(--black);text-align:center;">ดูผลคะแนน</a><% } %>
          <% }else{ %><span class="chip locked" style="margin-top:auto;">ล็อค</span><% } %>
        </div>
      </div>
    </div>

    <div style="margin-top:1.5rem;">
      <a href="courses.jsp" class="btn btn-outline btn-sm"><i data-lucide="arrow-left" style="width:13px;height:13px;"></i>กลับบทเรียนทั้งหมด</a>
    </div>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
