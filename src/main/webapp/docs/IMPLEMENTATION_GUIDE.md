# 📚 Exam System - Implementation Guide
## Student Retake & Teacher Management Features

---

## 📋 Table of Contents
1. [Database Setup](#database-setup)
2. [Project Structure](#project-structure)
3. [New Features Overview](#new-features-overview)
4. [Files Created](#files-created)
5. [Configuration](#configuration)
6. [Installation Steps](#installation-steps)
7. [Usage Guide](#usage-guide)

---

## 🗄️ Database Setup

### Database Creation
```sql
CREATE DATABASE exam_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE exam_system;
```

### Tables Created
All SQL is in `database_schema.sql`. Key tables:

| Table | Purpose |
|-------|---------|
| `users` | User login and profiles |
| `subjects` | Courses taught by teachers |
| `exams` | Exam settings (retry, randomization) |
| `questions` | Unlimited questions per exam |
| `question_options` | Multiple choice options |
| `exam_attempts` | Student attempt tracking |
| `exam_answers` | Individual answer records |
| `student_retry_permissions` | Teacher-granted retry permissions |
| `enrollments` | Student-subject enrollment |
| `lessons` | Course materials |

### Import SQL Schema
```bash
mysql -u root -p < database_schema.sql
```

---

## 📁 Project Structure

```
TomcatProjectFolder/
├── database_schema.sql          # Database setup
├── login.jsp                    # Login page (existing)
├── logout.jsp                   # Logout (existing)
│
├── student/
│   ├── student_dashboard.jsp    # Student home (existing)
│   ├── student_exam_attempt.jsp # Take exam with retry support ✨
│   ├── student_results.jsp      # View exam results (existing)
│   └── student_lessons.jsp      # View lessons (existing)
│
├── teacher/
│   ├── teacher_dashboard.jsp    # Teacher home ✨
│   ├── teacher_students.jsp     # View & manage students ✨
│   ├── teacher_student_retry_permission.jsp # Grant retry ✨
│   ├── teacher_create_exam.jsp  # Create exams with settings ✨
│   ├── teacher_manage_questions.jsp # Add unlimited questions ✨
│   ├── exams.jsp                # List exams (existing)
│   ├── lessons.jsp              # Manage lessons (existing)
│   └── exam_retry_settings.jsp  # Quick retry config (existing)
│
├── admin/
│   └── admin_dashboard.jsp      # Admin panel (existing)
│
└── common/
    └── database_connection.jsp  # DB utility (existing)
```

---

## ✨ New Features Overview

### 1. **Student Exam Retry** 
- ✅ Students can retake exams if teacher allows
- ✅ Tracks attempt number
- ✅ Can retry only wrong questions OR all questions
- ✅ Timer support for time-limited exams

**Files:**
- `student_exam_attempt.jsp` - Exam interface with retry support

**Database:**
- `exam_attempts` - Tracks each attempt
- `exam_answers` - Records all answers
- `student_retry_permissions` - Teacher permissions

---

### 2. **Teacher Student Management**
- ✅ View all students in teacher's subjects
- ✅ Search and filter students
- ✅ View individual student results
- ✅ Grant/revoke retry permissions per student per exam

**Files:**
- `teacher_dashboard.jsp` - Main teacher hub
- `teacher_students.jsp` - Student list and management
- `teacher_student_retry_permission.jsp` - Grant/revoke permissions

**Database:**
- `enrollments` - Student enrollment tracking
- `student_retry_permissions` - Individual permissions

---

### 3. **Exam Retry Settings**
Teachers can configure:
- ✅ Allow exam to be retaken (yes/no)
- ✅ Retry type: Only wrong answers OR all questions
- ✅ Question randomization
- ✅ Number of random questions
- ✅ Time limit
- ✅ Passing score

**Files:**
- `teacher_create_exam.jsp` - Create exam with all settings

**Database:**
- `exams` table with retry and randomization fields

---

### 4. **Unlimited Questions (No 10-Limit)**
- ✅ Add unlimited questions to exams
- ✅ Delete questions anytime
- ✅ Multiple choice or short answer
- ✅ Add/remove options
- ✅ Mark correct answers
- ✅ Questions numbered automatically

**Files:**
- `teacher_manage_questions.jsp` - Question management interface

**Database:**
- `questions` table - No limit enforced
- `question_options` - Answer options
- Auto-incrementing question numbers

---

## 📄 Files Created

### JSP Files (Newly Created)
1. **`teacher_dashboard.jsp`** - Teacher main menu with quick links
2. **`teacher_students.jsp`** - List and manage students
3. **`teacher_student_retry_permission.jsp`** - Grant/revoke retry access
4. **`teacher_create_exam.jsp`** - Create exam with retry/random settings
5. **`teacher_manage_questions.jsp`** - Add/delete unlimited questions
6. **`student_exam_attempt.jsp`** - Take exam with retry support

### SQL File
7. **`database_schema.sql`** - Complete database setup

---

## ⚙️ Configuration

### Database Connection Parameters
Edit each JSP file and set:

```jsp
String dbURL = "jdbc:mysql://localhost:3306/exam_system";
String dbUser = "root";
String dbPassword = "";
```

Change based on your setup:
- `localhost` → Your MySQL server
- `3306` → Your MySQL port
- `exam_system` → Your database name
- `root` → Your username
- `""` → Your password

### JDBC Driver
Ensure MySQL JDBC driver is in:
```
TomcatFolder/lib/mysql-connector-java-8.0.x.jar
```

Download from: https://dev.mysql.com/downloads/connector/j/

---

## 🚀 Installation Steps

### Step 1: Database Setup
```bash
# Login to MySQL
mysql -u root -p

# Run SQL file
source /path/to/database_schema.sql;

# Verify tables created
SHOW TABLES;
```

### Step 2: Copy Files to Tomcat
```bash
# Copy JSP files to appropriate folders
cp teacher_dashboard.jsp $TOMCAT_HOME/webapps/yourproject/teacher/
cp teacher_students.jsp $TOMCAT_HOME/webapps/yourproject/teacher/
cp teacher_student_retry_permission.jsp $TOMCAT_HOME/webapps/yourproject/teacher/
cp teacher_create_exam.jsp $TOMCAT_HOME/webapps/yourproject/teacher/
cp teacher_manage_questions.jsp $TOMCAT_HOME/webapps/yourproject/teacher/
cp student_exam_attempt.jsp $TOMCAT_HOME/webapps/yourproject/student/
```

### Step 3: Update Database Credentials
Edit each JSP file:
- Find database connection strings
- Update with your MySQL credentials
- Test connection

### Step 4: Restart Tomcat
```bash
$TOMCAT_HOME/bin/shutdown.sh
$TOMCAT_HOME/bin/startup.sh
```

---

## 📖 Usage Guide

### For Teachers

#### 1. Create an Exam
1. Go to Teacher Dashboard → "Create Exam"
2. Select subject
3. Enter exam name and description
4. Configure retry settings:
   - ☑️ Allow Retry
   - Choose: "Only Wrong Answers" or "All Questions"
5. Configure randomization:
   - ☑️ Randomize Questions
   - Enter number of questions
6. Set time limit and passing score
7. Click "Create Exam"

#### 2. Add Questions
1. Click on exam
2. Go to "Manage Questions"
3. Add question text
4. Choose type: Multiple Choice or Short Answer
5. For multiple choice:
   - Add options
   - Mark correct answer(s)
6. Click "+ Add Question"
7. Repeat for unlimited questions
8. Delete questions anytime

#### 3. Manage Students
1. Go to "Manage Students"
2. View all students in your subjects
3. Search by name or email
4. Click "Retry Access" for a student
5. Select exam and retry type
6. Click "Grant Permission"

#### 4. Grant Retry Permissions
1. Select student and exam
2. Choose retry type:
   - "Only Wrong Answers" - Retry failed questions only
   - "All Questions" - Retake entire exam
3. Click "Grant Permission"
4. Can revoke anytime

### For Students

#### 1. View Available Exams
1. Go to Student Dashboard
2. See all exams in enrolled subjects
3. Exams are enabled if teacher allows

#### 2. Take Exam
1. Click exam name
2. Click "Start Exam"
3. Answer all questions
4. Click "Submit Exam"
5. View your score

#### 3. Retake Exam (if allowed)
1. Go to Student Dashboard
2. View previous attempts
3. If teacher allowed retry:
   - Click "Retake Exam"
   - If "Only Wrong Answers": Answer only failed questions
   - If "All Questions": Answer all questions again
4. Submit and view new score

#### 4. Track Performance
- View all attempts and scores
- See passing score requirement
- Check which exams allow retries

---

## 🔒 Security Notes

### Implemented Security
✅ Session-based authentication
✅ User type validation (student/teacher/admin)
✅ Teacher can only see own students
✅ Students can only view own exams
✅ Permission-based retry access

### Recommendations
- Use HTTPS in production
- Hash passwords with bcrypt instead of MD5
- Add CSRF tokens to forms
- Validate all inputs server-side
- Use prepared statements (already implemented)

---

## 🛠️ Troubleshooting

### Issue: Database Connection Error
**Solution:**
- Verify MySQL is running: `mysql -u root -p`
- Check credentials in JSP files
- Verify database exists: `SHOW DATABASES;`

### Issue: 404 Error on JSP Files
**Solution:**
- Verify file paths match your Tomcat structure
- Check file names match exactly
- Restart Tomcat after copying files

### Issue: Exam Not Showing for Student
**Solution:**
- Verify student is enrolled: Check `enrollments` table
- Verify exam exists: Check `exams` table
- Verify exam has questions: Check `questions` table

### Issue: Retry Button Not Showing
**Solution:**
- Verify `allow_retry = 1` in exam settings
- Check teacher granted permission in `student_retry_permissions`
- Verify student took exam once (attempt exists)

---

## 📊 Database Queries Reference

### Get all students in teacher's subjects
```sql
SELECT DISTINCT u.user_id, u.full_name, u.email, s.subject_name
FROM users u
INNER JOIN enrollments e ON u.user_id = e.student_id
INNER JOIN subjects s ON e.subject_id = s.subject_id
WHERE s.teacher_id = ? AND u.user_type = 'student';
```

### Get student exam attempts
```sql
SELECT attempt_id, exam_id, attempt_number, score, status, end_time
FROM exam_attempts
WHERE student_id = ?
ORDER BY created_at DESC;
```

### Get student answers for an attempt
```sql
SELECT ea.answer_text, q.question_text, q.question_type, ea.is_correct
FROM exam_answers ea
INNER JOIN questions q ON ea.question_id = q.question_id
WHERE ea.attempt_id = ?;
```

### Check retry permission
```sql
SELECT permission_type FROM student_retry_permissions
WHERE exam_id = ? AND student_id = ?;
```

---

## 🎯 Feature Summary

| Feature | Before | After |
|---------|--------|-------|
| Student retakes | ❌ Not supported | ✅ Full support |
| Teacher manages students | ❌ Not available | ✅ View & manage |
| Retry permissions | ❌ N/A | ✅ Grant per student |
| Question limit | ⚠️ Limited to 10 | ✅ Unlimited |
| Delete questions | ❌ Cannot delete | ✅ Easy deletion |
| Exam randomization | ❌ Not available | ✅ Random questions |
| Retry types | N/A | ✅ Wrong only or all |

---

## 📞 Support

For issues:
1. Check database is running
2. Verify all files are in correct folders
3. Review browser console for errors
4. Check Tomcat logs: `$TOMCAT_HOME/logs/`
5. Verify database credentials match

---

**Version:** 1.0  
**Last Updated:** March 2026  
**Framework:** JSP + JDBC (No Servlets, No Spring)
