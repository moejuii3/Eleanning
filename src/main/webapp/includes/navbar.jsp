<%-- includes/navbar.jsp --%>
<%@ page import="java.sql.*" %>
<%
    String navRole     = (String) session.getAttribute("role");
    String navFullName = (String) session.getAttribute("full_name");
    String ctxPath     = request.getContextPath();
%>
<nav class="navbar navbar-expand-lg navbar-dark bg-primary shadow-sm">
  <div class="container-fluid px-4">
    <a class="navbar-brand fw-bold" href="<%=ctxPath%>/index.jsp">
      <i class="bi bi-mortarboard-fill me-2"></i>LMS Platform
    </a>
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="navbarNav">
      <ul class="navbar-nav me-auto">
        <% if ("student".equals(navRole)) { %>
        <li class="nav-item">
          <a class="nav-link" href="<%=ctxPath%>/student/dashboard.jsp">
            <i class="bi bi-house-door me-1"></i>หน้าหลัก
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link" href="<%=ctxPath%>/student/lessons.jsp">
            <i class="bi bi-book me-1"></i>บทเรียนทั้งหมด
          </a>
        </li>
        <% } else if ("teacher".equals(navRole)) { %>
        <li class="nav-item">
          <a class="nav-link" href="<%=ctxPath%>/teacher/dashboard.jsp">
            <i class="bi bi-house-door me-1"></i>หน้าหลัก
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link" href="<%=ctxPath%>/teacher/lessons.jsp">
            <i class="bi bi-journal-text me-1"></i>จัดการบทเรียน
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link" href="<%=ctxPath%>/teacher/students.jsp">
            <i class="bi bi-people me-1"></i>จัดการผู้เรียน
          </a>
        </li>
        <% } else if ("admin".equals(navRole)) { %>
        <li class="nav-item">
          <a class="nav-link" href="<%=ctxPath%>/admin/dashboard.jsp">
            <i class="bi bi-speedometer2 me-1"></i>แดชบอร์ด
          </a>
        </li>
        <% } %>
      </ul>
      <ul class="navbar-nav ms-auto align-items-center">
        <li class="nav-item dropdown">
          <a class="nav-link dropdown-toggle d-flex align-items-center gap-2" href="#" id="userMenu"
             data-bs-toggle="dropdown">
            <div class="rounded-circle bg-white text-primary d-flex align-items-center justify-content-center"
                 style="width:32px;height:32px;font-size:.85rem;font-weight:700;">
              <%=navFullName != null ? navFullName.substring(0,1) : "U" %>
            </div>
            <span class="d-none d-lg-inline"><%=navFullName != null ? navFullName : "User"%></span>
          </a>
          <ul class="dropdown-menu dropdown-menu-end shadow">
            <li><h6 class="dropdown-header">
              <% if ("student".equals(navRole)) { %><i class="bi bi-person-fill me-1"></i>ผู้เรียน
              <% } else if ("teacher".equals(navRole)) { %><i class="bi bi-person-workspace me-1"></i>ผู้สอน
              <% } else { %><i class="bi bi-shield-fill me-1"></i>ผู้ดูแลระบบ<% } %>
            </h6></li>
            <li><hr class="dropdown-divider"></li>
            <li>
              <a class="dropdown-item text-danger" href="<%=ctxPath%>/logout.jsp">
                <i class="bi bi-box-arrow-right me-2"></i>ออกจากระบบ
              </a>
            </li>
          </ul>
        </li>
      </ul>
    </div>
  </div>
</nav>
