-- ============================================================
-- 高校选课系统 · MySQL 初始化脚本
-- 适用数据库：MySQL 8.0+ / 9.2（本实验使用 MySQL 9.2.0）
--
-- 执行方式（示例）：
--   mysql --protocol=TCP --host=127.0.0.1 --port=3307 --user=root \
--         --default-character-set=utf8mb4 < db/init.sql
--
-- 说明：
-- 1. 请使用具有建库、建用户、授权权限的数据库管理员账号执行。
-- 2. 脚本只操作本实验专用的 course_system 数据库，不删除其它数据库。
-- 3. 可重复执行；重复执行会将实验种子数据恢复为初始值。
-- 4. 本文件中的密码仅用于本地实验演示，请按需修改。
-- ============================================================

CREATE DATABASE IF NOT EXISTS course_system
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_bin;

-- 应用账号：只授予只读权限，Web 应用不需要写数据库
CREATE USER IF NOT EXISTS 'course_app'@'127.0.0.1' IDENTIFIED BY 'CourseApp2026';
ALTER USER 'course_app'@'127.0.0.1' IDENTIFIED BY 'CourseApp2026';
CREATE USER IF NOT EXISTS 'course_app'@'localhost' IDENTIFIED BY 'CourseApp2026';
ALTER USER 'course_app'@'localhost' IDENTIFIED BY 'CourseApp2026';
GRANT SELECT ON course_system.* TO 'course_app'@'127.0.0.1';
GRANT SELECT ON course_system.* TO 'course_app'@'localhost';

USE course_system;

CREATE TABLE IF NOT EXISTS students (
    student_id    VARCHAR(20)  COLLATE utf8mb4_bin NOT NULL,
    student_name  VARCHAR(50)  COLLATE utf8mb4_bin NOT NULL,
    password      VARCHAR(100) COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (student_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_bin;

CREATE TABLE IF NOT EXISTS courses (
    course_id    VARCHAR(20)  COLLATE utf8mb4_bin NOT NULL,
    course_name  VARCHAR(100) COLLATE utf8mb4_bin NOT NULL,
    teacher_name VARCHAR(50)  COLLATE utf8mb4_bin NOT NULL,
    credits      INT NOT NULL,
    capacity     INT NOT NULL,
    remaining    INT NOT NULL,
    PRIMARY KEY (course_id),
    CONSTRAINT chk_courses_credits CHECK (credits > 0),
    CONSTRAINT chk_courses_capacity CHECK (capacity >= 0),
    CONSTRAINT chk_courses_remaining CHECK (remaining >= 0 AND remaining <= capacity)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_bin;

INSERT INTO students (student_id, student_name, password) VALUES
    ('20260001', '张三', 'demo123'),
    ('20260002', '李四', 'demo456')
AS new
ON DUPLICATE KEY UPDATE
    student_name = new.student_name,
    password = new.password;

INSERT INTO courses (course_id, course_name, teacher_name, credits, capacity, remaining) VALUES
    ('CS001', 'Web应用开发', '王老师', 3, 40, 15),
    ('CS002', '计算机网络', '李老师', 4, 50, 8),
    ('CS003', '数据库原理', '张老师', 3, 40, 0),
    ('CS004', '操作系统', '刘老师', 4, 60, 20)
AS new
ON DUPLICATE KEY UPDATE
    course_name = new.course_name,
    teacher_name = new.teacher_name,
    credits = new.credits,
    capacity = new.capacity,
    remaining = new.remaining;
