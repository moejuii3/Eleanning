<?php
require_once '../includes/db.php';
requireRole('student');
$user_id = $_SESSION['user_id'];

// Get enrolled lessons with prereq and lock status
$lessons_sql = "
    SELECT l.*, ue.enrolled_at, up.status, up.is_completed,
           ls.pass_score,
           (SELECT GROUP_CONCAT(prereq_lesson_id) FROM lesson_prereq WHERE lesson_id=l.lesson_id) as prereqs
    FROM lesson l
    JOIN user_enroll ue ON ue.lesson_id=l.lesson_id AND ue.user_id=?
    LEFT JOIN user_progress up ON up.lesson_id=l.lesson_id AND up.user_id=?
    LEFT JOIN lesson_setting ls ON ls.lesson_id=l.lesson_id
    WHERE l.is_active=1
    ORDER BY l.sort_order, l.lesson_id
";
$stmt = $conn->prepare($lessons_sql);
$stmt->bind_param('ii', $user_id, $user_id);
$stmt->execute();
$lessons = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

// Get completed lesson IDs (passed post-test or marked completed)
$comp_stmt = $conn->prepare("SELECT lesson_id FROM user_progress WHERE user_id=? AND is_completed=1");
$comp_stmt->bind_param('i', $user_id);
$comp_stmt->execute();
$completed_ids = array_column($comp_stmt->get_result()->fetch_all(MYSQLI_ASSOC), 'lesson_id');

// Stats
$total = count($lessons);
$completed_count = count(array_filter($lessons, fn($l) => $l['is_completed']));

$pageTitle = 'แดชบอร์ดนักเรียน';
include '../includes/header.php';
?>

<div class="container-fluid">
    <div class="row">
        <!-- SIDEBAR -->
        <div class="col-md-2 sidebar d-none d-md-block">
            <nav class="nav flex-column">
                <a class="nav-link active" href="/student/dashboard.php"><i class="fas fa-th-large"></i> แดชบอร์ด</a>
                <a class="nav-link" href="/student/courses.php"><i class="fas fa-book-open"></i> บทเรียนทั้งหมด</a>
                <a class="nav-link" href="/student/profile.php"><i class="fas fa-user-edit"></i> แก้ไขข้อมูล</a>
                <a class="nav-link" href="/student/results.php"><i class="fas fa-chart-bar"></i> ผลคะแนน</a>
            </nav>
        </div>

        <!-- MAIN CONTENT -->
        <div class="col-md-10 p-4">
            <div class="page-header mb-4">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h4 class="mb-1"><i class="fas fa-hand-wave me-2"></i>สวัสดี, <?= htmlspecialchars($_SESSION['full_name']) ?>!</h4>
                        <p class="mb-0 opacity-75">มาเรียนต่อกันเลย 🎯</p>
                    </div>
                    <a href="/student/courses.php" class="btn btn-light text-danger fw-bold"><i class="fas fa-plus me-1"></i>ลงทะเบียนเพิ่ม</a>
                </div>
            </div>

            <!-- STATS -->
            <div class="row g-3 mb-4">
                <div class="col-6 col-md-3">
                    <div class="stat-card">
                        <div class="stat-icon"><i class="fas fa-book"></i></div>
                        <div><div class="stat-num"><?= $total ?></div><div class="stat-label">บทเรียนที่ลงทะเบียน</div></div>
                    </div>
                </div>
                <div class="col-6 col-md-3">
                    <div class="stat-card" style="border-left-color:#27ae60;">
                        <div class="stat-icon" style="background:#e8f8f0;color:#27ae60;"><i class="fas fa-check-circle"></i></div>
                        <div><div class="stat-num" style="color:#27ae60;"><?= $completed_count ?></div><div class="stat-label">เรียนจบแล้ว</div></div>
                    </div>
                </div>
                <div class="col-6 col-md-3">
                    <div class="stat-card" style="border-left-color:#f39c12;">
                        <div class="stat-icon" style="background:#fef3e2;color:#f39c12;"><i class="fas fa-spinner"></i></div>
                        <div><div class="stat-num" style="color:#f39c12;"><?= $total - $completed_count ?></div><div class="stat-label">กำลังเรียน</div></div>
                    </div>
                </div>
                <div class="col-6 col-md-3">
                    <div class="stat-card" style="border-left-color:#8e44ad;">
                        <div class="stat-icon" style="background:#f3e8ff;color:#8e44ad;"><i class="fas fa-percentage"></i></div>
                        <div><div class="stat-num" style="color:#8e44ad;"><?= $total > 0 ? round($completed_count/$total*100) : 0 ?>%</div><div class="stat-label">ความก้าวหน้า</div></div>
                    </div>
                </div>
            </div>

            <!-- LESSON LIST -->
            <h5 class="fw-bold mb-3"><i class="fas fa-book-open me-2 text-danger"></i>บทเรียนของฉัน</h5>
            <?php if (empty($lessons)): ?>
                <div class="text-center py-5 text-muted">
                    <i class="fas fa-book-open fa-3x mb-3 opacity-25"></i>
                    <h5>ยังไม่ได้ลงทะเบียนบทเรียน</h5>
                    <a href="/student/courses.php" class="btn btn-danger mt-2">ดูบทเรียนทั้งหมด</a>
                </div>
            <?php else: ?>
            <div class="row g-3">
                <?php foreach ($lessons as $lesson):
                    $prereqs = $lesson['prereqs'] ? explode(',', $lesson['prereqs']) : [];
                    $locked = false;
                    $missing = [];
                    foreach ($prereqs as $pid) {
                        if (!in_array($pid, $completed_ids)) {
                            $locked = true;
                            // get prereq name
                            $pn = $conn->query("SELECT title FROM lesson WHERE lesson_id=$pid")->fetch_assoc();
                            $missing[] = $pn['title'] ?? "บทที่ $pid";
                        }
                    }
                    $status_color = $lesson['is_completed'] ? '#27ae60' : ($lesson['status'] === 'in_progress' ? '#f39c12' : '#95a5a6');
                    $status_text  = $lesson['is_completed'] ? 'เรียนจบแล้ว' : ($lesson['status'] === 'in_progress' ? 'กำลังเรียน' : 'ยังไม่เริ่ม');
                ?>
                <div class="col-md-6 col-lg-4">
                    <div class="lesson-card <?= $locked ? 'locked' : '' ?>" style="position:relative;">
                        <div class="lesson-header">
                            <div class="d-flex align-items-start justify-content-between">
                                <div class="d-flex align-items-center gap-2">
                                    <div class="lesson-num"><?= $lesson['sort_order'] ?: $lesson['lesson_id'] ?></div>
                                    <div>
                                        <div class="fw-bold" style="font-size:0.95rem;"><?= htmlspecialchars($lesson['title']) ?></div>
                                        <?php if ($locked): ?>
                                            <small><i class="fas fa-lock me-1"></i>ล็อกอยู่</small>
                                        <?php else: ?>
                                            <small style="opacity:0.8;"><i class="fas fa-circle me-1" style="color:<?= $lesson['is_completed'] ? '#2ecc71' : '#f39c12' ?>;font-size:0.5rem;vertical-align:middle;"></i><?= $status_text ?></small>
                                        <?php endif; ?>
                                    </div>
                                </div>
                                <?php if ($lesson['is_completed']): ?>
                                    <i class="fas fa-check-circle text-success fs-5"></i>
                                <?php elseif ($locked): ?>
                                    <i class="fas fa-lock fs-5" style="opacity:0.7;"></i>
                                <?php endif; ?>
                            </div>
                        </div>
                        <div class="p-3">
                            <p class="text-muted small mb-3" style="min-height:40px;"><?= htmlspecialchars(mb_substr($lesson['description'] ?? '', 0, 80)) ?>...</p>
                            <?php if ($locked): ?>
                                <div class="alert alert-warning py-2 px-3 rounded-3 mb-3 small">
                                    <i class="fas fa-info-circle me-1"></i>
                                    ต้องเรียน <strong><?= implode(', ', $missing) ?></strong> ให้จบก่อน
                                </div>
                                <button class="btn btn-secondary w-100 rounded-3" disabled>
                                    <i class="fas fa-lock me-1"></i>บทเรียนถูกล็อก
                                </button>
                            <?php else: ?>
                                <a href="/student/learn.php?id=<?= $lesson['lesson_id'] ?>" class="btn btn-danger w-100 rounded-3">
                                    <i class="fas fa-<?= $lesson['is_completed'] ? 'redo' : ($lesson['status'] === 'in_progress' ? 'play' : 'play-circle') ?> me-1"></i>
                                    <?= $lesson['is_completed'] ? 'ทบทวนบทเรียน' : ($lesson['status'] === 'in_progress' ? 'เรียนต่อ' : 'เริ่มเรียน') ?>
                                </a>
                            <?php endif; ?>
                        </div>
                    </div>
                </div>
                <?php endforeach; ?>
            </div>
            <?php endif; ?>
        </div>
    </div>
</div>

<?php include '../includes/footer.php'; ?>
