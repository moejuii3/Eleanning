<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="/common/db.jsp" %>
<%
    if (isLoggedIn(session)) {
        String r = getRole(session);
        response.sendRedirect(request.getContextPath() +
            ("teacher".equals(r)||"admin".equals(r)?"/teacher/dashboard.jsp":"/student/dashboard.jsp"));
        return;
    }
%>
<!DOCTYPE html>
<html lang="th">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>EduLearn — ระบบจัดการเรียนรู้ออนไลน์</title>
<link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=DM+Sans:ital,wght@0,300;0,400;0,500;1,300&family=Noto+Sans+Thai:wght@300;400;500&display=swap" rel="stylesheet">
<style>
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

:root {
  --black: #0c0c0c;
  --white: #ffffff;
  --gray: #f4f4f4;
  --mid: #888;
  --border: #e2e2e2;
}

html { scroll-behavior: smooth; }
body {
  font-family: 'DM Sans', 'Noto Sans Thai', sans-serif;
  background: var(--white);
  color: var(--black);
  font-size: 15px;
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
}

/* ── NAV ── */
.nav {
  position: fixed;
  top: 0; left: 0; right: 0;
  z-index: 100;
  height: 56px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 2.5rem;
  background: rgba(255,255,255,.92);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid var(--border);
}
.nav-brand {
  display: flex;
  align-items: center;
  gap: 9px;
  text-decoration: none;
}
.nav-mark {
  width: 28px; height: 28px;
  background: var(--black);
  border-radius: 4px;
  display: flex; align-items: center; justify-content: center;
  font-family: 'Syne', sans-serif;
  font-size: .56rem; font-weight: 800;
  color: var(--white);
  letter-spacing: .01em;
}
.nav-name {
  font-family: 'Syne', sans-serif;
  font-size: .95rem; font-weight: 800;
  color: var(--black);
  letter-spacing: -.03em;
}
.nav-links { display: flex; align-items: center; gap: .5rem; }
.nav-link {
  font-size: .8rem; font-weight: 500;
  color: var(--mid);
  text-decoration: none;
  padding: 6px 14px;
  border-radius: 4px;
  border: 1px solid transparent;
  transition: all .15s;
}
.nav-link:hover { color: var(--black); background: var(--gray); }
.nav-link.cta {
  background: var(--black);
  color: var(--white);
  border-color: var(--black);
  font-weight: 600;
}
.nav-link.cta:hover { background: #2a2a2a; }

/* ── HERO ── */
.hero {
  min-height: 100vh;
  display: grid;
  grid-template-columns: 1fr 1fr;
  padding-top: 56px;
}
.hero-left {
  background: var(--black);
  display: flex;
  flex-direction: column;
  justify-content: center;
  padding: 5rem 4rem 5rem 3.5rem;
  position: relative;
  overflow: hidden;
}
/* Subtle grid texture on black side */
.hero-left::before {
  content: '';
  position: absolute; inset: 0;
  background-image:
    linear-gradient(rgba(255,255,255,.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255,255,255,.04) 1px, transparent 1px);
  background-size: 48px 48px;
}
.hero-kicker {
  position: relative;
  display: inline-flex;
  align-items: center;
  gap: 7px;
  font-size: .67rem;
  font-weight: 500;
  letter-spacing: .14em;
  text-transform: uppercase;
  color: rgba(255,255,255,.45);
  margin-bottom: 1.5rem;
}
.hero-kicker::before {
  content: '';
  width: 20px; height: 1px;
  background: rgba(255,255,255,.35);
  flex-shrink: 0;
}
.hero-h1 {
  position: relative;
  font-family: 'Syne', sans-serif;
  font-size: clamp(2.4rem, 4.5vw, 3.5rem);
  font-weight: 800;
  line-height: 1.07;
  letter-spacing: -.04em;
  color: var(--white);
  margin-bottom: 1.5rem;
}
.hero-h1 em {
  font-style: italic;
  font-family: 'DM Sans', sans-serif;
  font-weight: 300;
  color: rgba(255,255,255,.6);
}
.hero-sub {
  position: relative;
  font-size: .9rem;
  font-weight: 300;
  color: rgba(255,255,255,.5);
  line-height: 1.75;
  max-width: 340px;
  margin-bottom: 2.5rem;
}
.hero-actions {
  position: relative;
  display: flex;
  flex-direction: column;
  gap: .75rem;
  max-width: 240px;
}
.btn-main {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: .9rem 1.25rem;
  border-radius: 6px;
  font-family: 'Syne', sans-serif;
  font-size: .82rem;
  font-weight: 700;
  letter-spacing: -.01em;
  text-decoration: none;
  transition: all .15s;
}
.btn-main .arrow { font-size: .9rem; transition: transform .15s; }
.btn-main:hover .arrow { transform: translateX(4px); }
.btn-white { background: var(--white); color: var(--black); }
.btn-white:hover { background: #f0f0f0; color: var(--black); }
.btn-ghost-w {
  background: transparent;
  color: rgba(255,255,255,.65);
  border: 1px solid rgba(255,255,255,.2);
}
.btn-ghost-w:hover { background: rgba(255,255,255,.07); color: var(--white); border-color: rgba(255,255,255,.4); }

/* ── HERO RIGHT ── */
.hero-right {
  background: var(--gray);
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  padding: 4rem 3.5rem;
  gap: 0;
}
.stat-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1px;
  background: var(--border);
  border: 1px solid var(--border);
  border-radius: 8px;
  overflow: hidden;
  margin-bottom: 1.5rem;
}
.stat-cell {
  background: var(--white);
  padding: 1.25rem 1.5rem;
}
.stat-n {
  font-family: 'Syne', sans-serif;
  font-size: 2rem;
  font-weight: 800;
  letter-spacing: -.05em;
  color: var(--black);
  line-height: 1;
  margin-bottom: .2rem;
}
.stat-l {
  font-size: .72rem;
  font-weight: 400;
  color: var(--mid);
  letter-spacing: .02em;
}

.feat-list { display: flex; flex-direction: column; gap: 1px; }
.feat-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: .9rem 0;
  border-bottom: 1px solid var(--border);
  cursor: default;
}
.feat-row:last-child { border-bottom: none; }
.feat-tag {
  font-family: 'Syne', sans-serif;
  font-size: .72rem;
  font-weight: 700;
  letter-spacing: -.01em;
  color: var(--black);
}
.feat-info {
  font-size: .72rem;
  color: var(--mid);
  font-weight: 400;
  text-align: right;
  max-width: 200px;
  line-height: 1.4;
}
.feat-dot {
  width: 6px; height: 6px;
  border-radius: 50%;
  background: var(--black);
  flex-shrink: 0;
  margin: 0 1rem;
}

/* ── BOTTOM STRIP ── */
.strip {
  border-top: 1px solid var(--border);
  padding: 1.25rem 3.5rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  background: var(--white);
}
.strip-roles {
  display: flex;
  gap: .5rem;
}
.role-pill {
  font-size: .7rem;
  font-weight: 600;
  letter-spacing: .04em;
  text-transform: uppercase;
  padding: 3px 10px;
  border-radius: 2px;
  border: 1px solid var(--border);
  color: var(--mid);
  background: var(--gray);
}
.strip-copy {
  font-size: .7rem;
  color: var(--mid);
}

/* ── RESPONSIVE ── */
@media (max-width: 768px) {
  .nav { padding: 0 1.25rem; }
  .hero { grid-template-columns: 1fr; }
  .hero-left { padding: 3.5rem 1.75rem; min-height: 65vh; }
  .hero-right { padding: 2.5rem 1.75rem; }
  .strip { padding: 1rem 1.75rem; flex-direction: column; align-items: flex-start; }
  .stat-row { grid-template-columns: 1fr 1fr; }
}
</style>
</head>
<body>

<!-- NAV -->
<nav class="nav">
  <a href="#" class="nav-brand">
    <div class="nav-mark">EL</div>
    <span class="nav-name">EduLearn</span>
  </a>
  <div class="nav-links">
    <a href="<%= request.getContextPath() %>/login.jsp" class="nav-link">เข้าสู่ระบบ</a>
    <a href="<%= request.getContextPath() %>/register.jsp" class="nav-link cta">สมัครสมาชิก</a>
  </div>
</nav>

<!-- HERO -->
<section class="hero">

  <!-- LEFT — Black -->
  <div class="hero-left">
    <div class="hero-kicker">LMS Platform &nbsp;·&nbsp; 2026</div>
    <h1 class="hero-h1">
      เรียนรู้<br>
      <em>อย่างมีระบบ</em><br>
      วัดผลได้จริง
    </h1>
    <p class="hero-sub">
      ระบบจัดการบทเรียนและข้อสอบออนไลน์<br>
      สำหรับครูและนักเรียน ครบวงจรในที่เดียว
    </p>
    <div class="hero-actions">
      <a href="<%= request.getContextPath() %>/register.jsp" class="btn-main btn-white">
        <span>เริ่มใช้งานฟรี</span>
        <span class="arrow">→</span>
      </a>
      <a href="<%= request.getContextPath() %>/login.jsp" class="btn-main btn-ghost-w">
        <span>มีบัญชีอยู่แล้ว</span>
        <span class="arrow">→</span>
      </a>
    </div>
  </div>

  <!-- RIGHT — Light -->
  <div class="hero-right">

    <div class="stat-row">
      <div class="stat-cell">
        <div class="stat-n">3</div>
        <div class="stat-l">รูปแบบข้อสอบ</div>
      </div>
      <div class="stat-cell">
        <div class="stat-n">100%</div>
        <div class="stat-l">ตรวจอัตโนมัติ</div>
      </div>
      <div class="stat-cell">
        <div class="stat-n">∞</div>
        <div class="stat-l">จำนวนตัวเลือก</div>
      </div>
      <div class="stat-cell">
        <div class="stat-n">3</div>
        <div class="stat-l">ระดับผู้ใช้งาน</div>
      </div>
    </div>

    <div class="feat-list">
      <div class="feat-row">
        <span class="feat-tag">จัดการบทเรียน</span>
        <div class="feat-dot"></div>
        <span class="feat-info">สื่อการสอน วิดีโอ PDF เนื้อหา</span>
      </div>
      <div class="feat-row">
        <span class="feat-tag">Pre · During · Post</span>
        <div class="feat-dot"></div>
        <span class="feat-info">ข้อสอบ 3 ช่วง สุ่มข้อได้</span>
      </div>
      <div class="feat-row">
        <span class="feat-tag">ติดตามความก้าวหน้า</span>
        <div class="feat-dot"></div>
        <span class="feat-info">คะแนน ข้อผิด ประวัติสอบ</span>
      </div>
      <div class="feat-row">
        <span class="feat-tag">Admin Control</span>
        <div class="feat-dot"></div>
        <span class="feat-info">จัดการผู้ใช้ทุกบทบาท</span>
      </div>
    </div>

  </div>
</section>

<!-- BOTTOM STRIP -->
<div class="strip">
  <div class="strip-roles">
    <span class="role-pill">Student</span>
    <span class="role-pill">Teacher</span>
    <span class="role-pill">Admin</span>
  </div>
  <span class="strip-copy">&copy; 2026 EduLearn · ระบบจัดการเรียนรู้ออนไลน์</span>
</div>

</body>
</html>
