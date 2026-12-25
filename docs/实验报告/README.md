# 实验报告

《Java Web 应用开发》课程实验一至实验八的原始报告（.docx），与本仓库的 **3A 小游戏社区** 项目配套。除文件清单外，本页还说明每份报告对应的代码 / 工件路径（第 2 节），以及 AI 记录写在报告的哪一节（第 3 节）。

| 项 | 内容 |
| --- | --- |
| 版本 | v1.2 |
| 日期 | 2026-12-25 |
| 对应提交 | `feat/review-2-improvements` 分支 → PR → `main`（2026-12-25 第 2 次评审反馈：补实验五附录、实验七 curl 截图；第 1 次的实验—代码对照见 v1.1） |

## 1. 报告文件

| 实验 | 报告文件 | 大小 |
| --- | --- | --- |
| 实验一 | [曾涛24110741016实验一.docx](曾涛24110741016实验一.docx) | 3.7 MB |
| 实验二 | [曾涛24110741016实验二.docx](曾涛24110741016实验二.docx) | 235 KB |
| 实验三 | [曾涛24110741016实验三.docx](曾涛24110741016实验三.docx) | 141 KB |
| 实验四 | [曾涛24110741016实验四.docx](曾涛24110741016实验四.docx) | 5.0 MB |
| 实验五 | [曾涛24110741016实验五.docx](曾涛24110741016实验五.docx) | 4.3 MB（4,507,196 字节；2026-12-25 追加附录后略增） |
| 实验六 | [曾涛24110741016实验六.docx](曾涛24110741016实验六.docx) | 2.3 MB |
| 实验七 | [曾涛24110741016实验七.docx](曾涛24110741016实验七.docx) | 216 KB（221,515 字节；2026-12-25 加图 7-3 后增加） |
| 实验八 | [曾涛24110741016实验八.docx](曾涛24110741016实验八.docx) | 3.6 MB |

> 学号 24110741016 · 曾涛。报告内含截图，单文件较大，克隆仓库时请耐心等待。`.docx` 是课程提交时的原始文件；2026-12-25 按第 2 次评审意见只补了实验五（文末附录）与实验七（图 7-3 与正文），其余 6 份未改，改动明细见第 4 节。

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


## 4. 2026-12-25 第 2 次评审后的报告补充

第 2 次反馈「优先处理健康检查接口放行和实验报告验证截图」。健康检查代码本来就放行（`AuthFilter` 的 `@WebFilter` 只映射五个受限路径，不含 `/health`，无 Cookie 实测 200）；缺的是**实验七报告里的 curl 验证截图**，以及**实验五报告里积分流水界面与 `DataStore.pointRecords` 的对照**。两份报告用 `python-docx` 补入后，用 LibreOffice 转 PDF 逐页检查过。

| 文件 | 改在哪 | 补了什么 | 验证 |
| --- | --- | --- | --- |
| `曾涛24110741016实验七.docx` | 「图 7-2」之后、「加固二」之前 | 1 段正文（PowerShell 里 `curl.exe -sS -i` 未登录、未带 Cookie 请求 `/_3A-1.0-SNAPSHOT/health` 得到 HTTP 200 与 `Content-Type: application/json;charset=UTF-8`，与 `AuthFilter` 只映射五个受限路径一致）+ 图 **7-3** 截图（真实 curl 输出渲染，标题注明「未携带 Cookie，未登录」）+ 图题「图 7-3…（HealthServlet）」 | LibreOffice 转 8 页 PDF；第 4 页是新正文与图 7-2，第 5 页顶部是图 7-3 与图题，后面接「加固二」；三张内嵌图片正常 |
| `曾涛24110741016实验五.docx` | 全文末尾（「九、小结」之后）新增附录 | 「附录：积分流水界面与 DataStore.pointRecords 对照（2026-12-25 第 2 轮评审补充）」共 4 段：`pointRecords` 是 `Collections.synchronizedList(new ArrayList<>())`、`PointRecord` 的 5 个字段；`PointService.change` 在 `store` 锁内改 `points` 后 `addPointRecord` 追加（`recordSeq` 自增、`createdAt`）；`me.jsp` 三列（时间 / 事由 / 变动）直接读 `PointService.recordsOf → DataStore.pointRecordsOf`（锁内复制、按时间倒序）；签到 +20「每日签到」、发帖 +10、评论 +5、注册 +100 的常量；`admin` 初始 3200 分没有历史流水所以签到前「暂无积分记录」，签到后出现第一条「每日签到 +20」；是否重复签到由 `PointService.signIn` 比较 `lastSignInDate` 决定 | 先试在「四、命令级部署步骤」前正文中间插段，会把原第 6 页之后的版式挤乱（出现标题成孤儿）；改为文末附录后 LibreOffice 转 **9 页** PDF：原第 1—7 页的版式与分页保持，附录从第 8 页开始到第 9 页上半页结束 |
| 其余 6 份实验一至四、六、八 | — | 未改动（实验五的三层审查表、实验七的加固表在 v1.1 已核实存在，本次保留） | 文件大小未变 |

改动依据与逐条反馈回应见 [`../评审反馈处理记录.md`](../评审反馈处理记录.md) §6；真实来源：`doc_build/health_curl_raw.txt` 是 2026-12-25 13:31 的无 Cookie curl 原始输出，图 7-3 由 `doc_build/make_curl_shot.py` 从该文件的真实文本渲染（不是画的假终端）。
