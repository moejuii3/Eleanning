# EduLearn — JSP E-Learning System
## Stack: Java NetBeans Web Application + JSP Scriptlet + JDBC + MySQL

---

## 📁 Project Structure
```
EduLearn/
├── index.jsp                   ← หน้า Landing page (ธีมแดง)
├── login.jsp                   ← หน้าเข้าสู่ระบบ
├── register.jsp                ← หน้าสมัครสมาชิก (ใหม่!)
├── logout.jsp                  ← ออกจากระบบ
├── WEB-INF/
│   └── web.xml
├── common/
│   ├── db.jsp                  ← JDBC connection + helpers (include ทุกหน้า)
│   ├── header.jsp              ← Navbar + CSS globals
│   ├── footer.jsp              ← Bootstrap JS + Sortable.js
│   └── profile.jsp             ← แก้ไขข้อมูลส่วนตัว (ทุก role)
├── student/
│   ├── dashboard.jsp           ← แดชบอร์ดนักเรียน + ระบบ Lock/Prereq
│   └── courses.jsp             ← ดูและลงทะเบียนบทเรียน
├── teacher/
│   ├── dashboard.jsp           ← แดชบอร์ดครู + ตารางบทเรียน
│   ├── lesson_form.jsp         ← เพิ่ม/แก้ไขบทเรียน
│   ├── lesson_delete.jsp       ← ลบบทเรียน
│   ├── content.jsp             ← จัดการสื่อ (Drag-Drop + Rich Text)
│   ├── questions.jsp           ← จัดการคำถาม (ปรนัย/อัตนัย ครบฟีเจอร์)
│   └── prereq.jsp              ← กำหนดบทบังคับ
└── admin/
    └── dashboard.jsp           ← แผงแอดมิน จัดการ User ได้เต็มที่
```

---

## 🚀 วิธีติดตั้ง

### 1. ฐานข้อมูล
```sql
-- 1) Import ไฟล์ SQL หลัก
-- phpMyAdmin → Import → elearning_1201__2_.sql

-- 2) รัน update script
-- phpMyAdmin → Import → update_db.sql
```

### 2. NetBeans Setup
1. **New Project** → Java with Ant → **Java Web** → **Web Application**
2. ตั้งชื่อโปรเจกต์: `EduLearn`
3. Server: **Apache Tomcat 10** (หรือ GlassFish)
4. **Java EE / Jakarta EE version**: 10+

### 3. เพิ่ม MySQL Connector
1. ดาวน์โหลด `mysql-connector-j-8.x.x.jar`
2. วางที่ `WEB-INF/lib/`
3. NetBeans → Project Properties → Libraries → Add JAR

### 4. แก้ไข DB Connection
เปิด `common/db.jsp` แก้ไข:
```java
static final String DB_URL  = "jdbc:mysql://localhost:3306/elearning_1201?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8";
static final String DB_USER = "root";
static final String DB_PASS = "";   // ← ใส่ password MySQL ของคุณ
```

### 5. Copy ไฟล์
วางทุกไฟล์ในโฟลเดอร์ `web/` ของโปรเจกต์ NetBeans:
```
web/
├── index.jsp
├── login.jsp
├── register.jsp
├── logout.jsp
├── WEB-INF/web.xml
├── common/*.jsp
├── student/*.jsp
├── teacher/*.jsp
└── admin/*.jsp
```

### 6. Run
คลิก **Run Project (F6)** → เปิดเบราว์เซอร์ที่ `http://localhost:8080/EduLearn/`

---

## 👤 ข้อมูล Login ทดสอบ

| Role | Username | Password |
|------|----------|----------|
| แอดมิน | `admin` | `1234` |
| ครู | `teacher1` | `test123` |
| ครู | `teacher2` | `test123` |
| นักเรียน | `student1` | `test123` |
| นักเรียน | `student3` | `1234` |

---

## ✅ ฟีเจอร์ที่แก้ไขและเพิ่มเติม

### 🎓 นักเรียน
- ✅ แก้ไขชื่อ อีเมล รหัสผ่านของตัวเองได้ (profile.jsp)
- ✅ ลำดับบทเรียนถูกต้อง (ใช้ sort_order เดียวกัน)
- ✅ บทบังคับ (Prerequisite) — บทที่ล็อกจะแสดงข้อความบอกว่าต้องผ่านบทไหนก่อน
- ✅ บทที่ไม่มีบทบังคับ เรียนได้ทันที
- ✅ Session ทำงานถูกต้อง

### 👩‍🏫 ครูผู้สอน
- ✅ Rich Text Editor สำหรับเนื้อหาประเภท "ข้อความ" (Bold, Italic, Underline, ขนาดฟอนต์, รายการ, จัดตำแหน่ง)
- ✅ Drag & Drop เรียงลำดับสื่อได้
- ✅ แก้ไขสื่อได้ (ปุ่ม Edit + Modal)
- ✅ คำถามอัตนัย: ครูเลือกได้ว่าตรวจเองหรือระบบตรวจ
- ✅ ลบตัวเลือกข้อสอบได้ (ขั้นต่ำ 2 ข้อ)
- ✅ ตัวเลือกมากกว่า 4 รองรับถึง A-J (10 ตัวเลือก)
- ✅ เลือกคำตอบด้วยการติ๊ก Checkbox (ไม่ต้องพิมพ์ตัวอักษร)
- ✅ คำตอบถูกหลายข้อ (Multi-Answer Toggle)
- ✅ แก้ไขข้อสอบได้ (Edit Modal)
- ✅ กำหนดบทบังคับ (prereq.jsp แยกต่างหาก)

### 🛡️ แอดมิน
- ✅ แก้ไข User ได้เต็มที่ (ชื่อ, อีเมล, บทบาท, สถานะ, รหัสผ่าน)
- ✅ เพิ่ม / ลบ / ปิด-เปิดใช้งาน User
- ✅ ค้นหา User แบบ Real-time
- ✅ จัดการบทเรียนได้เหมือนครู

### 🏠 หน้าหลัก
- ✅ ธีมสีแดง (เปลี่ยนจากฟ้า)
- ✅ Landing Page สวยงาม มีการเชิญชวน
- ✅ หน้าสมัครสมาชิก (register.jsp) — ใหม่!
- ✅ ไม่ใช้ Servlet, ไม่ใช้ Spring/Framework
- ✅ JSP Scriptlet + JDBC ล้วนๆ
