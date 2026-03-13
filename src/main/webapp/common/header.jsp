<%-- common/header.jsp — EduLearn v3 · Monochrome Minimal --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String _role  = (String) session.getAttribute("role");
    String _name  = (String) session.getAttribute("fullName");
    String _title = (pageTitle == null) ? "EduLearn" : pageTitle;
    String _init  = (_name!=null && !_name.isEmpty()) ? String.valueOf(_name.charAt(0)).toUpperCase() : "U";
%>
<!DOCTYPE html>
<html lang="th">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><%= _title %> — EduLearn</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;500;600;700;800&family=DM+Sans:ital,wght@0,300;0,400;0,500;0,600;0,700;1,400&family=JetBrains+Mono:wght@400;500;700&family=Noto+Sans+Thai:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<style>
/* ================================================================
   EduLearn v3 — Monochrome Minimal
   ================================================================ */
:root {
  /* ── Monochrome Scale ── */
  --black:     #0c0c0c;
  --gray-900:  #171717;
  --gray-800:  #262626;
  --gray-700:  #404040;
  --gray-600:  #525252;
  --gray-500:  #737373;
  --gray-400:  #a3a3a3;
  --gray-300:  #d4d4d4;
  --gray-200:  #e5e5e5;
  --gray-100:  #f5f5f5;
  --gray-50:   #fafafa;
  --white:     #ffffff;

  /* ── Semantic ── */
  --bg:        var(--gray-50);
  --surface:   var(--white);
  --panel:     var(--white);
  --border:    var(--gray-200);
  --border-strong: var(--gray-300);
  --ink:       var(--gray-900);
  --sub:       var(--gray-600);
  --muted:     var(--gray-400);
  --ghost:     var(--gray-300);

  /* ── Status (muted, still colorful) ── */
  --green:     #16a34a;
  --green-bg:  #f0fdf4;
  --amber:     #d97706;
  --amber-bg:  #fffbeb;
  --red:       #dc2626;
  --red-bg:    #fef2f2;
  --blue:      #2563eb;
  --blue-bg:   #eff6ff;

  /* ── Typography ── */
  --font-display: 'Syne', 'Noto Sans Thai', sans-serif;
  --font-body:    'DM Sans', 'Noto Sans Thai', sans-serif;
  --font-mono:    'JetBrains Mono', monospace;

  /* ── Layout ── */
  --sidebar-w: 224px;
  --nav-h:     52px;

  /* ── Radius ── */
  --r-xs: 2px;
  --r-sm: 4px;
  --r:    6px;
  --r-lg: 10px;
  --r-xl: 14px;
}

/* ── RESET ── */
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html { scroll-behavior: smooth; }
body {
  font-family: var(--font-body);
  background: var(--bg);
  color: var(--ink);
  font-size: 14px;
  line-height: 1.65;
  -webkit-font-smoothing: antialiased;
}
h1,h2,h3,h4,h5,h6 {
  font-family: var(--font-display);
  font-weight: 700;
  line-height: 1.25;
  color: var(--ink);
}
a { text-decoration: none; color: inherit; }
::-webkit-scrollbar { width: 4px; height: 4px; }
::-webkit-scrollbar-track { background: var(--gray-100); }
::-webkit-scrollbar-thumb { background: var(--gray-300); border-radius: 99px; }
::-webkit-scrollbar-thumb:hover { background: var(--gray-400); }

/* ══════════════════════════════════════
   TOP NAV
   ══════════════════════════════════════ */
/* ── Nav links (horizontal) ── */
.nav-links {
  display: flex; align-items: center; gap: 2px; flex: 1;
}
.n-link {
  display: inline-flex; align-items: center; gap: 6px;
  padding: 5px 11px; border-radius: var(--r-sm);
  font-size: .8rem; font-weight: 500; font-family: var(--font-body);
  color: rgba(255,255,255,.55); text-decoration: none; transition: all .12s; white-space: nowrap;
}
.n-link:hover { background: rgba(255,255,255,.1); color: var(--white); }
.n-link.active { background: rgba(255,255,255,.14); color: var(--white); font-weight: 600; }
.nav-right { display: flex; align-items: center; gap: .45rem; flex-shrink: 0; }
.nav-sep { width: 1px; height: 18px; background: rgba(255,255,255,.12); margin: 0 .2rem; }
.nav-hamburger {
  display: none; flex-direction: column; gap: 4px;
  cursor: pointer; padding: 5px; border: none; background: transparent;
}
.nav-hamburger span { width: 20px; height: 1.5px; background: rgba(255,255,255,.7); border-radius: 2px; display: block; }
.mobile-menu {
  display: none; position: fixed; top: var(--nav-h); left: 0; right: 0;
  background: var(--black); border-bottom: 1px solid rgba(255,255,255,.1);
  padding: .75rem 1rem; z-index: 899; flex-direction: column; gap: 2px;
}
.mobile-menu.open { display: flex; }
.mobile-menu .n-link { font-size: .85rem; padding: .55rem .75rem; }

.top-nav {
  position: sticky;
  top: 0;
  z-index: 900;
  height: var(--nav-h);
  background: var(--black);
  display: flex;
  align-items: center;
  padding: 0 1.5rem;
  gap: 0;
  border-bottom: 1px solid rgba(255,255,255,.08);
}
.nav-brand {
  display: flex;
  align-items: center;
  gap: 9px;
  text-decoration: none;
  flex-shrink: 0;
  margin-right: 1.25rem;
}
.brand-mark {
  width: 28px;
  height: 28px;
  background: var(--white);
  border-radius: var(--r-sm);
  display: flex;
  align-items: center;
  justify-content: center;
  font-family: var(--font-display);
  font-size: .6rem;
  font-weight: 800;
  color: var(--black);
  letter-spacing: -.02em;
}
.brand-text {
  font-family: var(--font-display);
  font-size: 1rem;
  font-weight: 800;
  color: var(--white);
  letter-spacing: -.03em;
}
.nav-spacer { display: none; }

/* ══════════════════════════════════════
   SIDEBAR (hidden - using navbar now)
   ══════════════════════════════════════ */
.sidebar { display: none !important; }
.sidebar-section, .sidebar-label, .sidebar-sep, .s-link { display: none !important; }

/* ══════════════════════════════════════
   LAYOUT (full-width, no sidebar)
   ══════════════════════════════════════ */
.app-layout { min-height: calc(100vh - var(--nav-h)); background: var(--bg); }
.app-main {
  max-width: 1080px;
  margin: 0 auto;
  padding: 1.75rem 2rem;
}
@media(max-width: 860px) {
  .app-main { padding: 1rem; }
  .nav-links { display: none; }
  .nav-name  { display: none; }
  .nav-hamburger { display: flex; }
}
  font-family: var(--font-display);
  font-size: .6rem;
  font-weight: 700;
  letter-spacing: .1em;
  text-transform: uppercase;
  padding: 3px 8px;
  border-radius: var(--r-sm);
  background: rgba(255,255,255,.1);
  color: rgba(255,255,255,.7);
  border: 1px solid rgba(255,255,255,.15);
}

.nav-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: var(--white);
  color: var(--black);
  font-family: var(--font-display);
  font-size: .65rem;
  font-weight: 800;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.nav-name {
  font-size: .78rem;
  font-weight: 500;
  color: rgba(255,255,255,.75);
  white-space: nowrap;
  max-width: 110px;
  overflow: hidden;
  text-overflow: ellipsis;
}
.nav-btn {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 10px;
  border-radius: var(--r-sm);
  font-size: .75rem;
  font-weight: 600;
  font-family: var(--font-body);
  background: transparent;
  border: 1px solid rgba(255,255,255,.2);
  color: rgba(255,255,255,.75);
  cursor: pointer;
  transition: all .12s;
  text-decoration: none;
}
.nav-btn:hover { background: rgba(255,255,255,.12); color: var(--white); border-color: rgba(255,255,255,.35); }
.nav-btn.logout:hover { background: rgba(220,38,38,.25); border-color: rgba(220,38,38,.4); color: #fca5a5; }
.nav-btn svg { width: 13px; height: 13px; }

/* ══════════════════════════════════════
   PAGE HEADING
   ══════════════════════════════════════ */
.page-hd { margin-bottom: 1.5rem; }
.page-hd-eyebrow {
  font-family: var(--font-display);
  font-size: .58rem;
  font-weight: 700;
  color: var(--muted);
  text-transform: uppercase;
  letter-spacing: .14em;
  margin-bottom: .25rem;
}
.page-hd h2 {
  font-family: var(--font-display);
  font-size: 1.45rem;
  font-weight: 800;
  letter-spacing: -.03em;
  margin: 0 0 .2rem;
}
.page-hd p { font-size: .84rem; color: var(--sub); margin: 0; }
.page-hd-row {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 1rem;
  flex-wrap: wrap;
}

/* ══════════════════════════════════════
   STATS GRID
   ══════════════════════════════════════ */
.stat-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
  gap: .65rem;
  margin-bottom: 1.25rem;
}
.stat-card {
  background: var(--white);
  border: 1.5px solid var(--border);
  border-radius: var(--r-lg);
  padding: .9rem 1rem;
}
.stat-card:hover { border-color: var(--gray-400); }
.stat-num {
  font-family: var(--font-display);
  font-size: 1.6rem;
  font-weight: 800;
  line-height: 1;
  letter-spacing: -.04em;
  color: var(--ink);
  margin-bottom: .2rem;
}
.stat-num.green { color: var(--green); }
.stat-num.amber { color: var(--amber); }
.stat-num.red   { color: var(--red); }
.stat-num.blue  { color: var(--blue); }
.stat-lbl { font-size: .72rem; color: var(--muted); font-weight: 500; line-height: 1.3; }

/* ══════════════════════════════════════
   PANEL / CARD
   ══════════════════════════════════════ */
.panel {
  background: var(--white);
  border: 1.5px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  margin-bottom: 1rem;
}
.panel-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: .75rem;
  padding: .8rem 1.1rem;
  border-bottom: 1.5px solid var(--border);
  background: var(--gray-50);
}
.panel-head h5 {
  font-family: var(--font-display);
  font-size: .88rem;
  font-weight: 700;
  margin: 0;
  letter-spacing: -.02em;
}
.panel-head-stripe {
  border-left: 3px solid var(--black);
  background: var(--white);
}
.panel-body { padding: 1.1rem; }

/* ══════════════════════════════════════
   LESSON GRID (student)
   ══════════════════════════════════════ */
.lesson-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: .85rem;
}
.lesson-card {
  background: var(--white);
  border: 1.5px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  display: flex;
  flex-direction: column;
  transition: border-color .13s;
}
.lesson-card:hover { border-color: var(--gray-400); }
.l-top { height: 2.5px; background: var(--black); }
.l-top.done   { background: var(--green); }
.l-top.locked { background: var(--gray-200); }
.lesson-body { padding: .9rem 1rem .6rem; flex: 1; }
.lesson-ord {
  font-family: var(--font-mono);
  font-size: .62rem;
  font-weight: 500;
  color: var(--muted);
  letter-spacing: .04em;
  margin-bottom: .3rem;
}
.lesson-title { font-weight: 700; font-size: .88rem; color: var(--ink); line-height: 1.35; margin-bottom: .3rem; }
.lesson-desc  { font-size: .75rem; color: var(--muted); line-height: 1.5; }
.lesson-foot {
  padding: .6rem 1rem .8rem;
  border-top: 1.5px solid var(--border);
  display: flex;
  align-items: center;
  gap: .5rem;
}

/* ══════════════════════════════════════
   BUTTONS
   ══════════════════════════════════════ */
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  font-family: var(--font-body);
  font-weight: 600;
  border-radius: var(--r-sm);
  border: 1.5px solid transparent;
  cursor: pointer;
  transition: all .12s;
  text-decoration: none;
  white-space: nowrap;
  line-height: 1.3;
  padding: 7px 14px;
  font-size: .82rem;
  letter-spacing: -.01em;
}
.btn svg { width: 14px; height: 14px; flex-shrink: 0; }
.btn-sm  { padding: 5px 11px; font-size: .76rem; }
.btn-xs  { padding: 3px 8px; font-size: .71rem; }
.btn-lg  { padding: 10px 20px; font-size: .9rem; }
.btn-full { width: 100%; }

/* Black — primary */
.btn-primary {
  background: var(--black);
  color: var(--white) !important;
  border-color: var(--black);
}
.btn-primary:hover { background: var(--gray-800); border-color: var(--gray-800); color: var(--white) !important; }
.btn-primary svg { color: var(--white); }

/* Outline */
.btn-outline, .btn-secondary {
  background: transparent;
  border-color: var(--border-strong);
  color: var(--sub) !important;
}
.btn-outline:hover, .btn-secondary:hover {
  background: var(--gray-100);
  border-color: var(--gray-400);
  color: var(--ink) !important;
}

/* Ghost */
.btn-ghost {
  background: var(--gray-100);
  border-color: var(--border);
  color: var(--sub) !important;
}
.btn-ghost:hover { background: var(--gray-200); color: var(--ink) !important; }

/* Danger */
.btn-danger, .btn-outline-danger {
  background: transparent;
  border-color: rgba(220,38,38,.3);
  color: var(--red) !important;
}
.btn-danger:hover, .btn-outline-danger:hover { background: var(--red-bg); border-color: rgba(220,38,38,.5); }

/* Success */
.btn-success, .btn-outline-success {
  background: transparent;
  border-color: rgba(22,163,74,.3);
  color: var(--green) !important;
}
.btn-success:hover, .btn-outline-success:hover { background: var(--green-bg); border-color: rgba(22,163,74,.5); }

/* Outline-black (link-like) */
.btn-outline-primary {
  background: transparent;
  border-color: var(--border-strong);
  color: var(--ink) !important;
}
.btn-outline-primary:hover { background: var(--gray-100); }
.btn-dark { background: var(--gray-900); border-color: var(--gray-900); color: var(--white) !important; }
.btn-dark:hover { background: var(--gray-800); }
.w-100 { width: 100%; }

/* ══════════════════════════════════════
   BADGES
   ══════════════════════════════════════ */
.badge {
  font-family: var(--font-body);
  font-size: .67rem;
  font-weight: 700;
  padding: 2px 7px;
  border-radius: var(--r-xs);
  display: inline-block;
  letter-spacing: .01em;
}
.badge.bg-success   { background: var(--green-bg) !important; color: var(--green) !important; border: 1px solid rgba(22,163,74,.2); }
.badge.bg-danger    { background: var(--red-bg) !important; color: var(--red) !important; border: 1px solid rgba(220,38,38,.2); }
.badge.bg-warning   { background: var(--amber-bg) !important; color: var(--amber) !important; border: 1px solid rgba(217,119,6,.2); }
.badge.bg-info      { background: var(--blue-bg) !important; color: var(--blue) !important; border: 1px solid rgba(37,99,235,.2); }
.badge.bg-secondary { background: var(--gray-100) !important; color: var(--gray-600) !important; border: 1px solid var(--border); }
.badge.bg-primary   { background: var(--gray-900) !important; color: var(--white) !important; }

/* ── Status Chips ── */
.chip, .status-chip {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: .7rem;
  font-weight: 600;
  font-family: var(--font-body);
  padding: 2px 8px;
  border-radius: var(--r-xs);
  border: 1px solid var(--border);
  white-space: nowrap;
  background: var(--gray-100);
  color: var(--sub);
}
.chip.done,     .status-chip.done     { background: var(--green-bg); color: var(--green); border-color: rgba(22,163,74,.2); }
.chip.progress, .status-chip.progress { background: var(--gray-900); color: var(--white); border-color: var(--gray-900); }
.chip.locked,   .status-chip.locked   { background: var(--gray-100); color: var(--muted); border-color: var(--border); }
.chip.new,      .status-chip.new      { background: transparent; color: var(--muted); border-color: var(--border); }

/* ══════════════════════════════════════
   TABLES
   ══════════════════════════════════════ */
.table { font-size: .83rem; border-collapse: separate; border-spacing: 0; }
.table th {
  font-family: var(--font-display);
  font-size: .67rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: .08em;
  color: var(--muted);
  background: var(--gray-50);
  border-bottom: 1.5px solid var(--border) !important;
  padding: .65rem .9rem !important;
  white-space: nowrap;
}
.table td {
  padding: .65rem .9rem !important;
  border-bottom: 1px solid var(--border) !important;
  vertical-align: middle;
  color: var(--ink);
}
.table tbody tr:last-child td { border-bottom: none !important; }
.table tbody tr:hover td { background: var(--gray-50); }
.table-responsive { overflow-x: auto; }

/* ══════════════════════════════════════
   FORMS
   ══════════════════════════════════════ */
.form-control, .form-select {
  font-family: var(--font-body);
  font-size: .84rem;
  background: var(--white);
  border: 1.5px solid var(--border-strong);
  border-radius: var(--r-sm);
  color: var(--ink);
  padding: .45rem .75rem;
  transition: border-color .12s;
}
.form-control:focus, .form-select:focus {
  border-color: var(--black) !important;
  box-shadow: 0 0 0 2px rgba(0,0,0,.08) !important;
  outline: none;
}
.form-control::placeholder { color: var(--muted); }
.form-control:disabled, .form-control[readonly] { background: var(--gray-100); color: var(--muted); }
.form-label {
  font-family: var(--font-body);
  font-size: .78rem;
  font-weight: 600;
  color: var(--gray-700);
  margin-bottom: .3rem;
  display: block;
}
.form-text { font-size: .72rem; color: var(--muted); margin-top: .2rem; }
.input-group-text {
  background: var(--gray-100);
  border: 1.5px solid var(--border-strong);
  border-radius: var(--r-sm);
  font-size: .82rem;
  color: var(--sub);
}

/* ══════════════════════════════════════
   ALERTS
   ══════════════════════════════════════ */
.alert {
  font-size: .83rem;
  border-radius: var(--r-sm);
  border: 1.5px solid;
  padding: .7rem 1rem;
}
.alert-success { background: var(--green-bg); border-color: rgba(22,163,74,.3); color: var(--green); }
.alert-danger  { background: var(--red-bg);   border-color: rgba(220,38,38,.3); color: var(--red); }
.alert-warning { background: var(--amber-bg); border-color: rgba(217,119,6,.3); color: var(--amber); }
.alert-info    { background: var(--blue-bg);  border-color: rgba(37,99,235,.3); color: var(--blue); }

/* ══════════════════════════════════════
   PROGRESS
   ══════════════════════════════════════ */
.prog-wrap { height: 4px; background: var(--gray-200); border-radius: 99px; overflow: hidden; }
.prog-fill { height: 100%; border-radius: 99px; background: var(--black); transition: width .5s; }
.prog-fill.green { background: var(--green); }
.prog-fill.amber { background: var(--amber); }
.prog-fill.red   { background: var(--red); }

/* ══════════════════════════════════════
   MODALS
   ══════════════════════════════════════ */
.modal-content {
  border: 1.5px solid var(--border-strong) !important;
  border-radius: var(--r-xl) !important;
  box-shadow: 0 8px 40px rgba(0,0,0,.12) !important;
  overflow: hidden;
  background: var(--white);
}
.modal-header {
  border-bottom: 1.5px solid var(--border) !important;
  padding: .9rem 1.25rem !important;
  background: var(--gray-50);
}
.modal-header .modal-title {
  font-family: var(--font-display);
  font-size: .9rem;
  font-weight: 700;
  color: var(--ink);
  letter-spacing: -.02em;
}
.modal-body  { padding: 1.25rem !important; background: var(--white); }
.modal-footer {
  border-top: 1.5px solid var(--border) !important;
  padding: .8rem 1.25rem !important;
  background: var(--gray-50);
}
.modal-backdrop { background: rgba(0,0,0,.45) !important; }
.btn-close { opacity: .5; }
.btn-close:hover { opacity: .9; }

/* ══════════════════════════════════════
   SCORE RING
   ══════════════════════════════════════ */
.score-ring {
  width: 90px; height: 90px;
  border-radius: 50%;
  border: 3px solid var(--border-strong);
  display: flex; flex-direction: column;
  align-items: center; justify-content: center;
  margin: 0 auto;
}
.score-ring.pass { border-color: var(--green); color: var(--green); background: var(--green-bg); }
.score-ring.fail { border-color: var(--red); color: var(--red); background: var(--red-bg); }
.score-ring .score-n { font-family: var(--font-display); font-size: 1.4rem; font-weight: 800; line-height: 1; }
.score-ring .score-s { font-size: .58rem; color: var(--muted); margin-top: 1px; }

/* ══════════════════════════════════════
   EMPTY STATE
   ══════════════════════════════════════ */
.empty-state {
  text-align: center;
  padding: 3rem 1.5rem;
  color: var(--muted);
}
.empty-state svg { width: 32px; height: 32px; color: var(--gray-300); margin-bottom: .75rem; }
.empty-state p { font-size: .84rem; margin-top: .3rem; }

/* ══════════════════════════════════════
   SORTABLE
   ══════════════════════════════════════ */
.sortable-ghost { opacity: .2; background: var(--gray-100) !important; }
.drag-handle { cursor: grab; color: var(--muted); }
.drag-handle:active { cursor: grabbing; }

/* ══════════════════════════════════════
   DIVIDER
   ══════════════════════════════════════ */
.rule { border: none; border-top: 1.5px solid var(--border); margin: 1rem 0; }

/* ══════════════════════════════════════
   TABS
   ══════════════════════════════════════ */
.tab-bar {
  display: flex;
  gap: 1px;
  background: var(--border);
  border-radius: var(--r-sm);
  padding: 2px;
  margin-bottom: 1rem;
  width: fit-content;
}
.tab-btn {
  padding: 5px 14px;
  font-size: .78rem;
  font-weight: 600;
  font-family: var(--font-body);
  color: var(--sub);
  border-radius: 3px;
  cursor: pointer;
  transition: all .1s;
  border: none;
  background: transparent;
  display: flex;
  align-items: center;
  gap: 5px;
}
.tab-btn svg { width: 13px; height: 13px; }
.tab-btn.active { background: var(--white); color: var(--ink); box-shadow: 0 1px 3px rgba(0,0,0,.08); }
.tab-panel { display: none; }
.tab-panel.active { display: block; }

/* ══════════════════════════════════════
   QUESTION / CHOICE (teacher)
   ══════════════════════════════════════ */
.choice-row {
  display: grid; grid-template-columns: 28px 1fr 22px;
  align-items: center; gap: 5px;
  background: var(--gray-50);
  border: 1px solid var(--border);
  border-radius: var(--r-sm);
  padding: 5px 8px;
  margin-bottom: 5px;
  transition: border-color .1s;
}
.choice-row.is-correct { border-color: var(--green); background: var(--green-bg); }
.choice-row:hover { border-color: var(--gray-400); }
.choice-num {
  font-family: var(--font-mono); font-size: .7rem; font-weight: 700;
  color: var(--muted); text-align: center;
}
.choice-input {
  border: none; background: transparent; font-size: .82rem; color: var(--ink);
  padding: 0; outline: none; font-family: var(--font-body);
}
.choice-check { width: 15px; height: 15px; accent-color: var(--green); cursor: pointer; }
.mchoice-row {
  display: grid; grid-template-columns: 28px 1fr 22px;
  align-items: center; gap: 5px;
  background: var(--gray-50);
  border: 1px solid var(--border);
  border-radius: var(--r-sm);
  padding: 5px 8px;
  margin-bottom: 5px;
}
.mchoice-row.is-correct { border-color: var(--green); background: var(--green-bg); }
.mchoice-num { font-family: var(--font-mono); font-size: .7rem; font-weight: 700; color: var(--muted); text-align: center; }
.mchoice-input { border: none; background: transparent; font-size: .82rem; color: var(--ink); padding: 0; outline: none; font-family: var(--font-body); }
.mchoice-check { width: 15px; height: 15px; accent-color: var(--green); cursor: pointer; }
.add-choice-btn, .add-mchoice-btn {
  font-size: .75rem; font-weight: 600; color: var(--sub);
  background: transparent; border: 1.5px dashed var(--border-strong);
  border-radius: var(--r-sm); padding: 5px 12px; cursor: pointer;
  font-family: var(--font-body); width: 100%; text-align: left;
  transition: all .12s;
}
.add-choice-btn:hover, .add-mchoice-btn:hover { border-color: var(--black); color: var(--ink); background: var(--gray-50); }
.f-lbl { font-size: .78rem; font-weight: 600; color: var(--gray-700); margin-bottom: .3rem; display: block; font-family: var(--font-body); }
.f-hint { font-size: .72rem; color: var(--muted); margin-bottom: .65rem; display: block; }

/* ══════════════════════════════════════
   MISC
   ══════════════════════════════════════ */
.text-muted  { color: var(--muted) !important; }
.text-center { text-align: center; }
.ms-auto     { margin-left: auto; }
.mb-0 { margin-bottom: 0; }
.mb-1 { margin-bottom: .25rem; }
.mb-2 { margin-bottom: .5rem; }
.mb-3 { margin-bottom: 1rem; }
.mb-4 { margin-bottom: 1.5rem; }
.mt-auto { margin-top: auto; }

/* ── Inline icon helpers ── */
.icon-sm svg { width: 14px; height: 14px; vertical-align: -2px; }
.icon-xs svg { width: 12px; height: 12px; vertical-align: -1px; }

@media(max-width:767px){
  .lesson-grid { grid-template-columns: 1fr; }
  .stat-grid   { grid-template-columns: 1fr 1fr; }
}
</style>
</head>
<body>

<!-- ═══ TOP NAV ═══ -->
<nav class="top-nav">
  <a href="<%= request.getContextPath() %>/" class="nav-brand">
    <div class="brand-mark">EL</div>
    <span class="brand-text">EduLearn</span>
  </a>

  <% if(_role != null){ %>
  <!-- Desktop nav links -->
  <div class="nav-links" id="navLinks">
    <% if("student".equals(_role)){ %>
      <a class="n-link" href="<%= request.getContextPath() %>/student/dashboard.jsp">
        <i data-lucide="layout-dashboard"></i> แดชบอร์ด
      </a>
      <a class="n-link" href="<%= request.getContextPath() %>/student/courses.jsp">
        <i data-lucide="book-open"></i> บทเรียน
      </a>
      <a class="n-link" href="<%= request.getContextPath() %>/student/results.jsp">
        <i data-lucide="bar-chart-2"></i> ผลคะแนน
      </a>
      <a class="n-link" href="<%= request.getContextPath() %>/student/progress.jsp">
        <i data-lucide="trending-up"></i> ความก้าวหน้า
      </a>
    <% } else if("teacher".equals(_role) || "admin".equals(_role)){ %>
      <a class="n-link" href="<%= request.getContextPath() %>/teacher/dashboard.jsp">
        <i data-lucide="layout-dashboard"></i> แดชบอร์ด
      </a>
      <a class="n-link" href="<%= request.getContextPath() %>/teacher/lesson_form.jsp">
        <i data-lucide="plus-circle"></i> เพิ่มบทเรียน
      </a>
      <a class="n-link" href="<%= request.getContextPath() %>/teacher/students.jsp">
        <i data-lucide="users"></i> ผู้เรียน
      </a>
      <% if("admin".equals(_role)){ %>
      <a class="n-link" href="<%= request.getContextPath() %>/admin/dashboard.jsp">
        <i data-lucide="shield"></i> Admin
      </a>
      <% } %>
    <% } %>
  </div>
  <% } %>

  <div class="nav-right">
    <% if(_role != null){ %>
      <span class="nav-role-chip">
        <%= "admin".equals(_role)?"Admin":"teacher".equals(_role)?"Teacher":"Student" %>
      </span>
      <div class="nav-sep"></div>
      <div class="nav-avatar"><%= _init %></div>
      <span class="nav-name"><%= _name != null ? _name : "" %></span>
      <a href="<%= request.getContextPath() %>/common/profile.jsp" class="nav-btn">
        <i data-lucide="settings" style="width:13px;height:13px;"></i>
      </a>
      <a href="<%= request.getContextPath() %>/login.jsp?logout=1" class="nav-btn logout">
        <i data-lucide="log-out" style="width:13px;height:13px;"></i>
      </a>
      <!-- Mobile hamburger -->
      <button class="nav-hamburger" onclick="toggleMobile()" aria-label="Menu">
        <span></span><span></span><span></span>
      </button>
    <% } else { %>
      <a href="<%= request.getContextPath() %>/login.jsp" class="nav-btn">เข้าสู่ระบบ</a>
    <% } %>
  </div>
</nav>

<!-- Mobile dropdown menu -->
<% if(_role != null){ %>
<div class="mobile-menu" id="mobileMenu">
  <% if("student".equals(_role)){ %>
    <a class="n-link" href="<%= request.getContextPath() %>/student/dashboard.jsp"><i data-lucide="layout-dashboard"></i> แดชบอร์ด</a>
    <a class="n-link" href="<%= request.getContextPath() %>/student/courses.jsp"><i data-lucide="book-open"></i> บทเรียน</a>
    <a class="n-link" href="<%= request.getContextPath() %>/student/results.jsp"><i data-lucide="bar-chart-2"></i> ผลคะแนน</a>
    <a class="n-link" href="<%= request.getContextPath() %>/student/progress.jsp"><i data-lucide="trending-up"></i> ความก้าวหน้า</a>
  <% } else if("teacher".equals(_role) || "admin".equals(_role)){ %>
    <a class="n-link" href="<%= request.getContextPath() %>/teacher/dashboard.jsp"><i data-lucide="layout-dashboard"></i> แดชบอร์ด</a>
    <a class="n-link" href="<%= request.getContextPath() %>/teacher/lesson_form.jsp"><i data-lucide="plus-circle"></i> เพิ่มบทเรียน</a>
    <a class="n-link" href="<%= request.getContextPath() %>/teacher/students.jsp"><i data-lucide="users"></i> ผู้เรียน</a>
    <% if("admin".equals(_role)){ %>
    <a class="n-link" href="<%= request.getContextPath() %>/admin/dashboard.jsp"><i data-lucide="shield"></i> Admin</a>
    <% } %>
  <% } %>
  <div style="height:1px;background:rgba(255,255,255,.1);margin:.4rem 0;"></div>
  <a class="n-link" href="<%= request.getContextPath() %>/common/profile.jsp"><i data-lucide="user"></i> โปรไฟล์</a>
  <a class="n-link" href="<%= request.getContextPath() %>/login.jsp?logout=1" style="color:rgba(248,113,113,.8)"><i data-lucide="log-out"></i> ออกจากระบบ</a>
</div>
<% } %>

