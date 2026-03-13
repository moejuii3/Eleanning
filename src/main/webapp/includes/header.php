<?php
$pageTitle = $pageTitle ?? 'E-Learning System';
?>
<!DOCTYPE html>
<html lang="th">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><?= htmlspecialchars($pageTitle) ?> - EduLearn</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Prompt:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<style>
:root {
    --primary: #c0392b;
    --primary-dark: #922b21;
    --primary-light: #e74c3c;
    --accent: #f39c12;
    --accent2: #8e44ad;
    --dark: #1a1a2e;
    --text-dark: #2c3e50;
    --bg-light: #fdf2f2;
}
* { font-family: 'Prompt', sans-serif; }
body { background: #f8f9fa; color: var(--text-dark); }

/* NAVBAR */
.navbar-main {
    background: linear-gradient(135deg, var(--primary-dark) 0%, var(--primary) 60%, var(--primary-light) 100%);
    box-shadow: 0 3px 15px rgba(192,57,43,0.4);
    padding: 0.6rem 0;
}
.navbar-main .navbar-brand {
    font-size: 1.5rem; font-weight: 700; color: #fff !important;
    display: flex; align-items: center; gap: 10px;
}
.navbar-main .navbar-brand .logo-icon {
    width: 42px; height: 42px;
    background: rgba(255,255,255,0.2);
    border-radius: 12px; display: flex; align-items: center; justify-content: center;
    font-size: 1.4rem;
}
.navbar-main .nav-link { color: rgba(255,255,255,0.9) !important; font-weight: 500; }
.navbar-main .nav-link:hover { color: #fff !important; }
.navbar-main .btn-nav {
    background: rgba(255,255,255,0.15); border: 1px solid rgba(255,255,255,0.3);
    color: #fff; border-radius: 8px; padding: 0.35rem 1rem; transition: all 0.2s;
}
.navbar-main .btn-nav:hover { background: rgba(255,255,255,0.3); color: #fff; }
.navbar-main .badge-role {
    background: rgba(255,255,255,0.25); color: #fff;
    border-radius: 20px; padding: 2px 10px; font-size: 0.75rem;
}

/* SIDEBAR */
.sidebar {
    background: #fff;
    box-shadow: 2px 0 15px rgba(0,0,0,0.07);
    min-height: calc(100vh - 70px);
    padding: 1.5rem 0;
}
.sidebar .nav-link {
    color: var(--text-dark); padding: 0.6rem 1.5rem;
    border-radius: 0 25px 25px 0; margin-right: 1rem;
    display: flex; align-items: center; gap: 10px;
    font-weight: 500; transition: all 0.2s;
}
.sidebar .nav-link:hover, .sidebar .nav-link.active {
    background: linear-gradient(135deg, var(--bg-light), #fff);
    color: var(--primary); border-left: 3px solid var(--primary);
}
.sidebar .nav-link i { width: 20px; text-align: center; }

/* CARD */
.card-custom {
    border: none; border-radius: 16px;
    box-shadow: 0 2px 15px rgba(0,0,0,0.06); transition: all 0.3s;
}
.card-custom:hover { transform: translateY(-3px); box-shadow: 0 8px 25px rgba(0,0,0,0.1); }
.card-header-red {
    background: linear-gradient(135deg, var(--primary), var(--primary-light));
    color: #fff; border-radius: 16px 16px 0 0 !important; padding: 1rem 1.5rem;
}

/* BUTTONS */
.btn-primary { background: var(--primary); border-color: var(--primary); }
.btn-primary:hover { background: var(--primary-dark); border-color: var(--primary-dark); }
.btn-outline-primary { color: var(--primary); border-color: var(--primary); }
.btn-outline-primary:hover { background: var(--primary); border-color: var(--primary); }

/* BADGE */
.badge-student { background: #27ae60; }
.badge-teacher { background: var(--accent); }
.badge-admin { background: var(--primary); }

/* ALERT */
.alert-custom { border-radius: 12px; border: none; }

/* TABLE */
.table-custom thead { background: linear-gradient(135deg, var(--primary), var(--primary-light)); color: #fff; }
.table-custom tbody tr:hover { background: var(--bg-light); }

/* FORM */
.form-control:focus, .form-select:focus {
    border-color: var(--primary-light); box-shadow: 0 0 0 0.2rem rgba(231,76,60,0.15);
}

/* PAGE HEADER */
.page-header {
    background: linear-gradient(135deg, var(--primary-dark), var(--primary));
    color: #fff; padding: 2rem; border-radius: 16px; margin-bottom: 1.5rem;
}

/* STATS CARD */
.stat-card {
    background: #fff; border-radius: 16px; padding: 1.5rem;
    box-shadow: 0 2px 15px rgba(0,0,0,0.06);
    border-left: 4px solid var(--primary);
    display: flex; align-items: center; gap: 1rem;
}
.stat-card .stat-icon {
    width: 55px; height: 55px; border-radius: 14px;
    background: var(--bg-light); display: flex;
    align-items: center; justify-content: center; font-size: 1.5rem;
    color: var(--primary);
}
.stat-card .stat-num { font-size: 2rem; font-weight: 700; color: var(--primary); line-height: 1; }
.stat-card .stat-label { color: #888; font-size: 0.85rem; }

/* LESSON CARD */
.lesson-card {
    background: #fff; border-radius: 16px; overflow: hidden;
    box-shadow: 0 2px 15px rgba(0,0,0,0.06); transition: all 0.3s;
    border: 1px solid #f0f0f0;
}
.lesson-card:hover { transform: translateY(-4px); box-shadow: 0 10px 30px rgba(192,57,43,0.15); }
.lesson-card .lesson-header {
    background: linear-gradient(135deg, var(--primary-dark), var(--primary-light));
    color: #fff; padding: 1.2rem 1.5rem;
}
.lesson-card .lesson-num {
    width: 36px; height: 36px; background: rgba(255,255,255,0.25);
    border-radius: 50%; display: flex; align-items: center; justify-content: center;
    font-weight: 700; font-size: 1rem;
}

/* LOCKED LESSON */
.lesson-card.locked { opacity: 0.7; }
.lesson-card.locked .lesson-header { background: linear-gradient(135deg, #7f8c8d, #95a5a6); }
.lock-badge { position: absolute; top: 10px; right: 10px; background: rgba(0,0,0,0.3); color: #fff; border-radius: 8px; padding: 3px 10px; font-size: 0.8rem; }
</style>
</head>
<body>

<nav class="navbar navbar-main navbar-expand-lg">
    <div class="container-fluid px-4">
        <a class="navbar-brand" href="/">
            <div class="logo-icon"><i class="fas fa-graduation-cap"></i></div>
            EduLearn
        </a>
        <button class="navbar-toggler border-0 text-white" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
            <i class="fas fa-bars"></i>
        </button>
        <div class="collapse navbar-collapse" id="navMenu">
            <ul class="navbar-nav ms-auto align-items-center gap-2">
                <?php if (isLoggedIn()): ?>
                    <li class="nav-item">
                        <span class="badge-role">
                            <?php
                            $icons = ['student'=>'fas fa-user-graduate','teacher'=>'fas fa-chalkboard-teacher','admin'=>'fas fa-shield-alt'];
                            $labels = ['student'=>'นักเรียน','teacher'=>'ครูผู้สอน','admin'=>'แอดมิน'];
                            $role = $_SESSION['role'];
                            ?>
                            <i class="<?= $icons[$role] ?>"></i>
                            <?= $labels[$role] ?>
                        </span>
                    </li>
                    <li class="nav-item">
                        <a class="btn-nav btn" href="/<?= $role ?>/profile.php">
                            <i class="fas fa-user me-1"></i><?= htmlspecialchars($_SESSION['full_name']) ?>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="btn-nav btn" href="/logout.php"><i class="fas fa-sign-out-alt me-1"></i>ออกจากระบบ</a>
                    </li>
                <?php else: ?>
                    <li class="nav-item"><a class="nav-link" href="/login.php">เข้าสู่ระบบ</a></li>
                    <li class="nav-item"><a class="btn btn-light text-danger fw-bold px-3" href="/register.php">สมัครสมาชิก</a></li>
                <?php endif; ?>
            </ul>
        </div>
    </div>
</nav>
