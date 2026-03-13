<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    if (session.getAttribute("userId")==null||!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("../login.jsp"); return;
    }
    String fullName=(String)session.getAttribute("fullName");
    String filterLesson=request.getParameter("lessonId");
    String filterRole=request.getParameter("role");
%>
<!DOCTYPE html>
<html lang="th">
<head><meta charset="UTF-8"><title>รายงาน</title>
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
        <a href="lessons.jsp">บทเรียน</a>
        <a href="reports.jsp" class="active">รายงาน</a>
        <a href="../logout.jsp" class="btn-logout">ออกจากระบบ</a>
    </div>
</nav>
<div class="container">
    <h2 class="page-title">📊 รายงานภาพรวมระบบ</h2>

    <!-- Filter -->
    <div class="card" style="margin-bottom:20px;">
        <form method="get" action="reports.jsp" style="display:flex;gap:16px;align-items:flex-end;flex-wrap:wrap;">
            <div class="form-group" style="margin-bottom:0;min-width:200px;">
                <label class="form-label">กรองตามบทเรียน</label>
                <select name="lessonId" class="form-control">
                    <option value="">-- ทุกบทเรียน --</option>
                    <%
                        Connection connF=null;
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            connF=DriverManager.getConnection(
                                "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");
                            ResultSet rsLF=connF.prepareStatement("SELECT lesson_id,title FROM lesson ORDER BY lesson_order").executeQuery();
                            while(rsLF.next()) {
                                boolean sel=rsLF.getString("lesson_id").equals(filterLesson);
                    %>
                    <option value="<%= rsLF.getInt("lesson_id") %>" <%= sel?"selected":"" %>><%= rsLF.getString("title") %></option>
                    <%      }
                            rsLF.close();
                        } catch(Exception e) {}
                        finally { if(connF!=null) try{connF.close();}catch(Exception e){} }
                    %>
                </select>
            </div>
            <button type="submit" class="btn btn-primary">🔍 กรอง</button>
            <a href="reports.jsp" class="btn btn-secondary">รีเซ็ต</a>
        </form>
    </div>

    <!-- Exam Results Table -->
    <div class="card">
        <div class="card-header"><span class="card-title">📋 ผลการสอบทั้งหมด</span></div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ผู้เรียน</th><th>บทเรียน</th><th>ประเภท</th><th>คะแนน</th><th>%</th><th>ครั้งที่</th><th>วันที่สอบ</th></tr></thead>
            <tbody>
            <%
                Connection conn=null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn=DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");

                    String whereClause = filterLesson!=null&&!filterLesson.isEmpty() ? " AND ue.lesson_id="+filterLesson : "";
                    ResultSet rs=conn.prepareStatement(
                        "SELECT u.full_name, l.title, ue.exam_type, ue.score, ue.total_questions, ue.attempt_no, ue.taken_at " +
                        "FROM user_exam ue " +
                        "JOIN user u ON ue.user_id=u.user_id " +
                        "JOIN lesson l ON ue.lesson_id=l.lesson_id " +
                        "WHERE 1=1 "+whereClause+" ORDER BY ue.taken_at DESC").executeQuery();
                    boolean any=false;
                    while(rs.next()) {
                        any=true;
                        String et=rs.getString("exam_type");
                        String etLabel="pre".equals(et)?"ก่อนเรียน":"during".equals(et)?"ระหว่างเรียน":"หลังเรียน";
                        int sc=rs.getInt("score"), tot=rs.getInt("total_questions");
                        int pct2=tot>0?sc*100/tot:0;
            %>
            <tr>
                <td><strong><%= rs.getString("full_name") %></strong></td>
                <td><%= rs.getString("title") %></td>
                <td><span class="badge badge-secondary"><%= etLabel %></span></td>
                <td><%= sc %>/<%= tot %></td>
                <td><span class="badge <%= pct2>=60?"badge-success":"badge-danger" %>"><%= pct2 %>%</span></td>
                <td style="text-align:center;"><%= rs.getInt("attempt_no") %></td>
                <td style="font-size:.82rem;color:#64748b;"><%= rs.getString("taken_at") %></td>
            </tr>
            <%  }
                if(!any) { %><tr><td colspan="7" style="text-align:center;padding:20px;color:#94a3b8;">ไม่มีข้อมูล</td></tr><% }
                rs.close();
                } catch(Exception e) { out.println("<tr><td colspan='7'>Error: "+e.getMessage()+"</td></tr>"); }
                finally { if(conn!=null) try{conn.close();}catch(Exception e){} }
            %>
            </tbody>
        </table>
        </div>
    </div>

    <!-- Progress Report -->
    <div class="card">
        <div class="card-header"><span class="card-title">📈 ความคืบหน้าการเรียน</span></div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ผู้เรียน</th><th>บทเรียน</th><th>เริ่มเรียน</th><th>เรียนจบ</th><th>สถานะ</th></tr></thead>
            <tbody>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn=DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true","root","");
                    String wh = filterLesson!=null&&!filterLesson.isEmpty() ? " AND up.lesson_id="+filterLesson : "";
                    ResultSet rs2=conn.prepareStatement(
                        "SELECT u.full_name, l.title, up.start_time, up.end_time, up.is_completed " +
                        "FROM user_progress up " +
                        "JOIN user u ON up.user_id=u.user_id " +
                        "JOIN lesson l ON up.lesson_id=l.lesson_id " +
                        "WHERE 1=1 "+wh+" ORDER BY up.start_time DESC").executeQuery();
                    boolean any2=false;
                    while(rs2.next()) {
                        any2=true;
                        boolean done=rs2.getInt("is_completed")==1;
            %>
            <tr>
                <td><strong><%= rs2.getString("full_name") %></strong></td>
                <td><%= rs2.getString("title") %></td>
                <td style="font-size:.82rem;"><%= rs2.getString("start_time")!=null?rs2.getString("start_time"):"-" %></td>
                <td style="font-size:.82rem;"><%= rs2.getString("end_time")!=null?rs2.getString("end_time"):"-" %></td>
                <td>
                    <% if(done) { %><span class="badge badge-success">✓ จบแล้ว</span>
                    <% } else { %><span class="badge badge-warning">กำลังเรียน</span><% } %>
                </td>
            </tr>
            <%  }
                if(!any2) { %><tr><td colspan="5" style="text-align:center;padding:20px;color:#94a3b8;">ไม่มีข้อมูล</td></tr><% }
                rs2.close();
                } catch(Exception e) { out.println("<tr><td colspan='5'>Error: "+e.getMessage()+"</td></tr>"); }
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
