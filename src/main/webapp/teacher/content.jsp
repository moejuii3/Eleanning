<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role=getRole(session); boolean isAdmin="admin".equals(role);
    if (!"teacher".equals(role)&&!isAdmin) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid=(Integer)session.getAttribute("userId");

    int lid=0; try{lid=Integer.parseInt(request.getParameter("id"));}catch(Exception e){}
    if(lid==0){ response.sendRedirect("dashboard.jsp"); return; }

    Connection con=null; Map<String,Object> lesson=null;
    try {
        con=getConn();
        String lsql=isAdmin?"SELECT * FROM lesson WHERE lesson_id=?":"SELECT * FROM lesson WHERE lesson_id=? AND teacher_id=?";
        PreparedStatement lps=con.prepareStatement(lsql); lps.setInt(1,lid); if(!isAdmin)lps.setInt(2,uid);
        ResultSet lrs=lps.executeQuery();
        if(lrs.next()){ lesson=new HashMap<>(); lesson.put("title",lrs.getString("title")); }
    }catch(Exception ex){}finally{if(con!=null)try{con.close();}catch(Exception e){}}
    if(lesson==null){ response.sendRedirect("dashboard.jsp"); return; }

    String msg=""; String action=request.getParameter("action")!=null?request.getParameter("action"):"";
    String formAction=request.getParameter("formAction")!=null?request.getParameter("formAction"):"";

    if("reorder".equals(action)&&"POST".equals(request.getMethod())){
        String orderJson=request.getParameter("order");
        if(orderJson!=null){
            orderJson=orderJson.replaceAll("[\\[\\]\\s]","");
            String[] ids=orderJson.split(",");
            Connection cr=null;
            try{
                cr=getConn();
                for(int i=0;i<ids.length;i++){
                    PreparedStatement pr=cr.prepareStatement("UPDATE lesson_content SET sort_order=? WHERE content_id=? AND lesson_id=?");
                    pr.setInt(1,i+1); pr.setInt(2,Integer.parseInt(ids[i].trim())); pr.setInt(3,lid); pr.executeUpdate();
                }
                out.print("ok"); return;
            }catch(Exception e){out.print("err"); return;}
            finally{if(cr!=null)try{cr.close();}catch(Exception e){}}
        }
    }

    if("POST".equals(request.getMethod())){
        if("add".equals(formAction)||"edit".equals(formAction)){
            String ctype=request.getParameter("content_type")!=null?request.getParameter("content_type"):"text";
            String ctitle=request.getParameter("title")!=null?request.getParameter("title").trim():"";
            String curl=request.getParameter("content_url")!=null?request.getParameter("content_url").trim():"";
            String ctext=request.getParameter("content_text")!=null?request.getParameter("content_text").trim():"";
            if("video".equals(ctype)&&!curl.isEmpty()){
                curl=curl.replaceAll(".*youtube\\.com/watch\\?v=([^&]+).*","https://www.youtube.com/embed/$1");
                curl=curl.replaceAll(".*youtu\\.be/([^?]+).*","https://www.youtube.com/embed/$1");
            }
            Connection ca=null;
            try{
                ca=getConn();
                if("add".equals(formAction)){
                    PreparedStatement pa=ca.prepareStatement("INSERT INTO lesson_content (lesson_id,content_type,title,content_url,content_text,sort_order) VALUES (?,?,?,?,?,(SELECT COALESCE(MAX(sort_order),0)+1 FROM lesson_content lc2 WHERE lesson_id=?))");
                    pa.setInt(1,lid);pa.setString(2,ctype);pa.setString(3,ctitle);pa.setString(4,curl);pa.setString(5,ctext);pa.setInt(6,lid); pa.executeUpdate();
                    msg="ok:เพิ่มสื่อสำเร็จ";
                } else {
                    int cid=0; try{cid=Integer.parseInt(request.getParameter("content_id"));}catch(Exception e){}
                    PreparedStatement pe=ca.prepareStatement("UPDATE lesson_content SET content_type=?,title=?,content_url=?,content_text=? WHERE content_id=? AND lesson_id=?");
                    pe.setString(1,ctype);pe.setString(2,ctitle);pe.setString(3,curl);pe.setString(4,ctext);pe.setInt(5,cid);pe.setInt(6,lid); pe.executeUpdate();
                    msg="ok:อัปเดตสื่อสำเร็จ";
                }
            }catch(Exception e){msg="Error: "+e.getMessage();}
            finally{if(ca!=null)try{ca.close();}catch(Exception e){}}
        } else if("delete".equals(formAction)){
            int cid=0; try{cid=Integer.parseInt(request.getParameter("content_id"));}catch(Exception e){}
            Connection cd=null;
            try{
                cd=getConn();
                PreparedStatement pd=cd.prepareStatement("DELETE FROM lesson_content WHERE content_id=? AND lesson_id=?");
                pd.setInt(1,cid); pd.setInt(2,lid); pd.executeUpdate(); msg="ok:ลบสื่อสำเร็จ";
            }catch(Exception e){msg="Error: "+e.getMessage();}
            finally{if(cd!=null)try{cd.close();}catch(Exception e){}}
        }
    }

    List<Map<String,Object>> contents=new ArrayList<>();
    Connection cl=null;
    try{
        cl=getConn();
        PreparedStatement pl=cl.prepareStatement("SELECT * FROM lesson_content WHERE lesson_id=? ORDER BY sort_order,content_id");
        pl.setInt(1,lid); ResultSet rl=pl.executeQuery();
        while(rl.next()){
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("content_id",   rl.getInt("content_id"));
            row.put("content_type", rl.getString("content_type"));
            row.put("title",        rl.getString("title"));
            row.put("content_url",  rl.getString("content_url")!=null?rl.getString("content_url"):"");
            row.put("content_text", rl.getString("content_text")!=null?rl.getString("content_text"):"");
            contents.add(row);
        }
    }catch(Exception e){}finally{if(cl!=null)try{cl.close();}catch(Exception e){}}

    boolean msgOk=msg.startsWith("ok:"); String msgText=msgOk?msg.substring(3):msg;
    String pageTitle="สื่อการเรียนรู้";
%>
<%@ include file="/common/header.jsp" %>
<style>
.type-tag {
  font-size:.63rem;font-weight:700;text-transform:uppercase;letter-spacing:.06em;
  padding:1px 7px;border-radius:4px;background:var(--panel-3);color:var(--muted);
  border:1px solid var(--border);
}
.type-tag.video { background:var(--blue-bg);color:var(--blue);border-color:rgba(96,165,250,.2); }
.type-tag.text  { background:rgba(0,0,0,.05);color:var(--black);border-color:rgba(124,95,245,.2); }
.type-tag.pdf   { background:var(--red-bg);color:var(--red);border-color:rgba(239,68,68,.2); }
.type-tag.link  { background:var(--green-bg);color:var(--green);border-color:rgba(34,197,94,.2); }
.content-row {
  display:flex;align-items:center;gap:.75rem;padding:.75rem 1rem;
  border-bottom:1px solid var(--border-l);
}
.content-row:last-child { border-bottom:none; }
.content-row:hover { background:var(--panel-2); }
.toolbar-btn {
  background:var(--panel-3);border:1px solid var(--border);border-radius:5px;
  padding:3px 8px;cursor:pointer;font-size:.82rem;color:var(--sub);
}
.toolbar-btn:hover { background:rgba(0,0,0,.05);border-color:var(--black);color:var(--black); }
#richEditor {
  min-height:160px;padding:1rem;outline:none;line-height:1.8;
  background:var(--panel-2);border:1px solid var(--border);border-radius:var(--r-sm);
  color:var(--ink);
}
#richEditor:focus { border-color:var(--black); }
#editRichEditor {
  min-height:160px;padding:1rem;outline:none;line-height:1.8;
  background:var(--panel-2);border:1px solid var(--border);border-radius:var(--r-sm);
  color:var(--ink);
}
</style>

<div class="app-layout">
<main class="app-main">
    <div class="page-hd">
      <div class="page-hd-eyebrow">Manage Content</div>
      <h2>สื่อการเรียนรู้</h2>
      <p><%= esc((String)lesson.get("title")) %></p>
    </div>

    <% if(!msgText.isEmpty()){ %>
      <div class="alert alert-<%= msgOk?"success":"danger" %>" style="margin-bottom:1rem;"><%= esc(msgText) %></div>
    <% } %>

    <div style="display:grid;grid-template-columns:1fr 1.5fr;gap:1rem;">

      <%-- ADD FORM --%>
      <div class="panel">
        <div class="panel-head panel-head-stripe"><h5>เพิ่มสื่อใหม่</h5></div>
        <div class="panel-body">
          <form method="POST" id="addForm">
            <input type="hidden" name="formAction" value="add">
            <div style="margin-bottom:.85rem;">
              <label class="form-label">ประเภทสื่อ</label>
              <select name="content_type" id="addType" class="form-select" onchange="toggleType('add')">
                <option value="video">วิดีโอ (YouTube)</option>
                <option value="pdf">PDF / ไฟล์</option>
                <option value="link">ลิงก์ภายนอก</option>
                <option value="text">ข้อความ/บทความ</option>
              </select>
            </div>
            <div style="margin-bottom:.85rem;">
              <label class="form-label">ชื่อสื่อ *</label>
              <input type="text" name="title" class="form-control" required placeholder="ชื่อของสื่อนี้">
            </div>
            <div id="add_url" style="margin-bottom:.85rem;">
              <label class="form-label">URL / ลิงก์</label>
              <input type="text" name="content_url" class="form-control" placeholder="https://...">
              <div style="font-size:.72rem;color:var(--muted);margin-top:.25rem;">วิดีโอ: วาง YouTube link ระบบจะแปลงให้อัตโนมัติ</div>
            </div>
            <div id="add_text" style="margin-bottom:.85rem;display:none;">
              <label class="form-label">เนื้อหา</label>
              <div style="display:flex;flex-wrap:wrap;gap:3px;margin-bottom:.4rem;">
                <button type="button" class="toolbar-btn" style="font-weight:700;" onclick="fmt('add','bold')">B</button>
                <button type="button" class="toolbar-btn" style="font-style:italic;" onclick="fmt('add','italic')">I</button>
                <button type="button" class="toolbar-btn" style="text-decoration:underline;" onclick="fmt('add','underline')">U</button>
                <button type="button" class="toolbar-btn" onclick="fmt('add','insertUnorderedList')">รายการ</button>
                <button type="button" class="toolbar-btn" onclick="fmt('add','insertOrderedList')">ลำดับ</button>
              </div>
              <div id="richEditor" contenteditable="true" oninput="syncRich('add')"></div>
              <textarea name="content_text" id="richHidden" style="display:none;"></textarea>
            </div>
            <button type="submit" class="btn btn-primary w-100">เพิ่มสื่อ</button>
          </form>
        </div>
      </div>

      <%-- LIST --%>
      <div class="panel">
        <div class="panel-head panel-head-stripe">
          <h5>รายการสื่อ <span style="color:var(--muted);font-weight:400;">(ลากเพื่อเรียง)</span></h5>
          <span class="badge bg-secondary"><%= contents.size() %> รายการ</span>
        </div>
        <% if(contents.isEmpty()){ %>
          <div class="empty-state"><p>ยังไม่มีสื่อการเรียนรู้</p></div>
        <% }else{ %>
        <div id="sortList">
          <% for(Map<String,Object> c : contents){
               String ctype=(String)c.get("content_type");
               String curlVal=(String)c.get("content_url");
               String ctextVal=(String)c.get("content_text");
               String jsonC="{\"content_id\":"+c.get("content_id")
                   +",\"content_type\":\""+esc(ctype)
                   +"\",\"title\":\""+esc((String)c.get("title")).replace("\"","\\\"")
                   +"\",\"content_url\":\""+esc(curlVal).replace("\"","\\\"")
                   +"\",\"content_text\":\""+esc(ctextVal).replace("\"","\\\"").replace("\n","\\n").replace("\r","")
                   +"\"}";
          %>
          <div class="content-row" data-id="<%= c.get("content_id") %>">
            <span class="drag-handle" style="cursor:grab;color:var(--ghost);user-select:none;">&#8942;&#8942;</span>
            <div style="flex:1;min-width:0;">
              <div style="font-weight:600;font-size:.88rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;"><%= esc(c.get("title")) %></div>
              <div style="display:flex;align-items:center;gap:.5rem;margin-top:.15rem;">
                <span class="type-tag <%= esc(ctype) %>"><%= esc(ctype) %></span>
                <% if(!curlVal.isEmpty()){ %>
                  <a href="<%= esc(curlVal) %>" target="_blank" style="font-size:.75rem;color:var(--black);">ดูลิงก์</a>
                <% } %>
                <% if(!ctextVal.isEmpty()){ %>
                  <span style="font-size:.73rem;color:var(--muted);"><%= esc(ctextVal.length()>30?ctextVal.substring(0,30)+"...":ctextVal) %></span>
                <% } %>
              </div>
            </div>
            <div style="display:flex;gap:4px;flex-shrink:0;">
              <button class="btn btn-outline btn-xs" onclick='openEdit(<%= jsonC %>)'>แก้ไข</button>
              <form method="POST" style="display:inline;" onsubmit="return confirm('ลบสื่อนี้?')">
                <input type="hidden" name="formAction" value="delete">
                <input type="hidden" name="content_id" value="<%= c.get("content_id") %>">
                <button class="btn btn-danger btn-xs" type="submit">ลบ</button>
              </form>
            </div>
          </div>
          <% } %>
        </div>
        <% } %>
      </div>

    </div>

    <div style="margin-top:1rem;">
      <a href="questions.jsp?id=<%= lid %>" class="btn btn-primary btn-sm">ถัดไป: ข้อสอบ</a>
      <a href="dashboard.jsp" class="btn btn-outline btn-sm" style="margin-left:.5rem;">กลับ</a>
    </div>
  </main>
</div>

<!-- EDIT MODAL -->
<div class="modal fade" id="editModal" tabindex="-1">
  <div class="modal-dialog modal-lg">
    <div class="modal-content">
      <form method="POST">
        <input type="hidden" name="formAction" value="edit">
        <input type="hidden" name="content_id" id="edit_id">
        <div class="modal-header">
          <h5 class="modal-title">แก้ไขสื่อ</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <div class="modal-body">
          <div style="margin-bottom:.85rem;">
            <label class="form-label">ประเภทสื่อ</label>
            <select name="content_type" id="edit_type" class="form-select" onchange="toggleType('edit')">
              <option value="video">วิดีโอ (YouTube)</option>
              <option value="pdf">PDF / ไฟล์</option>
              <option value="link">ลิงก์ภายนอก</option>
              <option value="text">ข้อความ/บทความ</option>
            </select>
          </div>
          <div style="margin-bottom:.85rem;">
            <label class="form-label">ชื่อสื่อ *</label>
            <input type="text" name="title" id="edit_title" class="form-control" required>
          </div>
          <div id="edit_url" style="margin-bottom:.85rem;">
            <label class="form-label">URL / ลิงก์</label>
            <input type="text" name="content_url" id="edit_url_input" class="form-control" placeholder="https://...">
          </div>
          <div id="edit_text" style="margin-bottom:.85rem;display:none;">
            <label class="form-label">เนื้อหา</label>
            <div style="display:flex;flex-wrap:wrap;gap:3px;margin-bottom:.4rem;">
              <button type="button" class="toolbar-btn" style="font-weight:700;" onclick="fmt('edit','bold')">B</button>
              <button type="button" class="toolbar-btn" style="font-style:italic;" onclick="fmt('edit','italic')">I</button>
              <button type="button" class="toolbar-btn" style="text-decoration:underline;" onclick="fmt('edit','underline')">U</button>
              <button type="button" class="toolbar-btn" onclick="fmt('edit','insertUnorderedList')">รายการ</button>
              <button type="button" class="toolbar-btn" onclick="fmt('edit','insertOrderedList')">ลำดับ</button>
            </div>
            <div id="editRichEditor" contenteditable="true" oninput="syncRich('edit')"></div>
            <textarea name="content_text" id="editRichHidden" style="display:none;"></textarea>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-outline" data-bs-dismiss="modal">ยกเลิก</button>
          <button type="submit" class="btn btn-primary">บันทึก</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script>
function toggleType(prefix){
  var t=document.getElementById(prefix==='add'?'addType':'edit_type').value;
  var urlDiv=document.getElementById(prefix+'_url');
  var textDiv=document.getElementById(prefix+'_text');
  if(t==='text'){ urlDiv.style.display='none'; textDiv.style.display=''; }
  else { urlDiv.style.display=''; textDiv.style.display='none'; }
}
function syncRich(prefix){
  var edId=prefix==='add'?'richEditor':'editRichEditor';
  var hidId=prefix==='add'?'richHidden':'editRichHidden';
  document.getElementById(hidId).value=document.getElementById(edId).innerHTML;
}
function fmt(prefix,cmd){
  var edId=prefix==='add'?'richEditor':'editRichEditor';
  document.getElementById(edId).focus();
  document.execCommand(cmd,false,null);
  syncRich(prefix);
}
function openEdit(c){
  document.getElementById('edit_id').value=c.content_id;
  document.getElementById('edit_title').value=c.title;
  var sel=document.getElementById('edit_type');
  for(var i=0;i<sel.options.length;i++){ if(sel.options[i].value===c.content_type){ sel.selectedIndex=i; break; } }
  document.getElementById('edit_url_input').value=c.content_url||'';
  document.getElementById('editRichEditor').innerHTML=c.content_text||'';
  document.getElementById('editRichHidden').value=c.content_text||'';
  toggleType('edit');
  new bootstrap.Modal(document.getElementById('editModal')).show();
}
// Sortable drag-drop
var sortEl=document.getElementById('sortList');
if(sortEl&&typeof Sortable!=='undefined'){
  Sortable.create(sortEl,{
    handle:'.drag-handle',
    animation:150,
    onEnd:function(){
      var ids=[].slice.call(sortEl.children).map(el=>el.dataset.id);
      fetch('?id=<%= lid %>&action=reorder',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'order='+JSON.stringify(ids)});
    }
  });
}
</script>
<%@ include file="/common/footer.jsp" %>
