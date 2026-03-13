<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if ("1".equals(request.getParameter("logout"))) {
        session.invalidate();
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    if (isLoggedIn(session)) {
        String r = getRole(session);
        response.sendRedirect(request.getContextPath() +
            ("teacher".equals(r)||"admin".equals(r)?"/teacher/dashboard.jsp":"/student/dashboard.jsp"));
        return;
    }
    String errMsg = "";
    if ("POST".equals(request.getMethod())) {
        String uname = request.getParameter("username");
        String pass  = request.getParameter("password");
        Connection c = null;
        try {
            c = getConn();
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("MD5");
            byte[] hash = md.digest(pass.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) sb.append(String.format("%02x", b));
            PreparedStatement ps = c.prepareStatement(
                "SELECT * FROM user WHERE username=? AND password=? LIMIT 1");
            ps.setString(1, uname); ps.setString(2, sb.toString());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                session.setAttribute("userId",   rs.getInt("user_id"));
                session.setAttribute("fullName", rs.getString("full_name"));
                session.setAttribute("role",     rs.getString("role"));
                String role2 = rs.getString("role");
                response.sendRedirect(request.getContextPath() +
                    ("teacher".equals(role2)||"admin".equals(role2)?"/teacher/dashboard.jsp":"/student/dashboard.jsp"));
                return;
            } else { errMsg = "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง"; }
        } catch (Exception ex) { errMsg = "เกิดข้อผิดพลาด: " + ex.getMessage(); }
        finally { if(c!=null) try{c.close();}catch(Exception e){} }
    }
%>
<!DOCTYPE html>
<html lang="th">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>เข้าสู่ระบบ — EduLearn</title>
<link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;700;800&family=DM+Sans:wght@400;500;600&family=Noto+Sans+Thai:wght@400;500;600&display=swap" rel="stylesheet">
<style>
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
body{font-family:'DM Sans','Noto Sans Thai',sans-serif;background:#fafafa;color:#0c0c0c;min-height:100vh;display:flex;flex-direction:column;}
.auth-wrap{flex:1;display:flex;align-items:center;justify-content:center;padding:2rem 1rem;}
.auth-card{
  background:#fff;border:1.5px solid #e5e5e5;border-radius:12px;
  width:100%;max-width:380px;overflow:hidden;
}
.auth-top{
  background:#0c0c0c;padding:1.75rem 2rem 1.5rem;
  display:flex;flex-direction:column;align-items:flex-start;
}
.auth-mark{
  display:flex;align-items:center;gap:8px;margin-bottom:1.25rem;
}
.mark-box{
  width:26px;height:26px;background:#fff;border-radius:4px;
  display:flex;align-items:center;justify-content:center;
  font-family:'Syne',sans-serif;font-size:.55rem;font-weight:800;color:#0c0c0c;
}
.mark-name{font-family:'Syne',sans-serif;font-size:.9rem;font-weight:800;color:#fff;letter-spacing:-.03em;}
.auth-top h2{font-family:'Syne',sans-serif;font-size:1.35rem;font-weight:800;color:#fff;letter-spacing:-.04em;margin:0 0 .2rem;}
.auth-top p{font-size:.8rem;color:rgba(255,255,255,.55);margin:0;}
.auth-body{padding:1.5rem 2rem;}
.f-row{margin-bottom:1rem;}
.f-lbl{display:block;font-size:.76rem;font-weight:600;color:#404040;margin-bottom:.3rem;letter-spacing:-.01em;}
.f-inp{
  width:100%;border:1.5px solid #e5e5e5;border-radius:5px;
  padding:.5rem .75rem;font-size:.85rem;font-family:inherit;
  background:#fff;color:#0c0c0c;transition:border-color .12s;
}
.f-inp:focus{border-color:#0c0c0c;outline:none;box-shadow:0 0 0 2px rgba(0,0,0,.07);}
.f-inp::placeholder{color:#a3a3a3;}
.err-box{background:#fef2f2;border:1.5px solid rgba(220,38,38,.25);border-radius:5px;padding:.55rem .75rem;font-size:.78rem;color:#dc2626;margin-bottom:1rem;display:flex;align-items:center;gap:.5rem;}
.btn-login{
  width:100%;background:#0c0c0c;color:#fff;border:none;border-radius:5px;
  padding:.62rem;font-size:.86rem;font-weight:700;font-family:'Syne',sans-serif;
  letter-spacing:-.01em;cursor:pointer;transition:background .12s;
}
.btn-login:hover{background:#262626;}
.auth-foot{padding:.85rem 2rem 1.25rem;text-align:center;}
.auth-foot a{font-size:.78rem;color:#737373;font-weight:500;text-decoration:none;}
.auth-foot a:hover{color:#0c0c0c;text-decoration:underline;}
.auth-foot span{color:#d4d4d4;margin:0 .4rem;}
footer{border-top:1.5px solid #e5e5e5;padding:.9rem 2rem;display:flex;justify-content:space-between;align-items:center;background:#fff;}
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
      <h2>เข้าสู่ระบบ</h2>
      <p>ยินดีต้อนรับกลับมา</p>
    </div>
    <div class="auth-body">
      <% if(!errMsg.isEmpty()){ %>
      <div class="err-box">
        <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
        <%= esc(errMsg) %>
      </div>
      <% } %>
      <form method="POST">
        <div class="f-row">
          <label class="f-lbl">ชื่อผู้ใช้</label>
          <input type="text" name="username" class="f-inp" placeholder="กรอกชื่อผู้ใช้" required autofocus>
        </div>
        <div class="f-row" style="margin-bottom:1.25rem;">
          <label class="f-lbl">รหัสผ่าน</label>
          <input type="password" name="password" class="f-inp" placeholder="••••••••" required>
        </div>
        <button type="submit" class="btn-login">เข้าสู่ระบบ</button>
      </form>
    </div>
    <div class="auth-foot">
      <a href="<%= request.getContextPath() %>/register.jsp">สมัครสมาชิก</a>
      <span>|</span>
      <a href="<%= request.getContextPath() %>/">กลับหน้าหลัก</a>
    </div>
  </div>
</div>
<footer>
  <span class="ft-brand">EduLearn</span>
  <span>&copy; 2026 ระบบจัดการเรียนรู้ออนไลน์</span>
</footer>
</body>
</html>
