<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%
  request.setCharacterEncoding("UTF-8");
  String role = (String) session.getAttribute("role");
  Integer userId = (Integer) session.getAttribute("userId");
  boolean loggedIn = (userId != null);
%>
<!DOCTYPE html>
<html lang="th">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>eLearning — ระบบจัดการเรียนการสอนออนไลน์</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .index-bg {
    min-height: 100vh;
    background: linear-gradient(135deg, #0C0F1A 0%, #111827 40%, #1C2333 100%);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 40px 20px;
    position: relative;
    overflow: hidden;
  }
  .index-bg::before {
    content: '';
    position: absolute;
    width: 600px; height: 600px;
    background: radial-gradient(circle, rgba(14,165,233,0.12) 0%, transparent 70%);
    top: -100px; left: -100px;
    pointer-events: none;
  }
  .index-bg::after {
    content: '';
    position: absolute;
    width: 400px; height: 400px;
    background: radial-gradient(circle, rgba(99,102,241,0.10) 0%, transparent 70%);
    bottom: -50px; right: -50px;
    pointer-events: none;
  }
  .idx-brand {
    display: flex;
    align-items: center;
    gap: 14px;
    margin-bottom: 12px;
    animation: fadeSlideUp 0.6s ease both;
  }
  .idx-logo {
    width: 56px; height: 56px;
    border-radius: 16px;
    background: linear-gradient(135deg, #0EA5E9, #0369A1);
    display: flex; align-items: center; justify-content: center;
    font-size: 28px;
    box-shadow: 0 8px 32px rgba(14,165,233,0.4);
  }
  .idx-sitename {
    font-family: 'Outfit', sans-serif;
    font-size: 36px; font-weight: 900;
    color: #fff; letter-spacing: -1px;
  }
  .idx-sitename span { color: #0EA5E9; }

  .idx-tagline {
    font-family: 'Noto Sans Thai', sans-serif;
    font-size: 16px; color: #94A3B8;
    margin-bottom: 48px; text-align: center;
    animation: fadeSlideUp 0.7s ease 0.1s both;
  }

  .idx-hero {
    text-align: center;
    margin-bottom: 48px;
    animation: fadeSlideUp 0.7s ease 0.15s both;
  }
  .idx-hero h1 {
    font-family: 'Outfit', 'Noto Sans Thai', sans-serif;
    font-size: 48px; font-weight: 900;
    color: #fff;
    line-height: 1.1;
    margin-bottom: 16px;
  }
  .idx-hero h1 .hl {
    background: linear-gradient(90deg, #0EA5E9, #6366F1);
    -webkit-background-clip: text; -webkit-text-fill-color: transparent;
    background-clip: text;
  }
  .idx-hero p {
    font-family: 'Noto Sans Thai', sans-serif;
    font-size: 18px; color: #94A3B8; max-width: 500px; margin: 0 auto;
    line-height: 1.7;
  }

  /* Role cards */
  .role-section {
    width: 100%; max-width: 860px;
    margin-bottom: 40px;
    animation: fadeSlideUp 0.7s ease 0.25s both;
  }
  .role-section-title {
    text-align: center;
    font-family: 'Noto Sans Thai', sans-serif;
    font-size: 13px; font-weight: 600;
    color: #64748B; letter-spacing: 2px; text-transform: uppercase;
    margin-bottom: 20px;
  }
  .role-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
    gap: 16px;
  }
  .role-card {
    background: rgba(255,255,255,0.04);
    border: 1px solid rgba(255,255,255,0.08);
    border-radius: 20px;
    padding: 28px 24px;
    display: flex; flex-direction: column; align-items: center;
    text-align: center;
    transition: all 0.25s ease;
    position: relative;
    overflow: hidden;
    text-decoration: none;
  }
  .role-card::before {
    content: '';
    position: absolute; inset: 0;
    opacity: 0; transition: opacity 0.25s;
    pointer-events: none;
  }
  .role-card:hover {
    transform: translateY(-4px);
    border-color: rgba(255,255,255,0.15);
    box-shadow: 0 16px 48px rgba(0,0,0,0.3);
  }
  .role-card:hover::before { opacity: 1; }

  /* Admin card */
  .role-card.admin { border-color: rgba(245,158,11,0.25); }
  .role-card.admin::before { background: linear-gradient(135deg, rgba(245,158,11,0.06), transparent); }
  .role-card.admin .rc-ico { background: linear-gradient(135deg,#F59E0B,#F97316); }
  .role-card.admin .rc-btn { background: linear-gradient(135deg,#F59E0B,#F97316); color: #fff; }
  .role-card.admin:hover { border-color: rgba(245,158,11,0.5); box-shadow: 0 16px 48px rgba(245,158,11,0.15); }

  /* Teacher card */
  .role-card.teacher { border-color: rgba(99,102,241,0.25); }
  .role-card.teacher::before { background: linear-gradient(135deg, rgba(99,102,241,0.06), transparent); }
  .role-card.teacher .rc-ico { background: linear-gradient(135deg,#6366F1,#8B5CF6); }
  .role-card.teacher .rc-btn { background: linear-gradient(135deg,#6366F1,#8B5CF6); color: #fff; }
  .role-card.teacher:hover { border-color: rgba(99,102,241,0.5); box-shadow: 0 16px 48px rgba(99,102,241,0.15); }

  /* Student card */
  .role-card.student { border-color: rgba(14,165,233,0.25); }
  .role-card.student::before { background: linear-gradient(135deg, rgba(14,165,233,0.06), transparent); }
  .role-card.student .rc-ico { background: linear-gradient(135deg,#0EA5E9,#06B6D4); }
  .role-card.student .rc-btn { background: linear-gradient(135deg,#0EA5E9,#06B6D4); color: #fff; }
  .role-card.student:hover { border-color: rgba(14,165,233,0.5); box-shadow: 0 16px 48px rgba(14,165,233,0.15); }

  .rc-ico {
    width: 56px; height: 56px; border-radius: 16px;
    display: flex; align-items: center; justify-content: center;
    font-size: 26px; margin-bottom: 14px;
    box-shadow: 0 6px 20px rgba(0,0,0,0.25);
  }
  .rc-title {
    font-family: 'Noto Sans Thai', 'Outfit', sans-serif;
    font-size: 18px; font-weight: 700; color: #fff;
    margin-bottom: 8px;
  }
  .rc-desc {
    font-family: 'Noto Sans Thai', sans-serif;
    font-size: 13px; color: #94A3B8;
    line-height: 1.6; margin-bottom: 20px;
  }
  .rc-badge {
    font-size: 11px; font-weight: 600; letter-spacing: 1.5px;
    text-transform: uppercase; padding: 3px 10px;
    border-radius: 20px; margin-bottom: 20px;
  }
  .admin .rc-badge   { background: rgba(245,158,11,0.15); color: #F59E0B; }
  .teacher .rc-badge { background: rgba(99,102,241,0.15); color: #818CF8; }
  .student .rc-badge { background: rgba(14,165,233,0.15); color: #38BDF8; }

  .rc-btn {
    width: 100%; padding: 10px 20px;
    border-radius: 10px; border: none; cursor: pointer;
    font-family: 'Noto Sans Thai', 'Outfit', sans-serif;
    font-size: 14px; font-weight: 600;
    transition: all 0.2s;
    display: inline-flex; align-items: center; justify-content: center; gap: 6px;
    text-decoration: none;
  }
  .rc-btn:hover { opacity: 0.9; transform: scale(1.02); }

  /* Login/Register strip */
  .idx-auth {
    display: flex; align-items: center; gap: 14px;
    animation: fadeSlideUp 0.7s ease 0.35s both;
  }
  .idx-auth-sep { color: #334155; font-size: 13px; }
  .idx-auth a {
    font-family: 'Noto Sans Thai', sans-serif;
    font-size: 14px; font-weight: 600;
    padding: 10px 22px; border-radius: 10px;
    text-decoration: none; transition: all 0.2s;
  }
  .idx-auth .login-btn {
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.12);
    color: #fff;
  }
  .idx-auth .login-btn:hover { background: rgba(255,255,255,0.10); }
  .idx-auth .reg-btn {
    background: linear-gradient(135deg,#0EA5E9,#6366F1);
    color: #fff;
    box-shadow: 0 4px 16px rgba(14,165,233,0.3);
  }
  .idx-auth .reg-btn:hover { opacity: 0.9; transform: translateY(-1px); }

  .idx-logged {
    animation: fadeSlideUp 0.7s ease 0.35s both;
    text-align: center;
  }
  .idx-logged p { font-family: 'Noto Sans Thai',sans-serif; font-size: 14px; color: #64748B; margin-bottom: 12px; }
  .idx-logged a.go-dash {
    background: linear-gradient(135deg,#0EA5E9,#6366F1);
    color: #fff; font-family: 'Noto Sans Thai','Outfit',sans-serif;
    font-size: 15px; font-weight: 700;
    padding: 12px 32px; border-radius: 12px;
    text-decoration: none; display: inline-flex; align-items: center; gap: 8px;
    box-shadow: 0 6px 24px rgba(14,165,233,0.3);
    transition: all 0.2s;
  }
  .idx-logged a.go-dash:hover { opacity: 0.9; transform: translateY(-2px); }

  .idx-footer {
    margin-top: 48px;
    font-family: 'Noto Sans Thai',sans-serif;
    font-size: 12px; color: #334155;
    animation: fadeSlideUp 0.7s ease 0.4s both;
  }

  @keyframes fadeSlideUp {
    from { opacity: 0; transform: translateY(20px); }
    to   { opacity: 1; transform: translateY(0); }
  }
</style>
</head>
<body>
<div class="index-bg">

  <!-- Brand -->
  <div class="idx-brand">
    <div class="idx-logo">📚</div>
    <div class="idx-sitename">e<span>Learning</span></div>
  </div>
  <p class="idx-tagline">ระบบจัดการเรียนการสอนออนไลน์ครบวงจร</p>

  <!-- Hero -->
  <div class="idx-hero">
    <h1>เรียนรู้ได้ทุกที่ทุกเวลา<br>กับ <span class="hl">eLearning</span></h1>
    <p>เรียนรู้ สอน และบริหารจัดการได้ในที่เดียว</p>
  </div>

  <%-- Show role cards based on login status --%>
  <div class="role-section">
    <p class="role-section-title">เลือกเข้าสู่ระบบตามบทบาท</p>
    <div class="role-grid">

      <%-- STUDENT — visible to all or logged-in students --%>
      <% if (!loggedIn || "student".equals(role)) { %>
      <div class="role-card student">
        <div class="rc-ico">🎓</div>
        <div class="rc-badge">นักเรียน</div>
        <div class="rc-title">ห้องเรียนนักเรียน</div>
        <div class="rc-desc">เข้าเรียนบทเรียน ทำแบบทดสอบ และดูผลคะแนนของคุณ</div>
        <% if ("student".equals(role)) { %>
        <a href="dashboard.jsp" class="rc-btn">🏠 ไปยัง Dashboard →</a>
        <% } else { %>
        <a href="login.jsp" class="rc-btn">เข้าสู่ระบบ (นักเรียน) →</a>
        <% } %>
      </div>
      <% } %>

      <%-- TEACHER — visible to all or logged-in teachers --%>
      <% if (!loggedIn || "teacher".equals(role)) { %>
      <div class="role-card teacher">
        <div class="rc-ico">👨‍🏫</div>
        <div class="rc-badge">อาจารย์</div>
        <div class="rc-title">ห้องสอนอาจารย์</div>
        <div class="rc-desc">สร้างวิชา จัดการบทเรียน ตั้งแบบทดสอบ และดูผลการเรียนของนักเรียน</div>
        <% if ("teacher".equals(role)) { %>
        <a href="teacher/t-courses.jsp" class="rc-btn">🏠 ไปยัง Dashboard →</a>
        <% } else { %>
        <a href="login.jsp" class="rc-btn">เข้าสู่ระบบ (อาจารย์) →</a>
        <% } %>
      </div>
      <% } %>

      <%-- ADMIN — only visible to admins --%>
      <% if ("admin".equals(role)) { %>
      <div class="role-card admin">
        <div class="rc-ico">⚙️</div>
        <div class="rc-badge">ผู้ดูแลระบบ</div>
        <div class="rc-title">แผงควบคุมแอดมิน</div>
        <div class="rc-desc">จัดการผู้ใช้ วิชาเรียน การลงทะเบียน และดูผลคะแนนทั้งหมดในระบบ</div>
        <a href="admin/a-courses.jsp" class="rc-btn">⚙️ เข้าสู่แผงควบคุม →</a>
      </div>
      <% } %>

    </div>
  </div>

  <%-- Auth buttons --%>
  <% if (!loggedIn) { %>
  <div class="idx-auth">
    <a href="login.jsp" class="login-btn">🔑 เข้าสู่ระบบ</a>
    <span class="idx-auth-sep">หรือ</span>
    <a href="register.jsp" class="reg-btn">✨ สมัครสมาชิกฟรี</a>
  </div>
  <% } else { %>
  <div class="idx-logged">
    <p>คุณกำลังเข้าสู่ระบบในฐานะ <strong style="color:#fff"><%= session.getAttribute("fullname") %></strong></p>
    <a href="logout.jsp" style="font-family:'Noto Sans Thai',sans-serif;font-size:13px;color:#64748B;text-decoration:underline;margin-top:8px;display:inline-block;">🚪 ออกจากระบบ</a>
  </div>
  <% } %>

  <div class="idx-footer">© 2025 eLearning — ระบบจัดการเรียนการสอนออนไลน์</div>
</div>
</body>
</html>
