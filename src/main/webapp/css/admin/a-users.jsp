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
        String u=request.getParameter("username").trim();
        String f=request.getParameter("fullname").trim();
        String e=request.getParameter("email");
        String p=request.getParameter("password");
        String r=request.getParameter("role");
        PreparedStatement ps=con.prepareStatement("INSERT INTO users(username,password,fullname,email,role) VALUES(?,?,?,?,?)");
        ps.setString(1,u);ps.setString(2,p);ps.setString(3,f);ps.setString(4,e);ps.setString(5,r);
        ps.executeUpdate(); msg="เพิ่มผู้ใช้สำเร็จ!";mtype="al-ok";
      } else if("del".equals(act)){
        int did=Integer.parseInt(request.getParameter("user_id"));
        PreparedStatement ps=con.prepareStatement("DELETE FROM users WHERE user_id=?");
        ps.setInt(1,did);ps.executeUpdate(); msg="ลบผู้ใช้เรียบร้อย";mtype="al-ok";
      } else if("edit".equals(act)){
        int eid=Integer.parseInt(request.getParameter("user_id"));
        String f=request.getParameter("fullname").trim();
        String e=request.getParameter("email");
        String r=request.getParameter("role");
        String np=request.getParameter("password");
        if(np!=null&&!np.isEmpty()){
          PreparedStatement ps=con.prepareStatement("UPDATE users SET fullname=?,email=?,role=?,password=? WHERE user_id=?");
          ps.setString(1,f);ps.setString(2,e);ps.setString(3,r);ps.setString(4,np);ps.setInt(5,eid);ps.executeUpdate();
        } else {
          PreparedStatement ps=con.prepareStatement("UPDATE users SET fullname=?,email=?,role=? WHERE user_id=?");
          ps.setString(1,f);ps.setString(2,e);ps.setString(3,r);ps.setInt(4,eid);ps.executeUpdate();
        }
        msg="แก้ไขข้อมูลสำเร็จ!";mtype="al-ok";
      }
    }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
    finally{if(con!=null)try{con.close();}catch(Exception x){}}
  }

  List<String[]> users=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet rs=con.prepareStatement("SELECT user_id,username,fullname,email,role,created_at FROM users ORDER BY role,created_at").executeQuery();
    while(rs.next()) users.add(new String[]{rs.getString("user_id"),rs.getString("username"),
      rs.getString("fullname"),rs.getString("email"),rs.getString("role"),rs.getString("created_at")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>จัดการผู้ใช้ — eLearning</title>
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
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>👥 จัดการผู้ใช้</h1><p>ผู้ใช้ทั้งหมดในระบบ</p></div>
    <button onclick="document.getElementById('addM').classList.add('show')" class="btn btn-teal btn-sm">+ เพิ่มผู้ใช้</button>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <div class="sh"><h2>ผู้ใช้ทั้งหมด (<%=users.size()%> คน)</h2></div>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr><th>#</th><th>ชื่อผู้ใช้</th><th>ชื่อ-นามสกุล</th><th>อีเมล</th><th>บทบาท</th><th>วันที่สมัคร</th><th>จัดการ</th></tr></thead>
          <tbody>
            <% int ri=0; for(String[] u:users){ ri++; %>
            <tr>
              <td style="color:var(--slate)"><%=ri%></td>
              <td><strong><%=u[1]%></strong></td>
              <td><%=u[2]%></td>
              <td style="color:var(--slate);font-size:12px"><%=u[3]!=null&&!u[3].isEmpty()?u[3]:"-"%></td>
              <td><span class="badge <%="student".equals(u[4])?"bs":"teacher".equals(u[4])?"bt":"ba"%>">
                <%="student".equals(u[4])?"🎓 นักเรียน":"teacher".equals(u[4])?"👨‍🏫 อาจารย์":"⚙️ แอดมิน"%>
              </span></td>
              <td style="font-size:11px;color:var(--slate)"><%=u[5]!=null?u[5].substring(0,10):"-"%></td>
              <td style="white-space:nowrap">
                <button onclick="openEdit('<%=u[0]%>','<%=u[2].replace("'","\\'")%>','<%=u[3]!=null?u[3]:""%>','<%=u[4]%>')" class="btn btn-ghost btn-sm">✏️</button>
                <% if(!"admin".equals(u[4])){ %>
                <form method="POST" style="display:inline" onsubmit="return confirm('ลบผู้ใช้ <%=u[2]%>?')">
                  <input type="hidden" name="act" value="del">
                  <input type="hidden" name="user_id" value="<%=u[0]%>">
                  <button type="submit" class="btn btn-danger btn-sm">ลบ</button>
                </form>
                <% } %>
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
    <div class="modal-title">➕ เพิ่มผู้ใช้ใหม่</div>
    <form method="POST">
      <input type="hidden" name="act" value="add">
      <div class="fg"><label class="lbl">ชื่อผู้ใช้ *</label><input class="inp" name="username" required></div>
      <div class="fg"><label class="lbl">ชื่อ-นามสกุล *</label><input class="inp" name="fullname" required></div>
      <div class="fg"><label class="lbl">อีเมล</label><input class="inp" name="email" type="text"></div>
      <div class="fg"><label class="lbl">รหัสผ่าน *</label><input class="inp" name="password" required></div>
      <div class="fg"><label class="lbl">บทบาท</label>
        <select class="inp" name="role">
          <option value="student">🎓 นักเรียน</option>
          <option value="teacher">👨‍🏫 อาจารย์</option>
          <option value="admin">⚙️ แอดมิน</option>
        </select>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="this.closest('.overlay').classList.remove('show')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">เพิ่ม</button>
      </div>
    </form>
  </div>
</div>

<!-- EDIT MODAL -->
<div class="overlay" id="editM">
  <div class="modal">
    <div class="modal-title">✏️ แก้ไขข้อมูลผู้ใช้</div>
    <form method="POST">
      <input type="hidden" name="act" value="edit">
      <input type="hidden" name="user_id" id="euid">
      <div class="fg"><label class="lbl">ชื่อ-นามสกุล *</label><input class="inp" id="efull" name="fullname" required></div>
      <div class="fg"><label class="lbl">อีเมล</label><input class="inp" id="eemail" name="email"></div>
      <div class="fg"><label class="lbl">บทบาท</label>
        <select class="inp" id="erole" name="role">
          <option value="student">🎓 นักเรียน</option>
          <option value="teacher">👨‍🏫 อาจารย์</option>
          <option value="admin">⚙️ แอดมิน</option>
        </select>
      </div>
      <div class="fg"><label class="lbl">รหัสผ่านใหม่ (เว้นว่างถ้าไม่เปลี่ยน)</label><input class="inp" name="password" placeholder="เว้นว่างไว้ถ้าไม่ต้องการเปลี่ยน"></div>
      <div class="modal-foot">
        <button type="button" onclick="this.closest('.overlay').classList.remove('show')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">บันทึก</button>
      </div>
    </form>
  </div>
</div>
<script>
function openEdit(id,full,email,role){
  document.getElementById('euid').value=id;
  document.getElementById('efull').value=full;
  document.getElementById('eemail').value=email;
  document.getElementById('erole').value=role;
  document.getElementById('editM').classList.add('show');
}
document.querySelectorAll('.overlay').forEach(o=>o.addEventListener('click',function(e){if(e.target===this)this.classList.remove('show')}));
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
