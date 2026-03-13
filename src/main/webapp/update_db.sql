-- ══════════════════════════════════════════════════════════════
-- EduLearn — Database Setup & Update Script
-- Run this AFTER importing elearning_1201__2_.sql
-- ══════════════════════════════════════════════════════════════

-- 1. Fix sort_order for lessons that have 0 sort_order but have lesson_order
UPDATE lesson
SET sort_order = lesson_order
WHERE sort_order = 0 AND lesson_order > 0;

-- 2. Fix sort_order for lesson_content
UPDATE lesson_content
SET sort_order = content_order
WHERE sort_order = 0 AND content_order > 0;

-- 3. Add is_multi_answer column to question (for multi-correct-answer support)
ALTER TABLE question
ADD COLUMN IF NOT EXISTS is_multi_answer TINYINT(1) DEFAULT 0;

-- 4. Fix question correct_answer for questions that have no choices yet
--    (short_answer type with __REVIEW__ prefix is handled in PHP, no schema change needed)

-- 5. Add performance indexes
ALTER TABLE user_progress ADD INDEX IF NOT EXISTS idx_up_user_comp (user_id, is_completed);
ALTER TABLE user_exam ADD INDEX IF NOT EXISTS idx_ue_user_lesson (user_id, lesson_id, exam_type);
ALTER TABLE lesson_content ADD INDEX IF NOT EXISTS idx_lc_order (lesson_id, sort_order);
ALTER TABLE question ADD INDEX IF NOT EXISTS idx_q_exam (lesson_id, exam_type);

-- 6. Ensure all lessons have a lesson_setting row
INSERT IGNORE INTO lesson_setting (lesson_id, num_questions, passing_score, allow_retake, randomize, pass_score, pre_test_count, during_test_count, post_test_count)
SELECT lesson_id, 10, 60, 1, 0, 50, 5, 5, 5
FROM lesson l
WHERE NOT EXISTS (SELECT 1 FROM lesson_setting ls WHERE ls.lesson_id = l.lesson_id);

-- 7. Sample data: Make sure admin can login with plain password
--    admin / 1234  (already in DB as plain text — supported by login.jsp)
--    teacher1 / test123 (MD5: cc03e747a6afbbcbf8be7668acfebee5)
--    student1 / test123

-- ══════════════════════════════════════════════════════════════
-- Verification queries (optional, run to check)
-- ══════════════════════════════════════════════════════════════
-- SELECT lesson_id, title, sort_order, lesson_order FROM lesson ORDER BY sort_order;
-- SELECT content_id, lesson_id, title, sort_order FROM lesson_content ORDER BY lesson_id, sort_order;
-- SELECT * FROM lesson_setting;
