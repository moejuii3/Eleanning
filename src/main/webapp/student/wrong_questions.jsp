<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int userId = (Integer) session.getAttribute("userId");
    String examIdStr = request.getParameter("exam_id");
    if(examIdStr==null){ response.sendRedirect(request.getContextPath()+"/student/dashboard.jsp"); return; }
    int examId=0;
    try{ examId=Integer.parseInt(examIdStr); }catch(Exception e){ response.sendRedirect(request.getContextPath()+"/student/dashboard.jsp"); return; }

    Connection con=null;
    int lessonId=0; String lessonTitle="",examType="",examTime=""; int totalQ=0,correctA=0;
    try {
        con=getConn();
        PreparedStatement psCheck=con.prepareStatement(
            "SELECT e.lesson_id,e.exam_type,e.taken_at,e.total_questions,e.score,l.title " +
            "FROM user_exam e JOIN lesson l ON l.lesson_id=e.lesson_id " +
            "WHERE e.exam_id=? AND e.user_id=?");
        psCheck.setInt(1,examId); psCheck.setInt(2,userId);
        ResultSet rsC=psCheck.executeQuery();
        if(!rsC.next()){ response.sendRedirect(request.getContextPath()+"/student/dashboard.jsp"); return; }
        lessonId    = rsC.getInt("lesson_id");
        lessonTitle = rsC.getString("title");
        examType    = rsC.getString("exam_type");
        examTime    = rsC.getString("taken_at");
        totalQ      = rsC.getInt("total_questions");
        correctA    = rsC.getInt("score");
    }catch(Exception e){ out.println("<div class='alert alert-danger'>Error: "+e.getMessage()+"</div>"); }
    finally{ if(con!=null)try{con.close();}catch(Exception e){} }

    String etLabel="pre".equals(examType)?"ก่อนเรียน":"during".equals(examType)?"ระหว่างเรียน":"หลังเรียน";
    String pageTitle="ทบทวนข้อที่ตอบผิด";
%>
<%@ include file="/common/header.jsp" %>
<style>
.wrong-card { background:var(--panel); border:1px solid var(--border); border-radius:var(--r-lg); overflow:hidden; margin-bottom:1rem; }
.wrong-card-hd { padding:.75rem 1.1rem; border-bottom:1px solid var(--border); background:var(--panel-2); display:flex; align-items:center; gap:.6rem; }
.wrong-card-body { padding:1.1rem; }
.q-text { font-size:.95rem; font-weight:600; color:var(--ink); line-height:1.6; margin-bottom:1rem; }
.ans-row { display:flex; gap:.6rem; flex-wrap:wrap; margin-top:.75rem; }
.ans-box { flex:1; min-width:160px; border-radius:var(--r-sm); padding:.65rem .9rem; }
.ans-box.wrong-ans { background:var(--red-bg); border:1px solid rgba(239,68,68,.2); }
.ans-box.right-ans { background:var(--green-bg); border:1px solid rgba(34,197,94,.2); }
.ans-box-label { font-size:.68rem; font-weight:700; text-transform:uppercase; letter-spacing:.07em; margin-bottom:.2rem; }
.ans-box.wrong-ans .ans-box-label { color:var(--red); }
.ans-box.right-ans .ans-box-label { color:var(--green); }
.ans-box-val { font-size:.88rem; color:var(--ink); }
.choice-line {
  display:flex;align-items:center;gap:.6rem;padding:.5rem .85rem;
  border-radius:var(--r-sm);border:1px solid var(--border);
  background:var(--panel-2);margin-bottom:.35rem;font-size:.87rem;
}
.choice-line.is-correct { background:var(--green-bg);border-color:rgba(34,197,94,.2); }
.choice-line.is-user-wrong { background:var(--red-bg);border-color:rgba(239,68,68,.2); }
</style>

<div class="app-layout">
<main class="app-main" style="max-width:860px;">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Review</div>
      <h2>ทบทวนข้อที่ตอบผิด</h2>
      <p><%= esc(lessonTitle) %> — <%= etLabel %> &bull; <%= esc(examTime) %></p>
    </div>

    <div class="panel" style="margin-bottom:1.25rem;">
      <div class="panel-body" style="display:flex;align-items:center;gap:1.25rem;flex-wrap:wrap;">
        <div>
          <div style="font-weight:700;font-size:.96rem;">ผลการสอบ</div>
          <div style="color:var(--muted);font-size:.84rem;margin-top:.2rem;">
            ตอบถูก <%= correctA %> / <%= totalQ %> ข้อ &nbsp;&middot;&nbsp; ตอบผิด <%= totalQ-correctA %> ข้อ
          </div>
        </div>
        <span class="badge bg-danger" style="font-size:.82rem;padding:5px 14px;margin-left:auto;">
          ผิด <%= totalQ-correctA %> ข้อ
        </span>
      </div>
    </div>

<%
  Connection con2=null;
  try {
      con2=getConn();
      PreparedStatement psWrong=con2.prepareStatement(
          "SELECT w.question_id,w.user_answer," +
          "       q.question_text,q.question_type,q.correct_answer " +
          "FROM user_wrong_question w " +
          "JOIN question q ON q.question_id=w.question_id " +
          "WHERE w.exam_id=? AND w.user_id=?");
      psWrong.setInt(1,examId); psWrong.setInt(2,userId);
      ResultSet rsW=psWrong.executeQuery();
      int wrongNum=0;
      while(rsW.next()){
          wrongNum++;
          int qId=rsW.getInt("question_id");
          String qText=rsW.getString("question_text");
          String qType=rsW.getString("question_type");
          String corrAns=rsW.getString("correct_answer");
          String userAns=rsW.getString("user_answer");
          if(userAns==null||userAns.trim().isEmpty()) userAns="(ไม่ได้ตอบ)";
          boolean isReview=corrAns!=null&&corrAns.startsWith("__REVIEW__");
          String corrDisplay=isReview?corrAns.substring(10):corrAns;
%>
    <div class="wrong-card">
      <div class="wrong-card-hd">
        <span class="badge bg-danger">ข้อ <%= wrongNum %></span>
        <span class="badge bg-secondary"><%= "multiple_choice".equals(qType)?"ตัวเลือก":"เติมคำ" %></span>
      </div>
      <div class="wrong-card-body">
        <div class="q-text"><%= esc(qText) %></div>

        <% if("multiple_choice".equals(qType)){
               Set<String> corrSet=new HashSet<>(Arrays.asList(corrAns.split(",")));
               Set<String> userSet=new HashSet<>(userAns.equals("(ไม่ได้ตอบ)")?new ArrayList<>():Arrays.asList(userAns.split(",")));
        %>
          <%
             PreparedStatement psCh=con2.prepareStatement(
                 "SELECT choice_label,choice_text FROM question_choice WHERE question_id=? ORDER BY choice_label");
             psCh.setInt(1,qId); ResultSet rsCh=psCh.executeQuery();
             while(rsCh.next()){
                 String lbl=rsCh.getString("choice_label");
                 String txt=rsCh.getString("choice_text");
                 boolean isCorr=corrSet.contains(lbl);
                 boolean isUser=userSet.contains(lbl);
                 String lineClass=isCorr?"is-correct":isUser&&!isCorr?"is-user-wrong":"";
          %>
            <div class="choice-line <%= lineClass %>">
              <span style="font-size:.8rem;color:var(--muted);min-width:18px;"><%= esc(lbl) %></span>
              <span style="flex:1;"><%= esc(txt) %></span>
              <% if(isCorr){ %><span class="badge bg-success" style="font-size:.63rem;">เฉลย</span><% } %>
              <% if(isUser&&!isCorr){ %><span class="badge bg-danger" style="font-size:.63rem;">คุณตอบ</span><% } %>
            </div>
          <%
             }
             rsCh.close(); psCh.close();
          %>
        <% } %>

        <div class="ans-row">
          <div class="ans-box wrong-ans">
            <div class="ans-box-label">คำตอบของคุณ</div>
            <div class="ans-box-val"><%= esc(userAns) %></div>
          </div>
          <% if(!isReview){ %>
          <div class="ans-box right-ans">
            <div class="ans-box-label">คำตอบที่ถูก</div>
            <div class="ans-box-val"><%= corrDisplay.isEmpty()?"-":esc(corrDisplay) %></div>
          </div>
          <% } else { %>
          <div class="ans-box" style="background:var(--amber-bg);border:1px solid rgba(245,158,11,.2);">
            <div class="ans-box-label" style="color:var(--amber);">สถานะ</div>
            <div class="ans-box-val" style="color:var(--amber);">รอครูตรวจ</div>
          </div>
          <% } %>
        </div>
      </div>
    </div>
<%
      }
      if(wrongNum==0){
%>
    <div class="panel">
      <div class="empty-state">
        <p style="font-size:1rem;font-weight:700;color:var(--green);">ไม่มีข้อที่ตอบผิด — ยอดเยี่ยม!</p>
      </div>
    </div>
<%
      }
      rsW.close(); psWrong.close();
  }catch(Exception e){ out.println("<div class='alert alert-danger'>Error: "+e.getMessage()+"</div>"); }
  finally{ if(con2!=null)try{con2.close();}catch(Exception e){} }
%>

    <div style="display:flex;gap:.75rem;flex-wrap:wrap;margin-top:1.5rem;">
      <a href="results.jsp" class="btn btn-outline">กลับผลคะแนน</a>
      <a href="lesson_view.jsp?id=<%= lessonId %>" class="btn btn-primary">กลับบทเรียน</a>
    </div>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
