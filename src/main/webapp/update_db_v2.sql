-- ══════════════════════════════════════════════════════
-- update_db_v2.sql  — เพิ่ม retake_mode + per-student override
-- รันหลัง update_db.sql  (ที่มีอยู่แล้ว)
-- ══════════════════════════════════════════════════════

-- 1. เพิ่ม retake_mode ใน lesson_setting
ALTER TABLE lesson_setting
  ADD COLUMN IF NOT EXISTS retake_mode ENUM('all','wrong_only') NOT NULL DEFAULT 'all';

-- 2. เพิ่ม randomize_questions (ถ้าไม่มี — บาง schema อาจมีแล้ว)
ALTER TABLE lesson_setting
  ADD COLUMN IF NOT EXISTS randomize_questions TINYINT(1) DEFAULT 1;

-- 3. ตาราง per-student retake override
CREATE TABLE IF NOT EXISTS user_retake_permission (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT NOT NULL,
  lesson_id  INT NOT NULL,
  exam_type  ENUM('pre','during','post') NOT NULL,
  allow_retake TINYINT(1) NOT NULL DEFAULT 1,
  granted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_urp (user_id, lesson_id, exam_type),
  FOREIGN KEY (user_id)   REFERENCES user(user_id)   ON DELETE CASCADE,
  FOREIGN KEY (lesson_id) REFERENCES lesson(lesson_id) ON DELETE CASCADE
);

-- 4. Index เพิ่มเติม
ALTER TABLE user_retake_permission
  ADD INDEX IF NOT EXISTS idx_urp_lesson (lesson_id);

-- ══════════════════════════════════════════════════════
-- ตรวจสอบผล
-- ══════════════════════════════════════════════════════
-- SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
-- WHERE TABLE_SCHEMA='elearning_1201' AND TABLE_NAME='lesson_setting';
-- SELECT * FROM user_retake_permission LIMIT 5;
