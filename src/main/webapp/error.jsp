<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="th">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>เกิดข้อผิดพลาด — EduLearn 1201</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
  <link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;700;800;900&display=swap" rel="stylesheet">
  <style>
    *{font-family:'Nunito',sans-serif!important;}
    body{background:linear-gradient(135deg,#1e1b4b,#4361ee);min-height:100vh;display:flex;align-items:center;justify-content:center;}
    .error-box{background:#fff;border-radius:24px;padding:3rem 2.5rem;text-align:center;max-width:440px;width:100%;box-shadow:0 30px 80px rgba(0,0,0,.25);}
    .error-code{font-size:5rem;font-weight:900;background:linear-gradient(135deg,#4361ee,#7b8ef5);-webkit-background-clip:text;-webkit-text-fill-color:transparent;line-height:1;}
  </style>
</head>
<body>
  <div class="error-box">
    <div class="error-code">404</div>
    <h4 class="fw-800 mt-3 mb-2">ไม่พบหน้าที่ต้องการ</h4>
    <p class="text-muted mb-4">หน้าที่คุณกำลังหาอาจถูกย้ายหรือไม่มีอยู่แล้ว</p>
    <a href="<%=request.getContextPath()%>/index.jsp"
       style="background:linear-gradient(135deg,#4361ee,#7b8ef5);color:#fff;border:none;border-radius:12px;padding:.8rem 2rem;font-size:1rem;font-weight:800;text-decoration:none;display:inline-flex;align-items:center;gap:8px;">
      <i class="fas fa-home"></i> กลับหน้าหลัก
    </a>
  </div>
</body>
</html>
