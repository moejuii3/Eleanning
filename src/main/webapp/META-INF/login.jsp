<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
  request.setCharacterEncoding("UTF-8");
  if (session.getAttribute("userId") != null) { response.sendRedirect("index.jsp"); return; }
  String err = "", val = "";
  if ("POST".equals(request.getMethod())) {
    String u = request.getParameter("username") != null ? request.getParameter("username").trim() : "";
    String p = request.getParameter("password") != null ? request.getParameter("password") : "";
    val = u;
    if (u.isEmpty() || p.isEmpty()) { err = "กรุณากรอกข้อมูลให้ครบ"; }
    else {
      Connection con = null;
      try {
        con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(
          "SELECT user_id,fullname,role FROM users WHERE username=? AND password=?");
        ps.setString(1,u); ps.setString(2,p);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
          session.setAttribute("userId",   rs.getInt("user_id"));
          session.setAttribute("fullname", rs.getString("fullname"));
          session.setAttribute("username", u);
          session.setAttribute("role",     rs.getString("role"));
          response.sendRedirect("index.jsp"); return;
        } else { err = "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง"; }
      } catch(Exception e){ err = "เกิดข้อผิดพลาด: "+e.getMessage(); }
      finally { if(con!=null) try{con.close();}catch(Exception x){} }
    }
  }
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>เข้าสู่ระบบ — eLearning</title>
<link rel="stylesheet" href="css/style.css">
</head><body class="auth-bg">
<div class="auth-card fu">
  <div class="auth-top">
    <span class="ico">📚</span>
    <h1>eLearning</h1>
    <p>ระบบจัดการเรียนการสอนออนไลน์</p>
  </div>
  <% if (!err.isEmpty()) { %><div class="alert al-err">⚠️ <%= err %></div><% } %>
  <form method="POST">
    <div class="fg">
      <label class="lbl">ชื่อผู้ใช้</label>
      <div class="inp-wrap">
        <span class="inp-ico">👤</span>
        <input class="inp" type="text" name="username" placeholder="กรอกชื่อผู้ใช้" required value="<%= val %>">
      </div>
    </div>
    <div class="fg">
      <label class="lbl">รหัสผ่าน</label>
      <div class="inp-wrap">
        <span class="inp-ico">🔒</span>
        <input class="inp" type="password" name="password" placeholder="กรอกรหัสผ่าน" required>
      </div>
    </div>
    <button type="submit" class="btn btn-teal btn-blk" style="margin-top:4px">เข้าสู่ระบบ →</button>
  </form>
  <div class="auth-switch">ยังไม่มีบัญชี? <a href="register.jsp">สมัครสมาชิกฟรี</a></div>
  <div style="margin-top:18px;padding:14px;background:#F8FAFF;border-radius:10px;font-size:12px;color:var(--slate)">
    <strong style="color:var(--navy)">Demo Accounts:</strong><br>
    Admin: admin / admin1234 &nbsp;|&nbsp; Teacher: kru_wichai / teacher01 &nbsp;|&nbsp; Student: lek / student01
  </div>
</div>
</body></html>
