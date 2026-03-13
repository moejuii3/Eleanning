
<footer class="mt-5 py-4" style="background: linear-gradient(135deg, #1a1a2e, #16213e); color: rgba(255,255,255,0.7);">
    <div class="container text-center">
        <div class="mb-2">
            <i class="fas fa-graduation-cap text-danger me-2"></i>
            <strong class="text-white">EduLearn</strong> — ระบบจัดการเรียนรู้ออนไลน์
        </div>
        <small class="text-muted">© <?= date('Y') ?> All rights reserved.</small>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
<?php if (isset($extraJS)) echo $extraJS; ?>
</body>
</html>
