<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*,java.text.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int uid=(Integer)session.getAttribute("userId");
    Connection con=null;
    List<Map<String,Object>> rows=new ArrayList<>();
    int totalEnrolled=0,totalCompleted=0;

    try {
        con=getConn();
        PreparedStatement ps=con.prepareStatement(
            "SELECT l.lesson_id, l.title, " +
            "       CASE WHEN l.sort_order=0 THEN l.lesson_id ELSE l.sort_order END as eff_order, " +
            "       up.start_time, up.is_completed, up.status, " +
            "       (SELECT MIN(taken_at) FROM user_exam WHERE user_id=? AND lesson_id=l.lesson_id AND exam_type='pre')  as pre_date, " +
            "       (SELECT MIN(taken_at) FROM user_exam WHERE user_id=? AND lesson_id=l.lesson_id AND exam_type='post') as post_date, " +
            "       (SELECT COUNT(*) FROM question WHERE lesson_id=l.lesson_id AND exam_type='pre')  as has_pre, " +
            "       (SELECT COUNT(*) FROM question WHERE lesson_id=l.lesson_id AND exam_type='post') as has_post, " +
            "       (SELECT ROUND(AVG(score/total_questions*100),0) FROM user_exam WHERE user_id=? AND lesson_id=l.lesson_id AND exam_type='pre')  as pre_score, " +
            "       (SELECT ROUND(AVG(score/total_questions*100),0) FROM user_exam WHERE user_id=? AND lesson_id=l.lesson_id AND exam_type='post') as post_score " +
            "FROM lesson l " +
            "JOIN user_enroll ue ON ue.lesson_id=l.lesson_id AND ue.user_id=? " +
            "LEFT JOIN user_progress up ON up.lesson_id=l.lesson_id AND up.user_id=? " +
            "WHERE l.is_active=1 ORDER BY eff_order, l.lesson_id");
        for(int i=1;i<=6;i++) ps.setInt(i,uid);
        ResultSet rs=ps.executeQuery();
        SimpleDateFormat sdf=new SimpleDateFormat("dd/MM/yy");
        while(rs.next()){
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("lesson_id",    rs.getInt("lesson_id"));
            row.put("title",        rs.getString("title"));
            row.put("eff_order",    rs.getInt("eff_order"));
            row.put("is_completed", rs.getInt("is_completed"));
            row.put("status",       rs.getString("status"));
            row.put("has_pre",      rs.getInt("has_pre")>0);
            row.put("has_post",     rs.getInt("has_post")>0);
            row.put("pre_score",    rs.getString("pre_score"));
            row.put("post_score",   rs.getString("post_score"));
            String pd=rs.getString("pre_date"), ed=rs.getString("post_date"), st=rs.getString("start_time");
            String startD=pd!=null?pd:st!=null?st:null;
            row.put("start_display", startD!=null?startD.substring(0,Math.min(10,startD.length())):"—");
            row.put("end_display",   ed!=null?ed.substring(0,Math.min(10,ed.length())):"—");
            Long dur=null;
            if(startD!=null&&ed!=null){
                try{
                    java.text.SimpleDateFormat sdf2=new java.text.SimpleDateFormat("yyyy-MM-dd");
                    long diff=sdf2.parse(ed.substring(0,10)).getTime()-sdf2.parse(startD.substring(0,10)).getTime();
                    dur=diff/(86400000L);
                }catch(Exception e){}
            }
            row.put("duration_days",dur);
            rows.add(row);
            totalEnrolled++;
            if(rs.getInt("is_completed")==1) totalCompleted++;
        }
    }catch(Exception ex){out.print("Error: "+ex.getMessage());}
    finally{if(con!=null)try{con.close();}catch(Exception e){}}
    String pageTitle="ความก้าวหน้า";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Progress Tracking</div>
      <h2>ความก้าวหน้าการเรียน</h2>
      <p>ติดตามวันเริ่ม วันจบ และคะแนนของแต่ละบทเรียน</p>
    </div>

    <div class="stat-grid" style="grid-template-columns:repeat(3,1fr);margin-bottom:1.25rem;">
      <div class="stat-card">
        <div class="stat-num purple"><%= totalEnrolled %></div>
        <div class="stat-lbl">ลงทะเบียนทั้งหมด</div>
      </div>
      <div class="stat-card">
        <div class="stat-num green"><%= totalCompleted %></div>
        <div class="stat-lbl">จบแล้ว</div>
      </div>
      <div class="stat-card">
        <div class="stat-num amber"><%= totalEnrolled-totalCompleted %></div>
        <div class="stat-lbl">กำลังเรียน</div>
      </div>
    </div>

    <div style="font-size:.77rem;color:var(--muted);margin-bottom:1rem;padding:.5rem .85rem;background:var(--panel);border-radius:var(--r-sm);border:1px solid var(--border);">
      <strong style="color:var(--sub);">วันเริ่ม</strong> = วันทำ Pre-test ครั้งแรก (หรือวันเปิดบทเรียน) &nbsp;&middot;&nbsp;
      <strong style="color:var(--sub);">วันจบ</strong> = วันทำ Post-test ครั้งแรก
    </div>

    <div class="panel">
      <div class="panel-body" style="padding:0;overflow-x:auto;">
        <table class="table mb-0">
          <thead>
            <tr>
              <th>#</th>
              <th>บทเรียน</th>
              <th>สถานะ</th>
              <th>วันเริ่ม</th>
              <th>วันจบ</th>
              <th>ระยะเวลา</th>
              <th class="text-center">Pre (%)</th>
              <th class="text-center">Post (%)</th>
              <th class="text-center"></th>
            </tr>
          </thead>
          <tbody>
          <% if(rows.isEmpty()){ %>
            <tr><td colspan="9" style="text-align:center;padding:2.5rem;color:var(--muted);">
              ยังไม่ได้ลงทะเบียน — <a href="courses.jsp" style="color:var(--black);">ไปลงทะเบียน</a>
            </td></tr>
          <% } %>
          <% for(Map<String,Object> r : rows){
               int lId=(Integer)r.get("lesson_id");
               int isComp=r.get("is_completed")!=null?(Integer)r.get("is_completed"):0;
               String st2=r.get("status")!=null?(String)r.get("status"):"";
               Long durDays=(Long)r.get("duration_days");
               boolean hasPre=(Boolean)r.get("has_pre");
               boolean hasPost=(Boolean)r.get("has_post");
          %>
          <tr>
            <td style="color:var(--muted);font-size:.8rem;"><%= r.get("eff_order") %></td>
            <td>
              <div style="font-weight:600;font-size:.88rem;"><%= esc(r.get("title")) %></div>
            </td>
            <td>
              <% if(isComp==1){ %><span class="chip done">จบแล้ว</span>
              <% }else if("in_progress".equals(st2)){ %><span class="chip progress">กำลังเรียน</span>
              <% }else{ %><span class="chip new">ยังไม่เริ่ม</span>
              <% } %>
            </td>
            <td style="font-size:.82rem;white-space:nowrap;"><%= r.get("start_display") %></td>
            <td style="font-size:.82rem;white-space:nowrap;"><%= r.get("end_display") %></td>
            <td>
              <% if(durDays!=null){ %>
                <span style="font-size:.78rem;font-weight:700;color:var(--sub);background:var(--panel-2);border:1px solid var(--border);border-radius:5px;padding:1px 7px;">
                  <%= durDays==0?"< 1 วัน":durDays+" วัน" %>
                </span>
              <% }else{ %><span style="color:var(--muted);">—</span><% } %>
            </td>
            <td class="text-center">
              <% if(!hasPre){ %><span style="color:var(--muted);font-size:.78rem;">ไม่มี</span>
              <% }else{ %><span style="font-family:var(--font-ui);font-weight:800;color:var(--black);"><%= r.get("pre_score")!=null?r.get("pre_score"):"—" %>%</span>
              <% } %>
            </td>
            <td class="text-center">
              <% if(!hasPost){ %><span style="color:var(--muted);font-size:.78rem;">ไม่มี</span>
              <% }else{ %><span style="font-family:var(--font-ui);font-weight:800;color:var(--green);"><%= r.get("post_score")!=null?r.get("post_score"):"—" %>%</span>
              <% } %>
            </td>
            <td class="text-center">
              <a href="lesson_view.jsp?id=<%= lId %>" class="btn btn-outline btn-xs">เปิด</a>
            </td>
          </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div>

  </main>
</div>

<%@ include file="/common/footer.jsp" %>
