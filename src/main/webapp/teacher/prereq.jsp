<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role=getRole(session); boolean isAdmin="admin".equals(role);
    if (!"teacher".equals(role)&&!isAdmin) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid=(Integer)session.getAttribute("userId");
    int lid=0; try{lid=Integer.parseInt(request.getParameter("id"));}catch(Exception e){}
    if(lid==0){response.sendRedirect("dashboard.jsp");return;}
    Connection c0=null; Map<String,Object> lesson=null;
    try{
        c0=getConn(); String lsql=isAdmin?"SELECT * FROM lesson WHERE lesson_id=?":"SELECT * FROM lesson WHERE lesson_id=? AND teacher_id=?";
        PreparedStatement lps=c0.prepareStatement(lsql); lps.setInt(1,lid); if(!isAdmin)lps.setInt(2,uid);
        ResultSet lrs=lps.executeQuery(); if(lrs.next()){lesson=new HashMap<>();lesson.put("title",lrs.getString("title"));}
    }catch(Exception e){}finally{if(c0!=null)try{c0.close();}catch(Exception e){}}
    if(lesson==null){response.sendRedirect("dashboard.jsp");return;}
    String msg="";
    if("POST".equals(request.getMethod())){
        String fa=request.getParameter("formAction"); Connection cA=null;
        try{
            cA=getConn();
            if("set_prereqs".equals(fa)){
                PreparedStatement del=cA.prepareStatement("DELETE FROM lesson_prereq WHERE lesson_id=?"); del.setInt(1,lid); del.executeUpdate();
                String[] pids=request.getParameterValues("prereqs");
                if(pids!=null){
                    PreparedStatement ins=cA.prepareStatement("INSERT IGNORE INTO lesson_prereq (lesson_id,prereq_lesson_id) VALUES (?,?)");
                    for(String ps2:pids){ int pid=0; try{pid=Integer.parseInt(ps2);}catch(Exception ex){} if(pid>0&&pid!=lid){ins.setInt(1,lid);ins.setInt(2,pid);ins.executeUpdate();} }
                }
                msg="ok:บันทึกบทบังคับสำเร็จ";
            } else if("clear".equals(fa)){
                PreparedStatement del2=cA.prepareStatement("DELETE FROM lesson_prereq WHERE lesson_id=?"); del2.setInt(1,lid); del2.executeUpdate(); msg="ok:ล้างบทบังคับสำเร็จ";
            }
        }catch(Exception e){msg="err:"+e.getMessage();}
        finally{if(cA!=null)try{cA.close();}catch(Exception e){}}
    }
    Connection c1=null; List<Map<String,Object>> allLessons=new ArrayList<>(); Set<Integer> currentPreqs=new HashSet<>();
    try{
        c1=getConn();
        PreparedStatement alp=c1.prepareStatement("SELECT * FROM lesson WHERE lesson_id!=? AND is_active=1 ORDER BY sort_order,lesson_id"); alp.setInt(1,lid); ResultSet als=alp.executeQuery();
        while(als.next()){ Map<String,Object> r=new HashMap<>(); r.put("lesson_id",als.getInt("lesson_id")); r.put("title",als.getString("title")); r.put("sort_order",als.getInt("sort_order")); allLessons.add(r); }
        PreparedStatement prp=c1.prepareStatement("SELECT prereq_lesson_id FROM lesson_prereq WHERE lesson_id=?"); prp.setInt(1,lid); ResultSet prs=prp.executeQuery();
        while(prs.next()) currentPreqs.add(prs.getInt("prereq_lesson_id"));
    }catch(Exception e){}finally{if(c1!=null)try{c1.close();}catch(Exception e){}}
    boolean msgOk=msg.startsWith("ok:"); boolean msgErr=msg.startsWith("err:");
    String msgText=msgOk||msgErr?msg.substring(3):msg;
    String pageTitle="บทบังคับ";
%>
<%@ include file="/common/header.jsp" %>
<style>
.prereq-item {
  display:flex;align-items:center;gap:.85rem;
  padding:.8rem 1rem;border:1px solid var(--border);
  border-radius:var(--r-sm);background:var(--panel);
  cursor:pointer;transition:all .13s;margin-bottom:.45rem;
}
.prereq-item:hover { border-color:var(--ghost); background:var(--panel-2); }
.prereq-item.selected { border-color:var(--black);background:rgba(0,0,0,.05); }
.prereq-item.selected .prereq-title { color:var(--gray-900); }
.prereq-check { width:16px;height:16px;flex-shrink:0;accent-color:var(--black); }
.prereq-ord { font-size:.68rem;font-weight:700;color:var(--muted);font-family:var(--font-ui);width:24px;text-align:center; }
.prereq-title { font-size:.87rem;font-weight:600;color:var(--ink); }
</style>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Prerequisites</div>
      <h2>กำหนดบทบังคับ</h2>
      <p><%= esc((String)lesson.get("title")) %></p>
    </div>

    <% if(!msgText.isEmpty()){ %>
      <div class="alert alert-<%= msgOk?"success":"danger" %>" style="margin-bottom:1rem;"><%= esc(msgText) %></div>
    <% } %>

    <div style="display:grid;grid-template-columns:1fr 290px;gap:1rem;align-items:start;">

      <div class="panel">
        <div class="panel-head panel-head-stripe">
          <h5>เลือกบทบังคับ</h5>
          <span class="badge bg-primary"><%= currentPreqs.size() %> กำหนดแล้ว</span>
        </div>
        <div class="panel-body">
          <% if(allLessons.isEmpty()){ %>
            <div class="empty-state" style="padding:2rem;"><p>ไม่มีบทเรียนอื่นในระบบ</p></div>
          <% }else{ %>
          <form method="POST" id="prereqForm">
            <input type="hidden" name="formAction" value="set_prereqs">
            <% for(Map<String,Object> al : allLessons){
                 boolean sel=currentPreqs.contains((Integer)al.get("lesson_id"));
                 int ord2=(Integer)al.get("sort_order");
            %>
              <label class="prereq-item <%= sel?"selected":"" %>">
                <input type="checkbox" name="prereqs"
                       value="<%= al.get("lesson_id") %>"
                       class="prereq-check"
                       <%= sel?"checked":"" %>
                       onchange="this.closest('.prereq-item').classList.toggle('selected',this.checked)">
                <span class="prereq-ord"><%= ord2==0?al.get("lesson_id"):ord2 %></span>
                <span class="prereq-title"><%= esc(al.get("title")) %></span>
              </label>
            <% } %>
            <div style="margin-top:1rem;">
              <button type="submit" class="btn btn-primary">บันทึกบทบังคับ</button>
            </div>
          </form>
          <% } %>
        </div>
      </div>

      <div>
        <div class="panel" style="margin-bottom:.85rem;">
          <div class="panel-body" style="font-size:.84rem;color:var(--sub);line-height:1.65;">
            <div style="font-weight:700;color:var(--ink);margin-bottom:.5rem;">บทบังคับคืออะไร?</div>
            นักเรียนต้องผ่าน Post-test ของบทที่เลือกก่อน จึงจะเข้าบทนี้ได้
            ถ้าไม่กำหนด นักเรียนสามารถเรียนได้ทันที
          </div>
        </div>
        <div class="panel">
          <div class="panel-body">
            <form method="POST" onsubmit="return confirm('ล้างบทบังคับทั้งหมด?')">
              <input type="hidden" name="formAction" value="clear">
              <button type="submit" class="btn btn-danger btn-sm" style="width:100%;">ล้างบทบังคับทั้งหมด</button>
            </form>
          </div>
        </div>
      </div>

    </div>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
