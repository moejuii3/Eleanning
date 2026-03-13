<?php
require_once '../includes/db.php';
requireLogin();
$user = getCurrentUser();
$error = ''; $success = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $fullname = trim($_POST['full_name'] ?? '');
    $email    = trim($_POST['email'] ?? '');
    $old_pw   = $_POST['old_password'] ?? '';
    $new_pw   = $_POST['new_password'] ?? '';
    $confirm  = $_POST['confirm_password'] ?? '';

    if (empty($fullname)) { $error = 'กรุณากรอกชื่อ-นามสกุล'; }
    else {
        // Update profile
        $conn->prepare("UPDATE user SET full_name=?, email=? WHERE user_id=?")
             ->execute_stmt([$fullname, $email, $user['user_id']]);

        // Change password if requested
        if ($old_pw !== '') {
            $valid = ($old_pw === $user['password']) || (md5($old_pw) === $user['password']);
            if (!$valid) { $error = 'รหัสผ่านเดิมไม่ถูกต้อง'; }
            elseif (strlen($new_pw) < 4) { $error = 'รหัสผ่านใหม่ต้องมีอย่างน้อย 4 ตัว'; }
            elseif ($new_pw !== $confirm) { $error = 'รหัสผ่านใหม่ไม่ตรงกัน'; }
            else {
                $hashed = md5($new_pw);
                $conn->prepare("UPDATE user SET password=? WHERE user_id=?")->execute_stmt([$hashed, $user['user_id']]);
            }
        }
        if (empty($error)) {
            $_SESSION['full_name'] = $fullname;
            $success = 'บันทึกข้อมูลสำเร็จ!';
            $user = getCurrentUser();
        }
    }
}

// Add helper method
mysqli::$__methods = null;
if (!method_exists($conn, 'execute_stmt')) {
    // Use native prepare
}

// Redo update with proper code
if ($_SERVER['REQUEST_METHOD'] === 'POST' && empty($error)) {
    $fullname = trim($_POST['full_name'] ?? '');
    $email    = trim($_POST['email'] ?? '');
    $stmt2 = $conn->prepare("UPDATE user SET full_name=?, email=? WHERE user_id=?");
    $stmt2->bind_param('ssi', $fullname, $email, $user['user_id']);
    $stmt2->execute();
    $user = getCurrentUser();
}

$role = $_SESSION['role'];
$pageTitle = 'แก้ไขข้อมูลส่วนตัว';
include '../includes/header.php';
?>

<div class="container-fluid">
<div class="row">
    <div class="col-md-2 sidebar d-none d-md-block">
        <nav class="nav flex-column">
            <?php if ($role === 'student'): ?>
            <a class="nav-link" href="/student/dashboard.php"><i class="fas fa-th-large"></i> แดชบอร์ด</a>
            <a class="nav-link" href="/student/courses.php"><i class="fas fa-book-open"></i> บทเรียน</a>
            <a class="nav-link active" href="/student/profile.php"><i class="fas fa-user-edit"></i> แก้ไขข้อมูล</a>
            <?php elseif ($role === 'teacher'): ?>
            <a class="nav-link" href="/teacher/dashboard.php"><i class="fas fa-th-large"></i> แดชบอร์ด</a>
            <a class="nav-link active" href="/student/profile.php"><i class="fas fa-user-edit"></i> แก้ไขข้อมูล</a>
            <?php endif; ?>
        </nav>
    </div>
    <div class="col-md-10 p-4">
        <div class="page-header mb-4">
            <h4 class="mb-0"><i class="fas fa-user-edit me-2"></i>แก้ไขข้อมูลส่วนตัว</h4>
        </div>
        <div class="row justify-content-center">
            <div class="col-md-7">
                <?php if ($error): ?>
                    <div class="alert alert-danger rounded-3"><i class="fas fa-exclamation-circle me-2"></i><?= $error ?></div>
                <?php endif; ?>
                <?php if ($success): ?>
                    <div class="alert alert-success rounded-3"><i class="fas fa-check-circle me-2"></i><?= $success ?></div>
                <?php endif; ?>

                <div class="card-custom p-4">
                    <!-- Avatar -->
                    <div class="text-center mb-4">
                        <div style="width:90px;height:90px;background:linear-gradient(135deg,#c0392b,#e74c3c);border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:2.5rem;color:#fff;margin:0 auto 1rem;">
                            <?= mb_strtoupper(mb_substr($user['full_name'], 0, 1)) ?>
                        </div>
                        <h5 class="fw-bold mb-0"><?= htmlspecialchars($user['full_name']) ?></h5>
                        <span class="badge bg-danger"><?= ['student'=>'นักเรียน','teacher'=>'ครูผู้สอน','admin'=>'แอดมิน'][$user['role']] ?></span>
                    </div>

                    <form method="POST">
                        <div class="mb-3">
                            <label class="form-label fw-bold">ชื่อผู้ใช้</label>
                            <input type="text" class="form-control bg-light" value="<?= htmlspecialchars($user['username']) ?>" disabled>
                            <small class="text-muted">ไม่สามารถเปลี่ยนชื่อผู้ใช้ได้</small>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">ชื่อ-นามสกุล *</label>
                            <input type="text" name="full_name" class="form-control" value="<?= htmlspecialchars($user['full_name']) ?>" required>
                        </div>
                        <div class="mb-4">
                            <label class="form-label fw-bold">อีเมล</label>
                            <input type="email" name="email" class="form-control" value="<?= htmlspecialchars($user['email'] ?? '') ?>">
                        </div>

                        <hr>
                        <h6 class="fw-bold text-muted mb-3"><i class="fas fa-key me-2"></i>เปลี่ยนรหัสผ่าน (ถ้าต้องการ)</h6>
                        <div class="mb-3">
                            <label class="form-label">รหัสผ่านเดิม</label>
                            <input type="password" name="old_password" class="form-control" placeholder="กรอกรหัสผ่านเดิม">
                        </div>
                        <div class="row g-3 mb-4">
                            <div class="col-6">
                                <label class="form-label">รหัสผ่านใหม่</label>
                                <input type="password" name="new_password" class="form-control" placeholder="อย่างน้อย 4 ตัว">
                            </div>
                            <div class="col-6">
                                <label class="form-label">ยืนยันรหัสผ่านใหม่</label>
                                <input type="password" name="confirm_password" class="form-control" placeholder="พิมพ์ซ้ำ">
                            </div>
                        </div>
                        <button type="submit" class="btn btn-danger w-100 rounded-3 fw-bold py-2">
                            <i class="fas fa-save me-2"></i>บันทึกข้อมูล
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
</div>

<?php include '../includes/footer.php'; ?>
