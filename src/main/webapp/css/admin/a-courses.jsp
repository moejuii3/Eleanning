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
        String name=request.getParameter("course_name").trim();
        String desc=request.getParameter("description"); if(desc==null)desc="";
        String emoji=request.getParameter("cover_emoji"); if(emoji==null||emoji.trim().isEmpty())emoji="📚";
        int teacherId=Integer.parseInt(request.getParameter("teacher_id"));
        PreparedStatement ps=con.prepareStatement(
          "INSERT INTO courses(course_name,description,cover_emoji,teacher_id,is_active) VALUES(?,?,?,?,1)");
        ps.setString(1,name);ps.setString(2,desc.trim());ps.setString(3,emoji.trim());ps.setInt(4,teacherId);
        ps.executeUpdate(); msg="เพิ่มวิชาสำเร็จ!"; mtype="al-ok";
      } else if("edit".equals(act)){
        String name=request.getParameter("course_name").trim();
        String desc=request.getParameter("description"); if(desc==null)desc="";
        String emoji=request.getParameter("cover_emoji"); if(emoji==null||emoji.trim().isEmpty())emoji="📚";
        int teacherId=Integer.parseInt(request.getParameter("teacher_id"));
        int cid=Integer.parseInt(request.getParameter("course_id"));
        PreparedStatement ps=con.prepareStatement(
          "UPDATE courses SET course_name=?,description=?,cover_emoji=?,teacher_id=? WHERE course_id=?");
        ps.setString(1,name);ps.setString(2,desc.trim());ps.setString(3,emoji.trim());ps.setInt(4,teacherId);ps.setInt(5,cid);
        ps.executeUpdate(); msg="แก้ไขวิชาสำเร็จ!"; mtype="al-ok";
      } else if("del".equals(act)){
        PreparedStatement ps=con.prepareStatement("DELETE FROM courses WHERE course_id=?");
        ps.setInt(1,Integer.parseInt(request.getParameter("course_id")));ps.executeUpdate();
        msg="ลบวิชาเรียบร้อย"; mtype="al-ok";
      } else if("toggle".equals(act)){
        PreparedStatement ps=con.prepareStatement("UPDATE courses SET is_active=1-is_active WHERE course_id=?");
        ps.setInt(1,Integer.parseInt(request.getParameter("course_id")));ps.executeUpdate();
        msg="อัปเดตสถานะเรียบร้อย"; mtype="al-ok";
      }
    }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
    finally{if(con!=null)try{con.close();}catch(Exception x){}}
  }

  // Load courses
  List<String[]> courses=new ArrayList<>();
  // Load teachers for dropdown
  List<String[]> teachers=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet rs=con.prepareStatement(
      "SELECT c.course_id,c.course_name,c.cover_emoji,c.description,u.fullname,u.user_id,c.is_active,"+
      "(SELECT COUNT(*) FROM lessons WHERE course_id=c.course_id) lc,"+
      "(SELECT COUNT(DISTINCT user_id) FROM enrollments WHERE course_id=c.course_id) ec,"+
      "(SELECT COUNT(*) FROM quizzes WHERE course_id=c.course_id) qc,"+
      "c.created_at FROM courses c JOIN users u ON c.teacher_id=u.user_id ORDER BY c.created_at DESC").executeQuery();
    while(rs.next()) courses.add(new String[]{
      rs.getString("course_id"),rs.getString("course_name"),rs.getString("cover_emoji"),
      rs.getString("description"),rs.getString("fullname"),rs.getString("user_id"),
      rs.getString("is_active"),rs.getString("lc"),rs.getString("ec"),
      rs.getString("qc"),rs.getString("created_at")});
    // teachers only
    ResultSet tr=con.prepareStatement(
      "SELECT user_id,fullname FROM users WHERE role='teacher' ORDER BY fullname").executeQuery();
    while(tr.next()) teachers.add(new String[]{tr.getString("user_id"),tr.getString("fullname")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>จัดการวิชา — Admin</title>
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
<style>
.emoji-pick{display:flex;gap:6px;flex-wrap:wrap;margin-top:6px}
.ep-btn{font-size:22px;width:40px;height:40px;border:2px solid var(--line);border-radius:9px;background:#fff;cursor:pointer;display:flex;align-items:center;justify-content:center;transition:all .15s}
.ep-btn:hover,.ep-btn.selected{border-color:var(--teal);background:var(--teal-lt)}
</style>
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📚 จัดการวิชา</h1><p>วิชาทั้งหมดในระบบ</p></div>
    <button onclick="openAdd()" class="btn btn-teal btn-sm">+ เพิ่มวิชา</button>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <%if(teachers.isEmpty()){%>
    <div class="alert al-inf">⚠️ ยังไม่มีบัญชีอาจารย์ในระบบ — กรุณาสร้างบัญชีผู้ใช้ที่มี role = teacher ก่อนเพิ่มวิชา</div>
    <%}%>
    <div class="sh"><h2>วิชาทั้งหมด (<%=courses.size()%> วิชา)</h2></div>
    <%if(courses.isEmpty()){%>
    <div class="empty"><div class="ei">📚</div><p>ยังไม่มีวิชา กดปุ่ม + เพิ่มวิชา</p></div>
    <%}else{%>
    <div class="card">
      <div class="tbl-wrap">
        <table>
          <thead><tr><th>วิชา</th><th>อาจารย์</th><th>บทเรียน</th><th>Quiz</th><th>นักเรียน</th><th>สถานะ</th><th>สร้างเมื่อ</th><th>จัดการ</th></tr></thead>
          <tbody>
            <%for(String[] c:courses){ boolean active="1".equals(c[6]);%>
            <tr>
              <td><span style="font-size:18px;margin-right:6px"><%=c[2]%></span><strong><%=c[1]%></strong>
                <%if(c[3]!=null&&!c[3].isEmpty()){%><div style="font-size:11px;color:var(--slate);margin-top:2px"><%=c[3].length()>40?c[3].substring(0,40)+"…":c[3]%></div><%}%>
              </td>
              <td><%=c[4]%></td>
              <td><span class="badge bs">📝 <%=c[7]%></span></td>
              <td><span class="badge bt">❓ <%=c[9]%></span></td>
              <td><span class="badge bon">🎓 <%=c[8]%></span></td>
              <td>
                <form method="POST" style="display:inline">
                  <input type="hidden" name="act" value="toggle">
                  <input type="hidden" name="course_id" value="<%=c[0]%>">
                  <button type="submit" class="badge <%=active?"bon":"bof"%>" style="border:none;cursor:pointer;font-family:inherit"><%=active?"✅ เปิด":"⛔ ปิด"%></button>
                </form>
              </td>
              <td style="font-size:11px;color:var(--slate)"><%=c[10]!=null?c[10].substring(0,10):"-"%></td>
              <td style="white-space:nowrap">
                <button onclick="openEdit('<%=c[0]%>')" class="btn btn-ghost btn-sm">✏️ แก้ไข</button>
                <form method="POST" style="display:inline" onsubmit="return confirm('ลบวิชา <%=c[1].replace("'","\\'")%>?')">
                  <input type="hidden" name="act" value="del">
                  <input type="hidden" name="course_id" value="<%=c[0]%>">
                  <button type="submit" class="btn btn-danger btn-sm">🗑️ ลบ</button>
                </form>
              </td>
            </tr>
            <%}%>
          </tbody>
        </table>
      </div>
    </div>
    <%}%>
  </div>
</div></div>

<!-- Course data for JS -->
<script>
const COURSES_DATA = <%
  StringBuilder sb=new StringBuilder("[");
  for(int i=0;i<courses.size();i++){
    String[] c=courses.get(i);
    if(i>0)sb.append(",");
    String safeN=c[1]!=null?c[1].replace("\\","\\\\").replace("\"","\\\""):"";
    String safeD=c[3]!=null?c[3].replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n"):"";
    String safeE=c[2]!=null?c[2].replace("\"","\\\""):"📚";
    sb.append("{\"id\":").append(c[0])
      .append(",\"name\":\"").append(safeN).append("\"")
      .append(",\"desc\":\"").append(safeD).append("\"")
      .append(",\"emoji\":\"").append(safeE).append("\"")
      .append(",\"teacher\":").append(c[5]).append("}");
  }
  sb.append("]");
  out.print(sb.toString());
%>;
</script>

<!-- ADD MODAL -->
<div class="overlay" id="addModal">
  <div class="modal" style="max-width:520px">
    <div class="modal-title">➕ เพิ่มวิชาใหม่</div>
    <form method="POST" id="addForm">
      <input type="hidden" name="act" value="add">
      <input type="hidden" name="cover_emoji" id="a_emoji_val" value="📚">
      <div class="fg">
        <label class="lbl">อีโมจิประจำวิชา</label>
        <div class="emoji-pick" id="a_emoji_pick">
          <%String[] EMOJIS={"📚","📝","🔬","🧮","🌍","🎨","💻","🎵","📐","⚗️","🏃","🗺️","🌱","🔭","📖"};
            for(String em:EMOJIS){%>
          <button type="button" class="ep-btn" onclick="pickEmoji('a','<%=em%>')" title="<%=em%>"><%=em%></button>
          <%}%>
        </div>
      </div>
      <div class="fg"><label class="lbl">ชื่อวิชา *</label><input class="inp" name="course_name" required placeholder="เช่น คณิตศาสตร์พื้นฐาน"></div>
      <div class="fg"><label class="lbl">คำอธิบายวิชา</label><textarea class="inp" name="description" rows="2" placeholder="อธิบายสั้นๆ เกี่ยวกับวิชานี้"></textarea></div>
      <div class="fg">
        <label class="lbl">อาจารย์ผู้สอน *</label>
        <%if(teachers.isEmpty()){%>
        <div class="alert al-err" style="margin:0">ไม่มีบัญชีอาจารย์ในระบบ</div>
        <%}else{%>
        <select class="inp" name="teacher_id" required>
          <option value="">— เลือกอาจารย์ —</option>
          <%for(String[] t:teachers){%>
          <option value="<%=t[0]%>"><%=t[1]%></option>
          <%}%>
        </select>
        <%}%>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('addModal')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal" <%=teachers.isEmpty()?"disabled":""%>>+ เพิ่มวิชา</button>
      </div>
    </form>
  </div>
</div>

<!-- EDIT MODAL -->
<div class="overlay" id="editModal">
  <div class="modal" style="max-width:520px">
    <div class="modal-title">✏️ แก้ไขวิชา</div>
    <form method="POST" id="editForm">
      <input type="hidden" name="act" value="edit">
      <input type="hidden" name="course_id" id="e_cid">
      <input type="hidden" name="cover_emoji" id="e_emoji_val" value="📚">
      <div class="fg">
        <label class="lbl">อีโมจิประจำวิชา</label>
        <div class="emoji-pick" id="e_emoji_pick">
          <%for(String em:EMOJIS){%>
          <button type="button" class="ep-btn" onclick="pickEmoji('e','<%=em%>')" title="<%=em%>"><%=em%></button>
          <%}%>
        </div>
      </div>
      <div class="fg"><label class="lbl">ชื่อวิชา *</label><input class="inp" id="e_name" name="course_name" required></div>
      <div class="fg"><label class="lbl">คำอธิบายวิชา</label><textarea class="inp" id="e_desc" name="description" rows="2"></textarea></div>
      <div class="fg">
        <label class="lbl">อาจารย์ผู้สอน *</label>
        <%if(teachers.isEmpty()){%>
        <div class="alert al-err" style="margin:0">ไม่มีบัญชีอาจารย์ในระบบ</div>
        <%}else{%>
        <select class="inp" id="e_teacher" name="teacher_id" required>
          <option value="">— เลือกอาจารย์ —</option>
          <%for(String[] t:teachers){%>
          <option value="<%=t[0]%>"><%=t[1]%></option>
          <%}%>
        </select>
        <%}%>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('editModal')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">💾 บันทึก</button>
      </div>
    </form>
  </div>
</div>

<script>
const EMOJIS = ['📚','📝','🔬','🧮','🌍','🎨','💻','🎵','📐','⚗️','🏃','🗺️','🌱','🔭','📖'];

function pickEmoji(prefix, em){
  document.getElementById(prefix+'_emoji_val').value = em;
  document.querySelectorAll('#'+prefix+'_emoji_pick .ep-btn').forEach(b=>{
    b.classList.toggle('selected', b.title === em);
  });
}

// Init add modal with first emoji selected
pickEmoji('a','📚');

function openAdd(){
  document.getElementById('addForm').reset();
  pickEmoji('a','📚');
  document.getElementById('addModal').classList.add('show');
}

function openEdit(id){
  const c = COURSES_DATA.find(x=>x.id==id); if(!c)return;
  document.getElementById('e_cid').value = c.id;
  document.getElementById('e_name').value = c.name;
  document.getElementById('e_desc').value = c.desc;
  pickEmoji('e', c.emoji);
  const sel = document.getElementById('e_teacher');
  if(sel) sel.value = c.teacher;
  document.getElementById('editModal').classList.add('show');
}

function closeModal(id){ document.getElementById(id).classList.remove('show'); }
document.querySelectorAll('.overlay').forEach(o=>o.addEventListener('click',function(e){
  if(e.target===this) this.classList.remove('show');
}));
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
