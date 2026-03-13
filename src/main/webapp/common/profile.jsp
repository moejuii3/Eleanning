<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid=(Integer)session.getAttribute("userId");
    String role=getRole(session);
    String error="",success="";
    String fFn="",fEm="",fUn="";
    java.sql.Connection con0=null;
    try {
        con0=getConn();
        java.sql.PreparedStatement ps0=con0.prepareStatement("SELECT username,full_name,email FROM user WHERE user_id=?");
        ps0.setInt(1,uid); java.sql.ResultSet rs0=ps0.executeQuery();
        if(rs0.next()){ fFn=rs0.getString("full_name"); fEm=rs0.getString("email")!=null?rs0.getString("email"):""; fUn=rs0.getString("username"); }
    }catch(Exception ex){}
    finally{if(con0!=null)try{con0.close();}catch(Exception e){}}
    if ("POST".equals(request.getMethod())) {
        String fn  = request.getParameter("full_name")!=null?request.getParameter("full_name").trim():"";
        String em  = request.getParameter("email")!=null?request.getParameter("email").trim():"";
        String opw = request.getParameter("old_password")!=null?request.getParameter("old_password"):"";
        String npw = request.getParameter("new_password")!=null?request.getParameter("new_password"):"";
        String cpw = request.getParameter("confirm_pw")!=null?request.getParameter("confirm_pw"):"";
        if(fn.isEmpty()){ error="กรุณากรอกชื่อ-นามสกุล"; }
        else {
            java.sql.Connection con=null;
            try {
                con=getConn();
                con.prepareStatement("UPDATE user SET full_name='"+fn.replace("'","''")+"',email='"+em.replace("'","''")+"' WHERE user_id="+uid).executeUpdate();
                session.setAttribute("fullName",fn); fFn=fn; fEm=em;
                if(!opw.isEmpty()){
                    java.sql.PreparedStatement cur=con.prepareStatement("SELECT password FROM user WHERE user_id=?");
                    cur.setInt(1,uid); java.sql.ResultSet rs=cur.executeQuery(); rs.next(); String dbPw=rs.getString("password");
                    java.security.MessageDigest md=java.security.MessageDigest.getInstance("MD5");
                    StringBuilder sb=new StringBuilder();
                    for(byte b:md.digest(opw.getBytes("UTF-8"))) sb.append(String.format("%02x",b));
                    if(!sb.toString().equals(dbPw)){ error="รหัสผ่านเดิมไม่ถูกต้อง"; }
                    else if(npw.length()<4){ error="รหัสผ่านใหม่ต้องมีอย่างน้อย 4 ตัวอักษร"; }
                    else if(!npw.equals(cpw)){ error="รหัสผ่านใหม่ไม่ตรงกัน"; }
                    else {
                        StringBuilder sb2=new StringBuilder();
                        for(byte b:md.digest(npw.getBytes("UTF-8"))) sb2.append(String.format("%02x",b));
                        con.prepareStatement("UPDATE user SET password='"+sb2.toString()+"' WHERE user_id="+uid).executeUpdate();
                        success="บันทึกข้อมูลและเปลี่ยนรหัสผ่านสำเร็จ";
                    }
                } else { if(error.isEmpty()) success="บันทึกข้อมูลสำเร็จ"; }
            }catch(Exception ex){error="เกิดข้อผิดพลาด: "+ex.getMessage();}
            finally{if(con!=null)try{con.close();}catch(Exception e){}}
        }
    }
    String pageTitle="โปรไฟล์";
    String dashPath="student".equals(role)?"/student/dashboard.jsp":"teacher".equals(role)||"admin".equals(role)?"/teacher/dashboard.jsp":"/";
%>
<%@ include file="/common/header.jsp" %>

<div class="app-layout">
<main class="app-main" style="max-width:500px;">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Account</div>
      <h2>โปรไฟล์ของฉัน</h2>
      <p>แก้ไขข้อมูลส่วนตัวและเปลี่ยนรหัสผ่าน</p>
    </div>

    <div class="panel" style="margin-bottom:1rem;">
      <div class="panel-body" style="display:flex;align-items:center;gap:1rem;padding:1.25rem;">
        <div style="width:52px;height:52px;border-radius:50%;background:var(--gray-900);color:var(--white);display:flex;align-items:center;justify-content:center;font-family:var(--font-display);font-size:1.1rem;font-weight:800;flex-shrink:0;">
          <%= String.valueOf(fFn.isEmpty()?"U":fFn.charAt(0)).toUpperCase() %>
        </div>
        <div>
          <div style="font-weight:700;font-size:.95rem;"><%= esc(fFn) %></div>
          <div style="font-size:.78rem;color:var(--muted);font-family:var(--font-mono);margin-top:1px;"><%= esc(fUn) %></div>
          <span class="chip" style="margin-top:.35rem;font-size:.67rem;">
            <%= "student".equals(role)?"นักเรียน":"teacher".equals(role)?"ครูผู้สอน":"ผู้ดูแลระบบ" %>
          </span>
        </div>
      </div>
    </div>

    <% if(!error.isEmpty()){ %><div class="alert alert-danger" style="margin-bottom:1rem;"><%= esc(error) %></div><% } %>
    <% if(!success.isEmpty()){ %><div class="alert alert-success" style="margin-bottom:1rem;"><%= esc(success) %></div><% } %>

    <form method="POST">
      <div class="panel">
        <div class="panel-head panel-head-stripe">
          <h5><i data-lucide="user" style="width:14px;height:14px;vertical-align:-2px;margin-right:5px;"></i>ข้อมูลส่วนตัว</h5>
        </div>
        <div class="panel-body" style="display:flex;flex-direction:column;gap:.85rem;">
          <div>
            <label class="form-label">ชื่อ-นามสกุล *</label>
            <input type="text" name="full_name" class="form-control" required value="<%= esc(fFn) %>">
          </div>
          <div>
            <label class="form-label">อีเมล</label>
            <input type="email" name="email" class="form-control" value="<%= esc(fEm) %>" placeholder="example@email.com">
          </div>
        </div>
      </div>

      <div class="panel" style="margin-top:.85rem;">
        <div class="panel-head panel-head-stripe">
          <h5><i data-lucide="lock" style="width:14px;height:14px;vertical-align:-2px;margin-right:5px;"></i>เปลี่ยนรหัสผ่าน <span style="color:var(--muted);font-weight:400;font-size:.78rem;">(ไม่บังคับ)</span></h5>
        </div>
        <div class="panel-body" style="display:flex;flex-direction:column;gap:.85rem;">
          <div>
            <label class="form-label">รหัสผ่านเดิม</label>
            <input type="password" name="old_password" class="form-control" placeholder="ใส่เพื่อเปลี่ยนรหัสผ่าน">
          </div>
          <div>
            <label class="form-label">รหัสผ่านใหม่</label>
            <input type="password" name="new_password" class="form-control" placeholder="••••••••">
          </div>
          <div>
            <label class="form-label">ยืนยันรหัสผ่านใหม่</label>
            <input type="password" name="confirm_pw" class="form-control" placeholder="••••••••">
          </div>
        </div>
      </div>

      <div style="display:flex;gap:.75rem;margin-top:1rem;">
        <button type="submit" class="btn btn-primary"><i data-lucide="save"></i> บันทึก</button>
        <a href="<%= request.getContextPath()+dashPath %>" class="btn btn-outline">ยกเลิก</a>
      </div>
    </form>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
