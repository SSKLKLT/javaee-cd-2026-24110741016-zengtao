# AI 使用日志（AI_LOG）

| 项 | 内容 |
| --- | --- |
| 项目 | 3A 小游戏社区（`_3A`） |
| 仓库 | `github.com/SSKLKLT/javaee-cd-2026-24110741016-zengtao` |
| 记录人 | 曾涛，学号 24110741016 |
| 文档版本 | v1.2（2026-12-25） |
| 使用的工具 | DeepSeek 编程助手（DeepSeek Harness，模型 deepseek-v4.1-flash）；IDE 为 IntelliJ IDEA 2025.1 |
| 配套文档 | [需求规格说明书](./docs/需求规格说明书.md)、[架构与数据库设计](./docs/架构与数据库设计.md)、[仓库目录规范](./docs/仓库目录规范.md)、[评审反馈处理记录](./docs/评审反馈处理记录.md)、[实验报告](./docs/实验报告/) |

---

## 1. 说明

- 按课程纪律，**实验一至三未使用 AI 编程助手**；从实验四起在允许范围内使用，按「prompt 摘要 — AI 输出要点 — 人工修改与理由 — 运行验证」四段留痕。
- 本日志由两部分组成：一是各项实验报告（`docs/实验报告/*.docx`，含「AI 辅助编程记录」「三层审查表」「AI 辅助加固」「AI 使用总结」）中已经记录的关键轮次，这里按月日汇总成一张总表，方便查阅；二是补记 2026-12-21 至 12-25 用 AI 整理仓库文档与第 2 次评审修订的过程。
- 写进本文的每条建议都对照过技术基线：**JavaEE 8 / `javax.*` / Tomcat 9 / JDK 8 或 11 / Maven 3.8+ / MySQL 8**。与基线冲突的 AI 建议一律拒绝并在下表说明依据。
- AI 给出的代码没有经过审查和实际运行验证的，不写入任何报告结论。

## 2. 总览

| 实验/时间 | 日期 | 主题 | AI 参与的内容 | 处置结果 |
| --- | --- | --- | --- | --- |
| 实验四 | 2026.10.20 | AI 辅助编程入门 | 4 轮：帖子列表 Servlet 骨架、发帖校验、正文输出转义、数据层选型 | 2 轮采纳并修改，1 轮整合，1 轮整体拒绝；另记录 4 条与基线冲突的 AI 建议 |
| 实验五 | 2026.10.27 | 积分与签到闭环 + 三层审查 | 4 条审查建议：参数长度校验、关键词 SQL、后台删除越权、容器并发 | 1 条拒绝（SQL 拼接），3 条修改后采纳 |
| 实验六 | 2026.11.03 | 配对部署与互评 | 对搭档项目（无 Maven 的 `jar` 打包项目）的部署排查建议 | 采纳 1 条、拒绝 2 条（无 `pom.xml` 叫 `mvn clean package`；用 Tomcat 10/11） |
| 实验七 | 2026.11.10 | 加固 | 4 条：健康检查用 curl、Tomcat 镜像版本、`/health` 是否需要在 Filter 放行、PowerShell 验证脚本写法 | 采纳 1 条，拒绝 1 条，无需改 Filter 1 条，改造后采纳 1 条 |
| 实验八 | 2026.11.19 | AI 使用总结报告 | 无新增代码 | — |
| 文档整理 | 2026.12.21—12.24 | 需求、目录规范、架构与数据库设计、AI_LOG | AI 起草与逐条核对；按源码修正需求书 v1.1→v1.2；新增架构文档与本日志；`sql/schema.sql` 补两列 | 人工确认后提交（见第 5 节） |
| 评审反馈修订 | 2026.12.24 | 第 1 次评审反馈处理 | 按反馈核对文档与代码的出入，补依据、改 `web.xml`、开分支走 PR | 逐条记在 [docs/评审反馈处理记录.md](./docs/评审反馈处理记录.md)；本文件同步补「Tomcat 9 依据」「健康检查对应代码」两处 |
| 评审反馈修订（第 2 次） | 2026.12.25 | 第 2 次评审反馈处理：线程安全、迁移测试设计、文档与实验报告补强 | 核对代码：`DataStore` 多个读方法补 `synchronized`、`PointService`/`PostService` 改为 `synchronized (store)`、新增 `ServiceConcurrencyTest`；补需求书 v1.4、架构 v1.2（§3.1、§3.2 PlantUML、§4.8 测试设计）、目录规范 v1.4、实验报告说明 v1.2、MVP 说明 §6、`sql/change_log.md`、9 张演示截图；修改实验五、实验七 docx | 逐条记在本文件配套的处理记录 §6；`mvnw.cmd -B test` 31 个测试全过 |

## 3. 实验四（2026-10-20）：AI 辅助编程入门

使用了 4 轮对话，模式是「给上下文 → 让 AI 生成 → 粘回工程 → 自己审查 → 编译运行验证」，工具为 IDE 内对话窗口。

| 轮次 | prompt 摘要 | AI 输出要点 | 人工修改与理由 | 运行验证 |
| --- | --- | --- | --- | --- |
| 1 | 用 JavaEE 8（`javax.servlet`）写一个帖子列表 Servlet：支持关键词、板块筛选、最新/最热排序，每页 8 条 | `@WebServlet("/posts")` 的 `PostListServlet` 骨架，含 `page` 加减与 `request` 属性回填 | 补分页越界保护：总数为 0 时返回空列表而不是 `subList`，`page` 超过总页数时回退到末页。理由：空列表 `subList` 会抛 `IndexOutOfBoundsException` | 纳入工程后编译通过，Tomcat 9 部署后 `/posts` 可访问，翻页正常 |
| 2 | 给发帖接口加服务端校验 | 只判断了标题与正文是否为空串 | 按页面提示补长度校验（标题 4—60、正文 5—5000）和板块白名单 `normalizeCategory`（非法值回落到「讨论」）。理由：页面上的长度提示必须在服务端二次校验 | 空值、超长标题均被拦下并显示提示；合法帖子可发出 |
| 3 | 帖子正文里有用户输入的 HTML，JSP 上怎么显示 | 直接建议 `${post.content}` 输出 | 改为先经 `SecurityUtil.escapeHtml(...)` 转义再渲染。理由：不转义会形成存储型 XSS | 含标签的帖子以文本形式显示 |
| 4 | 数据层先不接数据库，怎么快速跑通 | 建议接 H2/SQLite + JPA（Hibernate 6） | **整体拒绝**，改为进程内 `DataStore`（后续换 MySQL + JDBC）。理由：Hibernate 6 依赖 `jakarta.persistence`，与基线冲突；MVP 阶段也不需要持久化 | `mvnw test` 全部通过 |

**与基线冲突的 AI 建议（4 条）**

| AI 建议 | 冲突点 | 处置 | 验证/依据 |
| --- | --- | --- | --- |
| 用 Spring Boot 3 + `spring-boot-starter-web` | Spring Boot 3 是 `jakarta.*` | 拒绝，保留 Servlet + JSP / Tomcat 9 | 现有工程编译打包正常，Tomcat 9 页面可访问 |
| 换 `jakarta.servlet-api 6.0` + Tomcat 10+ | 包名迁移，`javax` 全部失效 | 拒绝，继续用 `javax.servlet-api 4.0.1`（provided） | 同目录 `javac` 对比：`DemoJakarta.java` 报「程序包 jakarta.servlet.http 不存在」3 个错误，`DemoJavax.java` 通过并生成 `DemoJavax.class` |
| 持久层用 JPA（`jakarta.persistence`）+ Hibernate 6 | 同为 `jakarta.*` | 拒绝，先用内存 `DataStore`，后续 MySQL 8 + JDBC | 工程 `mvnw test` 通过 |
| `pom.xml` 的 `maven.compiler.target` 设为 17 | 与「JDK 8/11」基线不完全一致 | 记录差异：本阶段按 17 编译、JDK 17+ 运行；后续如果回退到 11 只改 target 并回归 | 当前部署正常，已列为待办 |

实验四报告记录本阶段有 3 次有意义的提交：初始工程、配置模板、MVP 说明。

## 4. 实验五（2026-10-27）：三层审查表

核心闭环：登录 → 个人中心 → 签到 +20 并写流水 → 排行榜与个人中心刷新；同一自然日只能签一次；任何积分变动都有一条流水；发帖 +10、评论 +5、注册 +100 共用同一个积分服务。签到前截图积分 3210，签到后 3230。

| 位置 | AI 原始输出 | 审查发现 | 处置 | 依据 |
| --- | --- | --- | --- | --- |
| `PostService.create` 参数校验 | 只判断 title/content 是否为 null 或空串 | 页面已标注标题 4—60、正文 5—5000，AI 未做长度校验，可被绕过 | 修改：补长度校验与板块白名单 `normalizeCategory`，非法值回落「讨论」 | 正确性：服务端必须二次校验 |
| 帖子关键词检索 | `String sql = "SELECT * FROM post WHERE title LIKE '%" + keyword + "%'"` | 字符串拼接，SQL 注入风险 | 拒绝：改为参数化查询 / 内存检索，keyword 只当数据 | 安全性 |
| 后台删除帖子/评论 | 按 id 直接删除，未判断操作者角色 | 任意登录用户可删他人内容（越权） | 修改：`AdminServlet` 先校验 `isAdmin()`，Service 层 `delete(postId, operator)` 再校验一次 | 安全性：双重校验防绕过 |
| `DataStore` 容器 | 用 `HashMap` / `ArrayList` 保存用户、帖子 | Servlet 多线程并发读写会抛 `ConcurrentModificationException` | 修改：改用 `synchronizedMap` / `synchronizedList` + `AtomicLong` 自增 | 可维护性 / 正确性 |

4 条中 1 条拒绝（SQL 拼接），3 条修改后采纳。

**运行验证**：修改后 `mvnw test` 通过；独立 Tomcat 9 部署 WAR，局域网 `http://10.190.218.37:8080/_3A-1.0-SNAPSHOT/posts` 返回 200。排查中一次 `/_3A` 404 的根因是 IDEA 自带的 Tomcat 占着 8080 且上下文为 `/_3A_war_exploded`，停掉后按 WAR 名作上下文访问恢复正常。部署文档 `DEPLOY.md` 的提交为 `f42871e`。

## 5. 实验六（2026-11-03）：配对部署的 AI 排查建议

这次部署的是搭档的项目（纯 `javac` 编译、无 `pom.xml` 的 `jar` 打包 Web 工程），AI 给了 3 条建议，是否适用于 JavaEE 8 / Tomcat 9 的判断如下：

| AI 建议 | 是否适用 | 我的处置与依据 |
| --- | --- | --- |
| 用 `jar --create --file dist/classscore.war -C out .` 打包 | 适用 | 采纳：裸项目没有 Maven，`jar` 是最直接的打包方式；生成 WAR 后 Tomcat 正常解压部署 |
| 「项目是标准 Web 工程，直接 `mvn clean package` 就行」 | 不适用 | 拒绝：仓库里没有 `pom.xml`，`mvn` 报「no POM in this directory」；实际走 `javac` + `jar` |
| 「用 tomcat:10 或 Tomcat 11 跑，版本更新」 | 不适用 | 拒绝：项目是 `javax.servlet`（Servlet 4.0），Tomcat 10 起改为 `jakarta.servlet`，会直接 `ClassNotFoundException`；必须 Tomcat 9。依据见本节末的「依据补充」 |

这次最大的收获写在实验六小结里：README 里的每一条「本机路径」都是一次潜在卡点，所以后来给自己的项目补了 `DEPLOY.md` 和 `.ps1`/`.sh` 两份脚本。

**依据补充（2026-12-24 第 1 次评审反馈后补）**：拒绝 Tomcat 10/11 不是凭印象。本仓库的 Web API 全部来自 `javax.servlet`：`pom.xml` 里 `javax.servlet-api` 的版本是 **4.0.1**，作用域 `provided`，源码里是 `import javax.servlet.http.*`、`@WebServlet`、`@WebFilter`。Tomcat 9 是 Servlet 4.0 容器，包名 `javax.servlet`；Tomcat 10 起（Jakarta EE 9）把包名整体改成 `jakarta.servlet`，同一个 WAR 丢进去，加载 `HttpServlet` 时就是 `ClassNotFoundException: javax.servlet.http.HttpServlet`。同理 Hibernate 5→6 是 `javax.persistence`→`jakarta.persistence`。实验四里已经用 `javac` 对比验证过：示例代码换成 `jakarta.servlet-api 6.0` 后在本机编译不过。也就是说，升级容器不是「换个镜像标签」的事，得把全仓库的 import 和依赖一起改到 Jakarta EE，超出本课程 JavaEE 8 的基线，所以拒绝。

## 6. 实验七（2026-11-10）：加固的 AI 建议

| AI 建议 | 兼容性判断 | 验证结果 |
| --- | --- | --- |
| 健康检查用 `curl -f http://localhost:8080/_3A/health`，失败返回非 0 | 兼容 Linux 与容器，但 Windows 不一定有 `curl` | 采纳并补 PowerShell 实现 `scripts/healthcheck.ps1`（`HttpWebRequest` 判断 302 与 JSON）；两套脚本在同一实例上都通过 |
| Dockerfile 用 `tomcat:10-jdk17` 或 `tomcat:11` 更新更安全 | 不兼容：Tomcat 10+ 是 `jakarta.servlet`，`javax.servlet` 4.0 会 `ClassNotFoundException` | 拒绝，改用 `tomcat:9.0-jdk17-temurin`，依据实验四的 `javac` 对比 |
| 把健康检查做成 `/health` 并在 `AuthFilter` 里放行 | 兼容：`AuthFilter` 只拦 `/posts/new`、`/comment`、`/me`、`/sign-in`、`/admin`，`/health` 本就不在范围内 | 无需改 Filter；实测未登录访问 `/health` 返回 200 |
| 验证脚本直接 `Invoke-WebRequest` 判断状态码 | 不完全适用：PowerShell 5.1 下 `-MaximumRedirection 0` 遇到 302 会抛异常，脚本含中文需要 UTF-8 BOM | 改为 `HttpWebRequest` + `AllowAutoRedirect=false` + 带 BOM 的 UTF-8，修复后四项检查全过（提交 `93bedd7`） |

三项加固是：`HealthServlet` + 两份 healthcheck 脚本；`DEPLOY.md` 的故障分支；`Dockerfile` + `docker-compose.yml`（草稿，本机没有跑过 `docker build`）。

**健康检查建议对应的实际代码（2026-12-24 逐项核对）**：

- `src/main/java/com/shop/_3a/web/HealthServlet.java`：`@WebServlet("/health")`，`doGet` 返回 HTTP 200 的 JSON，字段有 `status`（正常为 `UP`）、`app`、`contextPath`、`tomcat`、`javaVersion`、`servletApi`、`users`、`posts`、`uptimeSeconds`、`checkedAt`。仓库里没有叫 `HealthCheckServlet` 的类。
- `src/main/java/com/shop/_3a/web/AuthFilter.java`：`@WebFilter(urlPatterns = {"/posts/new", "/comment", "/me", "/sign-in", "/admin"})`，`/health` 不在拦截清单里，所以未登录也返回 200（实验七实测）。
- `scripts/healthcheck.sh`（入口参数 `BASE_URL` 缺省 `http://localhost:8080/_3A-1.0-SNAPSHOT`，`curl --max-time 8` 依次检查 `/health`、`/posts`、`/admin` 302、`/assets/style.css`）与 `scripts/healthcheck.ps1`（`HttpWebRequest`，`AllowAutoRedirect = $false`，UTF-8 BOM）。
- `Dockerfile` 的 `HEALTHCHECK` 与 `docker-compose.yml` 的 `healthcheck` 都是 `curl -fsS http://localhost:8080/_3A/health`：容器里 WAR 被 `COPY` 成 `webapps/_3A.war`，上下文是 `/_3A`；独立 Tomcat 9 部署时上下文是 `/_3A-1.0-SNAPSHOT`，两套地址别混。

## 7. 实验八（2026-11-19）：AI 使用总结（要点）

- 最信任 AI 的地方：CRUD 样板、解释报错堆栈、把需求翻译成 SQL / 正则。
- 最不信任的地方：技术选型与版本边界——不约束的话，它会给出 Spring Boot 3、`jakarta.servlet`、JPA。
- 自己的流程四步：写清约束再问 → 先看 `import` 和依赖 → `javac` / Maven / Tomcat 实跑 → 记录改了什么、为什么。
- 两次典型的版本错误（`jakarta.servlet-api 6.0`、Hibernate 6）都是用编译器裁决的，没有靠「看起来更新」拍板。
- 对后续同学的建议：不要把 AI 的默认选型当成课程要求。

实验八报告记录的仓库提交停在 `319c9f1`（当时 9 次提交、本地领先远端 7 个提交）。

## 8. 文档整理与修订（2026-12-21 至 2026-12-25）

这一段没有新增或修改 Java 业务代码，AI 的参与是文档起草与源码核对。工作方式是：先让 AI 通读仓库源码和实验报告 → 起草文档 → 由人给出章节结构与口径 → 对每一条字段、提示文案、路由回源码核对后再写入。

| 任务 | 输入与约束 | AI 产出 | 人工修改与核对 | 验证方式 |
| --- | --- | --- | --- | --- |
| 需求规格说明书 v1.0 | 源码、README、实验四 MVP 说明 | 按功能模块整理的初稿（账号、帖子、评论、积分、排行、AI 攻略、桌宠、后台、健康检查、验收清单） | 人工确定章节结构与需求编号；删掉「待定」等含糊表述 | 与源码逐条核对 |
| 需求规格说明书 v1.2 | 初稿 + 逐文件读码结果 | 修正 20 余处与实际代码不符的说法 | 例如：帖子搜索范围含昵称；排序只在列表页；注册无确认密码框、成功后自动登录；签到的实际跳转参数；AI 占位攻略的固定五节标题；后台四个 action；`/health` 实际字段 | 逐条对照 Servlet / Service / JSP；`git diff` 人工过一遍 |
| 仓库目录规范 v1.2 | 实际目录树、`pom.xml`、`docs/` | 目录职责表与命名规则初稿 | 把不存在的 `docs/images` 删掉，按真实资源文件重写 webapp 树；WAR 名改为「Maven 默认名 `_3A-1.0-SNAPSHOT`」（`pom.xml` 没有自定义 `finalName`）；补 `AI_LOG.md`、架构文档条目 | 与 `git ls-files` 输出比对 |
| 架构与数据库设计 v1.0（新增） | 各层类清单、`DataStore` 字段、`sql/schema.sql` | 分层图、请求链路、内存并发模型、四张表结构、迁移步骤 | 补「同步只覆盖单个方法、多步操作不是事务」的并发边界与迁移后的条件更新签到写法 | 表结构对照 `sql/schema.sql`；索引名、外键名逐一抄自脚本 |
| `sql/schema.sql` 补列 | `User` 模型的 `avatar`、`lastSignInDate` 两个字段在 DDL 中缺失 | 建议补 `avatar VARCHAR(32) NOT NULL DEFAULT '🎮'` 与 `last_sign_in_date DATE NULL` | 人工确认列类型与注释后写入 | `git diff sql/schema.sql` 只有这两列新增 |
| 本文件 AI_LOG.md（新增） | 八份实验报告中的 AI 相关表格、本轮文档记录 | 汇总总表与四段式记录 | 只保留报告里已有的轮次与结论；未验证的内容（如 Docker 未实跑）明确标注 | 与 `ai-log-src` 下从 docx 导出的原文逐条比对 |
| README 项目文档入口 | 新增的文档文件 | 在 README 中加目录与「项目文档」表格 | 人工确认链接可达 | `git ls-files` 与链接文件名比对 |
| 第 1 次评审反馈修订（v1.1） | 评审反馈 24 条 + 仓库源码/文档 | 核实每条意见、改文档、`web.xml` 会话超时改 10080 | 反馈里若干类名/路径（`com.a3…`、`AiHelpServlet`、`HealthCheckServlet`、`PostServlet`）与仓库实际不符，按实际写；会话超时确实不一致，改代码对齐「7 天」 | 见 [docs/评审反馈处理记录.md](./docs/评审反馈处理记录.md)；逐条对照 `.java`、`.xml` 与 `git diff` |
| 第 2 次评审反馈修订（2026-12-25） | 第 2 次评审反馈 11 条 + 源码 / 真实运行结果 | 需求书 v1.4、架构 v1.2、目录规范 v1.4、实验报告说明 v1.2、MVP 说明 §6、评审反馈处理记录 v1.1、`sql/change_log.md`、9 张演示截图；实验五附录、实验七图 7-3 | 反馈里的类名仍是 `com.a3`、`HealthCheckServlet`，按实际的 `com.shop._3a`、`HealthServlet` 写；`AuthFilter` 本就只映射五个受限路径，核实后只补注释、不改逻辑；实验五用附录而不是中间插段，避免整份报告分页错位；实验七截图取自真实无 Cookie 的 `curl -i` 输出 | `mvnw.cmd -B test`：Tests run: 31, Failures: 0, Errors: 0；两处 docx 用 LibreOffice 转 PDF 逐页看过；全部 Markdown 用严格 UTF-8 解码通过；`/health` 与 `/api/pet-chat` 用 curl 实测 |

**验证方式**：这一段只改文档、`README.md` 与 `sql/schema.sql`，没有改动 Java 代码，因此没有重跑 `mvnw test`；文档里引用的字段、常量、文案、路由均逐条回源码核对过，表结构、索引、外键名直接抄自 `sql/schema.sql`。第 1 次评审修订动了 `src/main/webapp/WEB-INF/web.xml`（`session-timeout` 60 → 10080），改动后重跑了 `mvnw test`，结果记在评审反馈处理记录里。

**第 2 次评审补充验证（2026-12-25）**：本轮做了代码改动——`store/DataStore.java`（类注释 + 多个读方法补 `synchronized`）、`service/PointService.java`（改用 `synchronized (store)`）、`service/PostService.java`（`view` 用 `synchronized (store)`），`web/AuthFilter.java` 只加注释未改逻辑；新增 `src/test/java/com/shop/_3a/service/ServiceConcurrencyTest.java`（3 个并发用例）。`mvnw.cmd -B test` 结果：**Tests run: 31, Failures: 0, Errors: 0, Skipped: 0，BUILD SUCCESS**。本机 Tomcat 9 无 Cookie 实测：`/health` → HTTP 200 + `application/json;charset=UTF-8` 的 UP JSON；`/api/pet-chat?q=` → HTTP 200 + `text/plain;charset=UTF-8`、`Cache-Control: no-store`，正文为一条内置台词。实验五 / 七 docx 用 LibreOffice 转 PDF 并逐页检查分页；架构文档、`.puml` 与源码字段核对。

## 9. 从这些记录里留下的规则

1. 先给约束（版本、包名、数据库、不允许的依赖），再让 AI 写；不给约束它就会默认选最新。
2. AI 的输出先看 `import` 和依赖，再看逻辑；与基线冲突的直接拒绝并记下依据。
3. 任何建议都要有实际运行结果（编译、测试、页面或命令输出）才算数；没验证的宁可不写。
4. 记录「拒绝」和记录「采纳」同样重要——上面几次版本冲突都是拒绝了才没把工程带偏。
5. 本文档由 AI 协助整理，内容以仓库源码与实验报告原文为准；如有偏差以源码为准并回改本文。
