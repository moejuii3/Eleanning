<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<%@ include file="/common/db.jsp" %>
<%
    if (!isLoggedIn(session)) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    String role=getRole(session); boolean isAdmin="admin".equals(role);
    if (!"teacher".equals(role)&&!isAdmin) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    int uid=(Integer)session.getAttribute("userId");

    int editId=0; try{editId=Integer.parseInt(request.getParameter("id"));}catch(Exception e){}
    boolean isEdit=editId>0;
    String fTitle="",fDesc="",fOrder="0",fActive="1",msg="";
    // setting fields
    int fPassing=60,fPreCount=5,fDuringCount=5,fPostCount=5;
    int fAllowRetake=1,fRandomize=1;
    String fRetakeMode="all";

    if(isEdit){
        Connection ce=null;
        try{
            ce=getConn();
            String sql=isAdmin?"SELECT * FROM lesson WHERE lesson_id=?":"SELECT * FROM lesson WHERE lesson_id=? AND teacher_id=?";
            PreparedStatement pe=ce.prepareStatement(sql); pe.setInt(1,editId); if(!isAdmin)pe.setInt(2,uid);
            ResultSet re=pe.executeQuery();
            if(re.next()){
                fTitle=re.getString("title");
                fDesc=re.getString("description")!=null?re.getString("description"):"";
                fOrder=String.valueOf(re.getInt("sort_order"));
                fActive=String.valueOf(re.getInt("is_active"));
            } else { response.sendRedirect("dashboard.jsp"); return; }
            // load settings
            PreparedStatement ps2=ce.prepareStatement("SELECT * FROM lesson_setting WHERE lesson_id=?");
            ps2.setInt(1,editId); ResultSet rs2=ps2.executeQuery();
            if(rs2.next()){
                fPassing=rs2.getInt("passing_score"); if(fPassing==0)fPassing=60;
                fPreCount=rs2.getInt("pre_test_count"); if(fPreCount==0)fPreCount=5;
                fDuringCount=rs2.getInt("during_test_count"); if(fDuringCount==0)fDuringCount=5;
                fPostCount=rs2.getInt("post_test_count"); if(fPostCount==0)fPostCount=5;
                fAllowRetake=rs2.getInt("allow_retake");
                fRandomize=rs2.getInt("randomize_questions");
                try{fRetakeMode=rs2.getString("retake_mode")!=null?rs2.getString("retake_mode"):"all";}catch(Exception e){}
            }
        }catch(Exception e){msg="Error: "+e.getMessage();}
        finally{if(ce!=null)try{ce.close();}catch(Exception e){}}
    }

    if("POST".equals(request.getMethod())){
        String title=request.getParameter("title")!=null?request.getParameter("title").trim():"";
        String desc =request.getParameter("description")!=null?request.getParameter("description").trim():"";
        int ord=0; try{ord=Integer.parseInt(request.getParameter("sort_order"));}catch(Exception e){}
        int act=1; try{act=Integer.parseInt(request.getParameter("is_active"));}catch(Exception e){}
        int pass=60; try{pass=Integer.parseInt(request.getParameter("passing_score"));}catch(Exception e){}
        int preC=5; try{preC=Integer.parseInt(request.getParameter("pre_test_count"));}catch(Exception e){}
        int durC=5; try{durC=Integer.parseInt(request.getParameter("during_test_count"));}catch(Exception e){}
        int postC=5; try{postC=Integer.parseInt(request.getParameter("post_test_count"));}catch(Exception e){}
        int allowR="1".equals(request.getParameter("allow_retake"))?1:0;
        int randQ ="1".equals(request.getParameter("randomize_questions"))?1:0;
        String retMode=request.getParameter("retake_mode")!=null?request.getParameter("retake_mode"):"all";
        if(!retMode.equals("wrong_only"))retMode="all";

        if(title.isEmpty()){ msg="กรุณากรอกชื่อบทเรียน"; }
        else{
            Connection ca=null;
            try{
                ca=getConn();
                if(isEdit){
                    PreparedStatement pu=ca.prepareStatement("UPDATE lesson SET title=?,description=?,sort_order=?,is_active=? WHERE lesson_id=?");
                    pu.setString(1,title);pu.setString(2,desc);pu.setInt(3,ord);pu.setInt(4,act);pu.setInt(5,editId); pu.executeUpdate();
                    PreparedStatement pu2=ca.prepareStatement(
                        "INSERT INTO lesson_setting (lesson_id,passing_score,pre_test_count,during_test_count,post_test_count,allow_retake,randomize_questions,retake_mode) " +
                        "VALUES (?,?,?,?,?,?,?,?) " +
                        "ON DUPLICATE KEY UPDATE passing_score=?,pre_test_count=?,during_test_count=?,post_test_count=?,allow_retake=?,randomize_questions=?,retake_mode=?");
                    pu2.setInt(1,editId);pu2.setInt(2,pass);pu2.setInt(3,preC);pu2.setInt(4,durC);pu2.setInt(5,postC);
                    pu2.setInt(6,allowR);pu2.setInt(7,randQ);pu2.setString(8,retMode);
                    pu2.setInt(9,pass);pu2.setInt(10,preC);pu2.setInt(11,durC);pu2.setInt(12,postC);
                    pu2.setInt(13,allowR);pu2.setInt(14,randQ);pu2.setString(15,retMode); pu2.executeUpdate();
                    msg="ok:อัปเดตบทเรียนสำเร็จ";
                    fTitle=title;fDesc=desc;fOrder=String.valueOf(ord);fActive=String.valueOf(act);
                    fPassing=pass;fPreCount=preC;fDuringCount=durC;fPostCount=postC;
                    fAllowRetake=allowR;fRandomize=randQ;fRetakeMode=retMode;
                } else {
                    PreparedStatement pi=ca.prepareStatement("INSERT INTO lesson (title,description,teacher_id,sort_order,is_active) VALUES (?,?,?,?,?)",java.sql.Statement.RETURN_GENERATED_KEYS);
                    pi.setString(1,title);pi.setString(2,desc);pi.setInt(3,uid);pi.setInt(4,ord);pi.setInt(5,act); pi.executeUpdate();
                    ResultSet gk=pi.getGeneratedKeys(); int newId=0; if(gk.next())newId=gk.getInt(1);
                    PreparedStatement ls2=ca.prepareStatement(
                        "INSERT INTO lesson_setting (lesson_id,passing_score,pre_test_count,during_test_count,post_test_count,allow_retake,randomize_questions,retake_mode) VALUES (?,?,?,?,?,?,?,?)");
                    ls2.setInt(1,newId);ls2.setInt(2,pass);ls2.setInt(3,preC);ls2.setInt(4,durC);ls2.setInt(5,postC);ls2.setInt(6,allowR);ls2.setInt(7,randQ);ls2.setString(8,retMode); ls2.executeUpdate();
                    response.sendRedirect("content.jsp?id="+newId); return;
                }
            }catch(Exception e){msg="Error: "+e.getMessage();}
            finally{if(ca!=null)try{ca.close();}catch(Exception e){}}
        }
    }

    boolean msgOk=msg.startsWith("ok:"); String msgText=msgOk?msg.substring(3):msg;
    String pageTitle=(isEdit?"แก้ไข":"เพิ่ม")+"บทเรียน";
%>
<%@ include file="/common/header.jsp" %>
<style>
.form-page { max-width:660px; margin:0 auto; }
.toggle-row { display:flex; gap:.5rem; }
.toggle-opt {
  flex:1;display:flex;align-items:center;justify-content:center;
  padding:.55rem;border:1.5px solid var(--border);border-radius:var(--r-sm);
  cursor:pointer;font-size:.84rem;font-weight:600;color:var(--muted);transition:all .14s;
}
.toggle-opt:has(input:checked) {
  border-color:var(--black);background:rgba(0,0,0,.05);color:var(--black);
}
.toggle-opt input { display:none; }
.count-grid { display:grid;grid-template-columns:1fr 1fr 1fr;gap:.75rem; }
@media(max-width:500px){.count-grid{grid-template-columns:1fr;}}
.section-hd { font-size:.68rem;font-weight:700;color:var(--muted);text-transform:uppercase;letter-spacing:.1em;margin-bottom:.75rem; }
</style>

<div class="app-layout">
<main class="app-main">
    <div class="form-page">

      <div style="display:flex;align-items:center;gap:.5rem;font-size:.77rem;color:var(--muted);margin-bottom:1rem;">
        <a href="dashboard.jsp" style="color:var(--muted);"><i data-lucide="layout-dashboard"></i>แดชบอร์ด</a>
        <span>/</span>
        <span><%= isEdit?"แก้ไขบทเรียน":"เพิ่มบทเรียนใหม่" %></span>
      </div>

      <div class="page-hd">
        <div class="page-hd-eyebrow"><%= isEdit?"Edit Lesson":"New Lesson" %></div>
        <h2><%= isEdit?"แก้ไขบทเรียน":"เพิ่มบทเรียนใหม่" %></h2>
      </div>

      <% if(!msgText.isEmpty()){ %>
        <div class="alert alert-<%= msgOk?"success":"danger" %>" style="margin-bottom:1rem;"><%= esc(msgText) %></div>
      <% } %>

      <form method="POST">

        <%-- ส่วน 1: ข้อมูลบทเรียน --%>
        <div class="panel" style="margin-bottom:.85rem;">
          <div class="panel-head panel-head-stripe"><h5>ข้อมูลบทเรียน</h5></div>
          <div class="panel-body" style="display:flex;flex-direction:column;gap:.85rem;">
            <div>
              <label class="form-label">ชื่อบทเรียน <span style="color:var(--red);">*</span></label>
              <input type="text" name="title" class="form-control" value="<%= esc(fTitle) %>" required placeholder="เช่น Introduction to Java">
            </div>
            <div>
              <label class="form-label">คำอธิบาย</label>
              <textarea name="description" class="form-control" rows="3" placeholder="อธิบายเนื้อหาบทเรียน"><%= esc(fDesc) %></textarea>
            </div>
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:.85rem;">
              <div>
                <label class="form-label">ลำดับ (sort order)</label>
                <input type="number" name="sort_order" class="form-control" value="<%= fOrder %>" min="0">
              </div>
              <div>
                <label class="form-label">สถานะ</label>
                <div class="toggle-row">
                  <label class="toggle-opt"><input type="radio" name="is_active" value="1" <%= "1".equals(fActive)?"checked":"" %>>เปิดใช้</label>
                  <label class="toggle-opt"><input type="radio" name="is_active" value="0" <%= "0".equals(fActive)?"checked":"" %>>ปิด</label>
                </div>
              </div>
            </div>
          </div>
        </div>

        <%-- ส่วน 2: ตั้งค่าข้อสอบ --%>
        <div class="panel" style="margin-bottom:.85rem;">
          <div class="panel-head panel-head-stripe"><h5>ตั้งค่าข้อสอบ</h5></div>
          <div class="panel-body" style="display:flex;flex-direction:column;gap:1rem;">
            <div>
              <label class="form-label">คะแนนผ่าน (%)</label>
              <input type="number" name="passing_score" class="form-control" value="<%= fPassing %>" min="1" max="100" style="max-width:160px;">
            </div>
            <div>
              <div class="section-hd">จำนวนคำถามที่ส่งให้นักเรียน (สุ่มจากคลัง)</div>
              <div class="count-grid">
                <div>
                  <label class="form-label">ก่อนเรียน</label>
                  <input type="number" name="pre_test_count" class="form-control" value="<%= fPreCount %>" min="1">
                </div>
                <div>
                  <label class="form-label">ระหว่างเรียน</label>
                  <input type="number" name="during_test_count" class="form-control" value="<%= fDuringCount %>" min="1">
                </div>
                <div>
                  <label class="form-label">หลังเรียน</label>
                  <input type="number" name="post_test_count" class="form-control" value="<%= fPostCount %>" min="1">
                </div>
              </div>
            </div>
            <div>
              <label class="form-label">สุ่มลำดับคำถาม</label>
              <div class="toggle-row" style="max-width:260px;">
                <label class="toggle-opt"><input type="radio" name="randomize_questions" value="1" <%= fRandomize==1?"checked":"" %>>เปิด</label>
                <label class="toggle-opt"><input type="radio" name="randomize_questions" value="0" <%= fRandomize==0?"checked":"" %>>ปิด</label>
              </div>
            </div>
          </div>
        </div>

        <%-- ส่วน 3: ตั้งค่า Retake --%>
        <div class="panel" style="margin-bottom:.85rem;">
          <div class="panel-head panel-head-stripe"><h5>ตั้งค่าการทำซ้ำ (Retake)</h5></div>
          <div class="panel-body" style="display:flex;flex-direction:column;gap:1rem;">
            <div>
              <label class="form-label">อนุญาตให้ทำซ้ำ (ค่าเริ่มต้นทั้งคลาส)</label>
              <div class="toggle-row" style="max-width:260px;">
                <label class="toggle-opt"><input type="radio" name="allow_retake" value="1" <%= fAllowRetake==1?"checked":"" %>>อนุญาต</label>
                <label class="toggle-opt"><input type="radio" name="allow_retake" value="0" <%= fAllowRetake==0?"checked":"" %>>ไม่อนุญาต</label>
              </div>
            </div>
            <div>
              <label class="form-label">โหมดการทำซ้ำ</label>
              <div class="toggle-row" style="max-width:340px;">
                <label class="toggle-opt">
                  <input type="radio" name="retake_mode" value="all" <%= "all".equals(fRetakeMode)?"checked":"" %>>ทำทั้งหมด
                </label>
                <label class="toggle-opt">
                  <input type="radio" name="retake_mode" value="wrong_only" <%= "wrong_only".equals(fRetakeMode)?"checked":"" %>>เฉพาะข้อผิด
                </label>
              </div>
              <div style="font-size:.75rem;color:var(--muted);margin-top:.4rem;">
                "เฉพาะข้อผิด" = นักเรียนทำเฉพาะข้อที่ตอบผิดในครั้งก่อน
              </div>
            </div>
            <% if(isEdit){ %>
            <div style="border-top:1px solid var(--border-l);padding-top:.85rem;">
              <div style="font-size:.78rem;color:var(--sub);margin-bottom:.4rem;">ตั้งค่ารายบุคคล (override ค่าข้างต้น)</div>
              <a href="students.jsp?lesson_id=<%= editId %>" class="btn btn-outline btn-sm">จัดการสิทธิ์นักเรียน</a>
            </div>
            <% } %>
          </div>
        </div>

        <div style="display:flex;gap:.75rem;">
          <button type="submit" class="btn btn-primary"><%= isEdit?"บันทึกการแก้ไข":"สร้างบทเรียน" %></button>
          <a href="dashboard.jsp" class="btn btn-outline">ยกเลิก</a>
        </div>

      </form>

    </div>
  </main>
</div>

<%@ include file="/common/footer.jsp" %>
