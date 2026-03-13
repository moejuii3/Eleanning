<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session) || !"admin".equals(getRole(session))) {
        response.sendRedirect(request.getContextPath()+"/login.jsp"); return;
    }
    String msg="";
    if("POST".equals(request.getMethod())){
        String fa=request.getParameter("formAction"); Connection cA=null;
        try {
            cA=getConn();
            if("add_user".equals(fa)){
                String un=request.getParameter("username").trim();
                String fn=request.getParameter("full_name").trim();
                String em=request.getParameter("email")!=null?request.getParameter("email").trim():"";
                String pw=request.getParameter("password");
                String r =request.getParameter("role");
                java.security.MessageDigest md=java.security.MessageDigest.getInstance("MD5");
                StringBuilder sb=new StringBuilder();
                for(byte b:md.digest(pw.getBytes("UTF-8"))) sb.append(String.format("%02x",b));
                PreparedStatement pi=cA.prepareStatement("INSERT INTO user(username,password,full_name,email,role) VALUES(?,?,?,?,?)");
                pi.setString(1,un);pi.setString(2,sb.toString());pi.setString(3,fn);pi.setString(4,em);pi.setString(5,r);
                pi.executeUpdate(); msg="ok:เพิ่มผู้ใช้สำเร็จ";
            } else if("edit_user".equals(fa)){
                int eid=Integer.parseInt(request.getParameter("user_id"));
                String fn=request.getParameter("full_name").trim();
                String em=request.getParameter("email")!=null?request.getParameter("email").trim():"";
                String r =request.getParameter("role");
                int act=Integer.parseInt(request.getParameter("is_active"));
                PreparedStatement pu=cA.prepareStatement("UPDATE user SET full_name=?,email=?,role=?,is_active=? WHERE user_id=?");
                pu.setString(1,fn);pu.setString(2,em);pu.setString(3,r);pu.setInt(4,act);pu.setInt(5,eid); pu.executeUpdate();
                String npw=request.getParameter("new_password");
                if(npw!=null&&!npw.trim().isEmpty()){
                    java.security.MessageDigest md2=java.security.MessageDigest.getInstance("MD5");
                    StringBuilder sb2=new StringBuilder();
                    for(byte b:md2.digest(npw.getBytes("UTF-8"))) sb2.append(String.format("%02x",b));
                    PreparedStatement pwU=cA.prepareStatement("UPDATE user SET password=? WHERE user_id=?");
                    pwU.setString(1,sb2.toString()); pwU.setInt(2,eid); pwU.executeUpdate();
                }
                msg="ok:แก้ไขผู้ใช้สำเร็จ";
            } else if("delete_user".equals(fa)){
                int did=Integer.parseInt(request.getParameter("user_id"));
                if(did==1){ msg="ไม่สามารถลบแอดมินหลักได้"; }
                else {
                    cA.prepareStatement("DELETE FROM user_wrong_question WHERE user_id="+did).executeUpdate();
                    cA.prepareStatement("DELETE FROM user_exam WHERE user_id="+did).executeUpdate();
                    cA.prepareStatement("DELETE FROM user_progress WHERE user_id="+did).executeUpdate();
                    cA.prepareStatement("DELETE FROM user_enroll WHERE user_id="+did).executeUpdate();
                    try{cA.prepareStatement("DELETE FROM user_retake_permission WHERE user_id="+did).executeUpdate();}catch(Exception e2){}
                    PreparedStatement lesQ=cA.prepareStatement("SELECT lesson_id FROM lesson WHERE teacher_id=?");
                    lesQ.setInt(1,did); ResultSet lesR=lesQ.executeQuery();
                    while(lesR.next()){
                        int lid2=lesR.getInt(1);
                        cA.prepareStatement("DELETE FROM user_wrong_question WHERE exam_id IN (SELECT exam_id FROM user_exam WHERE lesson_id="+lid2+")").executeUpdate();
                        cA.prepareStatement("DELETE FROM user_exam WHERE lesson_id="+lid2).executeUpdate();
                        cA.prepareStatement("DELETE FROM user_progress WHERE lesson_id="+lid2).executeUpdate();
                        cA.prepareStatement("DELETE FROM user_enroll WHERE lesson_id="+lid2).executeUpdate();
                        cA.prepareStatement("DELETE FROM lesson_setting WHERE lesson_id="+lid2).executeUpdate();
                        cA.prepareStatement("DELETE FROM lesson_content WHERE lesson_id="+lid2).executeUpdate();
                        cA.prepareStatement("DELETE FROM question WHERE lesson_id="+lid2).executeUpdate();
                    }
                    cA.prepareStatement("DELETE FROM lesson WHERE teacher_id="+did).executeUpdate();
                    cA.prepareStatement("DELETE FROM user WHERE user_id="+did).executeUpdate();
                    msg="ok:ลบผู้ใช้สำเร็จ";
                }
            } else if("toggle_active".equals(fa)){
                int tid=Integer.parseInt(request.getParameter("user_id"));
                cA.prepareStatement("UPDATE user SET is_active=1-is_active WHERE user_id="+tid).executeUpdate();
                msg="ok:เปลี่ยนสถานะสำเร็จ";
            }
        } catch(Exception ex){ msg="err:"+ex.getMessage(); }
        finally{ if(cA!=null)try{cA.close();}catch(Exception e){} }
    }
    Connection c1=null;
    List<Map<String,Object>> users=new ArrayList<>();
    int cntStudent=0,cntTeacher=0,cntAdmin2=0,cntLesson=0;
    try {
        c1=getConn();
        ResultSet rs=c1.prepareStatement("SELECT * FROM user ORDER BY role,full_name").executeQuery();
        while(rs.next()){
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("user_id",  rs.getInt("user_id"));
            row.put("username", rs.getString("username"));
            row.put("full_name",rs.getString("full_name"));
            row.put("email",    rs.getString("email")!=null?rs.getString("email"):"");
            row.put("role",     rs.getString("role"));
            row.put("is_active",rs.getInt("is_active"));
            users.add(row);
            String r2=rs.getString("role");
            if("student".equals(r2))cntStudent++;
            else if("teacher".equals(r2))cntTeacher++;
            else cntAdmin2++;
        }
        ResultSet lr=c1.prepareStatement("SELECT COUNT(*) FROM lesson").executeQuery();
        if(lr.next()) cntLesson=lr.getInt(1);
    }catch(Exception e){}finally{if(c1!=null)try{c1.close();}catch(Exception e){}}
    boolean msgOk=msg.startsWith("ok:"); boolean msgErr=msg.startsWith("err:");
    String msgText=msgOk||msgErr?msg.substring(3):msg;
    String pageTitle="Admin Dashboard";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-row">
        <div>
          <div class="page-hd-eyebrow">Administrator</div>
          <h2>จัดการระบบ</h2>
          <p>เพิ่ม แก้ไข และลบผู้ใช้งานในระบบ</p>
        </div>
        <button class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#addModal" style="align-self:flex-start;margin-top:.5rem;"
                style="align-self:flex-start;margin-top:.5rem;">
          + เพิ่มผู้ใช้
        </button>
      </div>
    </div>

    <% if(!msgText.isEmpty()){ %>
      <div class="alert alert-<%= msgOk?"success":"danger" %>" style="margin-bottom:1rem;"><%= esc(msgText) %></div>
    <% } %>

    <div class="stat-grid" style="grid-template-columns:repeat(auto-fill,minmax(130px,1fr));margin-bottom:1.5rem;">
      <div class="stat-card"><div class="stat-num purple"><%= users.size() %></div><div class="stat-lbl">ผู้ใช้ทั้งหมด</div></div>
      <div class="stat-card"><div class="stat-num green"><%= cntStudent %></div><div class="stat-lbl">นักเรียน</div></div>
      <div class="stat-card"><div class="stat-num amber"><%= cntTeacher %></div><div class="stat-lbl">ครูผู้สอน</div></div>
      <div class="stat-card"><div class="stat-num blue"><%= cntLesson %></div><div class="stat-lbl">บทเรียน</div></div>
    </div>

    <div class="panel">
      <div class="panel-head panel-head-stripe">
        <h5>จัดการผู้ใช้</h5>
        <input type="text" id="srch" class="form-control" placeholder="ค้นหาชื่อ / ชื่อผู้ใช้..."
               style="width:200px;font-size:.82rem;padding:5px 10px;" onkeyup="filterTbl()">
      </div>
      <div class="table-responsive">
        <table class="table mb-0" id="userTbl">
          <thead>
            <tr>
              <th>ID</th>
              <th>ชื่อ-นามสกุล</th>
              <th>ชื่อผู้ใช้</th>
              <th>อีเมล</th>
              <th class="text-center">บทบาท</th>
              <th class="text-center">สถานะ</th>
              <th class="text-center" style="min-width:200px;">จัดการ</th>
            </tr>
          </thead>
          <tbody>
          <% for(Map<String,Object> u : users){
               int uid2=(Integer)u.get("user_id");
               int act=(Integer)u.get("is_active");
               String urole=(String)u.get("role");
               String fn2=((String)u.get("full_name")).replace("\\","\\\\").replace("\"","\\\"").replace("'","\\'");
               String em2=((String)u.get("email")).replace("\\","\\\\").replace("\"","\\\"");
          %>
            <tr>
              <td style="color:var(--muted);font-family:var(--font-ui);font-size:.75rem;font-weight:700;">#<%= uid2 %></td>
              <td style="font-weight:600;font-size:.88rem;"><%= esc(u.get("full_name")) %></td>
              <td style="font-family:var(--font-ui);font-size:.8rem;color:var(--muted);"><%= esc(u.get("username")) %></td>
              <td style="font-size:.82rem;color:var(--muted);">
                <%= ((String)u.get("email")).isEmpty()?"—":esc(u.get("email")) %>
              </td>
              <td class="text-center">
                <span class="badge <%= "student".equals(urole)?"bg-success":"teacher".equals(urole)?"bg-warning":"bg-danger" %>">
                  <%= "student".equals(urole)?"นักเรียน":"teacher".equals(urole)?"ครู":"แอดมิน" %>
                </span>
              </td>
              <td class="text-center">
                <span class="badge <%= act==1?"bg-success":"bg-secondary" %>">
                  <%= act==1?"เปิด":"ปิด" %>
                </span>
              </td>
              <td class="text-center">
                <div style="display:flex;gap:4px;justify-content:center;flex-wrap:wrap;">
                  <button class="btn btn-ghost btn-xs"
                    onclick="openEdit(<%= uid2 %>,'<%= esc(u.get("username")) %>','<%= fn2 %>','<%= em2 %>','<%= urole %>',<%= act %>)">
                    แก้ไข
                  </button>
                  <form method="POST" style="display:inline;" onsubmit="return confirm('เปลี่ยนสถานะ?')">
                    <input type="hidden" name="formAction" value="toggle_active">
                    <input type="hidden" name="user_id" value="<%= uid2 %>">
                    <button class="btn btn-ghost btn-xs" type="submit"><%= act==1?"ปิด":"เปิด" %></button>
                  </form>
                  <% if(uid2!=1){ %>
                  <form method="POST" style="display:inline;"
                        onsubmit="return confirm('ลบผู้ใช้ <%= fn2 %>?')">
                    <input type="hidden" name="formAction" value="delete_user">
                    <input type="hidden" name="user_id" value="<%= uid2 %>">
                    <button class="btn btn-danger btn-xs" type="submit">ลบ</button>
                  </form>
                  <% } %>
                </div>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div>
  </main>
</div>

<!-- ADD MODAL -->
<div class="modal fade" id="addModal" tabindex="-1">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">เพิ่มผู้ใช้ใหม่</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <form method="POST">
        <input type="hidden" name="formAction" value="add_user">
        <div class="modal-body" style="display:flex;flex-direction:column;gap:.85rem;">
          <div><label class="form-label">ชื่อ-นามสกุล <span style="color:var(--red);">*</span></label>
            <input type="text" name="full_name" class="form-control" required placeholder="ชื่อ นามสกุล"></div>
          <div><label class="form-label">ชื่อผู้ใช้ <span style="color:var(--red);">*</span></label>
            <input type="text" name="username" class="form-control" required placeholder="ไม่มีช่องว่าง ตัวอักษรภาษาอังกฤษ"></div>
          <div><label class="form-label">อีเมล</label>
            <input type="email" name="email" class="form-control" placeholder="example@email.com"></div>
          <div><label class="form-label">รหัสผ่าน <span style="color:var(--red);">*</span></label>
            <input type="password" name="password" class="form-control" required placeholder="••••••••"></div>
          <div><label class="form-label">บทบาท</label>
            <select name="role" class="form-select">
              <option value="student">นักเรียน</option>
              <option value="teacher">ครูผู้สอน</option>
              <option value="admin">แอดมิน</option>
            </select></div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-outline" data-bs-dismiss="modal">ยกเลิก</button>
          <button type="submit" class="btn btn-primary">เพิ่มผู้ใช้</button>
        </div>
      </form>
    </div>
  </div>
</div>

<!-- EDIT MODAL -->
<div class="modal fade" id="editModal" tabindex="-1">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">แก้ไขผู้ใช้</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <form method="POST">
        <input type="hidden" name="formAction" value="edit_user">
        <input type="hidden" name="user_id" id="eu_id">
        <div class="modal-body" style="display:flex;flex-direction:column;gap:.85rem;">
          <div><label class="form-label">ชื่อผู้ใช้</label>
            <input id="eu_un" class="form-control" style="background:var(--panel-2);color:var(--muted);" disabled></div>
          <div><label class="form-label">ชื่อ-นามสกุล <span style="color:var(--red);">*</span></label>
            <input type="text" name="full_name" id="eu_fn" class="form-control" required></div>
          <div><label class="form-label">อีเมล</label>
            <input type="email" name="email" id="eu_em" class="form-control"></div>
          <div><label class="form-label">บทบาท</label>
            <select name="role" id="eu_role" class="form-select">
              <option value="student">นักเรียน</option>
              <option value="teacher">ครูผู้สอน</option>
              <option value="admin">แอดมิน</option>
            </select></div>
          <div><label class="form-label">สถานะ</label>
            <select name="is_active" id="eu_act" class="form-select">
              <option value="1">เปิดใช้งาน</option>
              <option value="0">ปิดใช้งาน</option>
            </select></div>
          <div><label class="form-label">รหัสผ่านใหม่ <span style="font-weight:400;color:var(--muted);font-size:.8rem;">(เว้นว่างถ้าไม่เปลี่ยน)</span></label>
            <input type="password" name="new_password" class="form-control" placeholder="••••••••"></div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-outline" data-bs-dismiss="modal">ยกเลิก</button>
          <button type="submit" class="btn btn-primary">บันทึกการแก้ไข</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script>
function openEdit(uid,un,fn,em,role,act){
  document.getElementById('eu_id').value=uid;
  document.getElementById('eu_un').value=un;
  document.getElementById('eu_fn').value=fn;
  document.getElementById('eu_em').value=em;
  document.getElementById('eu_role').value=role;
  document.getElementById('eu_act').value=act;
  new bootstrap.Modal(document.getElementById('editModal')).show();
}
function filterTbl(){
  const q=document.getElementById('srch').value.toLowerCase();
  document.querySelectorAll('#userTbl tbody tr').forEach(r=>{
    r.style.display=r.textContent.toLowerCase().includes(q)?'':'none';
  });
}
</script>

<%@ include file="/common/footer.jsp" %>
