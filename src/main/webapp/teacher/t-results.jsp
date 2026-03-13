<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role = getRole(session); boolean isAdmin = "admin".equals(role);
    if (!"teacher".equals(role) && !isAdmin) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid = (Integer) session.getAttribute("userId");

    List<Map<String,Object>> results = new ArrayList<>();
    Connection con = null;
    try {
        con = getConn();
        String sql = isAdmin
            ? "SELECT u.full_name, u.username, l.title as lesson_title, " +
              "ue.exam_type, ue.score, ue.total_questions, ue.taken_at, " +
              "COALESCE(ls.passing_score,60) as pass_score " +
              "FROM user_exam ue " +
              "JOIN user u ON ue.user_id=u.user_id " +
              "JOIN lesson l ON ue.lesson_id=l.lesson_id " +
              "LEFT JOIN lesson_setting ls ON ls.lesson_id=ue.lesson_id " +
              "ORDER BY ue.taken_at DESC"
            : "SELECT u.full_name, u.username, l.title as lesson_title, " +
              "ue.exam_type, ue.score, ue.total_questions, ue.taken_at, " +
              "COALESCE(ls.passing_score,60) as pass_score " +
              "FROM user_exam ue " +
              "JOIN user u ON ue.user_id=u.user_id " +
              "JOIN lesson l ON ue.lesson_id=l.lesson_id " +
              "LEFT JOIN lesson_setting ls ON ls.lesson_id=ue.lesson_id " +
              "WHERE l.teacher_id=? ORDER BY ue.taken_at DESC";
        PreparedStatement ps = con.prepareStatement(sql);
        if (!isAdmin) ps.setInt(1, uid);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            Map<String,Object> row = new LinkedHashMap<>();
            int sc = rs.getInt("score"), tot = rs.getInt("total_questions");
            int pass = rs.getInt("pass_score"); if(pass==0) pass=60;
            int pct = tot>0 ? sc*100/tot : 0;
            row.put("full_name",    rs.getString("full_name"));
            row.put("username",     rs.getString("username"));
            row.put("lesson_title", rs.getString("lesson_title"));
            row.put("exam_type",    rs.getString("exam_type"));
            row.put("score", sc); row.put("total", tot);
            row.put("pct", pct); row.put("pass_score", pass);
            row.put("passed", pct>=pass);
            row.put("taken_at", rs.getString("taken_at"));
            results.add(row);
        }
    } catch(Exception e){ out.println("<div class='alert alert-danger'>Error: "+e.getMessage()+"</div>"); }
    finally{ if(con!=null)try{con.close();}catch(Exception e){} }

    String pageTitle = "ผลคะแนนนักเรียน";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
  <nav class="sidebar d-none d-md-flex flex-column">
    <div class="sidebar-label">Teacher</div>
    <div class="sidebar-section">
      <a class="s-link" href="dashboard.jsp"><span class="s-emoji">◀</span> แดชบอร์ด</a>
      <a class="s-link active"><span class="icon">◈</span> ผลคะแนน</a>
    </div>
  </nav>

  <main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">📊 Analytics</div>
      <h2>ผลคะแนนนักเรียน</h2>
      <p><%= results.size() %> รายการ</p>
    </div>

    <div class="panel">
      <div class="panel-head">
        <h5>ประวัติการสอบทั้งหมด</h5>
        <input type="text" id="srch" class="form-control form-control-sm"
               placeholder="ค้นหา..." style="width:180px;" onkeyup="filterTbl()">
      </div>
      <% if(results.isEmpty()){ %>
        <div class="empty-state"><p>ยังไม่มีผลคะแนน</p></div>
      <% } else { %>
      <div class="table-responsive">
        <table class="table table-hover mb-0" id="resTbl">
          <thead>
            <tr>
              <th>นักเรียน</th><th>บทเรียน</th><th>ประเภท</th>
              <th class="text-center">คะแนน</th>
              <th class="text-center" style="min-width:130px;">สัดส่วน</th>
              <th class="text-center">ผล</th><th>วันที่</th>
            </tr>
          </thead>
          <tbody>
          <% for(Map<String,Object> r:results){
               int pct2=(Integer)r.get("pct"); boolean passed2=(Boolean)r.get("passed");
               String et2=(String)r.get("exam_type");
               String etLabel="pre".equals(et2)?"ก่อนเรียน":"during".equals(et2)?"ระหว่างเรียน":"หลังเรียน";
               String barColor=passed2?"var(--forest)":pct2>=40?"var(--amber)":"var(--rose)";
          %>
            <tr>
              <td>
                <div class="fw-display" style="font-weight:600;font-size:.88rem;"><%= esc(r.get("full_name")) %></div>
                <div class="text-muted" style="font-size:.75rem;font-family:monospace;"><%= esc(r.get("username")) %></div>
              </td>
              <td style="font-size:.85rem;"><%= esc(r.get("lesson_title")) %></td>
              <td>
                <span class="badge <%= "pre".equals(et2)?"bg-danger":"during".equals(et2)?"bg-warning":"bg-success" %>">
                  <%= etLabel %>
                </span>
              </td>
              <td class="text-center fw-display" style="font-weight:700;"><%= r.get("score") %>/<%= r.get("total") %></td>
              <td>
                <div style="display:flex;align-items:center;gap:.5rem;">
                  <div class="prog-wrap flex-grow-1">
                    <div class="prog-fill" style="width:<%= pct2 %>%;background:<%= barColor %>;"></div>
                  </div>
                  <span style="font-size:.8rem;font-weight:700;min-width:32px;color:<%= barColor %>;"><%= pct2 %>%</span>
                </div>
              </td>
              <td class="text-center">
                <span class="badge <%= passed2?"bg-success":"bg-danger" %>">
                  <%= passed2?"ผ่าน":"ไม่ผ่าน" %>
                </span>
              </td>
              <td><span class="text-muted" style="font-size:.75rem;"><%= r.get("taken_at") %></span></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <% } %>
    </div>
  </main>
</div>

<script>
function filterTbl(){
  const q=document.getElementById('srch').value.toLowerCase();
  document.querySelectorAll('#resTbl tbody tr').forEach(r=>{
    r.style.display=r.textContent.toLowerCase().includes(q)?'':'none';
  });
}
</script>

<%@ include file="/common/footer.jsp" %>
