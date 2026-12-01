# DEPLOY.md — 班级学生成绩管理系统 部署手册

> 版本：v1.1（2026-11-13）
> 适用对象：拿到本仓库、需要在自己机器上把系统跑起来的人（包括配对实验的搭档）。
>
> **v1.1 变更（依据第二部署人的实测反馈）**
> 1. 每条命令标注执行环境（PowerShell / cmd / bash），不再混用；
> 2. 步骤 4 的拷贝命令改成 Windows 写法，并补“同机第二实例要改三处端口”；
> 3. 步骤 5 改用 `curl.exe` + `NUL`，并说明 war 拷贝后是异步部署；
> 4. 步骤 2 补充“改了连接串必须重新打包”；
> 5. 故障分支新增 3 条（8005 端口冲突、跨平台命令不存在、部署期间 404）。

## 1. 部署拓扑

```
浏览器 ──HTTP/8080──> Tomcat 9.0.123（context: /StudentScoreManager）
                            │
                            └──JDBC(3306)──> MySQL 8.0.x（库 student_score）
```

本系统是传统 Servlet/JSP 应用，**没有**前端构建步骤、**不需要** Node、**不需要** Docker 也能跑。
所有页面由 JSP 在服务端渲染，浏览器只需要支持普通 HTML/CSS。

## 2. 环境要求（版本必须对齐，否则会出现类加载或包名错误）

| 组件 | 版本要求 | 说明 |
|---|---|---|
| JDK / JRE | **8**（1.8.x） | 本项目按 Java 8 编译（class major 52）。用 11 也能跑，但**不要**用 17+ 搭配 Tomcat 9 的旧配置 |
| Tomcat | **9.0.x**（本项目实测 9.0.123） | **禁止 Tomcat 10+**：10 起 Servlet API 迁移到 `jakarta.*`，本项目全是 `javax.*`，部署上去会 `ClassNotFoundException: javax.servlet.*` |
| MySQL | **8.0.x** | 5.7 也可运行，但 `CHECK` 约束不生效，成绩范围只能靠代码校验 |
| Maven | 3.6+（实测 3.9.14） | 仅用于打包 war；也可以直接用 IDE 导出 war |
| 内存 | ≥ 512MB 可用 | Tomcat 默认堆够用 |

## 3. 从零部署（5 步）

### 步骤 1：初始化数据库

```bash
mysql -uroot -p -e "source sql/student_score.sql"
```

> **坑位提示**：Windows 下 `source` 后面跟含中文的绝对路径会报
> `ERROR at line 1: Failed to open file ..., error: 2`。
> 解决：先把脚本拷到纯英文路径（如 `%TEMP%\student_score.sql`）再 source。

验证：

```bash
mysql -uroot -p -e "use student_score; show tables; select count(*) from t_score;"
# 期望：4 张表（t_course/t_score/t_student/t_user），成绩 20 条
```

### 步骤 2：修改数据库连接（如果本机不是 root/123456）

编辑 `src/main/java/com/score/util/DBUtil.java`（第 12~15 行）：

```java
private static final String URL = "jdbc:mysql://localhost:3306/student_score"
        + "?useUnicode=true&characterEncoding=utf8"
        + "&serverTimezone=Asia/Shanghai"
        + "&useSSL=false&allowPublicKeyRetrieval=true";
private static final String USERNAME = "root";
private static final String PASSWORD = "123456";
```

> **改完必须重新打包**：连接串是编译进 `.class` 的，只重启 Tomcat 不会生效，必须重新 `mvn -B clean package` 并重新拷贝 war。

四个参数不要删：
- `characterEncoding=utf8`：否则中文姓名/班级乱码；
- `serverTimezone=Asia/Shanghai`：否则 MySQL 8 驱动可能抛 `The server time zone value ... is unrecognized`；
- `useSSL=false`：本机连接不必开 TLS；
- `allowPublicKeyRetrieval=true`：MySQL 8 默认 `caching_sha2_password` 认证需要。

### 步骤 3：打包

```bash
mvn -B clean package
# 产物：target/StudentScoreManager.war
```

### 步骤 4：部署到 Tomcat

**PowerShell**：

```powershell
copy target\StudentScoreManager.war $env:CATALINA_HOME\webapps\
```

**cmd**：

```bat
copy target\StudentScoreManager.war %CATALINA_HOME%\webapps\
```

启动（Windows / cmd）：

```bat
set CATALINA_HOME=D:\Tomcat9\apache-tomcat-9.0.123
set JRE_HOME=C:\Program Files\Java\jre1.8.0_491
%CATALINA_HOME%\bin\startup.bat
```

启动（Windows / PowerShell）——注意 `set` 在 PowerShell 里是 `Set-Variable` 的别名，**不会**设置环境变量：

```powershell
$env:CATALINA_HOME = "D:\Tomcat9\apache-tomcat-9.0.123"
$env:JRE_HOME     = "C:\Program Files\Java\jre1.8.0_491"
& "$env:CATALINA_HOME\bin\startup.bat"
```

> **同机跑第二个实例**（例如 8080 已被占用）：把整个 Tomcat 目录复制一份，然后改 `conf/server.xml` 的**三处**端口——
> `Server port="8005"`→`8105`、Connector `port="8080"`→`8081`、AJP `port="8009"`→`8109`。
> 只改 8080 会出现“容器起来了、端口也监听了，但立刻自我停止”，日志里是 `BindException: Address already in use`。

Linux：

```bash
export CATALINA_HOME=/opt/tomcat9
export JRE_HOME=/usr/lib/jvm/java-8-openjdk-amd64
$CATALINA_HOME/bin/startup.sh
```

### 步骤 5：验证

> war 拷进 `webapps` 后 Tomcat 是**异步部署**：先卸载旧应用、再解包注册新应用，这个窗口内请求会返回 404。
> 实测部署耗时 1.6~1.7 秒，轮询 health.jsp 约 4~8 秒可稳定拿到 200。**不要**因为一开始 404 就判定部署失败。

**PowerShell**（注意必须写 `curl.exe`：PowerShell 把 `curl` 映射成了 `Invoke-WebRequest`，不认 `-s -o` 参数）：

```powershell
# 1) 健康检查（不需要登录）
curl.exe -s http://localhost:8080/StudentScoreManager/health.jsp
# 期望：STATUS=OK;DB=UP;APP=StudentScoreManager;CONTAINER=Tomcat9;TIME=...

# 2) 登录页
curl.exe -s -o NUL -w "%{http_code}" http://localhost:8080/StudentScoreManager/login.jsp
# 期望：200
```

浏览器打开 `http://localhost:8080/StudentScoreManager/login.jsp`，
用 `teacher01 / 123456`（教师）或 `stu001 / 123456`（学生）登录。

## 4. 测试账号

| 角色 | 账号 | 密码 | 姓名 |
|---|---|---|---|
| 教师 | teacher01 | 123456 | 张老师 |
| 学生 | stu001 | 123456 | 王小明 |
| 学生 | stu002 | 123456 | 李小红 |
| 学生 | stu003 | 123456 | 赵大勇 |
| 学生 | stu004 | 123456 | 陈静怡 |
| 学生 | stu005 | 123456 | 刘子豪 |

## 5. 故障分支（按现象查）

| 现象 | 可能原因 | 处理 |
|---|---|---|
| 启动窗口一闪而过，日志目录没有新增 `catalina.*.log` | `CATALINA_HOME` / `JRE_HOME` 未设置，或路径含空格未加引号 | 显式 `set CATALINA_HOME=...`、`set JRE_HOME=...` 后再启动；用 `echo %CATALINA_HOME%` 确认 |
| 访问应用返回 **404** | war 没拷进 `webapps`，或 context 名写错（大小写敏感） | 看 `webapps` 下是否有 `StudentScoreManager.war` 与同名目录；URL 必须是 `/StudentScoreManager/...` |
| 访问任意页面 500，日志出现 `ClassNotFoundException: javax.servlet.*` | 用了 Tomcat 10+ | 换回 Tomcat 9.0.x；**不要**把 `jakarta.servlet-api` 加进 pom |
| 500 且日志出现 `No suitable driver` / `Communications link failure` | 驱动没打进 war，或 MySQL 未启动、端口不是 3306 | 检查 `WEB-INF/lib` 里是否有 `mysql-connector-java-8.0.33.jar`；`net start mysql80`；`netstat -ano | findstr 3306` |
| 页面中文变问号 | 漏了 `characterEncoding=utf8`，或 JSP 缺 `pageEncoding` | 检查 DBUtil 的 URL 与 JSP 头部 `contentType="text/html;charset=UTF-8"` |
| 登录后立刻跳回登录页 | 浏览器禁用了 Cookie，或 `JSESSIONID` 被代理丢弃 | 换浏览器试；确认地址是 `localhost` 而不是 `127.0.0.1` 混用（Cookie 域不同） |
| 端口 8080 被占用 | 已有 Tomcat 或其它服务占用 | `netstat -ano | findstr :8080` 找到 PID 后 `taskkill /PID <pid> /F`，或改 `conf/server.xml` 的 Connector 端口 |
| 上传/导出中文文件名乱码 | 响应头未做 URL 编码 | 本项目的 `ExportServlet` 已用 `URLEncoder` + `filename*=UTF-8''`，若自建接口需照做 |
| 容器起来了、端口也在监听，但紧接着自我停止，日志 `BindException: Address already in use: JVM_Bind`（端口 8005） | 同机跑了两个 Tomcat 实例，只改了 HTTP 端口 | 复制实例时 `conf/server.xml` 三处端口一起改：Server 8005→8105、HTTP 8080→8081、AJP 8009→8109 |
| 报 `cp 不是内部或外部命令` / `curl: 参数错误` / `set` 之后变量仍为空 | 把 bash 写法用在了 Windows，或 PowerShell 把 `curl` 映射成 `Invoke-WebRequest`、把 `set` 映射成 `Set-Variable` | 按步骤 4、5 的 PowerShell 版本执行：`copy`、`curl.exe -o NUL`、`$env:CATALINA_HOME=...` |
| 拷贝 war 后立刻访问返回 404，几十秒后又正常 | war 是异步部署，部署窗口内 context 尚未注册 | 轮询 `health.jsp` 直到 200（实测 4~8 秒）；或看 `logs/localhost.*.log` 的 `deployWAR ... 的部署已在[xxxx]ms内完成` |

## 6. 端口与访问范围

- 默认只监听本机 8080；要让同网段其它设备访问，确认防火墙放行 8080，
  并用本机局域网 IP 访问：`http://<本机IP>:8080/StudentScoreManager/login.jsp`。
- 本手册实测：`http://192.168.10.8:8080/StudentScoreManager/login.jsp` 返回 200。

## 7. 卸载 / 重置

```bash
# 停止
%CATALINA_HOME%\bin\shutdown.bat
# 移除应用（连解压目录一起删，避免残留旧 class）
rmdir /s /q %CATALINA_HOME%\webapps\StudentScoreManager
del %CATALINA_HOME%\webapps\StudentScoreManager.war
# 重置数据库（会清空数据）
mysql -uroot -p -e "source sql/student_score.sql"
```
