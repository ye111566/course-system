# 数据库初始化说明

## 数据库产品与版本

- 数据库：MySQL Community Server 9.2.0（Windows x64）
- JDBC 驱动：`com.mysql:mysql-connector-j:9.2.0`
- 字符集与排序规则：`utf8mb4` / `utf8mb4_bin`

本实验要求数据库作为独立服务运行，不使用嵌入式 SQLite、H2 内存库或静态文件。

## 初始化步骤

1. 启动 MySQL 服务（本机使用 `run.bat` 启动项目目录内的便携实例，监听 `127.0.0.1:3307`；也可以使用已有的 MySQL 服务，端口自定）。
2. 使用具有建库、建用户、授权权限的管理员账号执行 `db/init.sql`：

```bat
mysql --protocol=TCP --host=127.0.0.1 --port=3307 --user=root --default-character-set=utf8mb4 < db/init.sql
```

3. 脚本会创建：
   - 数据库 `course_system`（`utf8mb4_bin`，大小写敏感）；
   - 只读应用账号 `course_app`（示例密码 `CourseApp2026`）；
   - 表 `students`、`courses` 及实验种子数据。

脚本可重复执行；重复执行会将种子数据恢复为初始值，但不会删除其它数据库。

## 表结构

```sql
students(student_id, student_name, password)
courses(course_id, course_name, teacher_name, credits, capacity, remaining)
```

- `student_id`、`course_id` 为主键，因此唯一；
- `courses.remaining` 有约束：`0 <= remaining <= capacity`；
- 学号、课程编号使用 `utf8mb4_bin`，保证大小写敏感。

## 实验数据

| 学号 | 姓名 | 密码 |
| --- | --- | --- |
| 20260001 | 张三 | demo123 |
| 20260002 | 李四 | demo456 |

| 课程编号 | 课程名称 | 教师 | 学分 | 容量 | 剩余 |
| --- | --- | --- | --- | --- | --- |
| CS001 | Web应用开发 | 王老师 | 3 | 40 | 15 |
| CS002 | 计算机网络 | 李老师 | 4 | 50 | 8 |
| CS003 | 数据库原理 | 张老师 | 3 | 40 | 0 |
| CS004 | 操作系统 | 刘老师 | 4 | 60 | 20 |

## 连接配置

Web 应用只从以下进程环境变量读取数据库配置（由 Servlet 容器进程继承）：

```bat
set "COURSE_DB_URL=jdbc:mysql://127.0.0.1:3307/course_system?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai"
set "COURSE_DB_USER=course_app"
set "COURSE_DB_PASSWORD=CourseApp2026"
```

- 修改数据库端口、账号或密码后，同步修改 `run.bat` 中的上述环境变量和 `db/init.sql`。
- `course_app` 只有 `SELECT` 权限，应用无法修改课程数据。
- `COURSE_DB_PASSWORD` 为本地实验占位密码，不包含真实生产凭证。

## 连接测试

```bat
mysql --protocol=TCP --host=127.0.0.1 --port=3307 --user=course_app --password=CourseApp2026 --default-character-set=utf8mb4 -e "USE course_system; SELECT * FROM courses ORDER BY course_id;"
```

应返回 4 门课程。

## 验证数据库确实参与业务

将 `CS003` 的剩余名额临时改为 1：

```sql
UPDATE courses SET remaining = 1 WHERE course_id = 'CS003';
```

重新请求 `/api/courses`，应出现 CS003；恢复为 0 后再次请求，CS003 消失。这验证了课程列表来自真实数据库查询，而不是硬编码数据。
