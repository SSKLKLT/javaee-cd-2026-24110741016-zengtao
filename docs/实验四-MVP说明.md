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