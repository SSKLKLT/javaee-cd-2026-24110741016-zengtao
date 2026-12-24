# 实验报告

《Java Web 应用开发》课程实验一至实验八的原始报告（.docx），与本仓库的 **3A 小游戏社区** 项目配套。除文件清单外，本页还说明每份报告对应的代码 / 工件路径（第 2 节），以及 AI 记录写在报告的哪一节（第 3 节）。

| 项 | 内容 |
| --- | --- |
| 版本 | v1.1 |
| 日期 | 2026-12-24 |
| 对应提交 | `main` 分支 2026-12-24 评审修订提交（第 1 次评审反馈：补「实验 → 代码模块」对照与 AI 记录核实） |

## 1. 报告文件

| 实验 | 报告文件 | 大小 |
| --- | --- | --- |
| 实验一 | [曾涛24110741016实验一.docx](曾涛24110741016实验一.docx) | 3.7 MB |
| 实验二 | [曾涛24110741016实验二.docx](曾涛24110741016实验二.docx) | 235 KB |
| 实验三 | [曾涛24110741016实验三.docx](曾涛24110741016实验三.docx) | 141 KB |
| 实验四 | [曾涛24110741016实验四.docx](曾涛24110741016实验四.docx) | 5.0 MB |
| 实验五 | [曾涛24110741016实验五.docx](曾涛24110741016实验五.docx) | 4.3 MB |
| 实验六 | [曾涛24110741016实验六.docx](曾涛24110741016实验六.docx) | 2.3 MB |
| 实验七 | [曾涛24110741016实验七.docx](曾涛24110741016实验七.docx) | 152 KB |
| 实验八 | [曾涛24110741016实验八.docx](曾涛24110741016实验八.docx) | 3.6 MB |

> 学号 24110741016 · 曾涛。报告内含截图，单文件较大，克隆仓库时请耐心等待。`.docx` 是课程提交时的原始文件，本次没有改动。

## 2. 实验与代码 / 工件的对应

路径相对仓库根，`web/…`、`service/…` 等简写都指 `src/main/java/com/shop/_3a/` 下的包；视图指 `src/main/webapp/WEB-INF/views/`。实验一至三是选题前的基础练习（实验二、三的选题不是 3A 小游戏社区），所以它们不对应当前仓库的业务代码，只留下通用的分层、会话、过滤器经验。

| 实验 | 主题（报告里的「题目或任务」） | 对应本仓库的代码 / 工件 | 说明 |
| --- | --- | --- | --- |
| 实验一 | JavaEE8 开发环境搭建与 Servlet 基础 | `pom.xml`、`src/main/java/com/shop/_3a/HelloServlet.java`（`/hello-servlet`）、`src/main/webapp/WEB-INF/web.xml`、`src/main/webapp/index.jsp` | WAR 打包、`javax.servlet-api 4.0.1`（`provided`）的起点；`HelloServlet` 是初始工程的演示入口 |
| 实验二 | JSP/Servlet MVC 与 JDBC CRUD（选题：实验室设备台账 `equipment`） | 无本仓库对应类（另一选题） | 留下的是 Controller—Service—DAO—JSP 的分层做法；本仓库的 `web → service → store` 见架构文档 §2.1。本仓库的运行期数据**没有**接 JDBC |
| 实验三 | JavaEE8 会话、过滤器、JSTL 与分层重构 | `web/LoginServlet.java`、`web/LogoutServlet.java`、`web/EncodingFilter.java`、`web/AuthFilter.java`、`web/MeServlet.java`、`web/SignInServlet.java`、`util/SecurityUtil.java`、`store/DataStore.java` | 会话与过滤器链在本仓库继续沿用（`EncodingFilter` 在 `AuthFilter` 之前）。注意：本仓库 JSP 是 scriptlet + EL + `SecurityUtil.escapeHtml`，**没有引入 JSTL**（`pom.xml` 无 jstl 依赖，JSP 无 taglib 指令），实验三练的 JSTL 改造没有带过来 |
| 实验四 | AI 辅助编程入门与个人项目正式选题（3A 小游戏社区） | `web/PostListServlet.java`、`web/PostCreateServlet.java`、`web/PostDetailServlet.java`、`service/PostService.java`、`model/Post.java`、`model/PostCard.java`、`store/DataStore.java`、`views/posts.jsp`、`views/post_new.jsp`、`views/post_detail.jsp`、`assets/style.css`；`docs/实验四-MVP说明.md` | 第一版 MVP：帖子列表、关键词 / 板块 / 排序 / 分页、发帖与长度校验 |
| 实验五 | 个人项目核心业务闭环与首次外部部署（登录 → 签到 → 积分流水 → 排行）+ 三层审查 | `web/LoginServlet.java`、`web/MeServlet.java`、`web/SignInServlet.java`、`web/RankServlet.java`、`web/CommentServlet.java`、`service/PointService.java`、`service/RankService.java`、`service/UserService.java`、`service/CommentService.java`、`views/me.jsp`、`views/rank.jsp`、`views/post_detail.jsp`；`DEPLOY.md`；`AI_LOG.md` §4 | 注册 +100、发帖 +10、评论 +5、签到 +20；同一自然日只能签一次；积分榜 / 活跃榜 |
| 实验六 | 配对编程与搭档项目的首次部署（搭档项目 `classscore`，纯 `javac` + `jar`，无 pom） | 本仓库不改业务代码；`DEPLOY.md`（构建、独立 Tomcat 启动、常见问题）是之后按这次踩坑补的，`scripts/healthcheck.*` 出自实验七 | 部署对象是搭档的工程；AI 排查记录见 `AI_LOG.md` §5 |
| 实验七 | 双向部署确认与个人项目部署加固 | `web/HealthServlet.java`（`/health`）、`web/AuthFilter.java`（`/health` 不在拦截清单）、`scripts/healthcheck.ps1`、`scripts/healthcheck.sh`、`Dockerfile`、`docker-compose.yml`、`DEPLOY.md`（故障分支速查、部署工件清单） | 健康检查端点 + 两份验证脚本 + `DEPLOY.md` 故障分支 + 容器工件（Docker 是草稿，未在本机跑过）；`AI_LOG.md` §6 |
| 实验八 | GitHub 最终提交与课程总结 | 无新增 Java 代码；`README.md`、`AI_LOG.md`、`docs/` 全套文档、`sql/schema.sql` | AI 使用总结与配对部署反思；课后的第 1 次评审修订见 [docs/评审反馈处理记录.md](../评审反馈处理记录.md) |

## 3. 每份报告里的 AI 记录（2026-12-24 核实）

反馈问「实验四至八是否包含三层审查表和 AI 加固记录」。用 python-docx 把 8 份 `.docx` 的表格文字（含嵌套表格）导出来逐份核对，结果如下：

| 报告 | 报告里的小节标题 | 形式 | 与 `AI_LOG.md` 的对应 |
| --- | --- | --- | --- |
| 实验四 | 「AI 使用记录」 | 表 4 行（prompt 摘要 / AI 输出 / 人工修改 / 运行验证） | `AI_LOG.md` §3（4 轮），另记 4 条与基线冲突的建议 |
| 实验五 | 「二、AI 生成代码的三层审查记录」 | 表 4 行（正确性 / 安全性 / 可维护性；1 条拒绝 SQL 拼接，3 条修改后采纳） | `AI_LOG.md` §4 |
| 实验六 | 「八、AI 辅助排查记录」 | 表 3 行 | `AI_LOG.md` §5 |
| 实验七 | 「五、AI 辅助加固记录」 | 表 4 行 | `AI_LOG.md` §6 |
| 实验八 | 「三、AI 使用总结报告」 | 正文约 700 字，不是表格 | `AI_LOG.md` §7 是要点摘录 |

结论：「三层审查表」只在实验五（不是实验四至八每份都有）；「AI 辅助加固记录」在实验七；实验四叫「AI 使用记录」，实验六叫「AI 辅助排查记录」，实验八是总结报告正文。实验一至三按课程纪律没有使用 AI 编程助手，报告里也没有 AI 记录。
