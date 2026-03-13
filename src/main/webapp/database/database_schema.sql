-- ===================================
-- DATABASE SCHEMA FOR EXAM SYSTEM
-- ===================================

-- 1. USERS TABLE (Login)
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    user_type ENUM('student', 'teacher', 'admin') NOT NULL,
    email VARCHAR(100),
    full_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. SUBJECTS TABLE
CREATE TABLE subjects (
    subject_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_name VARCHAR(100) NOT NULL,
    subject_code VARCHAR(20) UNIQUE NOT NULL,
    teacher_id INT NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_id) REFERENCES users(user_id)
);

-- 3. STUDENT-SUBJECT ENROLLMENT
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_enrollment (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

-- 4. EXAMS TABLE (WITH RETRY AND RANDOMIZATION SETTINGS)
CREATE TABLE exams (
    exam_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_id INT NOT NULL,
    exam_name VARCHAR(100) NOT NULL,
    exam_description TEXT,
    allow_retry BOOLEAN DEFAULT FALSE,
    retry_type ENUM('wrong_only', 'all') DEFAULT 'all',
    allow_random BOOLEAN DEFAULT FALSE,
    random_count INT,
    time_limit INT COMMENT 'Time limit in minutes',
    passing_score INT DEFAULT 60,
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);

-- 5. QUESTIONS TABLE (NO LIMIT)
CREATE TABLE questions (
    question_id INT PRIMARY KEY AUTO_INCREMENT,
    exam_id INT NOT NULL,
    question_text LONGTEXT NOT NULL,
    question_type ENUM('multiple_choice', 'short_answer') DEFAULT 'multiple_choice',
    question_order INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    INDEX idx_exam (exam_id)
);

-- 6. QUESTION OPTIONS (for multiple choice)
CREATE TABLE question_options (
    option_id INT PRIMARY KEY AUTO_INCREMENT,
    question_id INT NOT NULL,
    option_text TEXT NOT NULL,
    is_correct BOOLEAN DEFAULT FALSE,
    option_order INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
);

-- 7. EXAM ATTEMPTS TABLE
CREATE TABLE exam_attempts (
    attempt_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    exam_id INT NOT NULL,
    attempt_number INT DEFAULT 1,
    start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    end_time DATETIME,
    score INT,
    is_passed BOOLEAN,
    status ENUM('in_progress', 'submitted', 'graded') DEFAULT 'in_progress',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    INDEX idx_student_exam (student_id, exam_id)
);

-- 8. EXAM ANSWERS TABLE
CREATE TABLE exam_answers (
    answer_id INT PRIMARY KEY AUTO_INCREMENT,
    attempt_id INT NOT NULL,
    question_id INT NOT NULL,
    answer_text TEXT,
    selected_option_id INT,
    is_correct BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (attempt_id) REFERENCES exam_attempts(attempt_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE,
    FOREIGN KEY (selected_option_id) REFERENCES question_options(option_id) ON DELETE SET NULL,
    INDEX idx_attempt (attempt_id)
);

-- 9. STUDENT RETRY PERMISSIONS (Teacher allows specific students to retry)
CREATE TABLE student_retry_permissions (
    permission_id INT PRIMARY KEY AUTO_INCREMENT,
    exam_id INT NOT NULL,
    student_id INT NOT NULL,
    allowed_by INT NOT NULL COMMENT 'teacher_id',
    permission_type ENUM('allow_retry', 'allow_all_questions', 'allow_wrong_only') DEFAULT 'allow_retry',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_permission (exam_id, student_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (allowed_by) REFERENCES users(user_id)
);

-- 10. LESSON TABLE
CREATE TABLE lessons (
    lesson_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_id INT NOT NULL,
    lesson_name VARCHAR(100) NOT NULL,
    lesson_content LONGTEXT,
    lesson_order INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

-- 11. LESSON PREREQUISITES
CREATE TABLE lesson_prerequisites (
    prerequisite_id INT PRIMARY KEY AUTO_INCREMENT,
    lesson_id INT NOT NULL,
    prerequisite_lesson_id INT NOT NULL,
    FOREIGN KEY (lesson_id) REFERENCES lessons(lesson_id) ON DELETE CASCADE,
    FOREIGN KEY (prerequisite_lesson_id) REFERENCES lessons(lesson_id) ON DELETE CASCADE,
    UNIQUE KEY unique_prerequisite (lesson_id, prerequisite_lesson_id)
);

-- 12. STUDENT LESSON PROGRESS
CREATE TABLE student_lesson_progress (
    progress_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    lesson_id INT NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    completed_at DATETIME,
    UNIQUE KEY unique_progress (student_id, lesson_id),
    FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (lesson_id) REFERENCES lessons(lesson_id) ON DELETE CASCADE
);

-- 13. CONTENT TABLE (for general content management)
CREATE TABLE content (
    content_id INT PRIMARY KEY AUTO_INCREMENT,
    content_title VARCHAR(100) NOT NULL,
    content_body LONGTEXT NOT NULL,
    content_type ENUM('article', 'resource', 'announcement') DEFAULT 'article',
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);

-- ===================================
-- INDEXES FOR PERFORMANCE
-- ===================================
CREATE INDEX idx_exam_subject ON exams(subject_id);
CREATE INDEX idx_exam_teacher ON exams(created_by);
CREATE INDEX idx_attempts_student ON exam_attempts(student_id);
CREATE INDEX idx_attempts_exam ON exam_attempts(exam_id);
CREATE INDEX idx_questions_exam ON questions(exam_id);
CREATE INDEX idx_enrollment_student ON enrollments(student_id);
CREATE INDEX idx_enrollment_subject ON enrollments(subject_id);

-- ===================================
-- SAMPLE DATA
-- ===================================

-- Admin User
INSERT INTO users (username, password, user_type, full_name, email) 
VALUES ('admin', MD5('admin123'), 'admin', 'Administrator', 'admin@school.com');

-- Teachers
INSERT INTO users (username, password, user_type, full_name, email) 
VALUES 
('teacher1', MD5('pass123'), 'teacher', 'Mr. John Smith', 'john@school.com'),
('teacher2', MD5('pass123'), 'teacher', 'Mrs. Jane Doe', 'jane@school.com');

-- Students
INSERT INTO users (username, password, user_type, full_name, email) 
VALUES 
('student1', MD5('pass123'), 'student', 'Alice Johnson', 'alice@school.com'),
('student2', MD5('pass123'), 'student', 'Bob Wilson', 'bob@school.com'),
('student3', MD5('pass123'), 'student', 'Carol Davis', 'carol@school.com');
