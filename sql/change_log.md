# SQL 脚本变更记录

> 维护规则见 [docs/仓库目录规范.md](../docs/仓库目录规范.md) DIR-35：`sql/schema.sql`、`sql/seed.sql` 或将来迁移脚本每改一次，都在本文件表格**最上方**追加一行再提交；没改 SQL 的轮次不硬写。

| 日期 | 编号 | 文件 | 改了什么 | 为什么 / 对应 | 提交 |
| --- | --- | --- | --- | --- | --- |
| 2026-12-24 | 20261224-app_user 补 avatar 与 last_sign_in_date 两列 | `sql/schema.sql` | `app_user` 增 `avatar VARCHAR(32) NOT NULL DEFAULT '🎮'` 与 `last_sign_in_date DATE NULL`；`CREATE TABLE` 末行有调整 | `User` 模型已有 `avatar`、`lastSignInDate`，DDL 缺列；`sql/schema.sql` 与实体字段对齐（第 1 次评审 F-06） | `ce8fbd6`（2026-12-24，docs: 补 AI_LOG 与架构设计文档…） |
| 2026-11-19 | 20261119-MySQL 8 建表与演示数据初版 | `sql/schema.sql`、`sql/seed.sql` | 新增 `jaee_lab` 库与 `app_user`、`post`、`comment`、`point_record` 四张表（utf8mb4、外键、索引）及演示数据 | 实验八：MySQL 持久层迁移目标；当时尚未接 JDBC | `efe9550`（2026-11-19，feat(db): 新增 MySQL 8 建表与演示数据脚本…） |

**未改动轮次**：2026-12-25 第 2 次评审没有修改任何 `.sql` 文件（`git diff --stat -- sql/schema.sql sql/seed.sql` 为空），本轮只新增本变更记录并把 `sql/schema.sql` 头部加了一行指向本文件的注释。第 2 次评审的意见是「涉及数据库脚本变更的提交应包含 sql/change_log.md」——本轮没有 SQL 变更，这里把历史两条按 `git log -- sql/` 补记，下一次 SQL 改动从这里往下接着写。
