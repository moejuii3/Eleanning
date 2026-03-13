<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("../login.jsp");return;}
  String role=(String)session.getAttribute("role");
  if(!"teacher".equals(role)&&!"admin".equals(role)){response.sendRedirect("../dashboard.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");

  String cidStr=request.getParameter("cid");
  if(cidStr==null){response.sendRedirect("t-courses.jsp");return;}
  int cid=Integer.parseInt(cidStr);

  String msg="",mtype="",courseName="วิชา";

  if("POST".equals(request.getMethod())){
    String act=request.getParameter("act");
    Connection con=null;
    try{
      con=DBConnection.getConnection();
      if("add".equals(act)||"edit".equals(act)){
        String t=request.getParameter("lesson_title").trim();
        String c=request.getParameter("lesson_content"); if(c==null)c="";
        String v=request.getParameter("video_url"); if(v==null)v=""; v=v.trim();
        String so=request.getParameter("sort_order"); if(so==null||so.isEmpty())so="0";
        // extract youtube video id
        if(v.contains("youtube.com/watch?v=")) v=v.substring(v.indexOf("v=")+2).split("&")[0];
        else if(v.contains("youtu.be/")) v=v.substring(v.lastIndexOf("/")+1).split("\\?")[0];
        if("add".equals(act)){
          PreparedStatement ps=con.prepareStatement("INSERT INTO lessons(course_id,lesson_title,lesson_content,video_url,sort_order) VALUES(?,?,?,?,?)");
          ps.setInt(1,cid);ps.setString(2,t);ps.setString(3,c);ps.setString(4,v.isEmpty()?null:v);ps.setInt(5,Integer.parseInt(so));
          ps.executeUpdate(); msg="เพิ่มบทเรียนสำเร็จ!"; mtype="al-ok";
        } else {
          int lid=Integer.parseInt(request.getParameter("lesson_id"));
          PreparedStatement ps=con.prepareStatement("UPDATE lessons SET lesson_title=?,lesson_content=?,video_url=?,sort_order=? WHERE lesson_id=?");
          ps.setString(1,t);ps.setString(2,c);ps.setString(3,v.isEmpty()?null:v);ps.setInt(4,Integer.parseInt(so));ps.setInt(5,lid);
          ps.executeUpdate(); msg="แก้ไขบทเรียนสำเร็จ!"; mtype="al-ok";
        }
      } else if("del".equals(act)){
        PreparedStatement ps=con.prepareStatement("DELETE FROM lessons WHERE lesson_id=?");
        ps.setInt(1,Integer.parseInt(request.getParameter("lesson_id")));
        ps.executeUpdate(); msg="ลบบทเรียนเรียบร้อย"; mtype="al-ok";
      }
    }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
    finally{if(con!=null)try{con.close();}catch(Exception x){}}
  }

  List<String[]> lessons=new ArrayList<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet cn=con.prepareStatement("SELECT course_name FROM courses WHERE course_id="+cid).executeQuery();
    if(cn.next()) courseName=cn.getString("course_name");
    ResultSet rs=con.prepareStatement("SELECT lesson_id,lesson_title,lesson_content,sort_order,IFNULL(video_url,'') video_url FROM lessons WHERE course_id="+cid+" ORDER BY sort_order").executeQuery();
    while(rs.next()) lessons.add(new String[]{
      rs.getString("lesson_id"),rs.getString("lesson_title"),
      rs.getString("lesson_content"),rs.getString("sort_order"),rs.getString("video_url")});
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>บทเรียน — <%=courseName%></title>
<link rel="stylesheet" href="../css/style.css">
<link href="https://cdnjs.cloudflare.com/ajax/libs/quill/1.3.7/quill.snow.min.css" rel="stylesheet">
<style>
.lesson-card{background:#fff;border:1.5px solid var(--line);border-radius:14px;margin-bottom:10px;transition:box-shadow .18s}
.lesson-card:hover{box-shadow:0 4px 18px rgba(14,165,233,.1)}
.lesson-head{display:flex;align-items:center;gap:14px;padding:15px 18px}
.lnum{width:34px;height:34px;border-radius:9px;background:var(--teal-lt);color:var(--teal);font-family:'Outfit',sans-serif;font-weight:800;font-size:13px;display:flex;align-items:center;justify-content:center;flex-shrink:0}
.tag-v{background:#FEF3C7;color:#D97706;border-radius:6px;padding:2px 8px;font-size:11px;font-weight:600}
.tag-p{background:#EDE9FE;color:#7C3AED;border-radius:6px;padding:2px 8px;font-size:11px;font-weight:600}
.ql-container.ql-snow{border-radius:0 0 8px 8px;font-family:'Noto Sans Thai','Outfit',sans-serif}
.ql-toolbar.ql-snow{border-radius:8px 8px 0 0;background:#F8FAFC}
.ql-editor{min-height:180px;max-height:380px;overflow-y:auto}
.pdf-row{display:flex;gap:8px;margin-bottom:6px;align-items:center}
.pdf-row input{flex:1}
.modal-xl{max-width:760px;width:95vw}
</style>
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>📝 บทเรียน — <%=courseName%></h1><p>จัดการบทเรียนในวิชานี้</p></div>
    <div style="display:flex;gap:8px">
      <a href="t-courses.jsp" class="btn btn-ghost btn-sm">← วิชา</a>
      <button onclick="openAdd()" class="btn btn-teal btn-sm">+ เพิ่มบทเรียน</button>
    </div>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <div class="sh"><h2>บทเรียนทั้งหมด (<%=lessons.size()%> บท)</h2></div>
    <%if(lessons.isEmpty()){%>
    <div class="empty"><div class="ei">📝</div><p>ยังไม่มีบทเรียน กดปุ่ม + เพิ่มบทเรียน</p></div>
    <%}else{int li=0;for(String[] l:lessons){li++;
      boolean hv=l[4]!=null&&!l[4].isEmpty();
      boolean hp=l[2]!=null&&l[2].contains("pdf-attach");%>
    <div class="lesson-card">
      <div class="lesson-head">
        <div class="lnum"><%=li%></div>
        <div style="flex:1">
          <div style="font-weight:700;font-size:14px;color:var(--navy)"><%=l[1]%></div>
          <div style="font-size:11px;color:var(--slate);margin-top:2px;display:flex;gap:6px;flex-wrap:wrap">
            <span>ลำดับ <%=l[3]%></span>
            <%if(hv){%><span class="tag-v">🎬 VDO</span><%}%>
            <%if(hp){%><span class="tag-p">📄 PDF</span><%}%>
          </div>
        </div>
        <div style="display:flex;gap:6px">
          <button onclick="openEdit('<%=l[0]%>')" class="btn btn-ghost btn-sm">✏️ แก้ไข</button>
          <form method="POST" style="display:inline" onsubmit="return confirm('ลบบทเรียนนี้?')">
            <input type="hidden" name="act" value="del">
            <input type="hidden" name="lesson_id" value="<%=l[0]%>">
            <button type="submit" class="btn btn-danger btn-sm">🗑️ ลบ</button>
          </form>
        </div>
      </div>
    </div>
    <%}}%>
  </div>
</div></div>

<!-- Lesson data -->
<script>
const LESSONS_DATA = <%
  StringBuilder sb=new StringBuilder("[");
  for(int i=0;i<lessons.size();i++){
    String[] l=lessons.get(i);
    if(i>0)sb.append(",");
    String safeT=l[1]!=null?l[1].replace("\\","\\\\").replace("\"","\\\"").replace("\n",""):"";
    String safeC=l[2]!=null?l[2].replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n").replace("\r",""):"";
    String safeV=l[4]!=null?l[4].replace("\\","\\\\").replace("\"","\\\""):"";
    sb.append("{\"id\":").append(l[0]).append(",\"title\":\"").append(safeT)
      .append("\",\"content\":\"").append(safeC)
      .append("\",\"order\":").append(l[3])
      .append(",\"video\":\"").append(safeV).append("\"}");
  }
  sb.append("]");
  out.print(sb.toString());
%>;
const NEXT_ORDER = <%=lessons.size()+1%>;
</script>

<!-- ADD MODAL -->
<div class="overlay" id="addModal">
  <div class="modal modal-xl">
    <div class="modal-title">➕ เพิ่มบทเรียน</div>
    <form method="POST" id="addForm">
      <input type="hidden" name="act" value="add">
      <div style="display:grid;grid-template-columns:1fr 110px;gap:12px">
        <div class="fg"><label class="lbl">ชื่อบทเรียน *</label><input class="inp" name="lesson_title" id="a_title" required placeholder="เช่น บทที่ 1: ความรู้พื้นฐาน"></div>
        <div class="fg"><label class="lbl">ลำดับ</label><input class="inp" name="sort_order" id="a_order" type="number"></div>
      </div>
      <div class="fg">
        <label class="lbl">🎬 ลิงก์ YouTube (ไม่บังคับ)</label>
        <input class="inp" name="video_url" id="a_video" placeholder="วาง URL YouTube หรือ Video ID">
        <div style="font-size:11px;color:var(--slate);margin-top:3px">รองรับ URL เต็ม, youtu.be/... หรือแค่ Video ID</div>
      </div>
      <div class="fg">
        <label class="lbl">📄 ไฟล์ PDF (ลิงก์ Google Drive / URL)</label>
        <div id="a_pdfs"></div>
        <button type="button" onclick="addPdfRow('a_pdfs')" class="btn btn-ghost btn-sm" style="margin-top:4px">+ เพิ่มลิงก์ PDF</button>
        <div style="font-size:11px;color:var(--slate);margin-top:3px">แชร์ Google Drive เป็น "ทุกคนที่มีลิงก์" แล้ววางลิงก์ที่นี่</div>
      </div>
      <div class="fg">
        <label class="lbl">📖 เนื้อหาบทเรียน</label>
        <div id="a_qeditor"></div>
        <textarea name="lesson_content" id="a_content" style="display:none"></textarea>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('addModal')" class="btn btn-ghost">ยกเลิก</button>
        <button type="button" onclick="doSubmit('addForm','a_content','a_pdfs',addQ)" class="btn btn-teal">+ เพิ่มบทเรียน</button>
      </div>
    </form>
  </div>
</div>

<!-- EDIT MODAL -->
<div class="overlay" id="editModal">
  <div class="modal modal-xl">
    <div class="modal-title">✏️ แก้ไขบทเรียน</div>
    <form method="POST" id="editForm">
      <input type="hidden" name="act" value="edit">
      <input type="hidden" name="lesson_id" id="e_id">
      <div style="display:grid;grid-template-columns:1fr 110px;gap:12px">
        <div class="fg"><label class="lbl">ชื่อบทเรียน *</label><input class="inp" id="e_title" name="lesson_title" required></div>
        <div class="fg"><label class="lbl">ลำดับ</label><input class="inp" id="e_order" name="sort_order" type="number"></div>
      </div>
      <div class="fg">
        <label class="lbl">🎬 ลิงก์ YouTube (ไม่บังคับ)</label>
        <input class="inp" name="video_url" id="e_video" placeholder="วาง URL YouTube หรือ Video ID">
      </div>
      <div class="fg">
        <label class="lbl">📄 ไฟล์ PDF (ลิงก์ Google Drive / URL)</label>
        <div id="e_pdfs"></div>
        <button type="button" onclick="addPdfRow('e_pdfs')" class="btn btn-ghost btn-sm" style="margin-top:4px">+ เพิ่มลิงก์ PDF</button>
      </div>
      <div class="fg">
        <label class="lbl">📖 เนื้อหาบทเรียน</label>
        <div id="e_qeditor"></div>
        <textarea name="lesson_content" id="e_content" style="display:none"></textarea>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('editModal')" class="btn btn-ghost">ยกเลิก</button>
        <button type="button" onclick="doSubmit('editForm','e_content','e_pdfs',editQ)" class="btn btn-teal">💾 บันทึก</button>
      </div>
    </form>
  </div>
</div>

<script src="https://cdnjs.cloudflare.com/ajax/libs/quill/1.3.7/quill.min.js"></script>
<script>
const TB = [['bold','italic','underline'],[{'list':'ordered'},{'list':'bullet'}],[{'header':[2,3,false]}],['link'],['clean']];
const addQ = new Quill('#a_qeditor',{theme:'snow',modules:{toolbar:TB},placeholder:'พิมพ์เนื้อหาบทเรียน...'});
const editQ = new Quill('#e_qeditor',{theme:'snow',modules:{toolbar:TB}});

function addPdfRow(listId, url='', name=''){
  const d=document.createElement('div');
  d.className='pdf-row';
  d.innerHTML='<input class="inp" placeholder="ชื่อเอกสาร" value="'+name.replace(/"/g,'&quot;')+'" style="max-width:180px">'
    +'<input class="inp" placeholder="URL ลิงก์ PDF / Google Drive" value="'+url.replace(/"/g,'&quot;')+'">'
    +'<button type="button" onclick="this.closest(\'.pdf-row\').remove()" class="btn btn-danger btn-sm">✕</button>';
  document.getElementById(listId).appendChild(d);
}

function buildPdfHtml(listId){
  let html='';
  document.getElementById(listId).querySelectorAll('.pdf-row').forEach(r=>{
    const ins=r.querySelectorAll('input');
    const name=ins[0].value.trim(), url=ins[1].value.trim();
    if(url) html+='<a href="'+url+'" class="pdf-attach" target="_blank">📄 '+(name||'เอกสาร PDF')+'</a><br>';
  });
  return html;
}

function doSubmit(formId, hiddenId, pdfListId, quillInstance){
  const tmp=document.createElement('div');
  tmp.innerHTML=quillInstance.root.innerHTML;
  // ลบ pdf เดิมออกก่อน
  tmp.querySelectorAll('a.pdf-attach,br').forEach(el=>{
    if(el.tagName==='A'||el.previousSibling&&el.previousSibling.className==='pdf-attach') el.remove();
  });
  tmp.querySelectorAll('.pdf-section').forEach(s=>s.remove());
  let content=tmp.innerHTML;
  const pdfHtml=buildPdfHtml(pdfListId);
  if(pdfHtml) content+='<div class="pdf-section">'+pdfHtml+'</div>';
  document.getElementById(hiddenId).value=content;
  document.getElementById(formId).submit();
}

function openAdd(){
  document.getElementById('a_title').value='';
  document.getElementById('a_video').value='';
  document.getElementById('a_order').value=NEXT_ORDER;
  document.getElementById('a_pdfs').innerHTML='';
  addQ.setContents([{insert:'\n'}]);
  document.getElementById('addModal').classList.add('show');
}

function openEdit(id){
  const l=LESSONS_DATA.find(x=>x.id==id); if(!l)return;
  document.getElementById('e_id').value=l.id;
  document.getElementById('e_title').value=l.title;
  document.getElementById('e_order').value=l.order;
  document.getElementById('e_video').value=l.video;
  // parse PDF links
  const pdfDiv=document.getElementById('e_pdfs'); pdfDiv.innerHTML='';
  const tmp=document.createElement('div'); tmp.innerHTML=l.content;
  tmp.querySelectorAll('a.pdf-attach').forEach(a=>{
    addPdfRow('e_pdfs',a.href,a.textContent.replace('📄 ','').trim());
    a.remove();
  });
  tmp.querySelectorAll('.pdf-section').forEach(s=>s.remove());
  editQ.root.innerHTML=tmp.innerHTML;
  document.getElementById('editModal').classList.add('show');
}

function closeModal(id){document.getElementById(id).classList.remove('show');}
document.querySelectorAll('.overlay').forEach(o=>o.addEventListener('click',function(e){if(e.target===this)this.classList.remove('show');}));
</script>
</body></html>
