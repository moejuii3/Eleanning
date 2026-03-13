<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role = getRole(session); boolean isAdmin = "admin".equals(role);
    if (!"teacher".equals(role) && !isAdmin) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int teacherId = (Integer) session.getAttribute("userId");
    String pageTitle = "ผู้เรียน & Retake";

    // กรองตาม lesson_id (optional)
    int filterLesson = 0;
    try{ filterLesson=Integer.parseInt(request.getParameter("lesson_id")); }catch(Exception e){}

    String msg="";

    /* ── POST: อัปเดต retake permission รายคน ── */
    if("POST".equals(request.getMethod())){
        String fa = request.getParameter("formAction");
        Connection cP=null;
        try{
            cP=getConn();
            if("set_retake".equals(fa)){
                int tUserId  = Integer.parseInt(request.getParameter("target_user_id"));
                int tLessonId= Integer.parseInt(request.getParameter("target_lesson_id"));
                String tExam = request.getParameter("target_exam_type");
                int tAllow   = "1".equals(request.getParameter("allow_retake"))? 1 : 0;
                PreparedStatement up = cP.prepareStatement(
                    "INSERT INTO user_retake_permission (user_id,lesson_id,exam_type,allow_retake) VALUES(?,?,?,?) "+
                    "ON DUPLICATE KEY UPDATE allow_retake=?");
                up.setInt(1,tUserId); up.setInt(2,tLessonId); up.setString(3,tExam);
                up.setInt(4,tAllow); up.setInt(5,tAllow);
                up.executeUpdate();
                msg="ok:อัปเดตสิทธิ์ทำซ้ำสำเร็จ";
            }
        }catch(Exception ex){ msg="error:"+ex.getMessage(); }
        finally{ if(cP!=null)try{cP.close();}catch(Exception e){} }
    }

    boolean msgOk  = msg.startsWith("ok:");
    boolean msgErr = msg.startsWith("error:");
    String msgText = msgOk ? msg.substring(3) : msgErr ? msg.substring(6) : msg;
%>
<%@ include file="/common/header.jsp" %>
<style>
.lesson-block { margin-bottom:2rem; }
.retake-badge {
  display:inline-flex;align-items:center;gap:4px;
  font-size:.68rem;font-weight:700;padding:2px 8px;
  border-radius:99px; white-space:nowrap;
}
.rb-allow  { background:var(--green-bg); color:var(--green); border:1px solid rgba(22,163,74,.2); }
.rb-deny   { background:#fef2f2; color:#dc2626; border:1px solid rgba(220,38,38,.15); }
.rb-global { background:var(--panel-2); color:var(--muted); border:1px solid var(--border); }
.retake-cell { display:flex;flex-wrap:wrap;gap:4px;align-items:center; }
.rt-toggle {
  background:none;border:1px solid var(--border);border-radius:5px;
  font-size:.7rem;font-weight:600;color:var(--sub);cursor:pointer;
  padding:2px 9px;transition:all .12s;
}
.rt-toggle:hover { background:var(--black);color:var(--panel);border-color:var(--black); }
.rt-toggle.active-allow { background:var(--green);color:var(--panel);border-color:var(--green); }
.rt-toggle.active-deny  { background:#dc2626;color:var(--panel);border-color:#dc2626; }
</style>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Students</div>
      <h2>ผู้เรียนในบทเรียนของฉัน</h2>
      <p style="font-size:.82rem;color:var(--muted);">
        จัดการข้อมูลผู้เรียนและตั้งค่าสิทธิ์ทำข้อสอบซ้ำรายคน
      </p>
    </div>

    <% if(!msgText.isEmpty()){ %>
      <div class="alert alert-<%= msgOk?"success":"danger" %>" style="margin-bottom:1rem;"><%= esc(msgText) %></div>
    <% } %>

<%
    Connection con = null;
    try {
        con = getConn();

        // ดึงรายการบทเรียนของครู
        String lsql = isAdmin
            ? "SELECT lesson_id, title FROM lesson WHERE is_active=1 ORDER BY sort_order, lesson_id"
            : "SELECT lesson_id, title FROM lesson WHERE teacher_id=? AND is_active=1 ORDER BY sort_order, lesson_id";
        PreparedStatement psL = con.prepareStatement(lsql);
        if (!isAdmin) psL.setInt(1, teacherId);
        ResultSet rsL = psL.executeQuery();

        while (rsL.next()) {
            int lid = rsL.getInt("lesson_id");
            String ltitle = rsL.getString("title");
            if(filterLesson>0 && lid!=filterLesson) continue;

            // ดึง lesson_setting สำหรับแสดง global allow_retake + retake_mode
            int globalAllowRetake=1; String globalRetakeMode="all";
            PreparedStatement psSet=con.prepareStatement("SELECT allow_retake,retake_mode FROM lesson_setting WHERE lesson_id=?");
            psSet.setInt(1,lid); ResultSet rsSet=psSet.executeQuery();
            if(rsSet.next()){
                globalAllowRetake=rsSet.getInt("allow_retake");
                String rm=rsSet.getString("retake_mode");
                globalRetakeMode=(rm!=null)?rm:"all";
            }
            rsSet.close(); psSet.close();
%>
    <div class="lesson-block">
      <div class="panel">
        <div class="panel-head" style="display:flex;align-items:center;gap:.75rem;">
          <h5 style="margin:0;"><%= esc(ltitle) %></h5>
          <span class="retake-badge <%= globalAllowRetake==1?"rb-allow":"rb-deny" %>">
            <%= globalAllowRetake==1?"ทำซ้ำได้ (global)":"ทำซ้ำไม่ได้ (global)" %>
          </span>
          <% if(globalAllowRetake==1){ %>
            <span class="retake-badge rb-global">
              โหมด: <%= "wrong_only".equals(globalRetakeMode)?"เฉพาะข้อผิด":"ทุกข้อ" %>
            </span>
          <% } %>
          <a href="lesson_form.jsp?id=<%= lid %>" style="margin-left:auto;font-size:.75rem;color:var(--muted);">แก้ไขตั้งค่า →</a>
        </div>
        <div class="table-responsive">
          <table class="table table-hover mb-0">
            <thead>
              <tr>
                <th>ชื่อผู้เรียน</th>
                <th class="text-center">สถานะ</th>
                <th class="text-center">Pre</th>
                <th class="text-center">During</th>
                <th class="text-center">Post</th>
                <th>สิทธิ์ทำซ้ำ (รายคน)</th>
              </tr>
            </thead>
            <tbody>
<%
            // ดึงผู้เรียนพร้อมข้อมูลคะแนนและ per-student retake
            PreparedStatement psS = con.prepareStatement(
                "SELECT u.user_id, u.full_name, ue.enrolled_at, " +
                "up.start_time, up.end_time, up.is_completed, " +
                "(SELECT CONCAT(score,'/',total_questions,' (',attempt_no,'ครั้ง)') FROM user_exam WHERE user_id=u.user_id AND lesson_id=? AND exam_type='pre' ORDER BY taken_at DESC LIMIT 1) as pre_score, " +
                "(SELECT CONCAT(score,'/',total_questions,' (',attempt_no,'ครั้ง)') FROM user_exam WHERE user_id=u.user_id AND lesson_id=? AND exam_type='during' ORDER BY taken_at DESC LIMIT 1) as during_score, " +
                "(SELECT CONCAT(score,'/',total_questions,' (',attempt_no,'ครั้ง)') FROM user_exam WHERE user_id=u.user_id AND lesson_id=? AND exam_type='post' ORDER BY taken_at DESC LIMIT 1) as post_score " +
                "FROM user_enroll ue JOIN user u ON ue.user_id=u.user_id " +
                "LEFT JOIN user_progress up ON ue.user_id=up.user_id AND ue.lesson_id=up.lesson_id " +
                "WHERE ue.lesson_id=? ORDER BY ue.enrolled_at");
            psS.setInt(1,lid); psS.setInt(2,lid); psS.setInt(3,lid); psS.setInt(4,lid);
            ResultSet rsS = psS.executeQuery();
            boolean any = false;

            while (rsS.next()) {
                any = true;
                int sUid = rsS.getInt("user_id");
                int comp = rsS.getInt("is_completed");
                String startT  = rsS.getString("start_time");
                String endT    = rsS.getString("end_time");
                String enrollT = rsS.getString("enrolled_at");

                // ดึง per-student override แต่ละ exam_type
                Map<String,String> overrides = new HashMap<>();
                PreparedStatement psR=con.prepareStatement(
                    "SELECT exam_type,allow_retake FROM user_retake_permission WHERE user_id=? AND lesson_id=?");
                psR.setInt(1,sUid); psR.setInt(2,lid); ResultSet rsR=psR.executeQuery();
                while(rsR.next()) overrides.put(rsR.getString("exam_type"), String.valueOf(rsR.getInt("allow_retake")));
                rsR.close(); psR.close();
%>
              <tr>
                <td style="font-weight:600;font-size:.87rem;"><%= esc(rsS.getString("full_name")) %>
                  <div style="font-size:.72rem;color:var(--muted);">ลงทะเบียน <%= enrollT!=null?enrollT.substring(0,Math.min(10,enrollT.length())):"-" %></div>
                </td>
                <td class="text-center">
                  <span class="badge <%= comp==1?"bg-success":startT!=null?"bg-info":"bg-secondary" %>">
                    <%= comp==1?"จบแล้ว":startT!=null?"กำลังเรียน":"ยังไม่เริ่ม" %>
                  </span>
                  <% if(endT!=null){ %>
                    <div style="font-size:.68rem;color:var(--muted);margin-top:2px;">จบ <%= endT.substring(0,Math.min(10,endT.length())) %></div>
                  <% } %>
                </td>
                <td class="text-center"><small class="text-muted"><%= rsS.getString("pre_score")!=null?rsS.getString("pre_score"):"-" %></small></td>
                <td class="text-center"><small class="text-muted"><%= rsS.getString("during_score")!=null?rsS.getString("during_score"):"-" %></small></td>
                <td class="text-center"><small class="text-muted"><%= rsS.getString("post_score")!=null?rsS.getString("post_score"):"-" %></small></td>

                <td>
                  <div class="retake-cell">
                    <% String[] examTypes3={"pre","during","post"}; String[] examLabels3={"Pre","During","Post"};
                       for(int ei=0;ei<3;ei++){
                         String et3=examTypes3[ei]; String el3=examLabels3[ei];
                         String ov3=overrides.get(et3); // null=ใช้ global, "1"=อนุญาต, "0"=ไม่อนุญาต
                    %>
                    <div style="display:flex;flex-direction:column;align-items:center;gap:3px;">
                      <span style="font-size:.64rem;font-weight:700;color:var(--muted);"><%= el3 %></span>
                      <div style="display:flex;gap:2px;">
                        <form method="POST" style="display:inline;">
                          <input type="hidden" name="formAction" value="set_retake">
                          <input type="hidden" name="target_user_id" value="<%= sUid %>">
                          <input type="hidden" name="target_lesson_id" value="<%= lid %>">
                          <input type="hidden" name="target_exam_type" value="<%= et3 %>">
                          <input type="hidden" name="allow_retake" value="1">
                          <button type="submit" class="rt-toggle <%= "1".equals(ov3)?"active-allow":"" %>"
                                  title="อนุญาตให้ทำซ้ำ">✓</button>
                        </form>
                        <form method="POST" style="display:inline;">
                          <input type="hidden" name="formAction" value="set_retake">
                          <input type="hidden" name="target_user_id" value="<%= sUid %>">
                          <input type="hidden" name="target_lesson_id" value="<%= lid %>">
                          <input type="hidden" name="target_exam_type" value="<%= et3 %>">
                          <input type="hidden" name="allow_retake" value="0">
                          <button type="submit" class="rt-toggle <%= "0".equals(ov3)?"active-deny":"" %>"
                                  title="ไม่อนุญาต">✕</button>
                        </form>
                      </div>
                      <% if(ov3==null){ %>
                        <span class="retake-badge rb-global" style="font-size:.6rem;">global</span>
                      <% } else if("1".equals(ov3)){ %>
                        <span class="retake-badge rb-allow" style="font-size:.6rem;">อนุญาต</span>
                      <% } else { %>
                        <span class="retake-badge rb-deny" style="font-size:.6rem;">ไม่อนุญาต</span>
                      <% } %>
                    </div>
                    <% } %>
                  </div>
                  <div style="font-size:.68rem;color:var(--muted);margin-top:4px;">
                    ✓=อนุญาตรายคน · ✕=บล็อกรายคน · (ว่าง=ใช้ค่า global ของบทเรียน)
                  </div>
                </td>
              </tr>
<%
            }
            if (!any) {
%>
              <tr><td colspan="6" class="text-center text-muted" style="padding:1.5rem;">ยังไม่มีผู้เรียนลงทะเบียน</td></tr>
<%
            }
            rsS.close(); psS.close();
%>
            </tbody>
          </table>
        </div>
      </div>
    </div>
<%
        }
        rsL.close(); psL.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: "+e.getMessage()+"</div>");
    } finally { if(con!=null)try{con.close();}catch(Exception e){} }
%>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
