# 高校选课系统 · Web 应用开发实验一

按照《WEB应用开发 · 实验指南（一）· 接口契约 v1.1》实现的高校选课系统。系统只有两个页面、两个 API，严格采用 View → Controller → Service → DAO 四层结构，课程与学生账号来自独立运行的 MySQL 数据库。

## 1. 功能范围

| 页面 | 功能 |
| --- | --- |
| `index.html` | 学号、密码登录；登录成功跳转 `courses.html`，失败留在当前页并提示 |
| `courses.html` | 登录后查询并展示所有 `remaining > 0` 的课程；无课程时显示“暂无可选课程” |

不做注册、注销、选课、退课、管理员、验证码、分页、搜索、JWT、微服务等指南未要求的功能。

## 2. 统一技术环境

| 项目 | 本项目版本 |
| --- | --- |
| JDK | 17（编译目标 `maven.compiler.release=17`） |
| Web 容器 | Apache Tomcat 10.1.62 |
| Web 规范 | Jakarta Servlet 6.0，使用 `jakarta.servlet.*` |
| 构建工具 | Maven 3.9.11 |
| Servlet API | `jakarta.servlet:jakarta.servlet-api:6.0.0`，`provided` |
| 数据库 | MySQL Community Server 9.2.0，独立进程运行 |
| JDBC 驱动 | `com.mysql:mysql-connector-j:9.2.0` |
| 前端 | 原生 HTML/CSS/JavaScript + Fetch API |
| 编码 | UTF-8 |

项目未引入 Spring、MyBatis、Gson/Jackson 等框架或 JSON 库；Controller 使用标准 Java 字符串拼装 JSON。

## 3. 目录结构

```text
course-system/
├─ pom.xml
├─ README.md
├─ db/
│  ├─ init.sql                 # 建库、建用户、建表和实验数据
│  └─ README.md                # 数据库安装/初始化/连接测试说明
├─ src/main/java/edu/course/
│  ├─ controller/
│  │  ├─ LoginServlet.java     # @WebServlet("/api/login")
│  │  ├─ CourseServlet.java    # @WebServlet("/api/courses")
│  │  └─ JsonResponse.java     # 本层 JSON 拼装辅助类
│  ├─ service/
│  │  └─ CourseService.java
│  ├─ dao/
│  │  └─ CourseDao.java
│  └─ model/
│     ├─ Student.java
│     ├─ StudentAccount.java
│     └─ Course.java
├─ src/main/webapp/
│  ├─ index.html
│  ├─ courses.html
│  ├─ favicon.svg
│  ├─ css/style.css
│  └─ js/
│     ├─ login.js
│     └─ courses.js
├─ view.zip
├─ controller.zip
├─ service.zip
└─ dao.zip
```

## 4. 数据库初始化

### 4.1 环境

- MySQL 9.2.0（MySQL 8.0+ 均可，按实际版本调整驱动版本）
- 数据库名：`course_system`
- 字符集/排序规则：`utf8mb4` / `utf8mb4_bin`（学号大小写敏感）

### 4.2 执行初始化脚本

使用具有建库、建用户、授权权限的 MySQL 管理员账号：

```bat
mysql --protocol=TCP --host=127.0.0.1 --port=3306 --user=root --default-character-set=utf8mb4 < db/init.sql
```

脚本创建：

- 数据库 `course_system`；
- 只读应用账号 `course_app`（示例密码 `CourseApp2026`）；
- `students`、`courses` 两张表和实验种子数据。

脚本可重复执行，不会删除其它数据库；重复执行会把实验种子数据恢复为初始值。

更完整的说明见 [db/README.md](db/README.md)。

### 4.3 实验数据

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

### 4.4 连接配置

应用只从进程环境变量读取数据库配置，不在源码中散落连接信息：

```bat
set "COURSE_DB_URL=jdbc:mysql://127.0.0.1:3306/course_system?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai"
set "COURSE_DB_USER=course_app"
set "COURSE_DB_PASSWORD=CourseApp2026"
```

- 如果 MySQL 使用其它端口、账号或密码，请同步修改上述变量和 `db/init.sql`。
- 修改后必须重启 Tomcat，使 Servlet 进程重新读取环境变量。
- `course_app` 只有 `SELECT` 权限；应用不执行写数据库操作。
- 密码为本地实验占位值，不包含真实生产凭证。

## 5. 构建与部署

### 5.1 构建

```bat
mvn clean package
```

生成 `target/course-system.war`。项目使用标准 Maven WAR 构建，Servlet API 为 `provided`，不会打进 WAR；MySQL 驱动会进入 `WEB-INF/lib`。

### 5.2 部署到 Tomcat 10.1.62

1. 停止 Tomcat；
2. 删除旧的 `webapps/course-system/` 和 `webapps/course-system.war`（以及 `work/Catalina/localhost/course-system/`，避免运行旧版本）；
3. 把 `target/course-system.war` 复制到 Tomcat 的 `webapps/`；
4. 在启动 Tomcat 的同一个命令行窗口中设置第 4.4 节的环境变量；
5. 启动 Tomcat：

```bat
%CATALINA_HOME%\bin\startup.bat
```

访问：

```text
http://localhost:8080/course-system/index.html
```

如果 Tomcat 不是 8080 端口，按实际端口访问。访问 `courses.html` 时若没有有效会话，页面会提示重新登录并返回 `index.html`。

### 5.3 本机双击启动（可选）

项目根的 `run.bat` 是便于本机演示的封装，不改变实验契约：

- 使用 `tools/jdk-17` 或 JDK 21 启动；
- 使用 `tools/apache-maven-3.9.11` 构建；
- 在 `127.0.0.1:3307` 启动项目专用 MySQL 9.2 实例（数据目录 `.mysql/`），避免影响 3306 上已有数据库；
- 执行 `db/init.sql` 后部署到 `tools/apache-tomcat-10.1.62`，上下文为 `/course-system`；
- 启动完成后打开浏览器。

`tools/`、`.mysql/`、`.tomcat/`、`target/` 都是本机运行产物，已在 `.gitignore` 中排除，不进入提交仓库和四个源码 ZIP。

## 6. API 契约

所有响应统一为：

```json
{"code":"...","message":"...","data":...}
```

`Content-Type: application/json;charset=UTF-8`，`Cache-Control: no-store`。

### 6.1 登录

```http
POST /course-system/api/login
Content-Type: application/x-www-form-urlencoded; charset=UTF-8
Cookie: JSESSIONID=...
```

请求体：

```text
studentId=20260001&password=demo123
```

成功：

```json
{"code":"SUCCESS","message":"登录成功","data":{"studentId":"20260001","studentName":"张三"}}
```

| 场景 | HTTP | code |
| --- | --- | --- |
| 成功 | 200 | `SUCCESS` |
| 学号不存在/密码错误 | 401 | `INVALID_CREDENTIALS` |
| 缺少参数、空白参数、重复参数、查询字符串、错误 Content-Type | 400 | `INVALID_PARAMETER` |
| 数据库或内部异常 | 500 | `INTERNAL_ERROR` |

登录成功会废弃旧 Session 并新建 Session，保存 `studentId`（String），最大不活动时间 1800 秒。登录失败会废弃已有 Session。

### 6.2 查询可选课程

```http
GET /course-system/api/courses
Cookie: JSESSIONID=...
```

成功：

```json
{
  "code": "SUCCESS",
  "message": "查询成功",
  "data": [
    {"courseId":"CS001","courseName":"Web应用开发","teacherName":"王老师","credits":3,"capacity":40,"remaining":15},
    {"courseId":"CS002","courseName":"计算机网络","teacherName":"李老师","credits":4,"capacity":50,"remaining":8},
    {"courseId":"CS004","courseName":"操作系统","teacherName":"刘老师","credits":4,"capacity":60,"remaining":20}
  ]
}
```

- 未登录/会话失效：401 `UNAUTHORIZED`，`data` 为 `null`；
- 已登录但无剩余名额课程：200 `SUCCESS`，`data` 为 `[]`；
- 数据库或内部异常：500 `INTERNAL_ERROR`，不伪造空课程列表。

## 7. 四层职责

| 层 | 实现 | 职责 |
| --- | --- | --- |
| View | `index.html`、`courses.html`、`css/`、`js/` | 表单交互、Fetch 调用、提示与渲染；不保存密码/Session ID，不硬编码课程数据 |
| Controller | `LoginServlet`、`CourseServlet`、`JsonResponse` | 注解映射、参数校验、Session 管理、HTTP 状态码和 JSON 响应；只调用 Service |
| Service | `CourseService` | 登录校验、过滤剩余名额；不依赖 Servlet/HTTP/Session，不直接写 SQL |
| DAO | `CourseDao` | 读取环境变量、JDBC 连接、SQL 查询和结果映射；不包含登录规则或 HTTP 逻辑 |
| Model | `Student`、`StudentAccount`、`Course` | 教师给定的三个 record，字段和类型原样保留 |

数据库查询只在 `edu.course.dao` 中出现。Service/Controller/View 不直接引用 JDBC 或数据库表结构。

## 8. 验收测试结果

以下测试已在 MySQL 9.2.0 + Tomcat 10.1.62 + Jakarta Servlet 6.0 环境执行。

| 编号 | 测试 | 结果 |
| --- | --- | --- |
| T01 | `20260001/demo123` 登录 | 200 SUCCESS，返回张三 |
| T02 | `20260002/demo456` 登录 | 200 SUCCESS，返回李四 |
| T03 | 正确学号 + 错误密码 | 401 INVALID_CREDENTIALS，无有效会话 |
| T04 | 不存在的学号 | 401 INVALID_CREDENTIALS |
| T05 | 缺少密码、空白学号、重复参数、查询字符串、JSON 请求体 | 400 INVALID_PARAMETER |
| T06 | 新会话直接 GET `/api/courses` | 401 UNAUTHORIZED，无课程数据 |
| T07 | 登录后查询课程 | 200 SUCCESS，data 为 3 条记录，字段和类型正确 |
| T08 | 检查课程列表 | CS003 不存在；CS001、CS002、CS004 顺序正确 |
| T09 | 刷新课程页并保留 Cookie | 正常显示 3 门课程 |
| T10 | 清除 Cookie 后刷新 | 401，前端提示并返回登录页 |
| T11 | 成功登录后再次错误登录，再查询课程 | 后续课程请求返回 401 |
| T12 | 单独检查 DAO 与 Service | DAO 返回 4 门，Service 返回 3 门；Student 只有 2 个字段，不包含密码 |
| T13 | 干净环境 Maven 打包 + Tomcat 部署 | 构建、部署、访问通过；无未声明依赖 |
| T14 | 将 CS003 的 remaining 改为 1 再查询，随后恢复 0 | 1 时出现 CS003，0 时消失，验证真实数据库查询 |
| T15 | 停止 MySQL 后请求登录/课程接口 | 500 INTERNAL_ERROR；恢复数据库后复测正常 |

补充验证：

- 浏览器自动化验证登录、课程列表、刷新保持会话、未登录访问 `courses.html` 自动返回登录页；
- 检查 `localStorage`、`sessionStorage` 均为空，前端没有保存密码或 Session ID；
- 移动端 390px 宽度下列表和登录页可正常显示；
- `CourseDao` 公共方法签名、`CourseService` 构造器以及三个 record 的组件数量通过反射检查。

## 9. 已知说明

- `run.bat` 依赖本机已安装的 MySQL 9.2（默认路径 `C:\Program Files\MySQL\MySQL Server 9.2`）；如果没有安装，请按 `db/README.md` 配置一个独立的 MySQL 服务，并手动设置环境变量。
- 第一次构建需要网络下载 Maven 依赖；依赖下载完成后可以离线构建。
- 若 3307 端口已有其它 MySQL 实例占用，`run.bat` 会复用它；此时需要确保 root 空密码可初始化数据库，否则请用 `db/init.sql` 手动初始化并修改连接配置。
- 本项目只实现实验指南规定的两个页面和两个 API，没有额外业务功能。

## 10. 提交物

仓库根目录包含：

- 完整可构建项目（`pom.xml`、`src/`、`db/`、`README.md`）；
- `view.zip`：顶层目录 `webapp/`；
- `controller.zip`：顶层目录 `controller/`；
- `service.zip`：顶层目录 `service/`；
- `dao.zip`：顶层目录 `dao/`。

四个 ZIP 的内容与最终源码一致，不包含 `model/`、`pom.xml`、`db/`、README、`target/`、IDE 配置或数据库凭证。

## 11. 运行截图

![登录页](docs/screenshots/01-login.png)

![可选课程](docs/screenshots/02-courses.png)
