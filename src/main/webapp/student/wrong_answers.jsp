<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int studentId = (Integer) session.getAttribute("userId");

    int lessonId = 0;
    try { lessonId = Integer.parseInt(request.getParameter("lessonId")); } catch(Exception e) {}
    if (lessonId == 0) { response.sendRedirect("dashboard.jsp"); return; }

    String lessonTitle = "";
    List<Map<String,Object>> rows = new ArrayList<>();

    Connection con = null;
    try {
        con = getConn();
        PreparedStatement psL = con.prepareStatement("SELECT title FROM lesson WHERE lesson_id=?");
        psL.setInt(1, lessonId);
        ResultSet rsL = psL.executeQuery();
        if (rsL.next()) lessonTitle = rsL.getString("title");

        PreparedStatement ps = con.prepareStatement(
            "SELECT uwq.student_answer, q.question_text, q.correct_answer, q.question_type, " +
            "ue.exam_type, ue.attempt_no, ue.taken_at " +
            "FROM user_wrong_question uwq " +
            "JOIN user_exam ue ON uwq.exam_id=ue.exam_id " +
            "JOIN question q ON uwq.question_id=q.question_id " +
            "WHERE ue.user_id=? AND ue.lesson_id=? " +
            "ORDER BY ue.taken_at DESC, ue.exam_type");
        ps.setInt(1, studentId); ps.setInt(2, lessonId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            Map<String,Object> m = new LinkedHashMap<>();
            m.put("text",     rs.getString("question_text"));
            m.put("correct",  rs.getString("correct_answer"));
            m.put("student",  rs.getString("student_answer"));
            m.put("type",     rs.getString("question_type"));
            m.put("examType", rs.getString("exam_type"));
            m.put("attempt",  rs.getInt("attempt_no"));
            m.put("date",     rs.getString("taken_at"));
            rows.add(m);
        }
    } catch(Exception e) {
        out.println("<div class='alert alert-danger'>Error: "+e.getMessage()+"</div>");
    } finally { if(con!=null) try{con.close();}catch(Exception e){} }

    String pageTitle = "ข้อที่ตอบผิด";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
  <nav class="sidebar d-none d-md-flex flex-column">
    <div class="sidebar-section">
      <a class="s-link" href="dashboard.jsp"><span class="s-emoji">◀</span> กลับแดชบอร์ด</a>
      <a class="s-link active"><span class="s-emoji">❌</span> ข้อที่ตอบผิด</a>
    </div>
  </nav>

  <main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Review</div>
      <h2>ข้อที่ตอบผิด</h2>
      <p><%= esc(lessonTitle) %></p>
    </div>

    <% if(rows.isEmpty()){ %>
      <div class="panel">
        <div class="empty-state">
          <p style="font-size:2rem;margin-bottom:.4rem;">&#10004;</p>
          <p>คุณไม่มีข้อที่ตอบผิดในบทเรียนนี้</p>
          <a href="dashboard.jsp" class="btn btn-primary btn-sm mt-2">กลับแดชบอร์ด</a>
        </div>
      </div>
    <% } else {
         int wi=0;
         for(Map<String,Object> w : rows){ wi++;
           String et=(String)w.get("examType");
           String etLabel="pre".equals(et)?"ก่อนเรียน":"during".equals(et)?"ระหว่างเรียน":"หลังเรียน";
           String sa=(String)w.get("student"); if(sa==null||sa.trim().isEmpty()) sa="(ไม่ได้ตอบ)";
    %>
      <div class="panel mb-3">
        <div class="panel-head" style="background:var(--border-l);">
          <div style="display:flex;align-items:center;gap:.6rem;">
            <span class="badge bg-danger">ข้อ <%= wi %></span>
            <span class="badge bg-secondary"><%= etLabel %></span>
            <span class="badge bg-secondary">ครั้งที่ <%= w.get("attempt") %></span>
          </div>
          <span class="text-muted" style="font-size:.75rem;"><%= w.get("date") %></span>
        </div>
        <div class="panel-body">
          <p class="fw-display" style="font-weight:600;font-size:.98rem;margin-bottom:1rem;">
            <%= esc((String)w.get("text")) %>
          </p>
          <div style="display:flex;gap:.75rem;flex-wrap:wrap;">
            <div style="flex:1;min-width:200px;background:#fff0f3;border:1px solid rgba(225,29,72,.2);border-radius:var(--radius-sm);padding:.7rem 1rem;">
              <div style="font-size:.72rem;font-weight:700;color:var(--rose);text-transform:uppercase;letter-spacing:.05em;margin-bottom:.3rem;">คำตอบของคุณ</div>
              <div style="font-size:.9rem;color:var(--slate);"><%= esc(sa) %></div>
            </div>
            <div style="flex:1;min-width:200px;background:var(--forest-xl);border:1px solid rgba(26,107,58,.2);border-radius:var(--radius-sm);padding:.7rem 1rem;">
              <div style="font-size:.72rem;font-weight:700;color:var(--forest);text-transform:uppercase;letter-spacing:.05em;margin-bottom:.3rem;">คำตอบที่ถูกต้อง</div>
              <div style="font-size:.9rem;color:var(--slate);"><%= esc((String)w.get("correct")) %></div>
            </div>
          </div>
        </div>
      </div>
    <% } } %>

    <div style="text-align:center;margin-top:1.5rem;">
      <a href="learn.jsp?id=<%= lessonId %>" class="btn btn-outline">กลับหน้าบทเรียน</a>
    </div>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
