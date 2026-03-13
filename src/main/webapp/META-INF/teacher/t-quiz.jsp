<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("../login.jsp");return;}
  String role=(String)session.getAttribute("role");
  if(!"teacher".equals(role)&&!"admin".equals(role)){response.sendRedirect("../dashboard.jsp");return;}

  String cidStr=request.getParameter("cid");
  if(cidStr==null){response.sendRedirect("t-courses.jsp");return;}
  int cid=Integer.parseInt(cidStr);

  String msg="",mtype="",courseName="วิชา";

  if("POST".equals(request.getMethod())){
    String act=request.getParameter("act");
    Connection con=null;
    try{
      con=DBConnection.getConnection();
      if("add_quiz".equals(act)){
        String t=request.getParameter("quiz_title").trim();
        String qt=request.getParameter("quiz_type"); if(qt==null)qt="practice";
        PreparedStatement ps=con.prepareStatement("INSERT INTO quizzes(course_id,quiz_title,quiz_type) VALUES(?,?,?)");
        ps.setInt(1,cid);ps.setString(2,t);ps.setString(3,qt);ps.executeUpdate();
        msg="เพิ่มแบบทดสอบสำเร็จ!";mtype="al-ok";
      } else if("edit_quiz".equals(act)){
        String t=request.getParameter("quiz_title").trim();
        String qt=request.getParameter("quiz_type"); if(qt==null)qt="practice";
        int qzid=Integer.parseInt(request.getParameter("quiz_id"));
        PreparedStatement ps=con.prepareStatement("UPDATE quizzes SET quiz_title=?,quiz_type=? WHERE quiz_id=?");
        ps.setString(1,t);ps.setString(2,qt);ps.setInt(3,qzid);ps.executeUpdate();
        msg="แก้ไขแบบทดสอบสำเร็จ!";mtype="al-ok";
      } else if("del_quiz".equals(act)){
        PreparedStatement ps=con.prepareStatement("DELETE FROM quizzes WHERE quiz_id=?");
        ps.setInt(1,Integer.parseInt(request.getParameter("quiz_id")));ps.executeUpdate();
        msg="ลบแบบทดสอบเรียบร้อย";mtype="al-ok";
      } else if("add_q".equals(act)){
        int qzid=Integer.parseInt(request.getParameter("quiz_id"));
        String qt=request.getParameter("question_text").trim();
        String[] cho=request.getParameterValues("choices");
        int correct=Integer.parseInt(request.getParameter("correct_idx"));
        PreparedStatement qps=con.prepareStatement("INSERT INTO questions(quiz_id,question_text,sort_order) VALUES(?,?,?)",Statement.RETURN_GENERATED_KEYS);
        ResultSet cnt=con.prepareStatement("SELECT COUNT(*) FROM questions WHERE quiz_id="+qzid).executeQuery();
        int ord=cnt.next()?cnt.getInt(1)+1:1;
        qps.setInt(1,qzid);qps.setString(2,qt);qps.setInt(3,ord);qps.executeUpdate();
        ResultSet gk=qps.getGeneratedKeys(); int qid2=0; if(gk.next()) qid2=gk.getInt(1);
        int correctChoiceId=0,ci=0;
        for(String ch:cho){
          PreparedStatement cps=con.prepareStatement("INSERT INTO choices(question_id,choice_text) VALUES(?,?)",Statement.RETURN_GENERATED_KEYS);
          cps.setInt(1,qid2);cps.setString(2,ch.trim());cps.executeUpdate();
          ResultSet ck=cps.getGeneratedKeys(); if(ck.next()&&ci==correct) correctChoiceId=ck.getInt(1);
          ci++;
        }
        if(correctChoiceId>0){
          PreparedStatement up=con.prepareStatement("UPDATE questions SET correct_choice_id=? WHERE question_id=?");
          up.setInt(1,correctChoiceId);up.setInt(2,qid2);up.executeUpdate();
        }
        msg="เพิ่มคำถามสำเร็จ!";mtype="al-ok";
      } else if("del_q".equals(act)){
        PreparedStatement ps=con.prepareStatement("DELETE FROM questions WHERE question_id=?");
        ps.setInt(1,Integer.parseInt(request.getParameter("question_id")));ps.executeUpdate();
        msg="ลบคำถามเรียบร้อย";mtype="al-ok";
      }
    }catch(Exception e){msg="เกิดข้อผิดพลาด: "+e.getMessage();mtype="al-err";}
    finally{if(con!=null)try{con.close();}catch(Exception x){}}
  }

  List<String[]> quizzes=new ArrayList<>();
  Map<String,List<String[]>> questionsMap=new HashMap<>();
  Map<String,List<String[]>> choicesMap=new HashMap<>();
  Connection con=null;
  try{
    con=DBConnection.getConnection();
    ResultSet cn=con.prepareStatement("SELECT course_name FROM courses WHERE course_id="+cid).executeQuery();
    if(cn.next()) courseName=cn.getString("course_name");
    ResultSet qr=con.prepareStatement("SELECT quiz_id,quiz_title,quiz_type FROM quizzes WHERE course_id="+cid+" ORDER BY created_at").executeQuery();
    while(qr.next()){
      String qid=qr.getString("quiz_id");
      quizzes.add(new String[]{qid,qr.getString("quiz_title"),qr.getString("quiz_type")});
      PreparedStatement qsp=con.prepareStatement("SELECT question_id,question_text,correct_choice_id FROM questions WHERE quiz_id=? ORDER BY sort_order");
      qsp.setInt(1,Integer.parseInt(qid)); ResultSet qsr=qsp.executeQuery();
      List<String[]> ql=new ArrayList<>();
      while(qsr.next()){
        String qqid=qsr.getString("question_id");
        ql.add(new String[]{qqid,qsr.getString("question_text"),qsr.getString("correct_choice_id")});
        PreparedStatement csp=con.prepareStatement("SELECT choice_id,choice_text FROM choices WHERE question_id=?");
        csp.setInt(1,Integer.parseInt(qqid)); ResultSet csr=csp.executeQuery();
        List<String[]> cl=new ArrayList<>();
        while(csr.next()) cl.add(new String[]{csr.getString("choice_id"),csr.getString("choice_text")});
        choicesMap.put(qqid,cl);
        questionsMap.put(qid,ql);
      }
      if(!questionsMap.containsKey(qid)) questionsMap.put(qid,ql);
    }
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>จัดการ Quiz — <%=courseName%></title>
<link rel="stylesheet" href="../css/style.css">
<style>
.quiz-block{background:#fff;border:1.5px solid var(--line);border-radius:14px;margin-bottom:18px;overflow:hidden}
.quiz-head{padding:16px 20px;border-bottom:1.5px solid var(--line);display:flex;align-items:center;justify-content:space-between;gap:12px}
.qtype-badge{padding:3px 10px;border-radius:20px;font-size:11px;font-weight:700;letter-spacing:.3px}
.qt-pre{background:#FEF3C7;color:#D97706}
.qt-post{background:#D1FAE5;color:#059669}
.qt-practice{background:#E0F2FE;color:#0284C7}
.q-item{border:1.5px solid var(--line);border-radius:10px;padding:14px;margin-bottom:8px}
.choices-grid{display:grid;grid-template-columns:1fr 1fr;gap:6px;margin-top:10px}
.choice-chip{padding:7px 12px;border-radius:7px;font-size:13px;border:1.5px solid var(--line);display:flex;align-items:center;gap:8px;background:#fff}
.choice-chip.correct{border-color:var(--emerald);background:var(--emerald-lt)}
.ci-label{width:24px;height:24px;border-radius:5px;font-size:11px;font-weight:700;display:flex;align-items:center;justify-content:center;flex-shrink:0;background:var(--line);color:var(--slate)}
.choice-chip.correct .ci-label{background:var(--emerald);color:#fff}
/* choice inputs in modal */
.choice-inp-row{display:flex;align-items:center;gap:10px;margin-bottom:8px}
.choice-inp-row .ci-label{flex-shrink:0}
.radio-correct{accent-color:var(--emerald);width:16px;height:16px;cursor:pointer}
</style>
</head><body>
<div class="shell">
<%@ include file="../sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>❓ Quiz — <%=courseName%></h1><p>สร้างและจัดการแบบทดสอบ</p></div>
    <div style="display:flex;gap:8px">
      <a href="t-courses.jsp" class="btn btn-ghost btn-sm">← วิชา</a>
      <button onclick="openAddQuiz()" class="btn btn-teal btn-sm">+ เพิ่ม Quiz</button>
    </div>
  </div>
  <div class="page">
    <%if(!msg.isEmpty()){%><div class="alert <%=mtype%>"><%=msg%></div><%}%>
    <%if(quizzes.isEmpty()){%>
    <div class="empty"><div class="ei">❓</div><p>ยังไม่มีแบบทดสอบในวิชานี้</p></div>
    <%}%>
    <%for(String[] qz:quizzes){
      List<String[]> qs=questionsMap.get(qz[0]); if(qs==null)qs=new ArrayList<>();
      String typeLabel="ฝึกทำ"; String typeCls="qt-practice"; String typeEmoji="❓";
      if("pre".equals(qz[2])){typeLabel="ก่อนเรียน (Pre-test)";typeCls="qt-pre";typeEmoji="📋";}
      else if("post".equals(qz[2])){typeLabel="หลังเรียน (Post-test)";typeCls="qt-post";typeEmoji="🏆";}
    %>
    <div class="quiz-block">
      <div class="quiz-head">
        <div style="display:flex;align-items:center;gap:10px;flex:1;min-width:0">
          <span style="font-size:20px"><%=typeEmoji%></span>
          <div>
            <div style="font-weight:700;font-size:15px;color:var(--navy)"><%=qz[1]%></div>
            <div style="display:flex;align-items:center;gap:8px;margin-top:3px">
              <span class="qtype-badge <%=typeCls%>"><%=typeLabel%></span>
              <span style="font-size:12px;color:var(--slate)"><%=qs.size()%> คำถาม</span>
            </div>
          </div>
        </div>
        <div style="display:flex;gap:6px;flex-shrink:0">
          <button onclick="openEditQuiz('<%=qz[0]%>','<%=qz[1].replace("'","\\'")%>','<%=qz[2]%>')" class="btn btn-ghost btn-sm">✏️ แก้ไข</button>
          <button onclick="openAddQ('<%=qz[0]%>')" class="btn btn-ghost btn-sm">+ คำถาม</button>
          <form method="POST" style="display:inline" onsubmit="return confirm('ลบ Quiz นี้และคำถามทั้งหมด?')">
            <input type="hidden" name="act" value="del_quiz">
            <input type="hidden" name="quiz_id" value="<%=qz[0]%>">
            <button type="submit" class="btn btn-danger btn-sm">🗑️ ลบ</button>
          </form>
        </div>
      </div>
      <div style="padding:14px 20px">
        <%if(qs.isEmpty()){%><p style="color:var(--slate);font-size:13px;text-align:center;padding:12px 0">ยังไม่มีคำถาม — กดปุ่ม "+ คำถาม" เพื่อเพิ่ม</p>
        <%}else{int qi=0;for(String[] q:qs){qi++;
          List<String[]> cl=choicesMap.get(q[0]); if(cl==null)cl=new ArrayList<>();%>
        <div class="q-item">
          <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:10px">
            <div style="flex:1">
              <span style="color:var(--teal);font-size:11px;font-weight:700;letter-spacing:1px">ข้อ <%=qi%></span>
              <div style="font-weight:600;margin-top:3px;font-size:14px"><%=q[1]%></div>
            </div>
            <form method="POST" onsubmit="return confirm('ลบคำถามนี้?')" style="flex-shrink:0">
              <input type="hidden" name="act" value="del_q">
              <input type="hidden" name="question_id" value="<%=q[0]%>">
              <button type="submit" class="btn btn-danger btn-sm">ลบ</button>
            </form>
          </div>
          <div class="choices-grid">
            <%char[] ll={'A','B','C','D','E'};int ci2=0;for(String[] ch:cl){boolean isCor=q[2]!=null&&ch[0].equals(q[2]);%>
            <div class="choice-chip <%=isCor?"correct":""%>">
              <span class="ci-label"><%=ll[ci2++]%></span>
              <span><%=ch[1]%></span>
              <%if(isCor){%><span style="margin-left:auto;color:var(--emerald);font-size:14px">✓</span><%}%>
            </div>
            <%}%>
          </div>
        </div>
        <%}}%>
      </div>
    </div>
    <%}%>
  </div>
</div></div>

<!-- ADD QUIZ MODAL -->
<div class="overlay" id="addQuizM">
  <div class="modal">
    <div class="modal-title">➕ เพิ่มแบบทดสอบ</div>
    <form method="POST">
      <input type="hidden" name="act" value="add_quiz">
      <div class="fg"><label class="lbl">ชื่อแบบทดสอบ *</label><input class="inp" name="quiz_title" required placeholder="เช่น แบบทดสอบก่อนเรียน บทที่ 1"></div>
      <div class="fg">
        <label class="lbl">ประเภท</label>
        <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:6px">
          <label style="display:flex;align-items:center;gap:6px;cursor:pointer;padding:8px 14px;border:2px solid var(--line);border-radius:9px;font-size:13px;font-weight:600">
            <input type="radio" name="quiz_type" value="pre" style="accent-color:#D97706"> <span style="color:#D97706">📋 ก่อนเรียน (Pre-test)</span>
          </label>
          <label style="display:flex;align-items:center;gap:6px;cursor:pointer;padding:8px 14px;border:2px solid var(--line);border-radius:9px;font-size:13px;font-weight:600">
            <input type="radio" name="quiz_type" value="post" style="accent-color:#059669"> <span style="color:#059669">🏆 หลังเรียน (Post-test)</span>
          </label>
          <label style="display:flex;align-items:center;gap:6px;cursor:pointer;padding:8px 14px;border:2px solid var(--line);border-radius:9px;font-size:13px;font-weight:600">
            <input type="radio" name="quiz_type" value="practice" checked style="accent-color:#0284C7"> <span style="color:#0284C7">❓ ฝึกทำ (Practice)</span>
          </label>
        </div>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('addQuizM')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">+ เพิ่ม</button>
      </div>
    </form>
  </div>
</div>

<!-- EDIT QUIZ MODAL -->
<div class="overlay" id="editQuizM">
  <div class="modal">
    <div class="modal-title">✏️ แก้ไขแบบทดสอบ</div>
    <form method="POST">
      <input type="hidden" name="act" value="edit_quiz">
      <input type="hidden" name="quiz_id" id="eq_id">
      <div class="fg"><label class="lbl">ชื่อแบบทดสอบ *</label><input class="inp" id="eq_title" name="quiz_title" required></div>
      <div class="fg">
        <label class="lbl">ประเภท</label>
        <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:6px">
          <label style="display:flex;align-items:center;gap:6px;cursor:pointer;padding:8px 14px;border:2px solid var(--line);border-radius:9px;font-size:13px;font-weight:600">
            <input type="radio" name="quiz_type" value="pre" id="eq_pre" style="accent-color:#D97706"> <span style="color:#D97706">📋 ก่อนเรียน</span>
          </label>
          <label style="display:flex;align-items:center;gap:6px;cursor:pointer;padding:8px 14px;border:2px solid var(--line);border-radius:9px;font-size:13px;font-weight:600">
            <input type="radio" name="quiz_type" value="post" id="eq_post" style="accent-color:#059669"> <span style="color:#059669">🏆 หลังเรียน</span>
          </label>
          <label style="display:flex;align-items:center;gap:6px;cursor:pointer;padding:8px 14px;border:2px solid var(--line);border-radius:9px;font-size:13px;font-weight:600">
            <input type="radio" name="quiz_type" value="practice" id="eq_prac" style="accent-color:#0284C7"> <span style="color:#0284C7">❓ ฝึกทำ</span>
          </label>
        </div>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('editQuizM')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">💾 บันทึก</button>
      </div>
    </form>
  </div>
</div>

<!-- ADD QUESTION MODAL -->
<div class="overlay" id="addQM">
  <div class="modal" style="max-width:580px">
    <div class="modal-title">➕ เพิ่มคำถาม</div>
    <form method="POST">
      <input type="hidden" name="act" value="add_q">
      <input type="hidden" name="quiz_id" id="aq_qzid">
      <div class="fg"><label class="lbl">คำถาม *</label><textarea class="inp" name="question_text" required placeholder="พิมพ์คำถาม..." rows="2"></textarea></div>
      <div class="fg">
        <label class="lbl" style="margin-bottom:10px;display:block">ตัวเลือก — <span style="color:var(--emerald);font-weight:600">คลิกวงกลม ● ที่ตัวเลือกถูกต้อง</span></label>
        <%for(int i=0;i<4;i++){char ll2=(char)('A'+i);%>
        <div class="choice-inp-row">
          <input type="radio" name="correct_idx" value="<%=i%>" class="radio-correct" <%=i==0?"checked":""%> required title="เลือกตัวนี้เป็นคำตอบที่ถูก">
          <span class="ci-label" style="background:var(--teal-lt);color:var(--teal)"><%=ll2%></span>
          <input class="inp" name="choices" required placeholder="ตัวเลือก <%=ll2%>" style="flex:1;margin-bottom:0">
        </div>
        <%}%>
        <div style="font-size:12px;color:var(--slate);margin-top:4px;padding:8px 12px;background:#F8FAFC;border-radius:8px">
          💡 คลิกวงกลมหน้าตัวเลือกที่ถูกต้อง ก่อนกดเพิ่มคำถาม
        </div>
      </div>
      <div class="modal-foot">
        <button type="button" onclick="closeModal('addQM')" class="btn btn-ghost">ยกเลิก</button>
        <button type="submit" class="btn btn-teal">+ เพิ่มคำถาม</button>
      </div>
    </form>
  </div>
</div>

<script>
function openAddQuiz(){ document.getElementById('addQuizM').classList.add('show'); }
function openEditQuiz(id, title, type){
  document.getElementById('eq_id').value=id;
  document.getElementById('eq_title').value=title;
  document.getElementById('eq_pre').checked=(type==='pre');
  document.getElementById('eq_post').checked=(type==='post');
  document.getElementById('eq_prac').checked=(type==='practice');
  document.getElementById('editQuizM').classList.add('show');
}
function openAddQ(qzid){ document.getElementById('aq_qzid').value=qzid; document.getElementById('addQM').classList.add('show'); }
function closeModal(id){ document.getElementById(id).classList.remove('show'); }
document.querySelectorAll('.overlay').forEach(o=>o.addEventListener('click',function(e){if(e.target===this)this.classList.remove('show');}));
</script>
</body></html>
