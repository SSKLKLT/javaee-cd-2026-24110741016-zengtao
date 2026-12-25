# 实验四 MVP 说明（3A 游戏社区论坛后台）

> 本文件用于记录《JAVA EE 及高级开发》实验四「AI 辅助编程入门与个人项目正式选题」阶段的
> MVP 范围与 AI 协作过程，随代码一起提交，便于回顾。

## 1. 选题

- **题目**：3A 游戏社区论坛后台（仓库代号 `_3A`）
- **一句话描述**：面向 3A 单机游戏玩家的轻量社区，支持注册登录、发帖、评论、积分与排行榜，
  并内置「AI 攻略」与桌宠闲聊两个大模型能力。

## 2. 本阶段 MVP 范围（核心实体：帖子 Post）

| 功能 | 入口 | 说明 |
| --- | --- | --- |
| 帖子列表 | `GET /posts` | 关键词搜索、板块筛选、最新/最热排序、分页（每页 8 条） |
| 发帖 | `GET/POST /posts/new` | 标题 4—60 字、正文 5—5000 字、选择板块；发帖 +10 积分 |
| 帖子详情 | `GET /posts/detail?id=` | 正文、作者、浏览数、评论区 |
| 登录/注册 | `/login`、`/register` | `HttpSession` 保存 `currentUser`，`AuthFilter` 保护写操作 |

## 3. 技术栈（固定 JavaEE8 基线）

- `javax.servlet-api` **4.0.1**，`scope=provided`
- Tomcat **9.x**（Servlet 4.0），WAR 打包
- JSP + 手写 CSS/JS 视图，Maven 构建，JUnit 5 测试
- 持久层：当前为进程内 `DataStore`，后续替换为 MySQL 8 + JDBC（保持 service 层签名不变）

## 4. AI 协作过程（摘要）

1. **生成**：由 AI 编程助手生成帖子列表 Servlet、发帖 Servlet 与 JSP 骨架；
2. **审查**：逐行核对包名（必须 `javax.servlet.*`）、SQL/存储访问、HTML 转义与登录校验；
3. **拒绝**：AI 建议的 `jakarta.servlet`、Spring Boot 3、JPA（`jakarta.persistence`）均被拒绝，
   理由是课程基线锁定 JavaEE8 + Tomcat 9，`jakarta.*` 在本环境根本无法编译；
4. **验证**：`javac` 对比编译（`jakarta.*` 报「程序包不存在」，`javax.*` 通过）、
   Tomcat 9 部署后逐页功能验收、`mvnw test` 单元测试通过。

## 5. 提交纪律

- 每个独立改动单独提交，提交信息说明「改了什么、为什么」；
- 密钥不进仓库：`ai-config.properties` 已被 `.gitignore` 排除，仅提交 `*.example` 模板。


---

## 6. 核心功能演示路径（2026-12-25 第 2 次评审补充）

演示前按 [README](../README.md)「快速开始」启动 Tomcat 9，上下文路径 `/_3A-1.0-SNAPSHOT`。从首页 `/posts` 开始，按下面这条链走完主流程，约 5 分钟：

```mermaid
flowchart LR
    A["/posts 游客看种子帖"] --> B{已登录?}
    B -- 否 --> C["/register 注册<br>+100 分（新人注册奖励）"]
    B -- 是 --> D["/me 个人中心"]
    C --> D
    D -->|"POST /sign-in 每天首次<br>+20 分（每日签到）"| E["/me 积分流水<br>时间 / 事由 / 变动"]
    E --> F["/posts/new 发帖<br>+10 分（发布帖子）"]
    F --> G["/posts/detail?id=…<br>浏览 +1，评论 +5（发表评论）"]
    G --> H["/ai-guide 输入游戏名 + 关注点"]
    H --> I{密钥可用?}
    I -- 是 --> J["GENERATED<br>大模型攻略"]
    I -- 否 / 失败 --> K["PLACEHOLDER<br>五节占位攻略"]
    J --> L["/rank 积分榜 / 活跃榜"]
    K --> L
    L --> M["/admin 用 admin 看概览 / 置顶 / 删帖 / 删评"]
```

| 步骤 | 打开 / 操作 | 应该看到什么 | 对应实现 |
| --- | --- | --- | --- |
| 1 | 启动后打开 `/posts` | 4 条种子帖、每页 8 条；右上「登录 / 注册」 | `web/PostListServlet.java` |
| 2 | 注册新账号（如 `demo01` / `123456`） | 自动登录；个人中心积分 100，流水第一条「新人注册奖励 +100」 | `web/RegisterServlet.java`、`service/PointService.java` |
| 3 | 在 `/me` 点「签到 +20」 | 提示签到成功，积分 +20，流水顶部出现「每日签到 +20」；再点一次提示「今天已经签到过啦，明天再来」 | `web/SignInServlet.java`、`service/PointService.signIn` |
| 4 | `/posts/new` 发一帖（标题 4—60 字、正文 5—5000 字） | 跳回列表，第一条是刚发的帖子；`/me` 积分再 +10，流水「发布帖子 +10」 | `web/PostCreateServlet.java`、`service/PostService.create` |
| 5 | 点该帖进详情，发表一条评论 | 评论出现；`/me` 积分再 +5，流水「发表评论 +5」 | `web/CommentServlet.java`、`service/CommentService.create` |
| 6 | `/ai-guide` 填游戏名 + 关注点 | 有密钥：页面显示「AI 生成」标签与模型内容；没配密钥 / 调用失败：显示「占位内容」五节，`note` 说明原因 | `web/AiGuideServlet.java`、`service/AiGuideService.java` |
| 7 | `/rank` | 积分榜（积分降序）与活跃榜（近 7 天发帖 + 评论） | `web/RankServlet.java`、`service/RankService.java` |
| 8 | 退出后用 `admin` / `admin123` 登录，打开 `/admin` | 数据概览；可置顶、删帖、删评；普通用户访问 `/admin` 提示「仅管理员可访问后台」 | `web/AdminServlet.java` |
| 9 | 点右下角桌宠，发一句话 | 桌宠气泡回复；接口直接返回 `text/plain` 一行，不配密钥也能用内置台词 | `web/PetChatServlet.java`、`assets/pet.js` |
| 10 | `curl http://localhost:8080/_3A-1.0-SNAPSHOT/health`（不带 Cookie） | 200 JSON，`"status":"UP"`；无需登录 | `web/HealthServlet.java`、`web/AuthFilter.java` |

**演示截图**：实际运行上面这套 Tomcat 9 后由浏览器截取（1600×1000），共 9 张，放在仓库 `src/main/webapp/assets/screenshots/`，可直接链给评审或放进汇报 PPT：

- 帖子列表：[posts.png](../src/main/webapp/assets/screenshots/posts.png)
- 帖子详情：[detail.png](../src/main/webapp/assets/screenshots/detail.png)
- 个人中心（积分 / 流水 / 签到）：[me.png](../src/main/webapp/assets/screenshots/me.png)
- 排行榜：[rank.png](../src/main/webapp/assets/screenshots/rank.png)
- AI 攻略：[ai-guide.png](../src/main/webapp/assets/screenshots/ai-guide.png)
- 发帖页：[new.png](../src/main/webapp/assets/screenshots/new.png)
- 注册页：[register.png](../src/main/webapp/assets/screenshots/register.png)
- 登录页：[login.png](../src/main/webapp/assets/screenshots/login.png)
- 管理后台：[admin.png](../src/main/webapp/assets/screenshots/admin.png)

截图里桌宠气泡可能显示随机的 `FALLBACK_LINES` 台词；演示顺序与上方表格一致即可。
