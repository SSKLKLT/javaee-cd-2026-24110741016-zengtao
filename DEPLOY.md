# 部署说明 DEPLOY.md

> 目标读者：**没有参与开发的人**，按本文从一台干净机器开始，能把 3A 小游戏社区跑起来并验证核心功能。
> 适用版本：`_3A` 仓库 `main` 分支（Servlet 4.0 / `javax.servlet` / Tomcat 9）。

---

## 0. 一句话流程

装 JDK 17 → 下载 Tomcat 9 → `mvnw clean package` 出 WAR → 把 WAR 丢进 `webapps/` → 启动 Tomcat →
浏览器访问 `http://<主机IP>:8080/_3A-1.0-SNAPSHOT/posts` → 用 `admin/admin123` 登录验证。

---

## 1. 环境前提

| 组件 | 版本要求 | 说明 |
| --- | --- | --- |
| JDK | **17 及以上** | `pom.xml` 中 `maven.compiler.source/target=17`；低于 17 会报 `invalid target release: 17` |
| Tomcat | **9.0.x（不能用 10/11）** | 本项目是 `javax.servlet.*`；Tomcat 10 起迁到 `jakarta.*`，会 `ClassNotFoundException` |
| Maven | 3.6+（项目自带 wrapper，可不装） | 直接用 `mvnw.cmd` / `./mvnw` |
| 网络 | 首次构建需联网 | 下载依赖；国内慢见第 7 节 |
| 数据库 | **无**（当前版本） | 数据在内存 `DataStore`，重启即清空；无需初始化脚本 |

检查命令：

```powershell
java -version                 # 期望 17.x 或更高
.\mvnw.cmd -v                 # 期望 Apache Maven 3.9.x
```

---

## 2. 获取代码

```powershell
git clone https://github.com/SSKLKLT/_3A.git
cd _3A
```

> 没有 Git 时，直接在 GitHub 页面 *Code → Download ZIP* 解压，目录名 `_3A-main`，后续命令里的 `_3A` 换成它。

---

## 3. 构建（命令级）

```powershell
.\mvnw.cmd clean package
```

成功标志（最后几行）：

```
[INFO] Building war: ...\_3A\target\_3A-1.0-SNAPSHOT.war
[INFO] BUILD SUCCESS
```

产物路径：`target\_3A-1.0-SNAPSHOT.war`。

> 想跑单元测试：`.\mvnw.cmd test`（JUnit 5，覆盖 service 与 util）。

---

## 4. 启动（独立 Tomcat，不经过 IDE）

```powershell
# 假设 Tomcat 解压在 D:\apache-tomcat-9.0.x
copy target\_3A-1.0-SNAPSHOT.war "D:\apache-tomcat-9.0.x\webapps\"

# 确认 8080 没有被占用（很关键，见第 6 节问题 1）
netstat -ano | findstr :8080

# 启动
D:\apache-tomcat-9.0.x\bin\startup.bat
```

停止：

```powershell
D:\apache-tomcat-9.0.x\bin\shutdown.bat
```

**上下文路径由 WAR 文件名决定**：`_3A-1.0-SNAPSHOT.war` → `/_3A-1.0-SNAPSHOT`。
想用短路径 `/_3A`，把 WAR 改名为 `_3A.war` 再放进去。

---

## 5. 验证访问

本机：

```
http://localhost:8080/_3A-1.0-SNAPSHOT/posts
```

同一局域网内的其它电脑/手机：

```
http://<运行 Tomcat 的机器IP>:8080/_3A-1.0-SNAPSHOT/posts
```

查 IP：`ipconfig`（Windows）/ `ip addr`（Linux）。

放行防火墙（Windows，管理员 PowerShell）：

```powershell
New-NetFirewallRule -DisplayName "Tomcat 8080" -Direction Inbound -LocalPort 8080 -Protocol TCP -Action Allow
```

云服务器还要在**安全组**里放行 8080。

功能验收清单（逐项点一遍）：

| 步骤 | 预期结果 |
| --- | --- |
| 打开 `/posts` | 看到帖子列表与 4 个演示账号的统计数据 |
| 右上角「登录」→ `admin / admin123` | 顶部出现「社区管理员 3230 积分」，出现「后台」入口 |
| 点「发帖」，填标题（4—60 字）与正文（5—5000 字） | 提示「发帖成功，已获得 10 积分」，跳转详情页 |
| 「个人中心」→「签到 +20」 | 积分 +20，积分流水多一条「每日签到」；按钮消失、状态变「已签到」 |
| 再刷新回个人中心 | 仍显示「已签到」，**不会重复加分**（业务规则） |
| 未登录访问 `/admin` | 被 `AuthFilter` 重定向到登录页 |

---

## 6. 常见问题（按踩坑顺序）

**问题 1：启动后访问 404 / 打开的是别的项目**
- 原因 A：WAR 还没解压完，Tomcat 启动需几秒到几十秒；看 `logs\catalina.*.log` 出现
  `Deployment of web application archive ... has finished`。
- 原因 B：**8080 被别的 Tomcat（比如 IDEA 里跑的那个）占用**，你访问的是旧实例。
  `netstat -ano | findstr :8080` 查 PID，`taskkill /PID <pid> /F` 或改端口。
- 原因 C：上下文路径写错。以 `webapps` 下解压出的目录名为准。

**问题 2：`java.lang.NoClassDefFoundError: javax/servlet/...` 或 `jakarta.servlet`**
用成了 Tomcat 10/11。本项目只能跑在 Tomcat 9.0.x。

**问题 3：`UnsupportedClassVersionError`**
JDK 版本低于 17。换 JDK 17+ 并确认 `JAVA_HOME` 指向它，再重启 Tomcat。

**问题 4：中文乱码**
页面已由 `EncodingFilter` 统一 UTF-8；若控制台乱码，给 Tomcat 的 `bin\setenv.bat` 加
`set "CATALINA_OPTS=-Dfile.encoding=UTF-8"`。

**问题 5：重启后数据全没了**
设计如此（内存存储）。需要持久化就替换 `DataStore`。

**问题 6：`mvnw` 提示无执行权限（Linux/macOS）**
`chmod +x mvnw`。

---

## 7. 国内构建慢

`~/.m2/settings.xml` 加阿里云镜像：

```xml
<mirrors>
  <mirror>
    <id>aliyun</id>
    <mirrorOf>central</mirrorOf>
    <url>https://maven.aliyun.com/repository/public</url>
  </mirror>
</mirrors>
```

---

## 8. 可选：AI 攻略与桌宠

不配置也能用（AI 攻略返回占位内容，桌宠回落到内置台词）。要接真实模型：

```powershell
copy src\main\resources\ai-config.properties.example src\main\resources\ai-config.properties
# 填入 ai.api.key=sk-xxx，然后重新打包
```

或设置环境变量 `AI_API_KEY` 后重启 Tomcat。密钥**不要**提交到仓库（`.gitignore` 已排除）。

---

## 9. 可选：容器化（草稿，尚未在本机验证）

```dockerfile
# Dockerfile
FROM tomcat:9.0-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY target/_3A-1.0-SNAPSHOT.war /usr/local/tomcat/webapps/_3A.war
EXPOSE 8080
```

```bash
docker build -t _3a-web .
docker run -d --name _3a -p 8080:8080 _3a-web
# 访问 http://<主机IP>:8080/_3A/posts
```

> 注意必须用 `tomcat:9.0-jdk17-temurin`，用 `tomcat:10` 会因 `jakarta.*` 起不来。

---

## 10. 本次部署记录（供复核）

| 项 | 值 |
| --- | --- |
| 部署方式 | 独立 Tomcat 9（非 IDE），WAR 部署 |
| 主机 | Windows 11，JDK 17+（本机 Tomcat 以 JDK 24 运行） |
| Tomcat | apache-tomcat-9.0.124，端口 8080 |
| WAR | `_3A-1.0-SNAPSHOT.war`（约 700KB） |
| 访问 URL | `http://10.190.218.37:8080/_3A-1.0-SNAPSHOT/posts` |
| 数据库 | 无（内存 DataStore，启动时 `AppListener` 灌演示数据） |
| 验证账号 | `admin / admin123` |