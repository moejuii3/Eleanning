# SQL Queries Reference - Exam System

## 📚 Table Relationships

```
users
  ├── subjects (teacher_id)
  ├── enrollments (student_id)
  ├── exams (created_by)
  └── exam_attempts (student_id)
  
exams
  ├── questions
  │   └── question_options
  └── exam_attempts
      └── exam_answers
      
student_retry_permissions
  ├── exam_id
  ├── student_id
  └── allowed_by (teacher_id)
```

---

## 🔍 SELECT QUERIES

### Get Teacher's Students
```sql
SELECT DISTINCT 
    u.user_id, 
    u.full_name, 
    u.username, 
    u.email, 
    s.subject_id, 
    s.subject_name
FROM users u
INNER JOIN enrollments e ON u.user_id = e.student_id
INNER JOIN subjects s ON e.subject_id = s.subject_id
WHERE s.teacher_id = ?
ORDER BY s.subject_name, u.full_name;
```

### Get All Exams for a Subject
```sql
SELECT 
    exam_id, 
    exam_name, 
    exam_description, 
    allow_retry, 
    retry_type,
    allow_random, 
    random_count, 
    time_limit, 
    passing_score
FROM exams
WHERE subject_id = ?
ORDER BY created_at DESC;
```

### Get All Questions for an Exam
```sql
SELECT 
    question_id, 
    question_text, 
    question_type, 
    question_order
FROM questions
WHERE exam_id = ?
ORDER BY question_order ASC;
```

### Get Options for a Question
```sql
SELECT 
    option_id, 
    option_text, 
    is_correct, 
    option_order
FROM question_options
WHERE question_id = ?
ORDER BY option_order ASC;
```

### Get Student's Exam Attempts
```sql
SELECT 
    attempt_id, 
    exam_id, 
    attempt_number, 
    score, 
    is_passed, 
    status, 
    start_time, 
    end_time
FROM exam_attempts
WHERE student_id = ? AND exam_id = ?
ORDER BY attempt_number DESC;
```

### Get Student's Answers for an Attempt
```sql
SELECT 
    ea.answer_id,
    ea.question_id,
    ea.answer_text,
    ea.selected_option_id,
    ea.is_correct,
    q.question_text,
    q.question_type,
    qo.option_text
FROM exam_answers ea
INNER JOIN questions q ON ea.question_id = q.question_id
LEFT JOIN question_options qo ON ea.selected_option_id = qo.option_id
WHERE ea.attempt_id = ?
ORDER BY q.question_order ASC;
```

### Check Student Retry Permission
```sql
SELECT 
    permission_id, 
    permission_type, 
    allowed_by, 
    created_at
FROM student_retry_permissions
WHERE exam_id = ? AND student_id = ?;
```

### Get All Retry Permissions for an Exam
```sql
SELECT 
    srp.permission_id,
    u.user_id,
    u.full_name,
    u.username,
    srp.permission_type,
    srp.created_at
FROM student_retry_permissions srp
INNER JOIN users u ON srp.student_id = u.user_id
WHERE srp.exam_id = ?
ORDER BY u.full_name;
```

### Get Wrong Answers for Retry
```sql
SELECT DISTINCT
    q.question_id,
    q.question_text,
    q.question_type
FROM exam_answers ea
INNER JOIN questions q ON ea.question_id = q.question_id
WHERE ea.attempt_id = ? AND ea.is_correct = 0;
```

### Get Student Results Summary
```sql
SELECT 
    e.exam_id,
    e.exam_name,
    COUNT(ea.attempt_id) as total_attempts,
    MAX(ea.score) as best_score,
    MIN(ea.score) as lowest_score,
    AVG(ea.score) as average_score,
    SUM(CASE WHEN ea.is_passed = 1 THEN 1 ELSE 0 END) as passed_count,
    e.passing_score
FROM exams e
LEFT JOIN exam_attempts ea ON e.exam_id = ea.exam_id AND ea.student_id = ?
WHERE e.subject_id = ?
GROUP BY e.exam_id, e.exam_name, e.passing_score;
```

### Get Students with Permission to Retry
```sql
SELECT DISTINCT
    u.user_id,
    u.full_name,
    u.username,
    COUNT(srp.permission_id) as permission_count
FROM users u
INNER JOIN student_retry_permissions srp ON u.user_id = srp.student_id
INNER JOIN exams e ON srp.exam_id = e.exam_id
WHERE e.created_by = ?
GROUP BY u.user_id, u.full_name, u.username;
```

---

## ➕ INSERT QUERIES

### Create New Exam Attempt
```sql
INSERT INTO exam_attempts 
(student_id, exam_id, attempt_number, status, start_time)
VALUES (?, ?, ?, 'in_progress', NOW());
```

### Record Exam Answer (Multiple Choice)
```sql
INSERT INTO exam_answers 
(attempt_id, question_id, selected_option_id, is_correct)
VALUES (?, ?, ?, ?);
```

### Record Exam Answer (Short Answer)
```sql
INSERT INTO exam_answers 
(attempt_id, question_id, answer_text)
VALUES (?, ?, ?);
```

### Grant Retry Permission
```sql
INSERT INTO student_retry_permissions 
(exam_id, student_id, allowed_by, permission_type)
VALUES (?, ?, ?, ?)
ON DUPLICATE KEY UPDATE 
  permission_type = VALUES(permission_type),
  allowed_by = VALUES(allowed_by);
```

### Add New Question
```sql
INSERT INTO questions 
(exam_id, question_text, question_type, question_order)
VALUES (?, ?, ?, (
    SELECT COALESCE(MAX(question_order), 0) + 1 
    FROM questions 
    WHERE exam_id = ?
));
```

### Add Question Option
```sql
INSERT INTO question_options 
(question_id, option_text, is_correct, option_order)
VALUES (?, ?, ?, (
    SELECT COALESCE(MAX(option_order), 0) + 1 
    FROM question_options 
    WHERE question_id = ?
));
```

---

## 🔄 UPDATE QUERIES

### Mark Exam as Submitted
```sql
UPDATE exam_attempts 
SET status = 'submitted', end_time = NOW()
WHERE attempt_id = ? AND student_id = ?;
```

### Update Exam Score and Pass Status
```sql
UPDATE exam_attempts 
SET score = ?, is_passed = ?, status = 'graded'
WHERE attempt_id = ?;
```

### Mark Answers as Correct/Incorrect
```sql
UPDATE exam_answers 
SET is_correct = ?
WHERE attempt_id = ? AND question_id = ?;
```

### Update Question Text
```sql
UPDATE questions 
SET question_text = ?
WHERE question_id = ? AND exam_id = (
    SELECT exam_id FROM exams WHERE created_by = ?
);
```

### Update Exam Settings
```sql
UPDATE exams 
SET allow_retry = ?, 
    retry_type = ?, 
    allow_random = ?, 
    random_count = ?,
    time_limit = ?,
    passing_score = ?
WHERE exam_id = ? AND created_by = ?;
```

---

## 🗑️ DELETE QUERIES

### Delete Question Option
```sql
DELETE FROM question_options 
WHERE option_id = ? AND question_id = (
    SELECT question_id FROM questions WHERE exam_id = ?
);
```

### Delete Question (cascades to options and answers)
```sql
DELETE FROM questions 
WHERE question_id = ? AND exam_id = (
    SELECT exam_id FROM exams WHERE created_by = ?
);
```

### Revoke Student Retry Permission
```sql
DELETE FROM student_retry_permissions 
WHERE exam_id = ? AND student_id = ?;
```

### Delete Entire Exam (cascades)
```sql
DELETE FROM exams 
WHERE exam_id = ? AND created_by = ?;
```

---

## 🔐 Verification Queries

### Verify User Is Teacher
```sql
SELECT 1 FROM users 
WHERE user_id = ? AND user_type = 'teacher';
```

### Verify User Is Student
```sql
SELECT 1 FROM users 
WHERE user_id = ? AND user_type = 'student';
```

### Verify Teacher Owns Exam
```sql
SELECT 1 FROM exams 
WHERE exam_id = ? AND created_by = ?;
```

### Verify Student Is Enrolled
```sql
SELECT 1 FROM enrollments 
WHERE student_id = ? AND subject_id = ?;
```

### Verify Student Can Access Exam
```sql
SELECT 1 FROM exams e
INNER JOIN subjects s ON e.subject_id = s.subject_id
INNER JOIN enrollments en ON s.subject_id = en.subject_id
WHERE e.exam_id = ? AND en.student_id = ?;
```

### Verify Student Has Attempt
```sql
SELECT attempt_id, status FROM exam_attempts 
WHERE student_id = ? AND exam_id = ? 
ORDER BY attempt_number DESC LIMIT 1;
```

---

## 📊 Statistics Queries

### Get Teacher's Student Count
```sql
SELECT COUNT(DISTINCT e.student_id) as total_students
FROM enrollments e
INNER JOIN subjects s ON e.subject_id = s.subject_id
WHERE s.teacher_id = ?;
```

### Get Teacher's Exam Count
```sql
SELECT COUNT(*) as total_exams
FROM exams
WHERE created_by = ?;
```

### Get Total Questions in Exam
```sql
SELECT COUNT(*) as total_questions
FROM questions
WHERE exam_id = ?;
```

### Get Average Score for Exam
```sql
SELECT 
    AVG(score) as average_score,
    MIN(score) as lowest_score,
    MAX(score) as highest_score,
    COUNT(*) as total_attempts
FROM exam_attempts
WHERE exam_id = ? AND status = 'graded';
```

### Get Pass Rate for Exam
```sql
SELECT 
    COUNT(*) as total_attempts,
    SUM(CASE WHEN is_passed = 1 THEN 1 ELSE 0 END) as passed,
    ROUND(
        SUM(CASE WHEN is_passed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
        2
    ) as pass_percentage
FROM exam_attempts
WHERE exam_id = ? AND status = 'graded';
```

### Get Retry Statistics
```sql
SELECT 
    COUNT(DISTINCT student_id) as students_with_permission,
    COUNT(DISTINCT exam_id) as exams_with_permission
FROM student_retry_permissions
WHERE allowed_by = ?;
```

---

## 🎯 Complex Queries

### Get Student Performance Report
```sql
SELECT 
    e.exam_id,
    e.exam_name,
    s.subject_name,
    COUNT(ea.attempt_id) as attempts,
    MAX(ea.score) as best_score,
    CASE 
        WHEN MAX(ea.score) >= e.passing_score THEN 'PASSED'
        ELSE 'FAILED'
    END as status,
    e.passing_score
FROM exams e
INNER JOIN subjects s ON e.subject_id = s.subject_id
LEFT JOIN exam_attempts ea ON e.exam_id = ea.exam_id 
    AND ea.student_id = ? 
    AND ea.status = 'graded'
WHERE e.subject_id = s.subject_id
GROUP BY e.exam_id, e.exam_name, s.subject_name, e.passing_score
ORDER BY e.exam_name;
```

### Get Students Allowed to Retry Each Exam
```sql
SELECT 
    e.exam_id,
    e.exam_name,
    COUNT(DISTINCT srp.student_id) as allowed_students,
    GROUP_CONCAT(DISTINCT u.full_name ORDER BY u.full_name SEPARATOR ', ') as student_list
FROM exams e
LEFT JOIN student_retry_permissions srp ON e.exam_id = srp.exam_id
LEFT JOIN users u ON srp.student_id = u.user_id
WHERE e.created_by = ?
GROUP BY e.exam_id, e.exam_name;
```

### Get Questions Without Correct Answer (Multiple Choice)
```sql
SELECT 
    q.question_id,
    q.question_text,
    COUNT(qo.option_id) as option_count,
    SUM(CASE WHEN qo.is_correct = 1 THEN 1 ELSE 0 END) as correct_count
FROM questions q
LEFT JOIN question_options qo ON q.question_id = qo.question_id
WHERE q.exam_id = ? AND q.question_type = 'multiple_choice'
GROUP BY q.question_id, q.question_text
HAVING correct_count = 0;
```

---

## 🚨 Maintenance Queries

### Find Exams with No Questions
```sql
SELECT e.exam_id, e.exam_name
FROM exams e
LEFT JOIN questions q ON e.exam_id = q.exam_id
WHERE q.question_id IS NULL
ORDER BY e.created_at DESC;
```

### Find Incomplete Exam Attempts (Hung)
```sql
SELECT 
    ea.attempt_id,
    u.full_name,
    e.exam_name,
    ea.start_time,
    ea.status
FROM exam_attempts ea
INNER JOIN users u ON ea.student_id = u.user_id
INNER JOIN exams e ON ea.exam_id = e.exam_id
WHERE ea.status = 'in_progress' 
    AND ea.start_time < DATE_SUB(NOW(), INTERVAL 24 HOUR);
```

### Find Duplicate Permissions
```sql
SELECT 
    exam_id, 
    student_id, 
    COUNT(*) as count
FROM student_retry_permissions
GROUP BY exam_id, student_id
HAVING COUNT(*) > 1;
```

---

## 💡 Tips

1. **Use Prepared Statements** - Always use `?` placeholders
2. **Add Indexes** - Already defined in schema for performance
3. **Use Transactions** - For multi-table operations
4. **Verify Permissions** - Always check user_type before operations
5. **Log Activities** - Consider adding audit table
6. **Cache Results** - Session variables for frequently used data
7. **Limit Results** - Use LIMIT for large datasets
8. **Order Results** - Always ORDER BY for consistency

---

## ⚠️ Common Mistakes

❌ **Wrong:** `WHERE created_by = 'user@email.com'` (use ID, not email)  
✅ **Correct:** `WHERE created_by = ?` (use user_id)

❌ **Wrong:** Concatenating strings in query  
✅ **Correct:** Using prepared statements with ?

❌ **Wrong:** Trusting client-side validation  
✅ **Correct:** Validating all inputs server-side

❌ **Wrong:** Storing passwords in MD5  
✅ **Correct:** Use bcrypt or similar

---

**Last Updated:** March 2026
