<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="/common/db.jsp" %>
<%
    if (isLoggedIn(session)) { response.sendRedirect("index.jsp"); return; }
    String error="",success="",fUsername="",fFullname="",fEmail="",fRole="student";
    if ("POST".equals(request.getMethod())) {
        fUsername = request.getParameter("username")!=null?request.getParameter("username").trim():"";
        fFullname = request.getParameter("full_name")!=null?request.getParameter("full_name").trim():"";
        fEmail    = request.getParameter("email")!=null?request.getParameter("email").trim():"";
        fRole     = request.getParameter("role")!=null?request.getParameter("role"):"student";
        String pw  = request.getParameter("password")!=null?request.getParameter("password"):"";
        String pw2 = request.getParameter("confirm_password")!=null?request.getParameter("confirm_password"):"";
        if(!fRole.equals("student")&&!fRole.equals("teacher")) fRole="student";
        if(fUsername.length()<4) error="ชื่อผู้ใช้ต้องมีอย่างน้อย 4 ตัวอักษร";
        else if(pw.length()<4) error="รหัสผ่านต้องมีอย่างน้อย 4 ตัวอักษร";
        else if(!pw.equals(pw2)) error="รหัสผ่านไม่ตรงกัน";
        else if(fFullname.isEmpty()) error="กรุณากรอกชื่อ-นามสกุล";
        else {
            java.sql.Connection con=null;
            try {
                con=getConn();
                java.sql.PreparedStatement chk=con.prepareStatement("SELECT user_id FROM user WHERE username=?");
                chk.setString(1,fUsername);
                if(chk.executeQuery().next()){ error="ชื่อผู้ใช้นี้มีอยู่แล้ว"; }
                else {
                    java.security.MessageDigest md=java.security.MessageDigest.getInstance("MD5");
                    StringBuilder sb=new StringBuilder();
                    for(byte b:md.digest(pw.getBytes("UTF-8"))) sb.append(String.format("%02x",b));
                    java.sql.PreparedStatement ins=con.prepareStatement(
                        "INSERT INTO user (username,password,full_name,email,role) VALUES (?,?,?,?,?)");
                    ins.setString(1,fUsername); ins.setString(2,sb.toString());
                    ins.setString(3,fFullname); ins.setString(4,fEmail); ins.setString(5,fRole);
                    ins.executeUpdate();
                    success="สมัครสมาชิกสำเร็จ กรุณาเข้าสู่ระบบ";
                    fUsername=""; fFullname=""; fEmail=""; fRole="student";
                }
            } catch(Exception ex){ error="เกิดข้อผิดพลาด: "+ex.getMessage(); }
            finally{ if(con!=null)try{con.close();}catch(Exception e){} }
        }
    }
%>
<!DOCTYPE html>
<html lang="th">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>สมัครสมาชิก — EduLearn</title>
<link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;700;800&family=DM+Sans:wght@400;500;600&family=Noto+Sans+Thai:wght@400;500;600&display=swap" rel="stylesheet">
<style>
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
body{font-family:'DM Sans','Noto Sans Thai',sans-serif;background:#fafafa;color:#0c0c0c;min-height:100vh;display:flex;flex-direction:column;}
.auth-wrap{flex:1;display:flex;align-items:center;justify-content:center;padding:2rem 1rem;}
.auth-card{background:#fff;border:1.5px solid #e5e5e5;border-radius:12px;width:100%;max-width:400px;overflow:hidden;}
.auth-top{background:#0c0c0c;padding:1.5rem 2rem 1.25rem;}
.auth-mark{display:flex;align-items:center;gap:8px;margin-bottom:1rem;}
.mark-box{width:26px;height:26px;background:#fff;border-radius:4px;display:flex;align-items:center;justify-content:center;font-family:'Syne',sans-serif;font-size:.55rem;font-weight:800;color:#0c0c0c;}
.mark-name{font-family:'Syne',sans-serif;font-size:.9rem;font-weight:800;color:#fff;letter-spacing:-.03em;}
.auth-top h2{font-family:'Syne',sans-serif;font-size:1.25rem;font-weight:800;color:#fff;letter-spacing:-.04em;margin:0 0 .15rem;}
.auth-top p{font-size:.78rem;color:rgba(255,255,255,.5);margin:0;}
.auth-body{padding:1.4rem 2rem;}
.f-row{margin-bottom:.85rem;}
.f-lbl{display:block;font-size:.76rem;font-weight:600;color:#404040;margin-bottom:.28rem;}
.f-inp,.f-sel{width:100%;border:1.5px solid #e5e5e5;border-radius:5px;padding:.48rem .7rem;font-size:.84rem;font-family:inherit;background:#fff;color:#0c0c0c;transition:border-color .12s;}
.f-inp:focus,.f-sel:focus{border-color:#0c0c0c;outline:none;box-shadow:0 0 0 2px rgba(0,0,0,.07);}
.f-inp::placeholder{color:#a3a3a3;}
.msg-box{border-radius:5px;padding:.52rem .75rem;font-size:.78rem;margin-bottom:.85rem;display:flex;align-items:center;gap:.5rem;border:1.5px solid;}
.msg-err{background:#fef2f2;border-color:rgba(220,38,38,.25);color:#dc2626;}
.msg-ok{background:#f0fdf4;border-color:rgba(22,163,74,.25);color:#16a34a;}
.btn-reg{width:100%;background:#0c0c0c;color:#fff;border:none;border-radius:5px;padding:.6rem;font-size:.86rem;font-weight:700;font-family:'Syne',sans-serif;letter-spacing:-.01em;cursor:pointer;transition:background .12s;}
.btn-reg:hover{background:#262626;}
.auth-foot{padding:.8rem 2rem 1.1rem;text-align:center;}
.auth-foot a{font-size:.78rem;color:#737373;font-weight:500;text-decoration:none;}
.auth-foot a:hover{color:#0c0c0c;text-decoration:underline;}
footer{border-top:1.5px solid #e5e5e5;padding:.85rem 2rem;display:flex;justify-content:space-between;background:#fff;}
footer span{font-size:.72rem;color:#a3a3a3;}
footer .ft-brand{font-family:'Syne',sans-serif;font-weight:800;font-size:.78rem;color:#0c0c0c;letter-spacing:-.02em;}
</style>
</head>
<body>
<div class="auth-wrap">
  <div class="auth-card">
    <div class="auth-top">
      <div class="auth-mark">
        <div class="mark-box">EL</div>
        <span class="mark-name">EduLearn</span>
      </div>
      <h2>สมัครสมาชิก</h2>
      <p>สร้างบัญชีใหม่เพื่อเริ่มเรียน</p>
    </div>
    <div class="auth-body">
      <% if(!error.isEmpty()){ %>
        <div class="msg-box msg-err"><%= esc(error) %></div>
      <% } %>
      <% if(!success.isEmpty()){ %>
        <div class="msg-box msg-ok"><%= esc(success) %></div>
      <% } %>
      <form method="POST">
        <div class="f-row">
          <label class="f-lbl">ชื่อ-นามสกุล *</label>
          <input type="text" name="full_name" class="f-inp" value="<%= esc(fFullname) %>" placeholder="ชื่อ นามสกุล" required>
        </div>
        <div class="f-row">
          <label class="f-lbl">ชื่อผู้ใช้ *</label>
          <input type="text" name="username" class="f-inp" value="<%= esc(fUsername) %>" placeholder="อย่างน้อย 4 ตัวอักษร" required>
        </div>
        <div class="f-row">
          <label class="f-lbl">อีเมล</label>
          <input type="email" name="email" class="f-inp" value="<%= esc(fEmail) %>" placeholder="example@email.com">
        </div>
        <div class="f-row">
          <label class="f-lbl">รหัสผ่าน *</label>
          <input type="password" name="password" class="f-inp" placeholder="อย่างน้อย 4 ตัวอักษร" required>
        </div>
        <div class="f-row">
          <label class="f-lbl">ยืนยันรหัสผ่าน *</label>
          <input type="password" name="confirm_password" class="f-inp" placeholder="••••••••" required>
        </div>
        <div class="f-row" style="margin-bottom:1.1rem;">
          <label class="f-lbl">บทบาท</label>
          <select name="role" class="f-sel">
            <option value="student" <%= "student".equals(fRole)?"selected":"" %>>นักเรียน</option>
            <option value="teacher" <%= "teacher".equals(fRole)?"selected":"" %>>ครูผู้สอน</option>
          </select>
        </div>
        <button type="submit" class="btn-reg">สมัครสมาชิก</button>
      </form>
    </div>
    <div class="auth-foot">
      มีบัญชีแล้ว? <a href="<%= request.getContextPath() %>/login.jsp">เข้าสู่ระบบ</a>
    </div>
  </div>
</div>
<footer>
  <span class="ft-brand">EduLearn</span>
  <span>&copy; 2026 ระบบจัดการเรียนรู้ออนไลน์</span>
</footer>
</body>
</html>
