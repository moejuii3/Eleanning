<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int uid = (Integer) session.getAttribute("userId");

    int lid = 0; String examType = "";
    try { lid = Integer.parseInt(request.getParameter("lesson_id")); } catch(Exception e){}
    examType = request.getParameter("type");
    if(lid==0 || examType==null || (!examType.equals("pre")&&!examType.equals("during")&&!examType.equals("post"))){
        response.sendRedirect("dashboard.jsp"); return;
    }

    Connection con = null;
    String lessonTitle = "";
    List<Map<String,Object>> questions = new ArrayList<>();
    int passingScore = 60;
    boolean shuffleQ = true;
    int qCount = 5;            // จำนวนข้อที่สุ่มส่ง
    int globalAllowRetake = 1;
    String retakeMode = "all"; // all | wrong_only

    // ตรวจสอบว่าเคยทำข้อสอบนี้มาก่อนไหม
    boolean hasPreviousAttempt = false;
    int lastExamId = 0;

    String retakeError = null; // ถ้าไม่อนุญาตให้ทำซ้ำ ตั้ง error ตรงนี้

    try {
        con = getConn();

        // ตรวจสอบ enrollment
        PreparedStatement ep = con.prepareStatement("SELECT enroll_id FROM user_enroll WHERE user_id=? AND lesson_id=?");
        ep.setInt(1,uid); ep.setInt(2,lid);
        if(!ep.executeQuery().next()){ response.sendRedirect("dashboard.jsp"); return; }

        // ตรวจสอบ prerequisite
        PreparedStatement pp = con.prepareStatement(
            "SELECT lp.prereq_lesson_id FROM lesson_prereq lp " +
            "LEFT JOIN user_progress up ON up.lesson_id=lp.prereq_lesson_id AND up.user_id=? AND up.is_completed=1 " +
            "WHERE lp.lesson_id=? AND up.progress_id IS NULL");
        pp.setInt(1,uid); pp.setInt(2,lid);
        if(pp.executeQuery().next()){ response.sendRedirect("lesson_view.jsp?id="+lid); return; }

        // ชื่อบทเรียน
        PreparedStatement lps = con.prepareStatement("SELECT title FROM lesson WHERE lesson_id=?");
        lps.setInt(1,lid); ResultSet lr=lps.executeQuery();
        if(lr.next()) lessonTitle = lr.getString("title");

        // lesson_setting
        PreparedStatement sps = con.prepareStatement(
            "SELECT passing_score, randomize_questions, allow_retake, retake_mode, " +
            "pre_test_count, during_test_count, post_test_count FROM lesson_setting WHERE lesson_id=?");
        sps.setInt(1,lid); ResultSet sr=sps.executeQuery();
        if(sr.next()){
            passingScore      = sr.getInt("passing_score");
            shuffleQ          = sr.getInt("randomize_questions")==1;
            globalAllowRetake = sr.getInt("allow_retake");
            String rm         = sr.getString("retake_mode");
            retakeMode        = (rm!=null)?rm:"all";
            if("pre".equals(examType))    qCount = sr.getInt("pre_test_count");
            else if("during".equals(examType)) qCount = sr.getInt("during_test_count");
            else qCount = sr.getInt("post_test_count");
            if(qCount<=0) qCount=5;
        }

        // ตรวจสอบ per-student override
        PreparedStatement pso = con.prepareStatement(
            "SELECT allow_retake FROM user_retake_permission WHERE user_id=? AND lesson_id=? AND exam_type=?");
        pso.setInt(1,uid); pso.setInt(2,lid); pso.setString(3,examType);
        ResultSet rso=pso.executeQuery();
        if(rso.next()){
            globalAllowRetake = rso.getInt("allow_retake"); // override ด้วยค่ารายคน
        }

        // ตรวจสอบว่าเคยทำข้อสอบนี้ไหม
        PreparedStatement prevPs = con.prepareStatement(
            "SELECT exam_id FROM user_exam WHERE user_id=? AND lesson_id=? AND exam_type=? ORDER BY taken_at DESC LIMIT 1");
        prevPs.setInt(1,uid); prevPs.setInt(2,lid); prevPs.setString(3,examType);
        ResultSet prevRs = prevPs.executeQuery();
        if(prevRs.next()){
            hasPreviousAttempt = true;
            lastExamId = prevRs.getInt("exam_id");
        }

        // ถ้าเคยทำแล้ว ตรวจว่าอนุญาตทำซ้ำไหม
        if(hasPreviousAttempt && globalAllowRetake==0){
            retakeError = "ข้อสอบนี้ไม่อนุญาตให้ทำซ้ำ กรุณาติดต่อผู้สอน";
        }

        // โหลดคำถาม (ถ้ายังอนุญาต)
        if(retakeError==null){
            if(hasPreviousAttempt && "wrong_only".equals(retakeMode)){
                // โหมด wrong_only: ดึงเฉพาะข้อที่ตอบผิดในครั้งล่าสุด
                PreparedStatement wqPs = con.prepareStatement(
                    "SELECT q.question_id, q.question_type, q.question_text, q.correct_answer " +
                    "FROM user_wrong_question uwq " +
                    "JOIN question q ON uwq.question_id=q.question_id " +
                    "WHERE uwq.exam_id=? AND q.lesson_id=? AND q.exam_type=?");
                wqPs.setInt(1,lastExamId); wqPs.setInt(2,lid); wqPs.setString(3,examType);
                ResultSet wqRs=wqPs.executeQuery();
                while(wqRs.next()){
                    Map<String,Object> row = new LinkedHashMap<>();
                    int qid3 = wqRs.getInt("question_id");
                    row.put("question_id",   qid3);
                    row.put("question_type", wqRs.getString("question_type"));
                    row.put("question_text", wqRs.getString("question_text"));
                    row.put("correct_answer",wqRs.getString("correct_answer"));
                    List<Map<String,Object>> chs = new ArrayList<>();
                    PreparedStatement cps3 = con.prepareStatement("SELECT * FROM question_choice WHERE question_id=? ORDER BY choice_label");
                    cps3.setInt(1,qid3); ResultSet crs3=cps3.executeQuery();
                    while(crs3.next()){
                        Map<String,Object> ch=new HashMap<>();
                        ch.put("label",crs3.getString("choice_label")); ch.put("text",crs3.getString("choice_text")); chs.add(ch);
                    }
                    row.put("choices",chs);
                    questions.add(row);
                }
                if(shuffleQ) Collections.shuffle(questions);
                // wrong_only ไม่ limit จำนวน (ผิดมากี่ข้อก็ทำทุกข้อ)
            } else {
                // โหมด all (ทำทุกข้อ หรือครั้งแรก): สุ่มและจำกัดตาม qCount
                PreparedStatement qps = con.prepareStatement(
                    "SELECT question_id, question_type, question_text, correct_answer " +
                    "FROM question WHERE lesson_id=? AND exam_type=? ORDER BY sort_order, question_id");
                qps.setInt(1,lid); qps.setString(2,examType);
                ResultSet qrs = qps.executeQuery();
                List<Map<String,Object>> allQs = new ArrayList<>();
                while(qrs.next()){
                    Map<String,Object> row = new LinkedHashMap<>();
                    int qid3 = qrs.getInt("question_id");
                    row.put("question_id",   qid3);
                    row.put("question_type", qrs.getString("question_type"));
                    row.put("question_text", qrs.getString("question_text"));
                    row.put("correct_answer",qrs.getString("correct_answer"));
                    List<Map<String,Object>> chs = new ArrayList<>();
                    PreparedStatement cps3 = con.prepareStatement("SELECT * FROM question_choice WHERE question_id=? ORDER BY choice_label");
                    cps3.setInt(1,qid3); ResultSet crs3=cps3.executeQuery();
                    while(crs3.next()){
                        Map<String,Object> ch=new HashMap<>();
                        ch.put("label",crs3.getString("choice_label")); ch.put("text",crs3.getString("choice_text")); chs.add(ch);
                    }
                    row.put("choices",chs);
                    allQs.add(row);
                }
                // สุ่มและจำกัดจำนวน
                if(shuffleQ) Collections.shuffle(allQs);
                questions = allQs.size()>qCount ? allQs.subList(0,qCount) : allQs;
                questions = new ArrayList<>(questions); // copy เพื่อให้ mutable
            }
        }

    } catch(Exception ex){ out.print("<div class='alert alert-danger'>Error: "+ex.getMessage()+"</div>"); return; }
    finally{ if(con!=null)try{con.close();}catch(Exception e){} }

    // ถ้าไม่อนุญาตทำซ้ำ หรือไม่มีคำถาม
    if(retakeError!=null){
        // redirect ไปหน้าผลลัพธ์พร้อม error
        response.sendRedirect("results.jsp?lesson_id="+lid+"&msg="+java.net.URLEncoder.encode(retakeError,"UTF-8"));
        return;
    }
    if(questions.isEmpty()){ response.sendRedirect("lesson_view.jsp?id="+lid); return; }

    /* ── PROCESS SUBMITTED ANSWERS (POST) ── */
    String resultMsg = null;
    int scoreGot=0, scoreTotal=0;
    Map<Integer,String> userAnswers = new LinkedHashMap<>();
    List<Map<String,Object>> results = new ArrayList<>();

    if("POST".equals(request.getMethod())){
        scoreTotal = questions.size();
        for(Map<String,Object> q : questions){
            int qid4 = (Integer)q.get("question_id");
            String qtype4 = (String)q.get("question_type");
            String corrAns4 = (String)q.get("correct_answer");
            String userAns = ""; boolean correct = false;

            if("multiple_choice".equals(qtype4)){
                String[] sel = request.getParameterValues("q_"+qid4);
                if(sel!=null){ Arrays.sort(sel); userAns = String.join(",",sel); }
                String[] corrArr = corrAns4.split(","); Arrays.sort(corrArr);
                correct = Arrays.equals(corrArr, userAns.split(","));
            } else {
                userAns = request.getParameter("q_"+qid4);
                if(userAns==null) userAns="";
                if(corrAns4.startsWith("__REVIEW__")){ correct = false; }
                else { correct = userAns.trim().equalsIgnoreCase(corrAns4.trim()); }
            }
            if(correct) scoreGot++;
            userAnswers.put(qid4, userAns);

            Map<String,Object> r = new LinkedHashMap<>();
            r.put("question_id",   qid4); r.put("question_text", q.get("question_text"));
            r.put("question_type", qtype4); r.put("choices",       q.get("choices"));
            r.put("correct_answer",corrAns4); r.put("user_answer",   userAns);
            r.put("correct",       correct);
            results.add(r);
        }

        int pct = scoreTotal>0 ? Math.round((float)scoreGot/scoreTotal*100) : 0;
        boolean passed = pct >= passingScore;
        resultMsg = passed ? "ผ่าน" : "ไม่ผ่าน";

        Connection conS = null;
        try {
            conS = getConn();
            PreparedStatement atr = conS.prepareStatement(
                "SELECT COALESCE(MAX(attempt_no),0)+1 FROM user_exam WHERE user_id=? AND lesson_id=? AND exam_type=?");
            atr.setInt(1,uid); atr.setInt(2,lid); atr.setString(3,examType);
            ResultSet atrRs = atr.executeQuery();
            int attemptNo = atrRs.next() ? atrRs.getInt(1) : 1;

            PreparedStatement eis = conS.prepareStatement(
                "INSERT INTO user_exam(user_id,lesson_id,exam_type,score,attempt,taken_at,total_questions,attempt_no) VALUES(?,?,?,?,?,NOW(),?,?)",
                java.sql.Statement.RETURN_GENERATED_KEYS);
            eis.setInt(1,uid); eis.setInt(2,lid); eis.setString(3,examType);
            eis.setInt(4,scoreGot); eis.setInt(5,1); eis.setInt(6,scoreTotal); eis.setInt(7,attemptNo);
            eis.executeUpdate();
            ResultSet exR2=eis.getGeneratedKeys(); int examId=exR2.next()?exR2.getInt(1):0;

            if("post".equals(examType) && passed){
                PreparedStatement compU = conS.prepareStatement(
                    "UPDATE user_progress SET is_completed=1, status='completed', end_time=NOW() WHERE user_id=? AND lesson_id=?");
                compU.setInt(1,uid); compU.setInt(2,lid); compU.executeUpdate();
            }
            // บันทึกข้อที่ผิด (ลบเก่าของ exam นี้ก่อน แล้วเพิ่มใหม่)
            for(Map<String,Object> r2 : results){
                if(!(Boolean)r2.get("correct")){
                    PreparedStatement ws = conS.prepareStatement(
                        "INSERT INTO user_wrong_question(exam_id,user_id,question_id,user_answer,student_answer) VALUES(?,?,?,?,?)");
                    ws.setInt(1,examId); ws.setInt(2,uid); ws.setInt(3,(Integer)r2.get("question_id"));
                    ws.setString(4,(String)r2.get("user_answer")); ws.setString(5,(String)r2.get("user_answer"));
                    ws.executeUpdate();
                }
            }
        } catch(Exception ex){ ex.printStackTrace(); }
        finally{ if(conS!=null)try{conS.close();}catch(Exception e){} }
    }

    String typeLabel = "pre".equals(examType)?"ก่อนเรียน":"during".equals(examType)?"ระหว่างเรียน":"หลังเรียน";
    String typeCode  = "pre".equals(examType)?"PRE":"during".equals(examType)?"MID":"POST";
    String pageTitle = "แบบทดสอบ " + typeLabel;
    boolean isRetake = hasPreviousAttempt;
    boolean isWrongOnly = isRetake && "wrong_only".equals(retakeMode);
%>
<%@ include file="/common/header.jsp" %>
<style>
.exam-wrap { max-width:760px; margin:0 auto; }
.exam-header {
  background:var(--white); border:1px solid var(--border);
  border-radius:var(--r-lg); padding:1.25rem 1.5rem; margin-bottom:1.5rem;
}
.exam-q-card {
  background:var(--white); border:1px solid var(--border);
  border-radius:var(--r-lg); padding:1.25rem 1.5rem; margin-bottom:1rem;
}
.exam-q-num {
  font-family:var(--font-ui); font-size:.68rem; font-weight:800;
  color:var(--muted); background:var(--surface);
  border:1px solid var(--border); border-radius:4px; padding:1px 8px;
  margin-bottom:.6rem; display:inline-block;
}
.exam-q-text { font-size:.96rem; font-weight:600; color:var(--ink); line-height:1.6; margin-bottom:1rem; }
/* ตัวเลือก — ไม่มีป้าย A/B/C */
.choice-opt {
  display:flex; align-items:center; gap:.75rem;
  padding:.65rem .9rem; border:1.5px solid var(--border);
  border-radius:var(--r-sm); cursor:pointer; transition:all .13s;
  margin-bottom:.45rem; background:var(--white);
}
.choice-opt:hover { border-color:var(--ink); background:var(--surface); }
.choice-opt input { accent-color:var(--blue); flex-shrink:0; }
.choice-opt.selected { border-color:var(--blue); background:var(--blue-bg); }
/* Result styles */
.r-correct   { border-color:var(--green)!important; background:var(--green-bg)!important; }
.r-wrong     { border-color:#dc2626!important; background:#fef2f2!important; }
.r-answer    { border-color:var(--green)!important; background:var(--green-bg)!important; opacity:.7; }
.score-banner {
  padding:1.5rem; border-radius:var(--r-lg); text-align:center; margin-bottom:1.5rem;
}
.score-banner.pass { background:var(--green-bg); border:2px solid rgba(22,163,74,.3); }
.score-banner.fail { background:#fef2f2; border:2px solid rgba(220,38,38,.2); }
.score-num { font-size:2.5rem; font-weight:800; line-height:1; }
.score-banner.pass .score-num { color:var(--green); }
.score-banner.fail .score-num { color:#dc2626; }
.retake-notice {
  display:flex;align-items:center;gap:.5rem;
  padding:.5rem .85rem;background:var(--amber-bg);border:1px solid rgba(217,119,6,.2);
  border-radius:var(--r-sm);font-size:.78rem;font-weight:600;color:var(--amber);
  margin-bottom:1rem;
}
</style>

<div class="app-layout">
  <nav class="sidebar d-none d-md-flex flex-column">
    <div class="sidebar-label">Student</div>
    <div class="sidebar-section">
      <a class="s-link" href="dashboard.jsp"><span class="icon">←</span> แดชบอร์ด</a>
      <a class="s-link" href="lessons.jsp"><span class="icon">☰</span> บทเรียน</a>
    </div>
  </nav>

  <main class="app-main">
    <div class="exam-wrap">

      <%-- Banner ว่ากำลังทำซ้ำ --%>
      <% if(isRetake){ %>
        <div class="retake-notice">
          <% if(isWrongOnly){ %>
            🔁 ทำซ้ำเฉพาะข้อที่ผิด (<%= questions.size() %> ข้อ)
          <% } else { %>
            🔄 ทำซ้ำทั้งชุด — ครั้งใหม่
          <% } %>
        </div>
      <% } %>

      <%-- ── RESULT VIEW (after POST) ── --%>
      <% if(resultMsg!=null){ %>
        <%
          int pct2 = scoreTotal>0 ? Math.round((float)scoreGot/scoreTotal*100) : 0;
          boolean passed2 = pct2 >= passingScore;
        %>
        <div class="score-banner <%= passed2?"pass":"fail" %>">
          <div class="score-num"><%= scoreGot %>/<%= scoreTotal %></div>
          <div style="font-size:1.1rem;font-weight:700;margin-top:.4rem;"><%= passed2?"✅ ผ่าน":"❌ ไม่ผ่าน" %></div>
          <div style="font-size:.85rem;margin-top:.3rem;opacity:.8;"><%= pct2 %>% · ผ่านเกณฑ์ <%= passingScore %>%</div>
        </div>

        <% for(int ri=0; ri<results.size(); ri++){
             Map<String,Object> r=results.get(ri);
             String qtype5=(String)r.get("question_type");
             String corrA=(String)r.get("correct_answer");
             String userA=(String)r.get("user_answer");
             boolean isCorr=(Boolean)r.get("correct");
             List<Map<String,Object>> rchs=(List<Map<String,Object>>)r.get("choices");
        %>
        <div class="exam-q-card">
          <span class="exam-q-num">Q<%= ri+1 %> · <%= isCorr?"✓ ถูก":"✗ ผิด" %></span>
          <div class="exam-q-text"><%= esc((String)r.get("question_text")) %></div>
          <% if("multiple_choice".equals(qtype5)){
               Set<String> corrSet=new HashSet<>(Arrays.asList(corrA.split(",")));
               Set<String> userSet=new HashSet<>(userA.isEmpty()?new ArrayList<>():Arrays.asList(userA.split(",")));
          %>
            <% for(Map<String,Object> rch:rchs){
                 String lbl=(String)rch.get("label");
                 boolean uc=userSet.contains(lbl); boolean cc=corrSet.contains(lbl);
                 String cls=cc?"r-answer":""; if(uc&&!cc) cls="r-wrong"; if(uc&&cc) cls="r-correct";
            %>
              <div class="choice-opt <%= cls %>">
                <input type="radio" disabled <%= uc?"checked":"" %>>
                <span><%= esc((String)rch.get("text")) %></span>
                <% if(cc){ %><span style="margin-left:auto;font-size:.78rem;font-weight:700;color:var(--green);">✓ เฉลย</span><% } %>
                <% if(uc&&!cc){ %><span style="margin-left:auto;font-size:.78rem;font-weight:700;color:#dc2626;">✗ คำตอบของคุณ</span><% } %>
              </div>
            <% } %>
          <% } else {
               boolean isRev=corrA.startsWith("__REVIEW__");
               String saCorr=isRev?corrA.substring(10):corrA;
          %>
            <div style="font-size:.86rem;margin-bottom:.4rem;">
              <strong>คำตอบของคุณ:</strong> <span style="<%= isCorr?"color:var(--green)":"color:#dc2626" %>"><%= esc(userA.isEmpty()?"-":userA) %></span>
            </div>
            <% if(isRev){ %>
              <div class="review-badge" style="display:inline-flex;align-items:center;gap:5px;padding:3px 9px;background:var(--amber-bg);border-radius:5px;font-size:.75rem;font-weight:700;color:var(--amber);">⏳ รอครูตรวจ</div>
            <% } else if(!saCorr.isEmpty()){ %>
              <div style="font-size:.86rem;"><strong>เฉลย:</strong> <span style="color:var(--green);"><%= esc(saCorr) %></span></div>
            <% } %>
          <% } %>
        </div>
        <% } %>

        <div style="display:flex;gap:.75rem;flex-wrap:wrap;margin-top:1rem;">
          <a href="lesson_view.jsp?id=<%= lid %>" class="btn btn-outline">← กลับบทเรียน</a>
          <a href="results.jsp" class="btn btn-outline">ประวัติคะแนน</a>
          <% if(globalAllowRetake==1){ %>
            <a href="exam.jsp?lesson_id=<%= lid %>&type=<%= examType %>" class="btn btn-primary">
              🔁 ทำซ้ำ<%= "wrong_only".equals(retakeMode)?" (เฉพาะข้อผิด)":"ใหม่" %>
            </a>
          <% } %>
        </div>

      <%-- ── EXAM FORM (GET) ── --%>
      <% } else { %>

        <div class="exam-header">
          <div style="display:flex;align-items:center;gap:.75rem;flex-wrap:wrap;">
            <span style="font-family:var(--font-ui);font-size:.75rem;font-weight:700;background:var(--ink);color:var(--white);border-radius:4px;padding:2px 9px;"><%= typeCode %></span>
            <div>
              <h3 style="margin:0;font-size:1rem;"><%= esc(lessonTitle) %></h3>
              <div style="font-size:.78rem;color:var(--muted);margin-top:2px;">แบบทดสอบ<%= typeLabel %> · <%= questions.size() %> ข้อ</div>
            </div>
          </div>
        </div>

        <form method="POST" id="examForm">
          <% for(int qi=0; qi<questions.size(); qi++){
               Map<String,Object> q=questions.get(qi);
               int qid5=(Integer)q.get("question_id");
               String qtype5=(String)q.get("question_type");
               List<Map<String,Object>> qchs=(List<Map<String,Object>>)q.get("choices");
          %>
          <div class="exam-q-card">
            <span class="exam-q-num">Q<%= qi+1 %> / <%= questions.size() %></span>
            <div class="exam-q-text"><%= esc((String)q.get("question_text")) %></div>

            <% if("multiple_choice".equals(qtype5)){ %>
              <% for(Map<String,Object> ch5:qchs){ %>
                <label class="choice-opt"
                       onclick="this.classList.toggle('selected',this.querySelector('input').checked||!this.querySelector('input').checked)">
                  <input type="radio" name="q_<%= qid5 %>" value="<%= esc((String)ch5.get("label")) %>"
                         onchange="markSelected(this)">
                  <span><%= esc((String)ch5.get("text")) %></span>
                </label>
              <% } %>
            <% } else { %>
              <textarea name="q_<%= qid5 %>" class="form-control" rows="3"
                        placeholder="พิมพ์คำตอบของคุณที่นี่..."></textarea>
            <% } %>
          </div>
          <% } %>

          <div style="display:flex;gap:.75rem;margin-top:.5rem;flex-wrap:wrap;">
            <button type="submit" class="btn btn-primary" onclick="return confirm('ยืนยันส่งข้อสอบ?')">
              ส่งคำตอบ
            </button>
            <a href="lesson_view.jsp?id=<%= lid %>" class="btn btn-outline">ยกเลิก</a>
          </div>
        </form>

      <% } %>

    </div>
  </main>
</div>

<script>
function markSelected(input){
  const name=input.name;
  document.querySelectorAll(`input[name="${name}"]`).forEach(r=>{
    r.closest('.choice-opt').classList.remove('selected');
  });
  if(input.checked) input.closest('.choice-opt').classList.add('selected');
}
</script>
<%@ include file="/common/footer.jsp" %>
