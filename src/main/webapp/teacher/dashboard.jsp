<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role = getRole(session);
    if (!"teacher".equals(role) && !"admin".equals(role)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid = (Integer) session.getAttribute("userId");
    boolean isAdmin = "admin".equals(role);

    Connection con = null;
    List<Map<String,Object>> lessons = new ArrayList<>();
    int totalEnroll = 0;
    String dbErr = "";
    try {
        con = getConn();
        String sql = "SELECT l.*, u.full_name as tname, " +
            "(SELECT COUNT(*) FROM lesson_content WHERE lesson_id=l.lesson_id) as cc, " +
            "(SELECT COUNT(*) FROM user_enroll WHERE lesson_id=l.lesson_id) as ec " +
            "FROM lesson l JOIN user u ON u.user_id=l.teacher_id " +
            (isAdmin ? "" : "WHERE l.teacher_id=? ") +
            "ORDER BY l.sort_order, l.lesson_id";
        PreparedStatement ps = con.prepareStatement(sql);
        if (!isAdmin) ps.setInt(1, uid);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            Map<String,Object> row = new LinkedHashMap<>();
            row.put("lesson_id",  rs.getInt("lesson_id"));
            row.put("title",      rs.getString("title"));
            row.put("tname",      rs.getString("tname"));
            row.put("sort_order", rs.getInt("sort_order"));
            row.put("is_active",  rs.getInt("is_active"));
            row.put("cc",         rs.getInt("cc"));
            row.put("ec",         rs.getInt("ec"));
            lessons.add(row);
            totalEnroll += rs.getInt("ec");
        }
    } catch (Exception ex) { dbErr = ex.getMessage(); }
    finally { if (con!=null) try{con.close();}catch(Exception e){} }

    int totalMedia = lessons.stream().mapToInt(l->((Integer)l.get("cc"))).sum();
    String pageTitle = "แดชบอร์ด";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main">
    <% if(!dbErr.isEmpty()){ %><div class="alert alert-danger" style="margin-bottom:1rem;">DB Error: <%= esc(dbErr) %></div><% } %>

    <div class="page-hd">
      <div class="page-hd-row">
        <div>
          <div class="page-hd-eyebrow"><%= isAdmin?"Admin":"Teacher" %> Dashboard</div>
          <h2><%= isAdmin?"ภาพรวมระบบ":"บทเรียนของฉัน" %></h2>
          <p>จัดการบทเรียน ข้อสอบ และผู้เรียนได้จากที่นี่</p>
        </div>
        <a href="lesson_form.jsp" class="btn btn-primary btn-sm" style="align-self:flex-start;margin-top:.5rem;">
          เพิ่มบทเรียน
        </a>
      </div>
    </div>

    <div class="stat-grid" style="margin-bottom:1.5rem;">
      <div class="stat-card">
        <div class="stat-num purple"><%= lessons.size() %></div>
        <div class="stat-lbl">บทเรียนทั้งหมด</div>
        <div class="stat-bar"><div class="stat-bar-fill" style="width:100%;"></div></div>
      </div>
      <div class="stat-card">
        <div class="stat-num green"><%= totalEnroll %></div>
        <div class="stat-lbl">นักเรียนที่ลงทะเบียน</div>
        <div class="stat-bar"><div class="stat-bar-fill" style="background:var(--green);width:100%;"></div></div>
      </div>
      <div class="stat-card">
        <div class="stat-num amber"><%= totalMedia %></div>
        <div class="stat-lbl">สื่อการเรียนรู้</div>
        <div class="stat-bar"><div class="stat-bar-fill" style="background:var(--amber);width:100%;"></div></div>
      </div>
    </div>

    <div class="panel">
      <div class="panel-head panel-head-stripe">
        <h5>รายการบทเรียน</h5>
        <a href="lesson_form.jsp" class="btn btn-primary btn-xs"><i data-lucide="plus-circle"></i>เพิ่มบทเรียน</a>
      </div>
      <% if(lessons.isEmpty()){ %>
        <div class="empty-state">
          <p style="color:var(--sub);font-weight:600;">ยังไม่มีบทเรียน</p>
          <p>เริ่มสร้างบทเรียนแรกของคุณได้เลย</p>
          <a href="lesson_form.jsp" class="btn btn-primary btn-sm" style="margin-top:1rem;">สร้างบทเรียน</a>
        </div>
      <% } else { %>
      <div class="table-responsive">
        <table class="table mb-0">
          <thead>
            <tr>
              <th>ลำดับ</th>
              <th>ชื่อบทเรียน</th>
              <% if(isAdmin){ %><th>ผู้สอน</th><% } %>
              <th class="text-center">สื่อ</th>
              <th class="text-center">นักเรียน</th>
              <th class="text-center">สถานะ</th>
              <th class="text-center">จัดการ</th>
            </tr>
          </thead>
          <tbody>
            <% for(Map<String,Object> lrow : lessons) {
                 int lid=(Integer)lrow.get("lesson_id");
                 int active=(Integer)lrow.get("is_active");
            %>
            <tr>
              <td style="color:var(--muted);font-size:.8rem;"><%= lrow.get("sort_order") %></td>
              <td>
                <div style="font-weight:600;font-size:.88rem;"><%= esc((String)lrow.get("title")) %></div>
              </td>
              <% if(isAdmin){ %><td style="font-size:.82rem;color:var(--sub);"><%= esc((String)lrow.get("tname")) %></td><% } %>
              <td class="text-center"><span class="badge bg-secondary"><%= lrow.get("cc") %></span></td>
              <td class="text-center"><span class="badge bg-primary"><%= lrow.get("ec") %></span></td>
              <td class="text-center">
                <span class="badge <%= active==1?"bg-success":"bg-secondary" %>">
                  <%= active==1?"เปิดใช้":"ปิด" %>
                </span>
              </td>
              <td class="text-center">
                <div style="display:flex;gap:4px;justify-content:center;flex-wrap:wrap;">
                  <a href="lesson_form.jsp?id=<%= lid %>" class="btn btn-outline-primary btn-xs"><i data-lucide="pencil" style="width:11px;height:11px;"></i>แก้ไข</a>
                  <a href="content.jsp?id=<%= lid %>" class="btn btn-outline btn-xs">สื่อ</a>
                  <a href="questions.jsp?id=<%= lid %>" class="btn btn-outline btn-xs">ข้อสอบ</a>
                  <a href="prereq.jsp?id=<%= lid %>" class="btn btn-outline btn-xs">บังคับ</a>
                  <a href="students.jsp?lesson_id=<%= lid %>" class="btn btn-outline btn-xs"><i data-lucide="users"></i>ผู้เรียน</a>
                  <a href="lesson_delete.jsp?id=<%= lid %>" class="btn btn-danger btn-xs"
                     onclick="return confirm('ลบบทเรียนนี้? ข้อมูลทั้งหมดจะถูกลบถาวร')">ลบ</a>
                </div>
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
