<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    if (session.getAttribute("userId")==null||!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("../login.jsp"); return;
    }
    String fullName=(String)session.getAttribute("fullName");
    String msg="";

    Connection conn=null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn=DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");

        String action=request.getParameter("action");
        if("add".equals(action)) {
            String uname=request.getParameter("username");
            String upass=request.getParameter("password");
            String ufull=request.getParameter("full_name");
            String uemail=request.getParameter("email");
            String urole=request.getParameter("role");
            PreparedStatement psIns=conn.prepareStatement(
                "INSERT INTO user(username,password,full_name,email,role) VALUES(?,?,?,?,?)");
            psIns.setString(1,uname); psIns.setString(2,upass); psIns.setString(3,ufull);
            psIns.setString(4,uemail); psIns.setString(5,urole);
            psIns.executeUpdate(); psIns.close();
            msg="เพิ่มผู้ใช้สำเร็จ!";
        }
        if("delete".equals(action)) {
            int uid=Integer.parseInt(request.getParameter("uid"));
            conn.prepareStatement("DELETE FROM user_enroll WHERE user_id="+uid).executeUpdate();
            conn.prepareStatement("DELETE FROM user_progress WHERE user_id="+uid).executeUpdate();
            conn.prepareStatement("DELETE FROM user WHERE user_id="+uid).executeUpdate();
            msg="ลบผู้ใช้สำเร็จ";
        }
        if("resetpwd".equals(action)) {
            int uid=Integer.parseInt(request.getParameter("uid"));
            PreparedStatement psReset=conn.prepareStatement("UPDATE user SET password='1234' WHERE user_id=?");
            psReset.setInt(1,uid); psReset.executeUpdate(); psReset.close();
            msg="รีเซ็ตรหัสผ่านเป็น '1234' สำเร็จ";
        }
    } catch(Exception e) { msg="Error: "+e.getMessage(); }
    finally { if(conn!=null) try{conn.close();}catch(Exception e){} }
%>
<!DOCTYPE html>
<html lang="th">
<head><meta charset="UTF-8"><title>จัดการผู้ใช้</title>
<link rel="stylesheet" href="../css/style.css">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&display=swap" rel="stylesheet">
<style>
*{font-family:'Nunito',sans-serif!important;}
body{background:#f0f2f5;}
.navbar{background:linear-gradient(135deg,#4361ee,#7b8ef5)!important;height:60px!important;box-shadow:0 3px 15px rgba(67,97,238,.3)!important;}
.navbar .brand{font-size:1.2rem!important;font-weight:900!important;}
.navbar a{font-weight:700!important;}
.navbar a:hover,.navbar a.active{background:rgba(255,255,255,.2)!important;}
.container{max-width:1200px;}
.page-title{font-weight:900!important;font-size:1.5rem!important;}
.card{border-radius:14px!important;border:1px solid #e8ecf0!important;}
table th{font-family:'Nunito',sans-serif!important;}
table td{font-family:'Nunito',sans-serif!important;}
.btn{border-radius:8px!important;font-weight:700!important;font-family:'Nunito',sans-serif!important;}
</style>
<link href="https://fonts.googleapis.com/css2?family=Sarabun:wght@400;600;700;800&display=swap" rel="stylesheet">
</head>
<body>
<nav class="navbar">
    <a href="dashboard.jsp" class="brand">🎓 eLearning LMS</a>
    <div class="nav-links">
        <span class="user-info">👑 <%= fullName %></span>
        <a href="dashboard.jsp">แดชบอร์ด</a>
        <a href="users.jsp" class="active">ผู้ใช้</a>
        <a href="lessons.jsp">บทเรียน</a>
        <a href="reports.jsp">รายงาน</a>
        <a href="../logout.jsp" class="btn-logout">ออกจากระบบ</a>
    </div>
</nav>
<div class="container">
    <h2 class="page-title">👥 จัดการผู้ใช้</h2>
    <% if(!msg.isEmpty()) { %><div class="alert <%= msg.startsWith("Error")?"alert-danger":"alert-success" %>"><%= msg %></div><% } %>

    <!-- Add User Form -->
    <div class="card">
        <div class="card-header"><span class="card-title">➕ เพิ่มผู้ใช้ใหม่</span></div>
        <form method="post" action="users.jsp">
            <input type="hidden" name="action" value="add">
            <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:16px;">
                <div class="form-group">
                    <label class="form-label">ชื่อผู้ใช้ *</label>
                    <input type="text" name="username" class="form-control" required>
                </div>
                <div class="form-group">
                    <label class="form-label">รหัสผ่าน *</label>
                    <input type="text" name="password" class="form-control" required>
                </div>
                <div class="form-group">
                    <label class="form-label">บทบาท</label>
                    <select name="role" class="form-control">
                        <option value="student">ผู้เรียน</option>
                        <option value="teacher">ผู้สอน</option>
                        <option value="admin">Admin</option>
                    </select>
                </div>
            </div>
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;">
                <div class="form-group">
                    <label class="form-label">ชื่อ-สกุล *</label>
                    <input type="text" name="full_name" class="form-control" required>
                </div>
                <div class="form-group">
                    <label class="form-label">อีเมล</label>
                    <input type="email" name="email" class="form-control">
                </div>
            </div>
            <button type="submit" class="btn btn-primary">➕ เพิ่มผู้ใช้</button>
        </form>
    </div>

    <!-- Users Table -->
    <div class="card">
        <div class="card-header"><span class="card-title">รายชื่อผู้ใช้ทั้งหมด</span></div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>ชื่อผู้ใช้</th><th>ชื่อ-สกุล</th><th>อีเมล</th><th>บทบาท</th><th>สร้างเมื่อ</th><th>จัดการ</th></tr></thead>
            <tbody>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn=DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");
                    ResultSet rs=conn.prepareStatement("SELECT * FROM user ORDER BY role, user_id").executeQuery();
                    while(rs.next()) {
                        String r=rs.getString("role");
                        String badge="student".equals(r)?"badge-primary":"teacher".equals(r)?"badge-success":"badge-warning";
                        String rTh="student".equals(r)?"ผู้เรียน":"teacher".equals(r)?"ผู้สอน":"Admin";
            %>
            <tr>
                <td><%= rs.getInt("user_id") %></td>
                <td><strong><%= rs.getString("username") %></strong></td>
                <td><%= rs.getString("full_name") %></td>
                <td style="font-size:.85rem;"><%= rs.getString("email")!=null?rs.getString("email"):"-" %></td>
                <td><span class="badge <%= badge %>"><%= rTh %></span></td>
                <td style="font-size:.82rem;color:#64748b;"><%= rs.getString("created_at")!=null?rs.getString("created_at").substring(0,10):"-" %></td>
                <td style="white-space:nowrap;">
                    <a href="users.jsp?action=resetpwd&uid=<%= rs.getInt("user_id") %>" class="btn btn-warning btn-sm"
                       onclick="return confirm('รีเซ็ตรหัสผ่านเป็น 1234?')">รีเซ็ต</a>
                    <a href="users.jsp?action=delete&uid=<%= rs.getInt("user_id") %>" class="btn btn-danger btn-sm"
                       onclick="return confirm('ลบผู้ใช้นี้?')">ลบ</a>
                </td>
            </tr>
            <%  }
                rs.close();
                } catch(Exception e) { out.println("<tr><td colspan='7'>Error: "+e.getMessage()+"</td></tr>"); }
                finally { if(conn!=null) try{conn.close();}catch(Exception e){} }
            %>
            </tbody>
        </table>
        </div>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
