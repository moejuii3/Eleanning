<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("../login.jsp");return;}
  if(!"admin".equals(session.getAttribute("role"))){response.sendRedirect("../dashboard.jsp");return;}
  String msg="",mtype="";

  if("POST".equals(request.getMethod())){
    String act=request.getParameter("act");
    Connection con=null;
    try{
      con=DBConnection.getConnection();
      if("add".equals(act)){
        int uid2=Integer.parseInt(request.getParameter("user_id"));
        int cid=Integer.parseInt(request.getParameter("course_id"));
        PreparedStatement ps=con.prepareStatement("INSERT IGNORE INTO enrollments(user_id,course_id) VALUES(?,?)");
        ps.setInt(1,uid2);ps.setInt(2,cid);
        int rows=ps.executeUpdate();
        msg=rows>0?"ลงทะเบียนสำเร็จ!":"นักเรียนลงทะเบียนวิชานี้แล้ว";
        mtype=rows>0?"al-ok":"al-inf";
      } else if("del".equals(act)){
        PreparedStatement ps=con.prepareStatement("DELETE FROM enrollments WHERE enroll_id=?");
        ps.setInt(1,Integer.parseInt(request.getParameter("enroll_id")));ps.executeUpdate();
        msg="ลบการลงทะเบียนเรียบร้อย";mtype="al-ok";
      }
    }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
    finally{if(con!=null)try{con.close();}catch(Exception x){}}
  }

  List<String[]> enrolls=new ArrayList<>();
  List<String[]> students=new ArrayList<>();
  List<String[]> courses=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet er=con.prepareStatement(
      "SELECT e.enroll_id,u.fullname,u.username,c.course_name,c.cover_emoji,e.enrolled_at "+
      "FROM enrollments e JOIN users u ON e.user_id=u.user_id JOIN courses c ON e.course_id=c.course_id "+
      "ORDER BY e.enrolled_at DESC").executeQuery();
    while(er.next()) enrolls.add(new String[]{er.getString("enroll_id"),er.getString("fullname"),
      er.getString("username"),er.getString("course_name"),er.getString("cover_emoji"),er.getString("enrolled_at")});
    ResultSet sr=con.prepareStatement("SELECT user_id,fullname FROM users WHERE role='student' ORDER BY fullname").executeQuery();
    while(sr.next()) students.add(new String[]{sr.getString("user_id"),sr.getString("fullname")});
    ResultSet cr=con.prepareStatement("SELECT course_id,course_name FROM courses ORDER BY course_name").executeQuery();
    while(cr.next()) courses.add(new String[]{cr.getString("course_id"),cr.getString("course_name")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>การลงทะเบียน — eLearning</title>
<link rel="stylesheet" href="../css/style.css">
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📋 จัดการการลงทะเบียน</h1><p>จัดการการลงทะเบียนเรียนทั้งหมด</p></div>
    <button onclick="document.getElementById('addM').classList.add('show')" class="btn btn-teal btn-sm">+ เพิ่มการลงทะเบียน</button>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <div class="sh"><h2>การลงทะเบียนทั้งหมด (<%=enrolls.size()%> รายการ)</h2></div>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr><th>#</th><th>นักเรียน</th><th>วิชา</th><th>วันที่ลงทะเบียน</th><th>จัดการ</th></tr></thead>
          <tbody>
            <% int ri=0; for(String[] e:enrolls){ ri++; %>
            <tr>
              <td style="color:var(--slate)"><%=ri%></td>
              <td><strong><%=e[1]%></strong><br><span style="font-size:11px;color:var(--slate)"><%=e[2]%></span></td>
              <td><span style="font-size:16px;margin-right:6px"><%=e[4]%></span><%=e[3]%></td>
              <td style="font-size:11px;color:var(--slate)"><%=e[5]!=null?e[5].substring(0,16):"-"%></td>
              <td>
                <form method="POST" onsubmit="return confirm('ยกเลิกการลงทะเบียน?')">
                  <input type="hidden" name="act" value="del">
                  <input type="hidden" name="enroll_id" value="<%=e[0]%>">
                  <button type="submit" class="btn btn-danger btn-sm">ยกเลิก</button>
                </form>
              </td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div></div>

<!-- ADD MODAL -->
<div class="overlay" id="addM">
  <div class="modal">
    <div class="modal-title">➕ เพิ่มการลงทะเบียน</div>
    <form method="POST">
      <input type="hidden" name="act" value="add">
      <div class="fg"><label class="lbl">นักเรียน *</label>
        <select class="inp" name="user_id" required>
          <option value="">-- เลือกนักเรียน --</option>
          <% for(String[] s:students){ %>
          <option value="<%=s[0]%>"><%=s[1]%></option>
          <% } %>
        </select>
      </div>
      <div class="fg"><label class="lbl">วิชา *</label>
        <select class="inp" name="course_id" required>
          <option value="">-- เลือกวิชา --</option>
          <% for(String[] c:courses){ %>
          <option value="<%=c[0]%>"><%=c[1]%></option>
          <% } %>
        </select>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="this.closest('.overlay').classList.remove('show')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">ลงทะเบียน</button>
      </div>
    </form>
  </div>
</div>
<script>document.querySelectorAll('.overlay').forEach(o=>o.addEventListener('click',function(e){if(e.target===this)this.classList.remove('show')}));</script>
</body></html>
