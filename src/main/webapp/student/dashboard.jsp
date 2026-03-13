<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"student".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    int uid = (Integer) session.getAttribute("userId");

    Connection con = null;
    List<Map<String,Object>> lessons = new ArrayList<>();
    Set<Integer> completedIds = new HashSet<>();
    int totalEnrolled=0, totalCompleted=0;

    try {
        con = getConn();

        // ── บทเรียนที่ผ่านแล้ว ──
        PreparedStatement cps = con.prepareStatement(
            "SELECT lesson_id FROM user_progress WHERE user_id=? AND is_completed=1");
        cps.setInt(1,uid); ResultSet crs=cps.executeQuery();
        while(crs.next()) completedIds.add(crs.getInt("lesson_id"));

        // ── รายการบทเรียนที่ลงทะเบียน ──
        PreparedStatement ps = con.prepareStatement(
            "SELECT l.lesson_id, l.title, l.description, " +
            "  CASE WHEN l.sort_order=0 THEN l.lesson_id ELSE l.sort_order END as eff_order, " +
            "  up.status, up.is_completed " +
            "FROM lesson l " +
            "JOIN user_enroll ue ON ue.lesson_id=l.lesson_id AND ue.user_id=? " +
            "LEFT JOIN user_progress up ON up.lesson_id=l.lesson_id AND up.user_id=? " +
            "WHERE l.is_active=1 ORDER BY eff_order, l.lesson_id");
        ps.setInt(1,uid); ps.setInt(2,uid);
        ResultSet rs = ps.executeQuery();

        while(rs.next()){
            Map<String,Object> row = new LinkedHashMap<>();
            int lessonId = rs.getInt("lesson_id");
            row.put("lesson_id",   lessonId);
            row.put("title",       rs.getString("title"));
            row.put("description", rs.getString("description")!=null?rs.getString("description"):"");
            row.put("eff_order",   rs.getInt("eff_order"));
            row.put("status",      rs.getString("status")!=null?rs.getString("status"):"");
            int isComp = rs.getInt("is_completed");
            row.put("is_completed", isComp);

            // ── prerequisite check ──
            PreparedStatement pp = con.prepareStatement(
                "SELECT l2.title as ptitle FROM lesson_prereq lp " +
                "JOIN lesson l2 ON l2.lesson_id=lp.prereq_lesson_id " +
                "WHERE lp.lesson_id=? AND lp.prereq_lesson_id NOT IN (" +
                "  SELECT lesson_id FROM user_progress WHERE user_id=? AND is_completed=1)");
            pp.setInt(1,lessonId); pp.setInt(2,uid);
            ResultSet pr=pp.executeQuery();
            boolean locked=false; List<String> missing=new ArrayList<>();
            while(pr.next()){ locked=true; missing.add(pr.getString("ptitle")); }
            row.put("locked",  locked);
            row.put("missing", missing);

            // ── lesson_setting: จำนวนข้อ ──
            int preCount=0, duringCount=0, postCount=0, passingScore=60;
            boolean allowRetake=true;
            PreparedStatement sps = con.prepareStatement(
                "SELECT passing_score,pre_test_count,during_test_count,post_test_count,allow_retake FROM lesson_setting WHERE lesson_id=?");
            sps.setInt(1,lessonId); ResultSet sr=sps.executeQuery();
            if(sr.next()){
                passingScore=sr.getInt("passing_score"); if(passingScore==0)passingScore=60;
                preCount=sr.getInt("pre_test_count"); if(preCount==0)preCount=5;
                duringCount=sr.getInt("during_test_count"); if(duringCount==0)duringCount=5;
                postCount=sr.getInt("post_test_count"); if(postCount==0)postCount=5;
                allowRetake=sr.getInt("allow_retake")==1;
            }

            // ── นับจำนวนข้อจริงในคลัง (ไม่เกินที่ setting กำหนด) ──
            PreparedStatement qpc = con.prepareStatement(
                "SELECT exam_type, COUNT(*) as cnt FROM question WHERE lesson_id=? GROUP BY exam_type");
            qpc.setInt(1,lessonId); ResultSet qpcr=qpc.executeQuery();
            int prePool=0, duringPool=0, postPool=0;
            while(qpcr.next()){
                String et=qpcr.getString("exam_type"); int cnt=qpcr.getInt("cnt");
                if("pre".equals(et))prePool=cnt;
                else if("during".equals(et))duringPool=cnt;
                else if("post".equals(et))postPool=cnt;
            }
            // จำนวนข้อจริง = น้อยกว่าของ setting กับ pool
            int preQ    = prePool>0    ? Math.min(preCount,prePool)    : 0;
            int duringQ = duringPool>0 ? Math.min(duringCount,duringPool) : 0;
            int postQ   = postPool>0   ? Math.min(postCount,postPool)  : 0;

            row.put("preQ",       preQ);
            row.put("duringQ",    duringQ);
            row.put("postQ",      postQ);
            row.put("passingScore", passingScore);
            row.put("allowRetake",  allowRetake);

            // ── นับครั้งที่ทำและคะแนนล่าสุด ──
            PreparedStatement aps = con.prepareStatement(
                "SELECT exam_type, COUNT(*) as attempts, " +
                "  MAX(score) as best_score, MAX(total_questions) as total_q, " +
                "  (SELECT score FROM user_exam WHERE user_id=? AND lesson_id=? AND exam_type=ue.exam_type ORDER BY taken_at DESC LIMIT 1) as last_score " +
                "FROM user_exam ue WHERE user_id=? AND lesson_id=? GROUP BY exam_type");
            aps.setInt(1,uid); aps.setInt(2,lessonId); aps.setInt(3,uid); aps.setInt(4,lessonId);
            ResultSet apr=aps.executeQuery();
            int preAttempts=0, duringAttempts=0, postAttempts=0;
            int preLastScore=0, preLastTotal=0, postLastScore=0, postLastTotal=0;
            while(apr.next()){
                String et=apr.getString("exam_type"); int att=apr.getInt("attempts");
                if("pre".equals(et)){
                    preAttempts=att;
                    preLastScore=apr.getInt("last_score"); preLastTotal=apr.getInt("total_q");
                } else if("during".equals(et)){
                    duringAttempts=att;
                } else if("post".equals(et)){
                    postAttempts=att;
                    postLastScore=apr.getInt("last_score"); postLastTotal=apr.getInt("total_q");
                }
            }
            row.put("preAttempts",    preAttempts);
            row.put("duringAttempts", duringAttempts);
            row.put("postAttempts",   postAttempts);
            row.put("preLastScore",   preLastScore);
            row.put("preLastTotal",   preLastTotal);
            row.put("postLastScore",  postLastScore);
            row.put("postLastTotal",  postLastTotal);

            // ── ต้องทำ Pre-test ก่อนเรียน ──
            // กฏ: ถ้ามีข้อ pre ในคลัง และยังไม่ได้ทำ → ล็อกเนื้อหา
            boolean needPreFirst = (prePool>0) && (preAttempts==0);
            row.put("needPreFirst", needPreFirst);

            lessons.add(row);
        }
        totalEnrolled  = lessons.size();
        totalCompleted = (int)lessons.stream().filter(l->Integer.valueOf(1).equals(l.get("is_completed"))).count();
    } catch(Exception ex){ out.print("DB Error: "+ex.getMessage()); }
    finally{ if(con!=null)try{con.close();}catch(Exception e){} }

    int totalInProgress = (int)lessons.stream()
        .filter(l->Integer.valueOf(0).equals(l.get("is_completed")) && !"".equals(l.get("status")) && !(Boolean)l.get("locked"))
        .count();
    int pct = totalEnrolled>0 ? Math.round((float)totalCompleted/totalEnrolled*100) : 0;
    String pageTitle = "แดชบอร์ด";
%>
<%@ include file="/common/header.jsp" %>
<style>
/* ── Filter Buttons ── */
.stat-card-btn { cursor:pointer;user-select:none;transition:all .15s; }
.stat-card-btn:hover { border-color:var(--ghost)!important;box-shadow:var(--shadow-sm); }
.stat-card-btn.active { border-color:var(--black)!important;background:rgba(0,0,0,.05)!important; }
.stat-card-btn.active .stat-num { color:var(--black)!important; }
.stat-card-btn.active .stat-lbl { color:var(--sub)!important; }

/* ── Lesson Card ── */
.lc { border:1.5px solid var(--border);border-radius:var(--r-lg);background:var(--panel);overflow:hidden;transition:border-color .15s,box-shadow .15s;display:flex;flex-direction:column; }
.lc:hover { border-color:var(--ghost);box-shadow:var(--shadow-sm); }
.lc.done  { border-color:rgba(22,163,74,.25); }
.lc.locked-card { opacity:.75; }
.lc-top   { height:3px;background:var(--black); }
.lc.done .lc-top    { background:var(--green); }
.lc.locked-card .lc-top { background:var(--ghost); }
.lc-body  { padding:.95rem 1rem .6rem;flex:1; }
.lc-ord   { font-family:var(--font-ui);font-size:.6rem;font-weight:800;text-transform:uppercase;letter-spacing:.1em;color:var(--muted);margin-bottom:.25rem; }
.lc-title { font-weight:700;font-size:.9rem;color:var(--ink);line-height:1.35;margin-bottom:.35rem; }
.lc-desc  { font-size:.78rem;color:var(--muted);line-height:1.5;margin-bottom:.5rem; }

/* ── Exam Indicators ── */
.exam-indicators { display:flex;gap:5px;flex-wrap:wrap;margin-bottom:.6rem; }
.ei {
  display:inline-flex;align-items:center;gap:3px;
  font-family:var(--font-ui);font-size:.67rem;font-weight:700;
  padding:2px 7px;border-radius:4px;
  border:1px solid var(--border);background:var(--panel-2);color:var(--muted);
}
.ei.done  { background:var(--green-bg);color:var(--green);border-color:rgba(22,163,74,.2); }
.ei.pending { background:var(--amber-bg);color:var(--amber);border-color:rgba(217,119,6,.2); }
.ei.locked-ei { background:transparent;color:var(--ghost); }

.lc-foot  { padding:.6rem 1rem .85rem;border-top:1px solid var(--border-l);display:flex;align-items:center;gap:.5rem;flex-wrap:wrap; }
.missing-tag { font-size:.72rem;color:var(--red);background:var(--red-bg);border-radius:4px;padding:3px 8px;display:inline-block;margin-bottom:.4rem; }
.score-tag { font-size:.72rem;font-family:var(--font-ui);font-weight:800;color:var(--muted); }
.score-tag.pass { color:var(--green); }
.score-tag.fail { color:var(--red); }

/* ── Grid ── */
#lesson-grid { display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:.85rem; }
.lc.hidden { display:none; }
</style>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-row">
        <div>
          <div class="page-hd-eyebrow">Student Dashboard</div>
          <h2>สวัสดี, <%= esc(session.getAttribute("fullName")) %></h2>
          <p>ติดตามความก้าวหน้าและเริ่มเรียนบทเรียนต่อได้เลย</p>
        </div>
        <a href="courses.jsp" class="btn btn-primary btn-sm" style="align-self:flex-start;margin-top:.5rem;">
          ลงทะเบียนบทเรียน
        </a>
      </div>
    </div>

    <%-- Progress Bar --%>
    <% if(totalEnrolled > 0){ %>
    <div class="panel" style="margin-bottom:1.25rem;">
      <div class="panel-body" style="padding:.9rem 1.1rem;">
        <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:.5rem;">
          <span style="font-size:.82rem;font-weight:700;color:var(--sub);">ความก้าวหน้าโดยรวม</span>
          <span style="font-family:var(--font-ui);font-size:.82rem;font-weight:800;color:<%= pct==100?"var(--green)":"var(--black)" %>;">
            <%= pct %>%
          </span>
        </div>
        <div class="prog-wrap"><div class="prog-fill <%= pct==100?"green":"" %>" style="width:<%= pct %>%;"></div></div>
        <div style="font-size:.73rem;color:var(--muted);margin-top:.4rem;">
          ผ่านแล้ว <%= totalCompleted %> จาก <%= totalEnrolled %> บทเรียน
        </div>
      </div>
    </div>
    <% } %>

    <%-- Filter Stats --%>
    <div class="stat-grid" style="grid-template-columns:repeat(3,1fr);margin-bottom:1.25rem;">
      <div class="stat-card stat-card-btn active" id="filter-all" onclick="setFilter('all')">
        <div class="stat-num purple"><%= totalEnrolled %></div>
        <div class="stat-lbl">บทเรียนทั้งหมด</div>
      </div>
      <div class="stat-card stat-card-btn" id="filter-inprog" onclick="setFilter('inprog')">
        <div class="stat-num amber"><%= totalInProgress %></div>
        <div class="stat-lbl">กำลังเรียน</div>
      </div>
      <div class="stat-card stat-card-btn" id="filter-done" onclick="setFilter('done')">
        <div class="stat-num green"><%= totalCompleted %></div>
        <div class="stat-lbl">เรียนจบแล้ว</div>
      </div>
    </div>

    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:.9rem;">
      <h5 style="font-family:var(--font-ui);font-size:.95rem;font-weight:700;margin:0;color:var(--ink);">บทเรียนของฉัน</h5>
      <a href="courses.jsp" style="font-size:.78rem;color:var(--muted);font-weight:600;">ดูทั้งหมด</a>
    </div>

    <% if(lessons.isEmpty()){ %>
      <div class="panel">
        <div class="empty-state">
          <p style="font-size:.94rem;font-weight:700;color:var(--sub);margin-bottom:.35rem;">ยังไม่ได้ลงทะเบียนบทเรียน</p>
          <p>เลือกบทเรียนที่สนใจและเริ่มเรียนได้เลย</p>
          <a href="courses.jsp" class="btn btn-primary btn-sm" style="margin-top:1rem;">เลือกบทเรียน</a>
        </div>
      </div>
    <% } else { %>

    <div id="lesson-grid">
    <% for(Map<String,Object> l : lessons){
         int lessonId  = (Integer)l.get("lesson_id");
         boolean locked= (Boolean)l.get("locked");
         int isComp    = (Integer)l.get("is_completed");
         String status = (String) l.get("status");
         int effOrd    = (Integer)l.get("eff_order");
         List<String> miss = (List<String>)l.get("missing");
         boolean needPre = (Boolean)l.get("needPreFirst");
         boolean allowRetake = (Boolean)l.get("allowRetake");

         int preQ    = (Integer)l.get("preQ");
         int duringQ = (Integer)l.get("duringQ");
         int postQ   = (Integer)l.get("postQ");
         int passScore = (Integer)l.get("passingScore");
         int preAtt  = (Integer)l.get("preAttempts");
         int durAtt  = (Integer)l.get("duringAttempts");
         int postAtt = (Integer)l.get("postAttempts");
         int preLS   = (Integer)l.get("preLastScore");
         int preLT   = (Integer)l.get("preLastTotal");
         int postLS  = (Integer)l.get("postLastScore");
         int postLT  = (Integer)l.get("postLastTotal");
         int prePct  = preLT>0 ? Math.round((float)preLS/preLT*100) : 0;
         int postPct = postLT>0 ? Math.round((float)postLS/postLT*100) : 0;

         // filter tag
         String filterTag = isComp==1 ? "done" : (!"".equals(status)&&!locked) ? "inprog" : "other";

         // card modifier class
         String cardCls = isComp==1 ? "done" : locked ? "locked-card" : "";
    %>
    <div class="lc <%= cardCls %>" data-filter="<%= filterTag %>">
      <div class="lc-top"></div>
      <div class="lc-body">
        <div class="lc-ord">บทที่ <%= effOrd %></div>
        <div class="lc-title"><%= esc((String)l.get("title")) %></div>
        <%
          String desc = (String)l.get("description");
          if(!desc.isEmpty()){
            String shortD = desc.length()>80?desc.substring(0,80)+"…":desc;
        %>
        <div class="lc-desc"><%= esc(shortD) %></div>
        <% } %>

        <%-- Locked: prerequisite missing --%>
        <% if(locked && !miss.isEmpty()){ %>
          <div class="missing-tag">ต้องผ่าน: <%= esc(String.join(", ", miss)) %></div>
        <% } %>

        <%-- Exam Indicators --%>
        <div class="exam-indicators">
          <% if(preQ>0){ %>
            <span class="ei <%= preAtt>0?"done":"pending" %>">
              Pre <%= preQ %>ข้อ<% if(preAtt>0){ %> &middot; <%= prePct %>%<% } %>
            </span>
          <% } %>
          <% if(duringQ>0){ %>
            <span class="ei <%= durAtt>0?"done":"" %> <%= locked||needPre?"locked-ei":"" %>">
              During <%= duringQ %>ข้อ<% if(durAtt>0){ %> &middot; ทำแล้ว<% } %>
            </span>
          <% } %>
          <% if(postQ>0){ %>
            <span class="ei <%= postAtt>0?"done":"" %> <%= locked||needPre?"locked-ei":"" %>">
              Post <%= postQ %>ข้อ<% if(postAtt>0){ %> &middot; <%= postPct %>%<% } %>
            </span>
          <% } %>
          <% if(preQ==0 && duringQ==0 && postQ==0){ %>
            <span class="ei">ยังไม่มีข้อสอบ</span>
          <% } %>
        </div>

        <%-- Pass score --%>
        <div style="font-size:.72rem;color:var(--muted);">เกณฑ์ผ่าน <%= passScore %>%</div>
      </div>

      <div class="lc-foot">
        <% if(locked){ %>
          <span class="chip locked" style="font-size:.72rem;">ล็อก</span>
        <% } else if(isComp==1){ %>
          <span class="chip done" style="font-size:.72rem;">จบแล้ว</span>
          <% if(postAtt>0){ %>
            <span class="score-tag <%= postPct>=passScore?"pass":"fail" %>" style="margin-left:auto;">Post <%= postPct %>%</span>
          <% } %>
          <% if(allowRetake){ %>
          <a href="lesson_view.jsp?id=<%= lessonId %>" class="btn btn-outline btn-xs" style="margin-left:auto;">ทบทวน</a>
          <% } %>
        <% } else if(needPre){ %>
          <%-- ต้องทำ Pre-test ก่อน --%>
          <span class="chip progress" style="font-size:.72rem;">ทำ Pre-test ก่อน</span>
          <a href="exam.jsp?lesson_id=<%= lessonId %>&type=pre" class="btn btn-primary btn-xs" style="margin-left:auto;">
            ทำ Pre-test
          </a>
        <% } else { %>
          <span class="chip <%= "in_progress".equals(status)||"in-progress".equals(status)?"progress":"new" %>" style="font-size:.72rem;">
            <%= "in_progress".equals(status)||"in-progress".equals(status)?"กำลังเรียน":"ยังไม่เริ่ม" %>
          </span>
          <a href="lesson_view.jsp?id=<%= lessonId %>" class="btn btn-primary btn-xs" style="margin-left:auto;">
            <%= "in_progress".equals(status)||"in-progress".equals(status)?"เรียนต่อ":"เริ่มเรียน" %>
          </a>
        <% } %>
      </div>
    </div>
    <% } %>
    </div>

    <% } %>
  </main>
</div>

<script>
function setFilter(f) {
  document.querySelectorAll('.stat-card-btn').forEach(c=>c.classList.remove('active'));
  document.getElementById('filter-'+f).classList.add('active');
  document.querySelectorAll('#lesson-grid .lc').forEach(card=>{
    const tag = card.dataset.filter;
    let show = false;
    if(f==='all')    show = true;
    if(f==='inprog') show = (tag==='inprog');
    if(f==='done')   show = (tag==='done');
    card.classList.toggle('hidden', !show);
  });
}
</script>

<%@ include file="/common/footer.jsp" %>
