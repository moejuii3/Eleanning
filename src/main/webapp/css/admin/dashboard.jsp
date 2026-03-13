<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    if (session.getAttribute("userId")==null||!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("../login.jsp"); return;
    }
    String fullName=(String)session.getAttribute("fullName");
%>
<!DOCTYPE html>
<html lang="th">
<head><meta charset="UTF-8"><title>Admin - แดชบอร์ด</title>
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
        <a href="dashboard.jsp" class="active">แดชบอร์ด</a>
        <a href="users.jsp">ผู้ใช้</a>
        <a href="lessons.jsp">บทเรียน</a>
        <a href="reports.jsp">รายงาน</a>
        <a href="../logout.jsp" class="btn-logout">ออกจากระบบ</a>
    </div>
</nav>
<div class="container">
    <h2 class="page-title">👑 แดชบอร์ด Admin</h2>
    <%
        Connection conn=null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn=DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");

            int[] counts=new int[5];
            String[] sqls={
                "SELECT COUNT(*) FROM user WHERE role='student'",
                "SELECT COUNT(*) FROM user WHERE role='teacher'",
                "SELECT COUNT(*) FROM lesson",
                "SELECT COUNT(*) FROM question",
                "SELECT COUNT(*) FROM user_exam"
            };
            for(int i=0;i<sqls.length;i++) {
                ResultSet rs=conn.prepareStatement(sqls[i]).executeQuery();
                rs.next(); counts[i]=rs.getInt(1); rs.close();
            }
    %>
    <!-- Stats Grid -->
    <div style="display:grid;grid-template-columns:repeat(5,1fr);gap:14px;margin-bottom:28px;">
        <div class="card" style="text-align:center;padding:20px;">
            <div style="font-size:2rem;font-weight:800;color:#2563eb;"><%= counts[0] %></div>
            <div style="color:#64748b;font-size:.85rem;">ผู้เรียน</div>
        </div>
        <div class="card" style="text-align:center;padding:20px;">
            <div style="font-size:2rem;font-weight:800;color:#16a34a;"><%= counts[1] %></div>
            <div style="color:#64748b;font-size:.85rem;">ผู้สอน</div>
        </div>
        <div class="card" style="text-align:center;padding:20px;">
            <div style="font-size:2rem;font-weight:800;color:#d97706;"><%= counts[2] %></div>
            <div style="color:#64748b;font-size:.85rem;">บทเรียน</div>
        </div>
        <div class="card" style="text-align:center;padding:20px;">
            <div style="font-size:2rem;font-weight:800;color:#7c3aed;"><%= counts[3] %></div>
            <div style="color:#64748b;font-size:.85rem;">ข้อสอบ</div>
        </div>
        <div class="card" style="text-align:center;padding:20px;">
            <div style="font-size:2rem;font-weight:800;color:#dc2626;"><%= counts[4] %></div>
            <div style="color:#64748b;font-size:.85rem;">การสอบทั้งหมด</div>
        </div>
    </div>

    <!-- Recent Exams -->
    <div class="card">
        <div class="card-header">
            <span class="card-title">📊 การสอบล่าสุด</span>
            <a href="reports.jsp" class="btn btn-outline btn-sm">ดูรายงานทั้งหมด</a>
        </div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ผู้เรียน</th><th>บทเรียน</th><th>ประเภท</th><th>คะแนน</th><th>วันที่</th></tr></thead>
            <tbody>
            <%
                PreparedStatement psEx=conn.prepareStatement(
                    "SELECT u.full_name, l.title, ue.exam_type, ue.score, ue.total_questions, ue.taken_at " +
                    "FROM user_exam ue " +
                    "JOIN user u ON ue.user_id=u.user_id " +
                    "JOIN lesson l ON ue.lesson_id=l.lesson_id " +
                    "ORDER BY ue.taken_at DESC LIMIT 10");
                ResultSet rsEx=psEx.executeQuery();
                boolean any=false;
                while(rsEx.next()) {
                    any=true;
                    String et=rsEx.getString("exam_type");
                    String etLabel="pre".equals(et)?"ก่อนเรียน":"during".equals(et)?"ระหว่างเรียน":"หลังเรียน";
                    int sc=rsEx.getInt("score"), tot=rsEx.getInt("total_questions");
                    int pct=tot>0?sc*100/tot:0;
            %>
            <tr>
                <td><%= rsEx.getString("full_name") %></td>
                <td><%= rsEx.getString("title") %></td>
                <td><span class="badge badge-secondary"><%= etLabel %></span></td>
                <td>
                    <span class="badge <%= pct>=60?"badge-success":"badge-danger" %>">
                        <%= sc %>/<%= tot %> (<%= pct %>%)
                    </span>
                </td>
                <td style="font-size:.82rem;color:#64748b;"><%= rsEx.getString("taken_at") %></td>
            </tr>
            <%  }
                if(!any) { %><tr><td colspan="5" style="text-align:center;padding:20px;color:#94a3b8;">ยังไม่มีการสอบ</td></tr><% }
                rsEx.close(); psEx.close();
            %>
            </tbody>
        </table>
        </div>
    </div>

    <% } catch(Exception e) { out.println("<div class='alert alert-danger'>"+e.getMessage()+"</div>"); }
       finally { if(conn!=null) try{conn.close();}catch(Exception e){} } %>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
