<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int uid = (Integer) session.getAttribute("userId");
    String msg = "";
    if ("POST".equals(request.getMethod())) {
        String enid = request.getParameter("enroll_id");
        if (enid != null) {
            int lid2 = Integer.parseInt(enid);
            Connection con0=null;
            try {
                con0=getConn();
                PreparedStatement ei=con0.prepareStatement("INSERT IGNORE INTO user_enroll (user_id,lesson_id) VALUES (?,?)");
                ei.setInt(1,uid); ei.setInt(2,lid2); ei.executeUpdate();
                PreparedStatement pi=con0.prepareStatement("INSERT IGNORE INTO user_progress (user_id,lesson_id,start_time,status) VALUES (?,?,NOW(),'in_progress')");
                pi.setInt(1,uid); pi.setInt(2,lid2); pi.executeUpdate();
                msg="ok:ลงทะเบียนสำเร็จ!";
            }catch(Exception ex){msg="Error: "+ex.getMessage();}
            finally{if(con0!=null)try{con0.close();}catch(Exception e){}}
        }
    }
    Connection con=null;
    List<Map<String,Object>> lessons=new ArrayList<>();
    try {
        con=getConn();
        PreparedStatement ps=con.prepareStatement(
            "SELECT l.*, u.full_name as teacher_name, " +
            " (SELECT COUNT(*) FROM user_enroll WHERE lesson_id=l.lesson_id) as enroll_count, " +
            " (SELECT COUNT(*) FROM lesson_content WHERE lesson_id=l.lesson_id) as content_count, " +
            " (SELECT enroll_id FROM user_enroll WHERE lesson_id=l.lesson_id AND user_id=?) as is_enrolled " +
            "FROM lesson l JOIN user u ON u.user_id=l.teacher_id " +
            "WHERE l.is_active=1 ORDER BY CASE WHEN l.sort_order=0 THEN l.lesson_id ELSE l.sort_order END, l.lesson_id");
        ps.setInt(1,uid);
        ResultSet rs=ps.executeQuery();
        while(rs.next()){
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("lesson_id",   rs.getInt("lesson_id"));
            row.put("title",       rs.getString("title"));
            row.put("description", rs.getString("description"));
            row.put("sort_order",  rs.getInt("sort_order"));
            row.put("teacher_name",rs.getString("teacher_name"));
            row.put("enroll_count",rs.getInt("enroll_count"));
            row.put("content_count",rs.getInt("content_count"));
            row.put("is_enrolled", rs.getString("is_enrolled"));
            lessons.add(row);
        }
    }catch(Exception ex){out.print("DB Error: "+ex.getMessage());}
    finally{if(con!=null)try{con.close();}catch(Exception e){}}
    String pageTitle="บทเรียนทั้งหมด";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">All Courses</div>
      <h2>บทเรียนทั้งหมด</h2>
      <p>เลือกบทเรียนที่ต้องการลงทะเบียน</p>
    </div>

    <% if(msg.startsWith("ok:")){ %>
      <div class="alert alert-success" style="margin-bottom:1rem;"><%= esc(msg.substring(3)) %></div>
    <% } else if(!msg.isEmpty()){ %>
      <div class="alert alert-danger" style="margin-bottom:1rem;"><%= esc(msg) %></div>
    <% } %>

    <% if(lessons.isEmpty()){ %>
      <div class="panel"><div class="empty-state"><p>ยังไม่มีบทเรียนที่เปิดสอน</p></div></div>
    <% } else { %>
    <div class="lesson-grid">
      <% for(Map<String,Object> l : lessons) {
           int lid=(Integer)l.get("lesson_id");
           boolean enrolled=l.get("is_enrolled")!=null;
           String desc=(String)l.get("description");
      %>
      <div class="lesson-card">
        <div class="l-top <%= enrolled?"done":"" %>"></div>
        <div class="lesson-body">
          <div class="lesson-ord">บทที่ <%= l.get("sort_order") %> &middot; <%= esc((String)l.get("teacher_name")) %></div>
          <div class="lesson-title"><%= esc((String)l.get("title")) %></div>
          <% if(desc!=null&&!desc.isEmpty()){ %>
            <div class="lesson-desc"><%= esc(desc.length()>90?desc.substring(0,90)+"...":desc) %></div>
          <% } %>
          <div style="display:flex;gap:.5rem;flex-wrap:wrap;margin-top:.5rem;">
            <span style="font-size:.72rem;color:var(--muted);">สื่อ <%= l.get("content_count") %> รายการ</span>
            <span style="font-size:.72rem;color:var(--muted);">ผู้เรียน <%= l.get("enroll_count") %> คน</span>
          </div>
        </div>
        <div class="lesson-foot">
          <% if(enrolled){ %>
            <span class="chip done">ลงทะเบียนแล้ว</span>
          <% } else { %>
            <form method="POST" style="margin:0;">
              <input type="hidden" name="enroll_id" value="<%= lid %>">
              <button type="submit" class="btn btn-outline-primary btn-xs">ลงทะเบียน</button>
            </form>
          <% } %>
        </div>
      </div>
      <% } %>
    </div>
    <% } %>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
