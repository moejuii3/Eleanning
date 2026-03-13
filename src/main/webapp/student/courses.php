<?php
require_once '../includes/db.php';
requireRole('student');
$uid = $_SESSION['user_id'];

$msg = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['enroll_id'])) {
    $lid = intval($_POST['enroll_id']);
    $stmt = $conn->prepare("INSERT IGNORE INTO user_enroll (user_id,lesson_id) VALUES (?,?)");
    $stmt->bind_param('ii', $uid, $lid);
    $stmt->execute();
    $conn->prepare("INSERT IGNORE INTO user_progress (user_id,lesson_id,start_time,status) VALUES (?,?,NOW(),'in_progress')")->execute();
    // Manually insert
    $up = $conn->prepare("INSERT IGNORE INTO user_progress (user_id,lesson_id,start_time,status) VALUES (?,?,NOW(),'in_progress')");
    $up->bind_param('ii', $uid, $lid);
    $up->execute();
    $msg = 'ลงทะเบียนสำเร็จ!';
}

// Get all active lessons
$lessons = $conn->query("
    SELECT l.*, u.full_name as teacher_name,
           (SELECT COUNT(*) FROM user_enroll WHERE lesson_id=l.lesson_id) as enroll_count,
           (SELECT COUNT(*) FROM lesson_content WHERE lesson_id=l.lesson_id) as content_count,
           (SELECT enroll_id FROM user_enroll WHERE lesson_id=l.lesson_id AND user_id=$uid) as is_enrolled
    FROM lesson l JOIN user u ON u.user_id=l.teacher_id
    WHERE l.is_active=1 ORDER BY l.sort_order, l.lesson_id
")->fetch_all(MYSQLI_ASSOC);

$pageTitle = 'บทเรียนทั้งหมด';
include '../includes/header.php';
?>
<div class="container-fluid">
<div class="row">
    <div class="col-md-2 sidebar d-none d-md-block">
        <nav class="nav flex-column">
            <a class="nav-link" href="/student/dashboard.php"><i class="fas fa-th-large"></i> แดชบอร์ด</a>
            <a class="nav-link active" href="/student/courses.php"><i class="fas fa-book-open"></i> บทเรียนทั้งหมด</a>
            <a class="nav-link" href="/student/profile.php"><i class="fas fa-user-edit"></i> แก้ไขข้อมูล</a>
        </nav>
    </div>
    <div class="col-md-10 p-4">
        <div class="page-header mb-4">
            <h4 class="mb-1"><i class="fas fa-book-open me-2"></i>บทเรียนทั้งหมด</h4>
            <p class="mb-0 opacity-75">เลือกบทเรียนที่ต้องการและลงทะเบียนเรียน</p>
        </div>
        <?php if ($msg): ?>
            <div class="alert alert-success rounded-3"><i class="fas fa-check-circle me-2"></i><?= $msg ?></div>
        <?php endif; ?>
        <div class="row g-3">
            <?php foreach ($lessons as $l): ?>
            <div class="col-md-6 col-lg-4">
                <div class="lesson-card">
                    <div class="lesson-header">
                        <div class="d-flex align-items-center gap-2">
                            <div class="lesson-num"><?= $l['sort_order'] ?: $l['lesson_id'] ?></div>
                            <div class="fw-bold"><?= htmlspecialchars($l['title']) ?></div>
                        </div>
                    </div>
                    <div class="p-3">
                        <p class="text-muted small mb-3"><?= htmlspecialchars(mb_substr($l['description'] ?? '', 0, 100)) ?>...</p>
                        <div class="d-flex gap-2 mb-3">
                            <span class="badge bg-light text-dark"><i class="fas fa-chalkboard-teacher text-danger me-1"></i><?= htmlspecialchars($l['teacher_name']) ?></span>
                            <span class="badge bg-light text-dark"><i class="fas fa-file text-danger me-1"></i><?= $l['content_count'] ?> สื่อ</span>
                            <span class="badge bg-light text-dark"><i class="fas fa-users text-danger me-1"></i><?= $l['enroll_count'] ?> คน</span>
                        </div>
                        <?php if ($l['is_enrolled']): ?>
                            <a href="/student/learn.php?id=<?= $l['lesson_id'] ?>" class="btn btn-success w-100 rounded-3">
                                <i class="fas fa-play me-1"></i>เรียนต่อ
                            </a>
                        <?php else: ?>
                            <form method="POST">
                                <input type="hidden" name="enroll_id" value="<?= $l['lesson_id'] ?>">
                                <button type="submit" class="btn btn-danger w-100 rounded-3 fw-bold">
                                    <i class="fas fa-user-plus me-1"></i>ลงทะเบียนเรียน
                                </button>
                            </form>
                        <?php endif; ?>
                    </div>
                </div>
            </div>
            <?php endforeach; ?>
        </div>
    </div>
</div>
</div>
<?php include '../includes/footer.php'; ?>
