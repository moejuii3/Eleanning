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
        if("toggle".equals(action)) {
            int lid=Integer.parseInt(request.getParameter("id"));
            conn.prepareStatement("UPDATE lesson SET is_active=1-is_active WHERE lesson_id="+lid).executeUpdate();
            msg="เปลี่ยนสถานะสำเร็จ";
        }
    } catch(Exception e) { msg="Error: "+e.getMessage(); }
    finally { if(conn!=null) try{conn.close();}catch(Exception e){} }
%>
<!DOCTYPE html>
<html lang="th">
<head><meta charset="UTF-8"><title>Admin - บทเรียน</title>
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
        <a href="users.jsp">ผู้ใช้</a>
        <a href="lessons.jsp" class="active">บทเรียน</a>
        <a href="reports.jsp">รายงาน</a>
        <a href="../logout.jsp" class="btn-logout">ออกจากระบบ</a>
    </div>
</nav>
<div class="container">
    <h2 class="page-title">📚 บทเรียนทั้งหมดในระบบ</h2>
    <% if(!msg.isEmpty()) { %><div class="alert <%= msg.startsWith("Error")?"alert-danger":"alert-success" %>"><%= msg %></div><% } %>
    <div class="card">
    <div class="table-wrap">
    <table>
        <thead><tr><th>ลำดับ</th><th>ชื่อบทเรียน</th><th>ผู้สอน</th><th>ผู้เรียน</th><th>เนื้อหา</th><th>ข้อสอบ</th><th>สถานะ</th><th>จัดการ</th></tr></thead>
        <tbody>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn=DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");
                PreparedStatement ps=conn.prepareStatement(
                    "SELECT l.*, u.full_name AS teacher_name, " +
                    "(SELECT COUNT(DISTINCT ue.user_id) FROM user_enroll ue WHERE ue.lesson_id=l.lesson_id) as enrolled, " +
                    "(SELECT COUNT(*) FROM lesson_content lc WHERE lc.lesson_id=l.lesson_id) as c_cnt, " +
                    "(SELECT COUNT(*) FROM question q WHERE q.lesson_id=l.lesson_id) as q_cnt " +
                    "FROM lesson l JOIN user u ON l.teacher_id=u.user_id ORDER BY u.full_name, l.lesson_order");
                ResultSet rs=ps.executeQuery();
                while(rs.next()) {
        %>
        <tr>
            <td style="text-align:center;"><%= rs.getInt("lesson_order") %></td>
            <td><strong><%= rs.getString("title") %></strong></td>
            <td><span class="badge badge-secondary"><%= rs.getString("teacher_name") %></span></td>
            <td><span class="badge badge-primary"><%= rs.getInt("enrolled") %></span></td>
            <td><span class="badge badge-secondary"><%= rs.getInt("c_cnt") %></span></td>
            <td><span class="badge badge-secondary"><%= rs.getInt("q_cnt") %></span></td>
            <td><span class="badge <%= rs.getInt("is_active")==1?"badge-success":"badge-danger" %>">
                <%= rs.getInt("is_active")==1?"เปิด":"ปิด" %>
            </span></td>
            <td>
                <a href="lessons.jsp?action=toggle&id=<%= rs.getInt("lesson_id") %>"
                   class="btn btn-sm" style="background:#e2e8f0;color:#475569;">
                    <%= rs.getInt("is_active")==1?"ปิด":"เปิด" %>
                </a>
            </td>
        </tr>
        <%  }
            rs.close(); ps.close();
            } catch(Exception e) { out.println("<tr><td colspan='8'>Error: "+e.getMessage()+"</td></tr>"); }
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
