<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if(session.getAttribute("userId")==null){response.sendRedirect("login.jsp");return;}
  int uid=(Integer)session.getAttribute("userId");

  String qidStr=request.getParameter("qid"), cidStr=request.getParameter("cid");
  if(qidStr==null){response.sendRedirect("dashboard.jsp");return;}
  int qid=Integer.parseInt(qidStr);

  String quizTitle="";
  List<String[]> questions=new ArrayList<>();      // [qid, text]
  Map<String,List<String[]>> choices=new HashMap<>(); // qid -> [[cid,text]]
  Map<String,String> correct=new HashMap<>();         // qid -> correct_cid

  Connection con=null;
  try{
    con=DBConnection.getConnection();
    PreparedStatement qp=con.prepareStatement("SELECT quiz_title FROM quizzes WHERE quiz_id=?");
    qp.setInt(1,qid); ResultSet qr=qp.executeQuery();
    if(qr.next()) quizTitle=qr.getString("quiz_title");

    PreparedStatement qs=con.prepareStatement("SELECT question_id,question_text,correct_choice_id FROM questions WHERE quiz_id=? ORDER BY sort_order");
    qs.setInt(1,qid); ResultSet qrs=qs.executeQuery();
    while(qrs.next()){
      String qidd=qrs.getString("question_id");
      questions.add(new String[]{qidd,qrs.getString("question_text")});
      if(qrs.getString("correct_choice_id")!=null) correct.put(qidd,qrs.getString("correct_choice_id"));
    }
    for(String[] q:questions){
      PreparedStatement cp=con.prepareStatement("SELECT choice_id,choice_text FROM choices WHERE question_id=?");
      cp.setInt(1,Integer.parseInt(q[0])); ResultSet cr=cp.executeQuery();
      List<String[]> cl=new ArrayList<>();
      while(cr.next()) cl.add(new String[]{cr.getString("choice_id"),cr.getString("choice_text")});
      choices.put(q[0],cl);
    }
  }catch(Exception e){}finally{if(con!=null)try{con.close();}catch(Exception x){}}

  // Build JSON for JS
  StringBuilder jCorrect=new StringBuilder("{");
  for(Map.Entry<String,String> e:correct.entrySet()) jCorrect.append("\"").append(e.getKey()).append("\":\"").append(e.getValue()).append("\",");
  if(jCorrect.length()>1) jCorrect.deleteCharAt(jCorrect.length()-1);
  jCorrect.append("}");
%>
<!DOCTYPE html><html lang="th"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title><%=quizTitle%> — eLearning</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .choice{cursor:pointer;border:none;font-size:14px}
  .choice[disabled]{cursor:default}
  #score-box{display:none;background:#fff;border:1.5px solid var(--line);border-radius:16px;padding:32px;text-align:center;margin-bottom:20px}
  .score-circle{width:110px;height:110px;border-radius:50%;display:flex;flex-direction:column;align-items:center;justify-content:center;margin:0 auto 16px;border:5px solid var(--teal)}
  .score-num{font-family:'Outfit',sans-serif;font-size:32px;font-weight:900;color:var(--navy);line-height:1}
  .score-sub{font-size:11px;color:var(--slate);margin-top:2px}
</style>
</head><body>
<div class="shell">
<%@ include file="sidebar.jspf" %>
<div class="main">
  <div class="topbar">
    <div class="topbar-l"><h1>❓ <%=quizTitle%></h1><p><%=questions.size()%> ข้อ — เลือกคำตอบที่ถูกต้อง</p></div>
    <% if(cidStr!=null){ %><a href="classroom.jsp?cid=<%=cidStr%>" class="btn btn-ghost btn-sm">← กลับ</a><% } %>
  </div>
  <div class="page" style="max-width:720px">
    <!-- score display (hidden until submit) -->
    <div id="score-box">
      <div class="score-circle"><div class="score-num" id="snNum">0</div><div class="score-sub">คะแนน</div></div>
      <div style="font-family:'Outfit',sans-serif;font-size:22px;font-weight:800;margin-bottom:6px" id="snLabel">-</div>
      <div style="font-size:14px;color:var(--slate);margin-bottom:20px" id="snSub">-</div>
      <div style="display:flex;gap:10px;justify-content:center">
        <button onclick="retake()" class="btn btn-ghost">🔄 ทำอีกครั้ง</button>
        <% if(cidStr!=null){ %><a href="classroom.jsp?cid=<%=cidStr%>" class="btn btn-teal">← กลับห้องเรียน</a><% } %>
      </div>
      <div id="save-status" style="margin-top:12px;font-size:13px;font-weight:600;text-align:center;color:var(--slate)"></div>
    </div>

    <!-- Progress -->
    <div style="display:flex;align-items:center;gap:12px;margin-bottom:22px">
      <div class="pbar" style="flex:1"><div class="pbar-fill" id="prog" style="width:0%"></div></div>
      <span style="font-size:12px;color:var(--slate);white-space:nowrap"><span id="progTxt">0</span>/<%=questions.size()%></span>
    </div>

    <form id="qform">
    <% int qi=0; for(String[] q:questions){ qi++;
       List<String[]> cl=choices.get(q[0]);
       char[] labels={'A','B','C','D','E','F'}; int li=0; %>
    <div class="qcard fu" style="animation-delay:<%=(qi*0.07)%>s" data-qid="<%=q[0]%>">
      <div class="qnum">ข้อที่ <%=qi%> / <%=questions.size()%></div>
      <div class="qtext"><%=q[1]%></div>
      <% for(String[] ch:cl){ %>
      <button type="button" class="choice"
        data-qid="<%=q[0]%>" data-cid="<%=ch[0]%>"
        onclick="pick(this,'<%=q[0]%>','<%=ch[0]%>')">
        <span class="clabel"><%=labels[li++]%></span><%=ch[1]%>
      </button>
      <% } %>
    </div>
    <% } %>
    </form>
    <div style="text-align:center;margin-top:10px">
      <button id="submitBtn" onclick="submitQuiz()" class="btn btn-teal" style="padding:13px 40px;font-size:15px" disabled>
        ส่งคำตอบ ✓
      </button>
    </div>
  </div>
</div></div>

<script>
const CORRECT = <%=jCorrect.toString()%>;
const TOTAL   = <%=questions.size()%>;
const uid     = <%=uid%>;
const QUIZ_ID = <%=qid%>;   // ใช้ชื่อ QUIZ_ID เพื่อไม่ทับ parameter ใน pick()
const ctx     = '<%=request.getContextPath()%>';
const cid     = '<%=cidStr!=null?cidStr:""%>';

const answers = {}; // questionId -> selected choiceId

function pick(btn, questionId, choiceId) {
  // ลบ .sel ออกจากทุก choice ในข้อนี้ก่อน (radio-button pattern)
  const allChoices = document.querySelectorAll('.choice[data-qid="' + questionId + '"]');
  allChoices.forEach(function(b){ b.classList.remove('sel'); });
  // เพิ่ม .sel ให้ตัวที่กด
  btn.classList.add('sel');
  answers[questionId] = choiceId;
  updateProgress();
}

function updateProgress(){
  const done = Object.keys(answers).length;
  const pct  = Math.round(done/TOTAL*100);
  document.getElementById('prog').style.width = pct+'%';
  document.getElementById('progTxt').textContent = done;
  document.getElementById('submitBtn').disabled = done < TOTAL;
}

function submitQuiz(){
  // disable all
  document.querySelectorAll('.choice').forEach(b=>b.disabled=true);
  document.getElementById('submitBtn').disabled=true;

  let score=0;
  // show correct/wrong
  for(const [qid, selCid] of Object.entries(answers)){
    const correctCid = CORRECT[qid];
    document.querySelectorAll(`.choice[data-qid="${qid}"]`).forEach(b=>{
      b.classList.remove('sel');
      if(b.dataset.cid === correctCid) b.classList.add('ok');
      else if(b.dataset.cid === selCid) b.classList.add('no');
    });
    if(selCid === correctCid) score++;
  }

  const pct = Math.round(score/TOTAL*100);
  const pass = pct >= 60;
  const box  = document.getElementById('score-box');
  document.getElementById('snNum').textContent   = score+'/'+TOTAL;
  document.getElementById('snLabel').textContent = pass ? '🎉 ผ่าน!' : '😔 ไม่ผ่าน';
  document.getElementById('snSub').textContent   = pct+'% — '+(pass?'ยอดเยี่ยมมาก!':'ลองทำอีกครั้งนะ');
  box.querySelector('.score-circle').style.borderColor = pass ? 'var(--emerald)' : 'var(--rose)';
  box.style.display='block';
  box.scrollIntoView({behavior:'smooth',block:'start'});

  // Save to server - ส่งเป็น query string เพื่อให้ server อ่านได้แน่นอน
  const saveStatus = document.getElementById('save-status');
  if(saveStatus) saveStatus.textContent = '⏳ กำลังบันทึกผล...';

  const saveUrl = ctx+'/save-result.jsp?uid='+uid+'&qid='+QUIZ_ID+'&score='+score+'&total='+TOTAL;
  fetch(saveUrl,{
    method:'GET',
    credentials:'include'
  }).then(r=>r.json()).then(data=>{
    if(saveStatus){
      if(data.ok){
        saveStatus.textContent = '✅ บันทึกผลเรียบร้อยแล้ว';
        saveStatus.style.color = 'var(--emerald)';
      } else {
        saveStatus.textContent = '❌ บันทึกไม่สำเร็จ: ' + (data.err||'unknown error');
        saveStatus.style.color = 'var(--rose)';
      }
    }
  }).catch(err=>{
    if(saveStatus){
      saveStatus.textContent = '❌ เกิดข้อผิดพลาด: ' + err.message;
      saveStatus.style.color = 'var(--rose)';
    }
  });
}

function retake(){
  window.location.reload();
}
</script>
</body></html>
