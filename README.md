# 班级学生成绩管理系统

JavaEE 期末课程设计：**教师录入成绩 / 学生查询成绩 / 平均分与及格率统计**

## 项目简介

面向高校课程的成绩管理 Web 应用。教师登录后可维护学生与课程、按课程/班级录入成绩并查看统计；学生用学号登录，只看本人成绩与班级排名。系统采用 Servlet + JSP + JDBC 的 Java EE 8 分层结构，包含登录鉴权、事务写入、CSV 导出与健康检查，以 war 包部署到 Tomcat 9。

## 技术栈

| 层 | 技术 |
|---|---|
| 表示层 | JSP + JSTL/EL + CSS |
| 控制层 | Servlet（注解配置） |
| 数据访问层 | JDBC + DAO 模式 |
| 数据库 | MySQL 8.0 |
| 构建 | Maven（war 包） |
| 运行 | Tomcat 9（Servlet 4.0，javax 命名空间） |

## 环境要求

- JDK 8 及以上
- Maven 3.6+
- MySQL 8.0
- Tomcat 9（**注意：Tomcat 10+ 使用 jakarta 命名空间，本项目基于 javax，请使用 Tomcat 9**）
- 开发工具：IDEA（推荐）或 Eclipse

## 快速运行步骤

### 1. 初始化数据库

打开 MySQL 命令行或 Navicat，执行：

```sql
source D:/路径/StudentScoreManager/sql/student_score.sql
```

或直接复制 `sql/student_score.sql` 的全部内容到 MySQL 中执行。
脚本会自动创建数据库 `student_score`、4 张表并插入测试数据。

### 2. 修改数据库连接配置

打开 `src/main/java/com/score/util/DBUtil.java`，按你本机的 MySQL 修改用户名和密码（本项目已配置为 root / 123456，若与你本机一致则无需修改）：

```java
private static final String USERNAME = "root";
private static final String PASSWORD = "123456";   // 改成你的 MySQL 密码
```

### 3. 导入 IDEA 并部署

1. IDEA → File → Open → 选择本项目目录 `StudentScoreManager`（等待 Maven 下载依赖）
2. 确保本地 JDK 为 8 或更高：File → Project Structure → Project SDK
3. 配置 Tomcat：
   - Run → Edit Configurations → 点 **+** → **Tomcat Server → Local**
   - Application server 选择你的 Tomcat 9 安装目录
   - Deployment → 点 **+** → Artifact → 选择 `StudentScoreManager:war exploded`
   - Application context 填 `/`（或 `/StudentScoreManager`）
4. 启动 Tomcat，浏览器访问：
   - `http://localhost:8080/` 或 `http://localhost:8080/StudentScoreManager/`

> 不熟悉 IDEA 部署的，也可以在项目根目录执行 `mvn clean package`，
> 将 `target/StudentScoreManager.war` 复制到 Tomcat 的 `webapps` 目录后启动 Tomcat。

### 4. 测试账号

| 角色 | 用户名 | 密码 |
|---|---|---|
| 教师 | teacher01 | 123456 |
| 学生 | stu001 ~ stu005 | 123456 |

## 功能清单

**教师端**
- 成绩录入：选择学生、课程、学期，录入 0~100 分（同学生同课程同学期防重复）
- 成绩管理：按课程 / 班级筛选查看，支持修改、删除；**一键导出 CSV（Excel 可直接打开，中文不乱码）**
- 成绩统计：按课程 / 按班级统计平均分、及格率（≥60）、优秀率（≥90）、最高分、最低分
- 学生管理：新增（自动创建登录账号，初始密码 123456）、编辑、删除（级联删除成绩和账号）
- 课程管理：新增、删除课程

**学生端**
- 查询本人各科成绩，标注是否及格
- 个人统计：已修课程门数、平均分、最高分、最低分、及格门数、个人及格率

## v2 差异化特色功能（加分项）

| 功能 | 说明 |
|---|---|
| 登录图形验证码 | 4 位去混淆字符（A-Z2-9），带干扰线与噪点，点击图片可刷新，忽略大小写、校验通过即失效 |
| 修改密码 | 教师/学生通用：原密码 MD5 校验、新密码 6~20 位、两次一致、不与原密码相同 |
| 成绩导出 CSV | UTF-8 BOM 编码，Excel 直接打开中文不乱码；字段逗号/引号自动转义，跟随当前筛选条件 |
| 不及格预警 | 成绩列表与统计页实时统计不及格条数并高亮提示；学生端显示个人学习预警 |
| 成绩段分布可视化 | 统计页按 &lt;60 / 60~69 / 70~79 / 80~89 / 90~100 五段绘制彩色分布条形图（纯 CSS 自绘，无外部依赖） |
| 学生个人排名 | 每门课程在班级内的名次徽章（第 1 名金牌高亮），同分按学号小者优先 |
| 界面体验升级 | 深蓝渐变导航/登录页、卡片强调条、按钮 hover 上浮阴影、表格斑马纹、三色提示框 |

## 目录结构

```
StudentScoreManager
├── pom.xml
├── sql/student_score.sql          # 建库脚本 + 测试数据
├── src/main/java/com/score/
│   ├── entity/                    # User、Student、Course、Score、StatItem
│   ├── dao/                       # UserDao、StudentDao、CourseDao、ScoreDao
│   ├── servlet/                   # 登录、成绩、学生、课程、统计、学生端查询
│   ├── filter/AuthFilter.java     # 登录认证 + 角色权限拦截
│   └── util/                      # DBUtil（JDBC）、MD5Util
└── src/main/webapp/
    ├── login.jsp                  # 登录页
    ├── css/style.css              # 全局样式
    ├── teacher/                   # 教师端页面
    └── student/                   # 学生端页面
```

## 技术要点

- **PreparedStatement** 预编译防 SQL 注入
- **MD5** 密码加密存储
- **Filter** 统一登录拦截与角色权限控制（教师/学生页面隔离）
- **事务** 学生删除、课程删除等跨表操作使用事务保证一致性
- **JSTL + EL + c:out** 输出转义，防 XSS

## 部署方式

从零部署的完整步骤（环境版本、五步命令、同机第二个实例的端口改法、11 条故障分支与验证口径）见 [DEPLOY.md](DEPLOY.md)。

## 配对部署验证

| 部署人 | 环境 | 结果 | 证据 |
|---|---|---|---|
| 本人（作者机器，独立 Tomcat） | Windows 11 + JRE 1.8.0_491 + Tomcat 9.0.123 + MySQL 8.0.46 | 成功 | `GET /health.jsp` 返回 `STATUS=OK;DB=UP`；局域网 `http://192.168.10.8:8080/StudentScoreManager/health.jsp` 同样 200 |
| 蒲诗移（同班搭档，24110741060） | Windows 11 + OpenJDK 1.8.0_504 + Tomcat 9.0.85（独立实例 HTTP 8090 / shutdown 8195 / AJP 8199）+ MySQL 8.0.46 | 部分成功 | `git clone` 后 HEAD `08df093`；`deployWAR` 1,468 ms；`health.jsp` 返回 `STATUS=OK;DB=UP;APP=StudentScoreManager;CONTAINER=Tomcat9;TIME=2026-12-01 21:54:26`；`login.jsp` 200；回填新增王小明/JavaEE开发技术/92.0/2025-2026-2，但回传列表截图未覆盖该新增行，待补证 |

搭档侧数据来自蒲诗移 2026-12-01 回传的 `06_回填表_已填.md`、`07_回填结果_已填.txt` 与 `6-2_partner_health.png`；部署过程为手动 `git clone` → `mvn -B clean package` → 复制 war 到独立 Tomcat 9.0.85 → 启动。按“deployWAR 完成行 + health 返回 DB=UP + 新增记录列表可见”三条硬指标，前两条有日志与截图，第三条只有回填文字、截图未见该行，因此记为部分成功，不写成完全成功。

- 构建产物：`target/StudentScoreManager.war`，4,347,645 字节，本机 SHA256 `E157D15E49FC271CB26310C170EED2033C200FBB7009AEF534BF44E709094807`
- 注意：Maven 打包会写入条目时间戳，**重建后 SHA256 会变**（实测两次构建：字节数与 61 个条目 CRC 全同，38 个条目时间戳不同）。验收请用“字节数 + 条目 CRC + class 主版本 52 + deployWAR 完成行”，不要只看哈希。
- 探活命令：`curl -s http://localhost:8080/StudentScoreManager/health.jsp`
- 判定标准：部署日志出现 deployWAR 完成行 + health 返回 `DB=UP` + 完成一次真实写操作（新增成绩后列表可见），三条全中才算成功。