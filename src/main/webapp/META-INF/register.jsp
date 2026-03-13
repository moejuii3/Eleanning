<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
  request.setCharacterEncoding("UTF-8");
  if (session.getAttribute("userId") != null) { response.sendRedirect("dashboard.jsp"); return; }
  String err="",ok="",vu="",vf="",ve="";
  if ("POST".equals(request.getMethod())) {
    String u  = request.getParameter("username") != null ? request.getParameter("username").trim():"";
    String f  = request.getParameter("fullname") != null ? request.getParameter("fullname").trim():"";
    String e  = request.getParameter("email")    != null ? request.getParameter("email").trim():"";
    String p  = request.getParameter("password") != null ? request.getParameter("password"):"";
    String p2 = request.getParameter("password2")!= null ? request.getParameter("password2"):"";
    vu=u; vf=f; ve=e;
    if (u.isEmpty()||f.isEmpty()||p.isEmpty()) { err="กรุณากรอกข้อมูลที่จำเป็น"; }
    else if (p.length()<4) { err="รหัสผ่านต้องมีอย่างน้อย 4 ตัวอักษร"; }
    else if (!p.equals(p2)) { err="รหัสผ่านไม่ตรงกัน"; }
    else {
      Connection con=null;
      try {
        con=DBConnection.getConnection();
        PreparedStatement chk=con.prepareStatement("SELECT user_id FROM users WHERE username=?");
        chk.setString(1,u); ResultSet rs=chk.executeQuery();
        if (rs.next()) { err="ชื่อผู้ใช้นี้ถูกใช้งานแล้ว"; }
        else {
          PreparedStatement ins=con.prepareStatement(
            "INSERT INTO users(username,password,fullname,email,role) VALUES(?,?,?,?,'student')");
          ins.setString(1,u); ins.setString(2,p); ins.setString(3,f); ins.setString(4,e);
          ins.executeUpdate();
          ok="สมัครสมาชิกสำเร็จ! กรุณาเข้าสู่ระบบ";
          vu=""; vf=""; ve="";
        }
      } catch(Exception ex){ err="เกิดข้อผิดพลาด: "+ex.getMessage(); }
      finally { if(con!=null) try{con.close();}catch(Exception x){} }
    }
  }
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>สมัครสมาชิก — eLearning</title>
<link rel="stylesheet" href="css/style.css">
</head><body class="auth-bg">
<div class="auth-card fu" style="max-width:440px">
  <div class="auth-top">
    <span class="ico">🎓</span>
    <h1>สมัครสมาชิก</h1>
    <p>สร้างบัญชีใหม่เพื่อเริ่มเรียนได้เลย</p>
  </div>
  <% if(!err.isEmpty()){%><div class="alert al-err">⚠️ <%=err%></div><%}%>
  <% if(!ok.isEmpty()){%><div class="alert al-ok">✅ <%=ok%> <a href="login.jsp" style="color:var(--teal);font-weight:700">เข้าสู่ระบบ →</a></div><%}%>
  <form method="POST">
    <div class="fg">
      <label class="lbl">ชื่อผู้ใช้ *</label>
      <div class="inp-wrap"><span class="inp-ico">👤</span>
        <input class="inp" type="text" name="username" placeholder="ตั้งชื่อผู้ใช้" required value="<%=vu%>">
      </div>
    </div>
    <div class="fg">
      <label class="lbl">ชื่อ-นามสกุล *</label>
      <div class="inp-wrap"><span class="inp-ico">🪪</span>
        <input class="inp" type="text" name="fullname" placeholder="ชื่อจริง-นามสกุล" required value="<%=vf%>">
      </div>
    </div>
    <div class="fg">
      <label class="lbl">อีเมล</label>
      <div class="inp-wrap"><span class="inp-ico">📧</span>
        <input class="inp" type="text" name="email" placeholder="email@example.com (ไม่บังคับ)" value="<%=ve%>">
      </div>
    </div>
    <div class="fg">
      <label class="lbl">รหัสผ่าน *</label>
      <div class="inp-wrap"><span class="inp-ico">🔒</span>
        <input class="inp" type="password" name="password" placeholder="อย่างน้อย 4 ตัวอักษร" required>
      </div>
    </div>
    <div class="fg">
      <label class="lbl">ยืนยันรหัสผ่าน *</label>
      <div class="inp-wrap"><span class="inp-ico">🔑</span>
        <input class="inp" type="password" name="password2" placeholder="กรอกรหัสผ่านอีกครั้ง" required>
      </div>
    </div>
    <button type="submit" class="btn btn-teal btn-blk">สมัครสมาชิก →</button>
  </form>
  <div class="auth-switch">มีบัญชีแล้ว? <a href="login.jsp">เข้าสู่ระบบ</a></div>
</div>
</body></html>
