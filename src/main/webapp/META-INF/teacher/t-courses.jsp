<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("../login.jsp");return;}
  if(!"teacher".equals(session.getAttribute("role"))&&!"admin".equals(session.getAttribute("role"))){response.sendRedirect("../dashboard.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");
  String role=(String)session.getAttribute("role");
  String msg="",mtype="";

  if("POST".equals(request.getMethod())){
    String act=request.getParameter("act");
    Connection con=null;
    try{
      con=DBConnection.getConnection();
      if("add".equals(act)){
        String nm=request.getParameter("course_name").trim();
        String de=request.getParameter("description");
        String em=request.getParameter("cover_emoji");
        if(em==null||em.trim().isEmpty()) em="📚";
        PreparedStatement ps=con.prepareStatement("INSERT INTO courses(course_name,description,cover_emoji,teacher_id) VALUES(?,?,?,?)");
        ps.setString(1,nm);ps.setString(2,de);ps.setString(3,em.trim());ps.setInt(4,uid);
        ps.executeUpdate(); msg="เพิ่มวิชาสำเร็จ!"; mtype="al-ok";
      } else if("del".equals(act)){
        int cid=Integer.parseInt(request.getParameter("course_id"));
        PreparedStatement ps=con.prepareStatement("DELETE FROM courses WHERE course_id=? AND teacher_id=?");
        ps.setInt(1,cid);ps.setInt(2,uid); ps.executeUpdate();
        msg="ลบวิชาเรียบร้อย"; mtype="al-ok";
      }
    }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
    finally{if(con!=null)try{con.close();}catch(Exception x){}}
  }

  List<String[]> courses=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    String sql="admin".equals(role)?
      "SELECT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname,(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) lc,(SELECT COUNT(DISTINCT user_id) FROM enrollments WHERE course_id=c.course_id) ec FROM courses c JOIN users u ON c.teacher_id=u.user_id ORDER BY c.created_at DESC":
      "SELECT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname,(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) lc,(SELECT COUNT(DISTINCT user_id) FROM enrollments WHERE course_id=c.course_id) ec FROM courses c JOIN users u ON c.teacher_id=u.user_id WHERE c.teacher_id="+uid+" ORDER BY c.created_at DESC";
    ResultSet rs=con.prepareStatement(sql).executeQuery();
    while(rs.next()) courses.add(new String[]{
      rs.getString("course_id"),rs.getString("course_name"),rs.getString("cover_emoji"),
      rs.getString("description"),rs.getString("fullname"),rs.getString("lc"),rs.getString("ec")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>วิชาของฉัน — eLearning</title>
<link rel="stylesheet" href="../css/style.css">
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📚 จัดการวิชา</h1><p>สร้าง แก้ไข และจัดการวิชาทั้งหมด</p></div>
    <button onclick="document.getElementById('addModal').classList.add('show')" class="btn btn-teal btn-sm">+ เพิ่มวิชา</button>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <div class="sh"><h2>วิชาทั้งหมด (<%=courses.size()%> วิชา)</h2></div>
    <% if(courses.isEmpty()){ %>
    <div class="empty"><div class="ei">📭</div><p>ยังไม่มีวิชา กดปุ่ม + เพิ่มวิชา เพื่อเริ่มต้น</p></div>
    <% } else { %>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr><th>วิชา</th><th>อาจารย์</th><th>บทเรียน</th><th>นักเรียน</th><th>จัดการ</th></tr></thead>
          <tbody>
            <% for(String[] c:courses){ %>
            <tr>
              <td><span style="font-size:20px;margin-right:8px"><%=c[2]%></span><strong><%=c[1]%></strong><br><span style="font-size:11px;color:var(--slate)"><%=c[3]!=null&&c[3].length()>40?c[3].substring(0,40)+"...":c[3]%></span></td>
              <td><%=c[4]%></td>
              <td><span class="badge bs">📝 <%=c[5]%></span></td>
              <td><span class="badge bon">🎓 <%=c[6]%></span></td>
              <td style="white-space:nowrap">
                <a href="t-lessons.jsp?cid=<%=c[0]%>" class="btn btn-ghost btn-sm">บทเรียน</a>
                <a href="t-quiz.jsp?cid=<%=c[0]%>" class="btn btn-ghost btn-sm">Quiz</a>
                <form method="POST" style="display:inline" onsubmit="return confirm('ลบวิชา <%=c[1]%>?')">
                  <input type="hidden" name="act" value="del">
                  <input type="hidden" name="course_id" value="<%=c[0]%>">
                  <button type="submit" class="btn btn-danger btn-sm">ลบ</button>
                </form>
              </td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </div>
    <% } %>
  </div>
</div></div>

<!-- ADD MODAL -->
<div class="overlay" id="addModal">
  <div class="modal">
    <div class="modal-title">➕ เพิ่มวิชาใหม่</div>
    <form method="POST">
      <input type="hidden" name="act" value="add">
      <div class="fg"><label class="lbl">ชื่อวิชา *</label><input class="inp" type="text" name="course_name" required placeholder="เช่น คณิตศาสตร์ ม.1"></div>
      <div class="fg"><label class="lbl">คำอธิบาย</label><textarea class="inp" name="description" placeholder="อธิบายเนื้อหาของวิชา..."></textarea></div>
      <div class="fg"><label class="lbl">อีโมจิปก</label><input class="inp" type="text" name="cover_emoji" placeholder="📚" maxlength="5" style="font-size:20px;text-align:center"></div>
      <div class="modal-foot">
        <button type="button" onclick="document.getElementById('addModal').classList.remove('show')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">เพิ่มวิชา</button>
      </div>
    </form>
  </div>
</div>
<script>document.getElementById('addModal').addEventListener('click',function(e){if(e.target===this)this.classList.remove('show')});</script>
</body></html>
