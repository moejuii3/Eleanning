<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int studentId=(Integer)session.getAttribute("userId");
    int examId=0, lessonId=0;
    String examType="";
    try {
        lessonId=Integer.parseInt(request.getParameter("lessonId"));
        examType=request.getParameter("type");
        String eid=request.getParameter("examId");
        if(eid!=null) examId=Integer.parseInt(eid);
    }catch(Exception e){}
    if(lessonId==0){ response.sendRedirect("dashboard.jsp"); return; }

    String lessonTitle="";
    int score=0,total=0,passScore=60,attemptNo=1;
    boolean passed=false;
    List<Map<String,Object>> wrongQs=new ArrayList<>();

    Connection con=null;
    try {
        con=getConn();
        PreparedStatement psL=con.prepareStatement("SELECT title FROM lesson WHERE lesson_id=?");
        psL.setInt(1,lessonId); ResultSet rsL=psL.executeQuery();
        if(rsL.next()) lessonTitle=rsL.getString("title");

        PreparedStatement psSetting=con.prepareStatement("SELECT passing_score FROM lesson_setting WHERE lesson_id=?");
        psSetting.setInt(1,lessonId); ResultSet rsSetting=psSetting.executeQuery();
        if(rsSetting.next()) passScore=rsSetting.getInt("passing_score");
        if(passScore==0) passScore=60;

        if(examId==0 && examType!=null){
            PreparedStatement psFind=con.prepareStatement(
                "SELECT exam_id FROM user_exam WHERE user_id=? AND lesson_id=? AND exam_type=? ORDER BY taken_at DESC LIMIT 1");
            psFind.setInt(1,studentId); psFind.setInt(2,lessonId); psFind.setString(3,examType);
            ResultSet rsFind=psFind.executeQuery();
            if(rsFind.next()) examId=rsFind.getInt("exam_id");
        }
        if(examId>0){
            PreparedStatement psEx=con.prepareStatement("SELECT * FROM user_exam WHERE exam_id=?");
            psEx.setInt(1,examId); ResultSet rsEx=psEx.executeQuery();
            if(rsEx.next()){
                score=rsEx.getInt("score"); total=rsEx.getInt("total_questions"); attemptNo=rsEx.getInt("attempt_no");
                double pctD=total>0?((double)score/total)*100:0;
                passed=pctD>=passScore;
            }
            PreparedStatement psW=con.prepareStatement(
                "SELECT uwq.user_answer, q.question_text, q.correct_answer " +
                "FROM user_wrong_question uwq JOIN question q ON uwq.question_id=q.question_id " +
                "WHERE uwq.exam_id=?");
            psW.setInt(1,examId); ResultSet rsW=psW.executeQuery();
            while(rsW.next()){
                Map<String,Object> m=new LinkedHashMap<>();
                m.put("text",    rsW.getString("question_text"));
                m.put("correct", rsW.getString("correct_answer"));
                m.put("student", rsW.getString("user_answer"));
                wrongQs.add(m);
            }
        }
    }catch(Exception e){out.println("<div class='alert alert-danger'>Error: "+e.getMessage()+"</div>");}
    finally{if(con!=null)try{con.close();}catch(Exception e){}}

    int pct=total>0?(score*100/total):0;
    String etLabel="pre".equals(examType)?"ก่อนเรียน":"during".equals(examType)?"ระหว่างเรียน":"หลังเรียน";
    String pageTitle="ผลการสอบ";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main" style="max-width:760px;">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Exam Result</div>
      <h2>ผลการสอบ</h2>
      <p><%= esc(lessonTitle) %> — แบบทดสอบ<%= etLabel %> (ครั้งที่ <%= attemptNo %>)</p>
    </div>

    <div class="panel" style="margin-bottom:1.25rem;">
      <div class="panel-body" style="text-align:center;padding:2.5rem 1.5rem;">
        <div class="score-ring <%= passed?"pass":"fail" %>">
          <div class="score-n"><%= pct %>%</div>
          <div class="score-s"><%= score %>/<%= total %></div>
        </div>
        <h3 style="font-family:var(--font-ui);font-size:1.5rem;font-weight:800;margin-bottom:.35rem;color:<%= passed?"var(--green)":"var(--red)" %>;">
          <%= passed ? "ผ่าน!" : "ยังไม่ผ่าน" %>
        </h3>
        <p style="color:var(--muted);font-size:.88rem;">
          ได้ <%= score %> จาก <%= total %> ข้อ &middot; เกณฑ์ผ่าน <%= passScore %>%
        </p>
        <div style="display:flex;gap:.75rem;justify-content:center;flex-wrap:wrap;margin-top:1.25rem;">
          <a href="lesson_view.jsp?id=<%= lessonId %>" class="btn btn-outline">กลับบทเรียน</a>
          <a href="wrong_questions.jsp?exam_id=<%= examId %>" class="btn btn-ghost">ดูข้อที่ตอบผิด</a>
          <a href="exam.jsp?lesson_id=<%= lessonId %>&type=<%= examType %>" class="btn btn-primary">ทำซ้ำ</a>
        </div>
      </div>
    </div>

    <% if(!wrongQs.isEmpty()){ %>
    <div style="border-left:3px solid var(--red);padding-left:.9rem;margin-bottom:1.25rem;">
      <h5 style="font-size:1rem;font-weight:800;">ข้อที่ตอบผิด</h5>
      <p style="color:var(--muted);font-size:.84rem;margin:0;"><%= wrongQs.size() %> ข้อ</p>
    </div>
    <% for(int i=0;i<wrongQs.size();i++){
         Map<String,Object> w=wrongQs.get(i);
         String sa2=(String)w.get("student"); if(sa2==null||sa2.trim().isEmpty()) sa2="(ไม่ได้ตอบ)";
    %>
      <div class="panel" style="margin-bottom:.75rem;">
        <div class="panel-body">
          <span class="badge bg-danger" style="margin-bottom:.65rem;">ข้อ <%= i+1 %></span>
          <p style="font-weight:600;margin-bottom:.85rem;font-size:.95rem;"><%= esc((String)w.get("text")) %></p>
          <div style="display:flex;gap:.6rem;flex-wrap:wrap;">
            <div style="flex:1;min-width:160px;background:var(--red-bg);border:1px solid rgba(239,68,68,.2);border-radius:var(--r-sm);padding:.65rem .9rem;">
              <div style="font-size:.68rem;font-weight:700;color:var(--red);text-transform:uppercase;letter-spacing:.07em;margin-bottom:.2rem;">คำตอบของคุณ</div>
              <div style="font-size:.88rem;"><%= esc(sa2) %></div>
            </div>
            <div style="flex:1;min-width:160px;background:var(--green-bg);border:1px solid rgba(34,197,94,.2);border-radius:var(--r-sm);padding:.65rem .9rem;">
              <div style="font-size:.68rem;font-weight:700;color:var(--green);text-transform:uppercase;letter-spacing:.07em;margin-bottom:.2rem;">คำตอบที่ถูก</div>
              <div style="font-size:.88rem;"><%= esc((String)w.get("correct")) %></div>
            </div>
          </div>
        </div>
      </div>
    <% } %>
    <% } else if(total>0){ %>
      <div class="alert alert-success" style="text-align:center;">ยอดเยี่ยม! คุณตอบถูกทุกข้อ</div>
    <% } %>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
