<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role = getRole(session);
    if (!"teacher".equals(role) && !"admin".equals(role)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    boolean isAdmin = "admin".equals(role);
    int uid = (Integer) session.getAttribute("userId");

    int lid = 0;
    try { lid = Integer.parseInt(request.getParameter("id")); } catch(Exception e){}
    if (lid==0) { response.sendRedirect("dashboard.jsp"); return; }

    Connection con0 = null; Map<String,Object> lesson = null;
    try {
        con0 = getConn();
        PreparedStatement lps = con0.prepareStatement(
            isAdmin ? "SELECT * FROM lesson WHERE lesson_id=?"
                    : "SELECT * FROM lesson WHERE lesson_id=? AND teacher_id=?");
        lps.setInt(1,lid); if(!isAdmin) lps.setInt(2,uid);
        ResultSet lrs = lps.executeQuery();
        if(lrs.next()){ lesson=new HashMap<>(); lesson.put("title",lrs.getString("title")); }
    } catch(Exception e){} finally { if(con0!=null)try{con0.close();}catch(Exception e2){} }
    if (lesson==null){ response.sendRedirect("dashboard.jsp"); return; }

    String msg = "";

    if ("POST".equals(request.getMethod())) {
        String fa = request.getParameter("formAction");
        Connection cA = null;
        try {
            cA = getConn();
            if ("add_q".equals(fa)) {
                String qtype = request.getParameter("question_type");
                String exam  = request.getParameter("exam_type");
                String qtext = request.getParameter("question_text");
                PreparedStatement morP = cA.prepareStatement(
                    "SELECT COALESCE(MAX(sort_order),0)+1 FROM question WHERE lesson_id=?");
                morP.setInt(1,lid); ResultSet mor=morP.executeQuery();
                int maxOrd = mor.next() ? mor.getInt(1) : 1;
                PreparedStatement qi = cA.prepareStatement(
                    "INSERT INTO question(lesson_id,exam_type,question_type,question_text,correct_answer,sort_order) VALUES(?,?,?,?,?,?)",
                    Statement.RETURN_GENERATED_KEYS);
                qi.setInt(1,lid); qi.setString(2,exam); qi.setString(3,qtype);
                qi.setString(4,qtext); qi.setString(5,""); qi.setInt(6,maxOrd);
                qi.executeUpdate();
                int qid = 0;
                ResultSet gk = qi.getGeneratedKeys(); if(gk.next()) qid = gk.getInt(1);
                String correctAns = "";
                if ("multiple_choice".equals(qtype)) {
                    String[] choices    = request.getParameterValues("choice");
                    String[] correctIdx = request.getParameterValues("correct_idx");
                    Set<Integer> corrSet = new HashSet<>();
                    if(correctIdx!=null) for(String ci:correctIdx) try{corrSet.add(Integer.parseInt(ci));}catch(Exception e2){}
                    List<String> corrLetters = new ArrayList<>();
                    if(choices!=null) {
                        int realIdx = 0;
                        for(int i=0;i<choices.length;i++){
                            if(choices[i]==null||choices[i].trim().isEmpty()) continue;
                            // generate label: A-Z then AA, AB...
                            String lbl = realIdx < 26
                                ? String.valueOf((char)(65+realIdx))
                                : "A" + String.valueOf((char)(65+(realIdx-26)));
                            PreparedStatement ci2 = cA.prepareStatement(
                                "INSERT INTO question_choice(question_id,choice_label,choice_text) VALUES(?,?,?)");
                            ci2.setInt(1,qid); ci2.setString(2,lbl); ci2.setString(3,choices[i].trim()); ci2.executeUpdate();
                            if(corrSet.contains(i)) corrLetters.add(lbl);
                            realIdx++;
                        }
                    }
                    correctAns = String.join(",", corrLetters);
                } else {
                    String sa  = request.getParameter("short_answer_correct");
                    String rev = request.getParameter("needs_review");
                    correctAns = "1".equals(rev) ? "__REVIEW__"+(sa!=null?sa.trim():"") : (sa!=null?sa.trim():"");
                }
                PreparedStatement upCA = cA.prepareStatement("UPDATE question SET correct_answer=? WHERE question_id=?");
                upCA.setString(1,correctAns); upCA.setInt(2,qid); upCA.executeUpdate();
                msg = "success:เพิ่มคำถามสำเร็จ";
            } else if ("edit_q".equals(fa)) {
                int qid   = Integer.parseInt(request.getParameter("question_id"));
                String qtype = request.getParameter("question_type");
                String exam  = request.getParameter("exam_type");
                String qtext = request.getParameter("question_text");
                String correctAns = "";
                if ("multiple_choice".equals(qtype)) {
                    PreparedStatement delCh = cA.prepareStatement("DELETE FROM question_choice WHERE question_id=?");
                    delCh.setInt(1,qid); delCh.executeUpdate();
                    String[] choices    = request.getParameterValues("choice");
                    String[] correctIdx = request.getParameterValues("correct_idx");
                    Set<Integer> corrSet = new HashSet<>();
                    if(correctIdx!=null) for(String ci:correctIdx) try{corrSet.add(Integer.parseInt(ci));}catch(Exception e2){}
                    List<String> corrLetters = new ArrayList<>();
                    if(choices!=null){
                        int realIdx = 0;
                        for(int i=0;i<choices.length;i++){
                            if(choices[i]==null||choices[i].trim().isEmpty()) continue;
                            String lbl = realIdx < 26
                                ? String.valueOf((char)(65+realIdx))
                                : "A" + String.valueOf((char)(65+(realIdx-26)));
                            PreparedStatement ci2 = cA.prepareStatement(
                                "INSERT INTO question_choice(question_id,choice_label,choice_text) VALUES(?,?,?)");
                            ci2.setInt(1,qid); ci2.setString(2,lbl); ci2.setString(3,choices[i].trim()); ci2.executeUpdate();
                            if(corrSet.contains(i)) corrLetters.add(lbl);
                            realIdx++;
                        }
                    }
                    correctAns = String.join(",", corrLetters);
                } else {
                    String sa  = request.getParameter("short_answer_correct");
                    String rev = request.getParameter("needs_review");
                    correctAns = "1".equals(rev) ? "__REVIEW__"+(sa!=null?sa.trim():"") : (sa!=null?sa.trim():"");
                }
                PreparedStatement eu = cA.prepareStatement(
                    "UPDATE question SET question_text=?,exam_type=?,question_type=?,correct_answer=? WHERE question_id=? AND lesson_id=?");
                eu.setString(1,qtext); eu.setString(2,exam); eu.setString(3,qtype);
                eu.setString(4,correctAns); eu.setInt(5,qid); eu.setInt(6,lid); eu.executeUpdate();
                msg = "success:แก้ไขคำถามสำเร็จ";
            } else if ("delete_q".equals(fa)) {
                int qid = Integer.parseInt(request.getParameter("question_id"));
                PreparedStatement dch=cA.prepareStatement("DELETE FROM question_choice WHERE question_id=?");
                dch.setInt(1,qid); dch.executeUpdate();
                PreparedStatement dq=cA.prepareStatement("DELETE FROM question WHERE question_id=? AND lesson_id=?");
                dq.setInt(1,qid); dq.setInt(2,lid); dq.executeUpdate();
                msg = "success:ลบคำถามสำเร็จ";
            }
        } catch(Exception ex){ msg = "error:"+ex.getMessage(); }
        finally{ if(cA!=null)try{cA.close();}catch(Exception e2){} }
    }

    Connection conB = null;
    Map<String,List<Map<String,Object>>> qGroups = new LinkedHashMap<>();
    qGroups.put("pre",new ArrayList<>()); qGroups.put("during",new ArrayList<>()); qGroups.put("post",new ArrayList<>());
    try {
        conB = getConn();
        PreparedStatement qps = conB.prepareStatement(
            "SELECT * FROM question WHERE lesson_id=? ORDER BY exam_type, sort_order, question_id");
        qps.setInt(1,lid); ResultSet qrs = qps.executeQuery();
        while(qrs.next()){
            Map<String,Object> row = new LinkedHashMap<>();
            int qid2 = qrs.getInt("question_id");
            row.put("question_id",   qid2);
            row.put("question_type", qrs.getString("question_type"));
            row.put("exam_type",     qrs.getString("exam_type"));
            row.put("question_text", qrs.getString("question_text"));
            row.put("correct_answer",qrs.getString("correct_answer"));
            List<Map<String,Object>> chs = new ArrayList<>();
            PreparedStatement cps2 = conB.prepareStatement(
                "SELECT * FROM question_choice WHERE question_id=? ORDER BY choice_label");
            cps2.setInt(1,qid2); ResultSet crs2 = cps2.executeQuery();
            while(crs2.next()){
                Map<String,Object> ch=new HashMap<>();
                ch.put("label",crs2.getString("choice_label")); ch.put("text",crs2.getString("choice_text")); chs.add(ch);
            }
            row.put("choices",chs);
            String et=qrs.getString("exam_type");
            if(qGroups.containsKey(et)) qGroups.get(et).add(row);
        }
    } catch(Exception ex){} finally{ if(conB!=null)try{conB.close();}catch(Exception e2){} }

    boolean msgOk  = msg.startsWith("success:");
    boolean msgErr = msg.startsWith("error:");
    String msgText = msgOk ? msg.substring(8) : msgErr ? msg.substring(6) : msg;
    int totalQ = qGroups.get("pre").size() + qGroups.get("during").size() + qGroups.get("post").size();
    String pageTitle = "Question Builder";
%>
<%@ include file="/common/header.jsp" %>
<style>
.qb-layout {
  display: grid;
  grid-template-columns: 340px 1fr;
  gap: 1.25rem;
  align-items: start;
}
@media(max-width:960px){ .qb-layout{ grid-template-columns:1fr; } }

.add-panel {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  position: sticky;
  top: calc(var(--nav-h) + 1rem);
}
.add-panel-head {
  padding: .85rem 1.1rem;
  border-bottom: 1px solid var(--border);
  font-family: var(--font-ui);
  font-size: .88rem; font-weight: 700; color: var(--ink);
}
.add-panel-body { padding: 1.1rem; }

.exam-tabs {
  display: flex; gap: 2px; margin-bottom: 1.25rem;
  background: var(--panel-2); border-radius: var(--r-sm);
  padding: 3px; border: 1px solid var(--border);
}
.exam-tab {
  flex: 1; padding: 6px 4px; border-radius: 5px; border: none;
  background: transparent; font-family: var(--font-th);
  font-size: .75rem; font-weight: 700; color: var(--muted);
  cursor: pointer; transition: all .13s; white-space: nowrap;
  display: flex; align-items: center; justify-content: center; gap: 4px;
}
.exam-tab.active { background: var(--ink); color: var(--panel); }
.tab-count {
  display: inline-flex; align-items: center; justify-content: center;
  min-width: 18px; height: 18px; border-radius: 99px;
  font-size: .65rem; font-weight: 700; padding: 0 4px;
}
.exam-tab.active .tab-count { background: rgba(255,255,255,.2); color: var(--panel); }
.exam-tab:not(.active) .tab-count { background: var(--border); color: var(--muted); }

.f-lbl { display: block; font-size: .73rem; font-weight: 700; color: var(--sub); margin-bottom: .28rem; }
.f-hint { font-size: .7rem; color: var(--muted); margin-top: .25rem; }

/* ── Choice rows: ไม่มีป้าย A/B/C — แสดงแค่หมายเลข ── */
.choice-zone { display: flex; flex-direction: column; gap: 5px; }
.choice-row {
  display: grid; grid-template-columns: 28px 1fr 22px;
  align-items: center; gap: 5px;
  background: var(--panel-2); border: 1px solid var(--border);
  border-radius: var(--r-sm); padding: 5px 7px; transition: border .13s;
}
.choice-row:hover { border-color: var(--ink); }
.choice-row.is-correct { border-color: var(--green); background: var(--green-bg); }
/* หมายเลข 1,2,3... แทน A,B,C */
.choice-num {
  width: 24px; height: 24px; border-radius: 50%;
  background: var(--border); display: flex; align-items: center; justify-content: center;
  font-family: var(--font-ui); font-size: .68rem; font-weight: 800;
  color: var(--sub); flex-shrink: 0;
}
.choice-row.is-correct .choice-num { background: var(--green); color: var(--panel); }
.choice-input {
  border: none; background: transparent; font-family: var(--font-th);
  font-size: .86rem; color: var(--ink); outline: none; width: 100%;
}
.choice-input::placeholder { color: var(--border); }
.choice-check { width: 15px; height: 15px; accent-color: var(--green); cursor: pointer; flex-shrink: 0; }
.choice-rm { background: none; border: none; cursor: pointer; color: var(--muted); font-size: .85rem; font-weight: 700; transition: color .13s; padding: 2px 4px; flex-shrink: 0; }
.choice-rm:hover { color: var(--red); }
.add-choice-btn {
  width: 100%; background: transparent; border: 1px dashed var(--border);
  border-radius: var(--r-sm); color: var(--muted); font-family: var(--font-th);
  font-size: .78rem; font-weight: 600; padding: 6px; cursor: pointer;
  transition: all .13s; display: flex; align-items: center; justify-content: center; gap: 5px;
  margin-top: 4px;
}
.add-choice-btn:hover { border-color: var(--ink); color: var(--ink); background: var(--panel-2); }

/* Question cards */
.q-card {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  transition: box-shadow .15s;
  margin-bottom: .65rem;
}
.q-card:hover { box-shadow: var(--shadow-sm); }
.q-card-hd {
  display: flex; align-items: center; gap: .7rem;
  padding: .7rem 1rem; border-bottom: 1px solid var(--border-l);
  background: var(--panel-2);
}
.q-num-tag {
  font-family: var(--font-ui); font-size: .65rem; font-weight: 700;
  color: var(--muted); background: var(--border);
  border-radius: 4px; padding: 2px 7px; white-space: nowrap;
}
.q-type-tag {
  font-size: .68rem; font-weight: 700; border-radius: 4px; padding: 2px 7px;
}
.q-type-tag.mc { background: var(--blue-bg); color: var(--blue); }
.q-type-tag.sa { background: var(--amber-bg); color: var(--amber); }
.q-actions { margin-left: auto; display: flex; gap: 4px; }
.q-act-btn {
  padding: 4px 10px; border-radius: var(--r-sm); font-size: .75rem; font-weight: 600;
  cursor: pointer; transition: all .13s; border: 1px solid var(--border);
  background: var(--panel); color: var(--sub);
}
.q-act-btn:hover { background: var(--black); color: var(--white); border-color: var(--black); }
.q-act-btn.del:hover { background: var(--red); border-color: var(--red); }
.q-card-body { padding: .85rem 1rem; }
.q-text { font-size: .9rem; font-weight: 500; color: var(--ink); line-height: 1.55; margin-bottom: .75rem; }

.pill-list { display: flex; flex-direction: column; gap: 4px; }
.pill {
  display: flex; align-items: center; gap: .6rem;
  padding: 5px 9px; border-radius: var(--r-sm);
  font-size: .82rem; background: var(--panel-2); border: 1px solid var(--border-l);
  color: var(--sub);
}
.pill.correct { background: var(--green-bg); border-color: rgba(22,163,74,.2); color: var(--green); font-weight: 600; }
.pill-num {
  font-family: var(--font-ui); font-size: .67rem; font-weight: 800;
  width: 20px; height: 20px; border-radius: 50%; display: flex; align-items: center; justify-content: center;
  background: var(--border); color: var(--muted); flex-shrink: 0;
}
.pill.correct .pill-num { background: var(--green); color: var(--panel); }
.answer-key {
  display: inline-flex; align-items: center; gap: 5px; margin-top: .5rem;
  background: var(--green-bg); border: 1px solid rgba(22,163,74,.2);
  border-radius: 5px; padding: 2px 9px; font-size: .73rem; font-weight: 700; color: var(--green);
}
.review-badge {
  display: inline-flex; align-items: center; gap: 5px; margin-top: .5rem;
  background: var(--amber-bg); border: 1px solid rgba(217,119,6,.2);
  border-radius: 5px; padding: 2px 9px; font-size: .73rem; font-weight: 700; color: var(--amber);
}
.tab-panel { display: none; }
.tab-panel.active { display: block; }

/* Modal choices */
.mchoice-zone { display: flex; flex-direction: column; gap: 5px; }
.mchoice-row {
  display: grid; grid-template-columns: 28px 1fr 22px;
  align-items: center; gap: 5px;
  background: var(--panel-2); border: 1.5px solid var(--border);
  border-radius: var(--r-sm); padding: 6px 8px; transition: border .13s;
}
.mchoice-row:hover { border-color: var(--ink); }
.mchoice-row.is-correct { border-color: var(--green); background: var(--green-bg); }
.mchoice-num {
  width: 24px; height: 24px; border-radius: 50%;
  background: var(--border); display: flex; align-items: center; justify-content: center;
  font-family: var(--font-ui); font-size: .68rem; font-weight: 800; color: var(--sub); flex-shrink: 0;
}
.mchoice-row.is-correct .mchoice-num { background: var(--green); color: var(--panel); }
.mchoice-input {
  border: none; background: transparent; font-family: var(--font-th);
  font-size: .88rem; color: var(--ink); outline: none; width: 100%;
}
.mchoice-check { width: 15px; height: 15px; accent-color: var(--green); cursor: pointer; }
.mchoice-rm { background: none; border: none; cursor: pointer; color: var(--muted); font-size: .85rem; font-weight: 700; transition: color .13s; padding: 2px 4px; flex-shrink: 0; }
.mchoice-rm:hover { color: var(--red); }
.add-mchoice-btn {
  width: 100%; background: transparent; border: 1px dashed var(--border);
  border-radius: var(--r-sm); color: var(--muted); font-family: var(--font-th);
  font-size: .78rem; font-weight: 600; padding: 6px; cursor: pointer;
  transition: all .13s; display: flex; align-items: center; justify-content: center; gap: 5px; margin-top: 4px;
}
.add-mchoice-btn:hover { border-color: var(--ink); color: var(--ink); }
</style>

<div class="app-layout">

  <%-- SIDEBAR --%>
<main class="app-main">

    <%-- BREADCRUMB --%>
    <div style="display:flex;align-items:center;gap:.5rem;font-size:.78rem;color:var(--muted);margin-bottom:1rem;">
      <a href="dashboard.jsp" style="color:var(--muted);"><i data-lucide="layout-dashboard"></i>แดชบอร์ด</a>
      <span>/</span>
      <span style="color:var(--ink);font-weight:600;"><%= esc(lesson.get("title")) %></span>
      <span>/</span>
      <span>คำถาม</span>
    </div>

    <div class="page-hd" style="margin-bottom:1rem;">
      <div class="page-hd-eyebrow">ข้อสอบ — Pre / During / Post</div>
      <h2><%= esc(lesson.get("title")) %></h2>
      <p>รวม <%= totalQ %> คำถาม &nbsp;·&nbsp; ตัวเลือกไม่จำกัด &nbsp;·&nbsp; ค่าเริ่มต้น 4 ตัวเลือก</p>
    </div>

    <%-- TAB NAV --%>
    <div class="panel" style="margin-bottom:1.25rem;">
      <div style="display:flex;gap:2px;padding:.85rem 1.1rem;border-bottom:1px solid var(--border);">
        <a style="padding:.42rem .9rem;border-radius:var(--r-sm);font-size:.82rem;font-weight:600;color:var(--muted);text-decoration:none;margin-right:.5rem;" href="dashboard.jsp">← กลับ</a>
        <a style="padding:.42rem .9rem;border-radius:var(--r-sm);font-size:.82rem;font-weight:600;color:var(--muted);text-decoration:none;" href="content.jsp?id=<%= lid %>">สื่อ</a>
        <a style="padding:.42rem .9rem;border-radius:var(--r-sm);font-size:.82rem;font-weight:600;background:var(--black);color:white;text-decoration:none;" href="questions.jsp?id=<%= lid %>">คำถาม (<%= totalQ %>)</a>
        <a style="padding:.42rem .9rem;border-radius:var(--r-sm);font-size:.82rem;font-weight:600;color:var(--muted);text-decoration:none;" href="prereq.jsp?id=<%= lid %>">บทบังคับ</a>
        <a style="padding:.42rem .9rem;border-radius:var(--r-sm);font-size:.82rem;font-weight:600;color:var(--muted);text-decoration:none;margin-left:auto;" href="lesson_form.jsp?id=<%= lid %>">ตั้งค่าข้อสอบ</a>
      </div>
    </div>

    <%-- MSG --%>
    <% if (!msgText.isEmpty()) { %>
      <div class="alert alert-<%= msgOk?"success":"danger" %>" style="margin-bottom:1rem;"><%= esc(msgText) %></div>
    <% } %>

    <div class="qb-layout">

      <%-- ADD FORM PANEL --%>
      <div class="add-panel">
        <div class="add-panel-head">เพิ่มคำถามใหม่</div>
        <div class="add-panel-body">
          <form method="POST" id="addQForm">
            <input type="hidden" name="formAction" value="add_q">

            <div class="mb-3">
              <label class="f-lbl">ประเภทข้อสอบ</label>
              <select name="exam_type" class="form-select">
                <option value="pre">Pre-test — ก่อนเรียน</option>
                <option value="during">During — ระหว่างเรียน</option>
                <option value="post">Post-test — หลังเรียน</option>
              </select>
            </div>

            <div class="mb-3">
              <label class="f-lbl">รูปแบบคำถาม</label>
              <select name="question_type" id="add_qtype" class="form-select" onchange="toggleQType('add')">
                <option value="multiple_choice">ปรนัย (Multiple Choice)</option>
                <option value="short_answer">อัตนัย (Short Answer)</option>
              </select>
            </div>

            <div class="mb-3">
              <label class="f-lbl">ข้อคำถาม <span style="color:var(--red);">*</span></label>
              <textarea name="question_text" class="form-control" rows="3" required placeholder="พิมพ์คำถามที่นี่..."></textarea>
            </div>

            <div class="rule"></div>

            <%-- MC choices — ไม่มีป้าย A/B/C แสดงหมายเลข 1,2,3 --%>
            <div id="add_mc">
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:.5rem;">
                <label class="f-lbl" style="margin-bottom:0;">ตัวเลือก</label>
                <span class="f-hint" style="margin:0;">☑ = คำตอบถูก</span>
              </div>
              <div class="choice-zone" id="add_choices"></div>
              <button type="button" class="add-choice-btn" id="add_add_btn"
                      onclick="addChoice('add_choices','add_add_btn')">+ เพิ่มตัวเลือก</button>
              <div class="f-hint" style="margin-top:.35rem;">ค่าเริ่มต้น 4 ตัวเลือก · เพิ่ม/ลบได้ไม่จำกัด · ขั้นต่ำ 2</div>
            </div>

            <%-- SA fields --%>
            <div id="add_sa" style="display:none;">
              <label class="f-lbl">เฉลยอ้างอิง</label>
              <input type="text" name="short_answer_correct" class="form-control mb-2" placeholder="กรอกเฉลย หรือเว้นว่างก็ได้">
              <label style="display:flex;align-items:center;gap:.5rem;cursor:pointer;font-size:.83rem;color:var(--sub);">
                <input type="checkbox" name="needs_review" value="1" checked style="width:15px;height:15px;accent-color:var(--amber);">
                <span>ให้ครูตรวจเอง</span>
              </label>
            </div>

            <button type="submit" class="btn btn-primary w-100" style="margin-top:1rem;">บันทึกคำถาม</button>
          </form>
        </div>
      </div>

      <%-- QUESTION LIST --%>
      <div>
        <%-- Exam type tabs --%>
        <div class="exam-tabs" style="margin-bottom:1rem;">
          <button class="exam-tab active" onclick="switchTab('pre',this)">
            Pre-test <span class="tab-count"><%= qGroups.get("pre").size() %></span>
          </button>
          <button class="exam-tab" onclick="switchTab('during',this)">
            During <span class="tab-count"><%= qGroups.get("during").size() %></span>
          </button>
          <button class="exam-tab" onclick="switchTab('post',this)">
            Post-test <span class="tab-count"><%= qGroups.get("post").size() %></span>
          </button>
        </div>

        <%
          String[] etypes  = {"pre","during","post"};
          String[] elabels = {"Pre-test","During","Post-test"};
          for (int ti=0; ti<3; ti++) {
            String et   = etypes[ti];
            List<Map<String,Object>> qs = qGroups.get(et);
        %>
        <div class="tab-panel <%= ti==0?"active":"" %>" id="tp_<%= et %>">
          <% if (qs.isEmpty()) { %>
            <div class="panel">
              <div class="empty-state">
                <p>ยังไม่มีคำถาม <%= elabels[ti] %></p>
                <div style="font-size:.8rem;color:var(--muted);margin-top:.25rem;">เพิ่มจากฟอร์มทางซ้าย</div>
              </div>
            </div>
          <% } else { %>
          <% for (int qi2=0; qi2<qs.size(); qi2++) {
               Map<String,Object> q = qs.get(qi2);
               int qid2     = (Integer)q.get("question_id");
               String qtype2 = (String)q.get("question_type");
               String corrAns = (String)q.get("correct_answer");
               if (corrAns==null) corrAns="";
               List<Map<String,Object>> chs = (List<Map<String,Object>>)q.get("choices");
               StringBuilder cjson = new StringBuilder("[");
               for (int ci3=0; ci3<chs.size(); ci3++) {
                   Map<String,Object> ch = chs.get(ci3);
                   String ct2 = (String)ch.get("text"); if (ct2==null) ct2="";
                   ct2 = ct2.replace("\\","\\\\").replace("\"","\\\"").replace("\r","").replace("\n","\\n");
                   cjson.append("{\"l\":\"").append(ch.get("label")).append("\",\"t\":\"").append(ct2).append("\"}");
                   if (ci3<chs.size()-1) cjson.append(",");
               }
               cjson.append("]");
               String qtextJs = (String)q.get("question_text"); if (qtextJs==null) qtextJs="";
               qtextJs = qtextJs.replace("\\","\\\\").replace("`","\\`").replace("${","\\${").replace("\"","\\\"");
               String corrJs = corrAns.replace("\\","\\\\").replace("`","\\`").replace("\"","\\\"");
               boolean isRev = corrAns.startsWith("__REVIEW__");
               String saVal  = isRev ? corrAns.substring(10) : corrAns;
          %>
            <div class="q-card">
              <div class="q-card-hd">
                <span class="q-num-tag">Q<%= qi2+1 %></span>
                <span class="q-type-tag <%= "multiple_choice".equals(qtype2)?"mc":"sa" %>">
                  <%= "multiple_choice".equals(qtype2)?"Multiple Choice":"Short Answer" %>
                </span>
                <div class="q-actions">
                  <button class="q-act-btn" title="แก้ไข"
                    onclick='openEditQ(<%= qid2 %>,"<%= qtype2 %>","<%= et %>",`<%= qtextJs %>`,`<%= corrJs %>`,<%= cjson %>)'>
                    แก้ไข
                  </button>
                  <form method="POST" style="display:inline;" onsubmit="return confirm('ลบคำถาม Q<%= qi2+1 %>?')">
                    <input type="hidden" name="formAction" value="delete_q">
                    <input type="hidden" name="question_id" value="<%= qid2 %>">
                    <button type="submit" class="q-act-btn del">ลบ</button>
                  </form>
                </div>
              </div>
              <div class="q-card-body">
                <div class="q-text"><%= esc((String)q.get("question_text")) %></div>
                <% if ("multiple_choice".equals(qtype2)) {
                     Set<String> cs2 = new HashSet<>(Arrays.asList(corrAns.split(",")));
                %>
                  <div class="pill-list">
                    <% int pnum=1; for (Map<String,Object> ch : chs) {
                         boolean isc = cs2.contains((String)ch.get("label")); %>
                      <div class="pill <%= isc?"correct":"" %>">
                        <span class="pill-num"><%= pnum++ %></span>
                        <span><%= esc((String)ch.get("text")) %></span>
                        <% if (isc) { %><span style="margin-left:auto;font-size:.78rem;font-weight:700;">✓</span><% } %>
                      </div>
                    <% } %>
                  </div>
                <% } else { %>
                  <% if (isRev) { %><span class="review-badge">ครูตรวจเอง</span><% } %>
                  <% if (!saVal.isEmpty()) { %><div class="answer-key">เฉลย: <%= esc(saVal) %></div><% } %>
                <% } %>
              </div>
            </div>
          <% } %>
          <% } %>
        </div>
        <% } %>
      </div>

    </div><%-- end qb-layout --%>
  </main>
</div>

<%-- EDIT MODAL --%>
<div class="modal fade" id="editQModal" tabindex="-1">
  <div class="modal-dialog modal-lg modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">แก้ไขคำถาม</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <div class="modal-body">
        <form method="POST" id="editQForm">
          <input type="hidden" name="formAction" value="edit_q">
          <input type="hidden" name="question_id" id="eq_id">
          <div class="row g-2 mb-3">
            <div class="col-md-6">
              <label class="f-lbl">ประเภทข้อสอบ</label>
              <select name="exam_type" id="eq_exam" class="form-select">
                <option value="pre">Pre-test — ก่อนเรียน</option>
                <option value="during">During — ระหว่างเรียน</option>
                <option value="post">Post-test — หลังเรียน</option>
              </select>
            </div>
            <div class="col-md-6">
              <label class="f-lbl">รูปแบบ</label>
              <select name="question_type" id="eq_qtype" class="form-select" onchange="toggleQType('edit')">
                <option value="multiple_choice">ปรนัย (Multiple Choice)</option>
                <option value="short_answer">อัตนัย (Short Answer)</option>
              </select>
            </div>
          </div>
          <div class="mb-3">
            <label class="f-lbl">ข้อคำถาม <span style="color:var(--red);">*</span></label>
            <textarea name="question_text" id="eq_text" class="form-control" rows="3" required></textarea>
          </div>
          <div class="rule"></div>
          <div id="edit_mc">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:.5rem;">
              <label class="f-lbl" style="margin-bottom:0;">ตัวเลือก</label>
              <span class="f-hint" style="margin:0;">☑ = คำตอบถูก</span>
            </div>
            <div class="mchoice-zone" id="edit_choices"></div>
            <button type="button" class="add-mchoice-btn" id="edit_add_btn"
                    onclick="addMChoice('edit_choices','edit_add_btn')">+ เพิ่มตัวเลือก</button>
            <div class="f-hint" style="margin-top:.35rem;">เพิ่ม/ลบได้ไม่จำกัด · ขั้นต่ำ 2</div>
          </div>
          <div id="edit_sa" style="display:none;">
            <label class="f-lbl">เฉลยอ้างอิง</label>
            <input type="text" name="short_answer_correct" id="eq_sa" class="form-control mb-2">
            <label style="display:flex;align-items:center;gap:.5rem;cursor:pointer;font-size:.83rem;color:var(--sub);">
              <input type="checkbox" name="needs_review" value="1" id="eq_review"
                     style="width:15px;height:15px;accent-color:var(--amber);">
              <span>ให้ครูตรวจเอง</span>
            </label>
          </div>
          <button type="submit" class="btn btn-primary w-100" style="margin-top:1rem;">บันทึกการแก้ไข</button>
        </form>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
/* ─── ไม่มี limit ตัวเลือก · ค่าเริ่มต้น 4 · ลบได้ ─── */

window.addEventListener('DOMContentLoaded',()=>{
  for(let i=0;i<4;i++) addChoice('add_choices','add_add_btn');
});

/* ── สร้าง label ภายใน (A-Z, AA-AZ...) ── */
function makeLabel(idx){
  if(idx<26) return String.fromCharCode(65+idx);
  return String.fromCharCode(65+Math.floor((idx-26)/26)) + String.fromCharCode(65+((idx-26)%26));
}

/* ── Add choice (add form) — แสดงหมายเลข ไม่มีปุ่มลบ ── */
function addChoice(zoneId, addBtnId) {
  const zone=document.getElementById(zoneId);
  const idx=zone.querySelectorAll('.choice-row').length;
  const num=idx+1;
  const d=document.createElement('div');
  d.className='choice-row'; d.dataset.idx=idx;
  d.innerHTML=
    `<span class="choice-num">${num}</span>`+
    `<input type="text" class="choice-input" placeholder="ตัวเลือกที่ ${num}">`+
    `<input type="checkbox" class="choice-check" title="ถูก" onchange="this.closest('.choice-row').classList.toggle('is-correct',this.checked)">`;
  zone.appendChild(d);
}

/* ── Add choice (modal) ── */
function addMChoice(zoneId, addBtnId) {
  const zone=document.getElementById(zoneId);
  const idx=zone.querySelectorAll('.mchoice-row').length;
  const num=idx+1;
  const d=document.createElement('div');
  d.className='mchoice-row'; d.dataset.idx=idx;
  d.innerHTML=
    `<span class="mchoice-num">${num}</span>`+
    `<input type="text" class="mchoice-input" placeholder="ตัวเลือกที่ ${num}">`+
    `<input type="checkbox" class="mchoice-check" onchange="this.closest('.mchoice-row').classList.toggle('is-correct',this.checked)">`;
  zone.appendChild(d);
}

function reindexRows(zone, itemSel, numSel, inputSel) {
  zone.querySelectorAll(itemSel).forEach((item,i)=>{
    item.dataset.idx=i;
    const n=i+1;
    item.querySelector(numSel).textContent=n;
    item.querySelector(inputSel).placeholder='ตัวเลือกที่ '+n;
  });
}

function toggleQType(pfx){
  const sel=document.getElementById(pfx==='add'?'add_qtype':'eq_qtype');
  const mc=document.getElementById(pfx+'_mc');
  const sa=document.getElementById(pfx+'_sa');
  const isMC=sel.value==='multiple_choice';
  if(mc) mc.style.display=isMC?'block':'none';
  if(sa) sa.style.display=isMC?'none':'block';
}

function injectChoices(form, zoneId, itemClass, inputClass){
  form.querySelectorAll('input[name="choice"],input[name="correct_idx"]').forEach(e=>e.remove());
  const zone=document.getElementById(zoneId); if(!zone) return;
  zone.querySelectorAll('.'+itemClass).forEach((item,i)=>{
    const txt=item.querySelector('.'+inputClass).value;
    const chk=item.querySelector('input[type=checkbox]').checked;
    const h1=document.createElement('input'); h1.type='hidden'; h1.name='choice'; h1.value=txt; form.appendChild(h1);
    if(chk){const h2=document.createElement('input'); h2.type='hidden'; h2.name='correct_idx'; h2.value=i; form.appendChild(h2);}
  });
}

document.getElementById('addQForm').addEventListener('submit',function(){injectChoices(this,'add_choices','choice-row','choice-input');});
document.getElementById('editQForm').addEventListener('submit',function(){injectChoices(this,'edit_choices','mchoice-row','mchoice-input');});

/* ── Open edit modal ── */
function openEditQ(qid,qtype,exam,qtext,corrAns,choices){
  document.getElementById('eq_id').value=qid;
  document.getElementById('eq_qtype').value=qtype;
  document.getElementById('eq_exam').value=exam;
  document.getElementById('eq_text').value=qtext;
  toggleQType('edit');
  const zone=document.getElementById('edit_choices'); zone.innerHTML='';
  if(qtype==='multiple_choice'){
    const corrArr=(corrAns||'').split(',');
    choices.forEach((ch,i)=>{
      const isC=corrArr.includes(ch.l);
      const d=document.createElement('div');
      d.className='mchoice-row'+(isC?' is-correct':''); d.dataset.idx=i;
      const num=i+1;
      d.innerHTML=
        `<span class="mchoice-num">${num}</span>`+
        `<input type="text" class="mchoice-input" placeholder="ตัวเลือกที่ ${num}">`+
        `<input type="checkbox" class="mchoice-check" ${isC?'checked':''} onchange="this.closest('.mchoice-row').classList.toggle('is-correct',this.checked)">`;
      zone.appendChild(d);
      d.querySelector('.mchoice-input').value=ch.t||'';
    });
  }
  if(qtype==='short_answer'){
    const isRev=corrAns&&corrAns.startsWith('__REVIEW__');
    document.getElementById('eq_sa').value=isRev?corrAns.substring(10):(corrAns||'');
    document.getElementById('eq_review').checked=isRev;
  }
  new bootstrap.Modal(document.getElementById('editQModal')).show();
}

function switchTab(et,btn){
  document.querySelectorAll('.tab-panel').forEach(p=>p.classList.remove('active'));
  document.querySelectorAll('.exam-tab').forEach(b=>b.classList.remove('active'));
  document.getElementById('tp_'+et).classList.add('active');
  btn.classList.add('active');
}
</script>
</body></html>
