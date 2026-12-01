# 班级学生成绩管理系统 · IDEA 使用指南

本项目为标准 Maven Web 工程（Servlet + JSP + JDBC + MySQL），可直接用 IntelliJ IDEA 打开运行。以下步骤在 IDEA 2023+ 与 IntelliJ 2019+ 通用。

---

## 一、环境准备

| 软件 | 版本要求 |
|---|---|
| JDK | 1.8 及以上（本工程 source/target 均为 1.8） |
| IntelliJ IDEA | Community 版即可（需自带或安装 Tomcat 插件） |
| Maven | IDEA 自带 Maven 或本机安装均可 |
| Tomcat | 9.x（建议 9.0.8x） |
| MySQL | 8.0（本项目按 8.0 编写，连接串含 serverTimezone 参数） |

> 若用 JDK 17/21 运行 Tomcat 9 遇到反射报错，请给 Tomcat 的 catalina.bat 加：
> `set CATALINA_OPTS=--add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.io=ALL-UNNAMED`

---

## 二、导入项目（二选一）

### 方式 A：直接打开（推荐）
1. 解压本 zip 到任意目录（路径不要含中文和空格）。
2. 打开 IDEA → `File → Open` → 选择 `StudentScoreManager` 文件夹（或直接选其中的 `pom.xml`）→ 以 **Maven 项目**方式导入。
3. 首次打开会提示下载依赖（mysql-connector-j、javax.servlet-api、jstl 等），等待右下角 Maven 索引构建完成（进度条走完）。

### 方式 B：命令行验证（可选）
```bash
cd StudentScoreManager
mvn compile
```
出现 `BUILD SUCCESS` 即说明环境无误。

---

## 三、初始化数据库

1. 用任意 MySQL 客户端（Navicat / IDEA Database 面板 / 命令行）执行脚本：
   - 命令行方式（推荐，避免编码问题）：
     ```bash
     mysql -uroot -p123456
     source <解压路径>/StudentScoreManager/sql/student_score.sql
     ```
   - 或在 IDEA 右侧 `Database` 面板新建 MySQL 数据源（root/123456），右键 `student_score.sql` → `Run`。
2. 脚本会创建库 `student_score`、4 张表（t_user/t_student/t_course/t_score）、6 个账号、20 条测试成绩。
3. 如果你的 MySQL 密码不是 `123456`，修改 `src/main/java/com/score/util/DBUtil.java` 中的连接串。

---

## 四、配置 Tomcat 并运行

1. 下载并解压 Tomcat 9（如 `apache-tomcat-9.0.87`），记住路径。
2. IDEA 顶部菜单 `Run → Edit Configurations → + → Tomcat Server → Local`：
   - **Application server**：选择你的 Tomcat 目录；
   - **Deployment 标签页**：点 `+ → Artifact`，选 `StudentScoreManager:war exploded`；
   - **Application context**：填 `/`（或保留 `/StudentScoreManager_war_exploded`，访问时对应加前缀）；
   - **Server 标签页**：确认 HTTP port 8080，`On frame deactivation` 可选 Update resources 方便热更新。
3. 若下拉列表里没有 Artifact，先 `File → Project Structure → Artifacts`，确认已存在 `war exploded` 或手动 `+ → Web Application: Exploded`，把 `src/main/webapp` 设为 Web 资源目录。
4. 点击运行（绿色三角）。浏览器打开：
   - `http://localhost:8080/`（若 context 为 `/`）
   - 或 `http://localhost:8080/StudentScoreManager_war_exploded/`

---

## 五、测试账号

| 角色 | 账号 | 密码 |
|---|---|---|
| 教师 | teacher01 | 123456 |
| 学生 | stu001 ~ stu005 | 123456 |

教师端：成绩录入/修改/删除、统计查询、学生管理、课程管理；
学生端：查询本人成绩单、个人成绩统计。

---

## 六、常见问题

| 现象 | 解决 |
|---|---|
| 启动报 `Port 8080 already in use` | 关闭占用程序，或改 Tomcat 端口（Server 标签页 HTTP port） |
| 访问页面 500，日志含 `Communications link failure` | MySQL 未启动，或 DBUtil 账号密码不对；确认已执行 SQL 脚本 |
| 中文乱码 | 连接串已带 `characterEncoding=utf8`；IDEA 中 `Settings → Editor → File Encodings` 全部设为 UTF-8；Tomcat 的 `conf/server.xml` 中 Connector 加 `URIEncoding="UTF-8"` |
| Maven 依赖下载慢 | `Settings → Maven` 中替换镜像为阿里云：`https://maven.aliyun.com/repository/public` |
| 页面提示"无权限/请先登录" | 未登录直接访问了 `/teacher/*` 或 `/student/*`，先访问首页登录 |

---

## 七、项目结构速览

```
StudentScoreManager
├── pom.xml                          Maven 配置（war 包、Java 1.8、依赖）
├── README.md                        总说明
├── sql/student_score.sql            建库脚本（表+账号+测试数据）
└── src/main
    ├── java/com/score
    │   ├── dao/       UserDao/StudentDao/CourseDao/ScoreDao
    │   ├── entity/    User/Student/Course/Score/StatItem
    │   ├── filter/    AuthFilter（登录与角色权限过滤）
    │   ├── servlet/   Login/Logout/Score/Stat/StudentManage/CourseManage/StudentScore
    │   └── util/      DBUtil（连接管理）/ MD5Util
    └── webapp
        ├── WEB-INF/web.xml          部署描述符（Servlet/Filter 映射）
        ├── css/style.css
        ├── login.jsp / error.jsp
        ├── teacher/                 教师端页面（index/scoreList/scoreAdd/scoreEdit/stat/studentList/...）
        └── student/                 学生端页面（index/myScore）
```
