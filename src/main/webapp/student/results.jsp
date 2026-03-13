<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int uid = (Integer) session.getAttribute("userId");
    // รับ msg จาก redirect (เช่น retake ไม่อนุญาต)
    String flashMsg = request.getParameter("msg");
    if(flashMsg!=null) flashMsg=flashMsg.trim();

    Connection con = null;
    List<Map<String,Object>> examHistory = new ArrayList<>();
    int totalExams=0, totalPassed=0;
    double avgScore=0;

    try {
        con = getConn();
        PreparedStatement ps = con.prepareStatement(
            "SELECT ue.*, l.title as lesson_title, ls.passing_score " +
            "FROM user_exam ue " +
            "JOIN lesson l ON l.lesson_id=ue.lesson_id " +
            "LEFT JOIN lesson_setting ls ON ls.lesson_id=ue.lesson_id " +
            "WHERE ue.user_id=? ORDER BY ue.taken_at DESC");
        ps.setInt(1,uid);
        ResultSet rs = ps.executeQuery();
        double sumPct = 0;
        while(rs.next()){
            Map<String,Object> row = new LinkedHashMap<>();
            int sc=rs.getInt("score"), tot=rs.getInt("total_questions");
            int pass=rs.getInt("passing_score"); if(pass==0) pass=60;
            int pct=tot>0?Math.round((float)sc/tot*100):0;
            boolean passed=pct>=pass;
            row.put("exam_id",      rs.getInt("exam_id"));
            row.put("lesson_id",    rs.getInt("lesson_id"));
            row.put("lesson_title", rs.getString("lesson_title"));
            row.put("exam_type",    rs.getString("exam_type"));
            row.put("score",sc); row.put("total",tot);
            row.put("pct",pct); row.put("passing_score",pass);
            row.put("passed",passed);
            row.put("taken_at",     rs.getString("taken_at"));
            row.put("attempt_no",   rs.getInt("attempt_no"));
            examHistory.add(row);
            totalExams++; if(passed) totalPassed++; sumPct+=pct;
        }
        if(totalExams>0) avgScore=sumPct/totalExams;
    } catch(Exception ex){ out.print("Error: "+ex.getMessage()); }
    finally{ if(con!=null)try{con.close();}catch(Exception e){} }

    String pageTitle = "ผลคะแนน";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">My Results</div>
      <h2>ผลคะแนนของฉัน</h2>
      <p><%= esc(session.getAttribute("fullName")) %></p>
    </div>

    <% if(flashMsg!=null && !flashMsg.isEmpty()){ %>
      <div class="alert alert-danger" style="margin-bottom:1rem;"><%= esc(flashMsg) %></div>
    <% } %>

    <div class="stat-grid" style="margin-bottom:1.5rem;">
      <div class="stat-card">
        <div class="stat-num purple"><%= totalExams %></div>
        <div class="stat-lbl">ครั้งที่ทำแบบทดสอบ</div>
      </div>
      <div class="stat-card">
        <div class="stat-num green"><%= totalPassed %></div>
        <div class="stat-lbl">ผ่าน</div>
        <div class="stat-bar"><div class="stat-bar-fill" style="background:var(--green);width:<%= totalExams>0?(int)((float)totalPassed/totalExams*100):0 %>%;"></div></div>
      </div>
      <div class="stat-card">
        <div class="stat-num red"><%= totalExams-totalPassed %></div>
        <div class="stat-lbl">ไม่ผ่าน</div>
      </div>
      <div class="stat-card">
        <div class="stat-num blue"><%= Math.round(avgScore) %>%</div>
        <div class="stat-lbl">คะแนนเฉลี่ย</div>
        <div class="stat-bar"><div class="stat-bar-fill" style="background:var(--blue);width:<%= Math.round(avgScore) %>%;"></div></div>
      </div>
    </div>

    <div class="panel">
      <div class="panel-head panel-head-stripe">
        <h5>ประวัติการทำแบบทดสอบ</h5>
        <span class="badge bg-secondary"><%= totalExams %> ครั้ง</span>
      </div>
      <% if(examHistory.isEmpty()){ %>
        <div class="empty-state">
          <p>ยังไม่มีประวัติการสอบ</p>
          <a href="dashboard.jsp" class="btn btn-primary btn-sm" style="margin-top:1rem;">ไปเรียนเลย</a>
        </div>
      <% } else { %>
      <div class="table-responsive">
        <table class="table mb-0">
          <thead>
            <tr>
              <th>#</th>
              <th>บทเรียน</th>
              <th>ประเภท</th>
              <th class="text-center">ครั้งที่</th>
              <th class="text-center">คะแนน</th>
              <th class="text-center" style="min-width:140px;">สัดส่วน</th>
              <th class="text-center">ผล</th>
              <th>เวลา</th>
              <th class="text-center">ข้อผิด</th>
            </tr>
          </thead>
          <tbody>
          <% int rowNum=0; for(Map<String,Object> e : examHistory){ rowNum++;
               int pct2=(Integer)e.get("pct"); boolean passed2=(Boolean)e.get("passed");
               String et2=(String)e.get("exam_type");
               String etLabel="pre".equals(et2)?"ก่อนเรียน":"during".equals(et2)?"ระหว่างเรียน":"หลังเรียน";
               String barColor=passed2?"var(--green)":pct2>=40?"var(--amber)":"var(--red)";
          %>
            <tr>
              <td style="color:var(--muted);font-size:.78rem;"><%= rowNum %></td>
              <td>
                <div style="font-weight:600;font-size:.88rem;"><%= esc(e.get("lesson_title")) %></div>
              </td>
              <td>
                <span class="badge <%= "pre".equals(et2)?"bg-danger":"during".equals(et2)?"bg-warning":"bg-success" %>">
                  <%= etLabel %>
                </span>
              </td>
              <td class="text-center"><span class="badge bg-secondary"><%= e.get("attempt_no") %></span></td>
              <td class="text-center" style="font-family:var(--font-ui);font-weight:700;">
                <%= e.get("score") %>/<%= e.get("total") %>
              </td>
              <td>
                <div style="display:flex;align-items:center;gap:.5rem;">
                  <div class="prog-wrap" style="flex:1;">
                    <div class="prog-fill" style="width:<%= pct2 %>%;background:<%= barColor %>;"></div>
                  </div>
                  <span style="font-family:var(--font-ui);font-size:.8rem;font-weight:700;min-width:34px;color:<%= barColor %>;"><%= pct2 %>%</span>
                </div>
              </td>
              <td class="text-center">
                <span class="badge <%= passed2?"bg-success":"bg-danger" %>"><%= passed2?"ผ่าน":"ไม่ผ่าน" %></span>
              </td>
              <td style="font-size:.78rem;color:var(--muted);white-space:nowrap;"><%= e.get("taken_at") %></td>
              <td class="text-center">
                <a href="wrong_questions.jsp?exam_id=<%= e.get("exam_id") %>" class="btn btn-outline btn-xs">
                  ดูข้อผิด
                </a>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <% } %>
    </div>

  </main>
</div>

<%@ include file="/common/footer.jsp" %>
