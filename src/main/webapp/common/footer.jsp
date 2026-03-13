<%-- common/footer.jsp — EduLearn v3 --%>
<footer style="margin-top:3rem;padding:1rem 2rem;border-top:1.5px solid var(--border);background:var(--white);">
  <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:.5rem;">
    <span style="font-family:var(--font-display);font-size:.78rem;font-weight:800;color:var(--ink);letter-spacing:-.02em;">EduLearn</span>
    <span style="font-size:.71rem;color:var(--muted);">&copy; 2026 ระบบจัดการเรียนรู้ออนไลน์</span>
  </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.min.js"></script>
<script>
  if(typeof lucide !== 'undefined') lucide.createIcons();

  // Mark active nav link
  (function(){
    var path = window.location.pathname;
    document.querySelectorAll('.n-link, .mobile-menu .n-link').forEach(function(a){
      if(a.getAttribute('href') && path.endsWith(a.getAttribute('href').split('/').pop())){
        a.classList.add('active');
      }
    });
  })();

  // Mobile menu toggle
  function toggleMobile(){
    var m = document.getElementById('mobileMenu');
    if(m) m.classList.toggle('open');
  }
  // Close on outside click
  document.addEventListener('click', function(e){
    var m = document.getElementById('mobileMenu');
    if(m && m.classList.contains('open') && !e.target.closest('.top-nav') && !e.target.closest('.mobile-menu')){
      m.classList.remove('open');
    }
  });
</script>
</body>
</html>
