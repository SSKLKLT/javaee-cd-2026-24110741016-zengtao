-- 3A 小游戏社区 —— MySQL 8 表结构（持久层迁移目标）
-- 说明：当前版本使用进程内 DataStore，本脚本用于迁移到 MySQL 8 时初始化使用。
-- 变更记录：见同目录 change_log.md；改本文件必须同步在 change_log.md 最上方追加一行（DIR-35）。
-- 字符集统一 utf8mb4，时间默认由数据库生成；密码只存 PBKDF2 哈希，不存明文。

CREATE DATABASE IF NOT EXISTS jaee_lab
    DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE jaee_lab;

DROP TABLE IF EXISTS point_record;
DROP TABLE IF EXISTS comment;
DROP TABLE IF EXISTS post;
DROP TABLE IF EXISTS app_user;

-- 用户：注册/登录、积分、角色
CREATE TABLE app_user (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    username    VARCHAR(32)     NOT NULL                COMMENT '登录名',
    nickname    VARCHAR(32)     NOT NULL                COMMENT '昵称',
    password    VARCHAR(128)    NOT NULL                COMMENT 'pbkdf2$迭代$盐$哈希',
    avatar      VARCHAR(32)     NOT NULL DEFAULT '🎮'   COMMENT '头像 emoji',
    points      INT             NOT NULL DEFAULT 0      COMMENT '当前积分',
    role        VARCHAR(16)     NOT NULL DEFAULT 'USER' COMMENT 'USER/ADMIN',
    last_sign_in_date DATE      NULL                    COMMENT '最近签到日期（同日幂等依据）',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社区用户';

-- 帖子：板块、标题、正文、浏览量、置顶
CREATE TABLE post (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    author_id   BIGINT UNSIGNED NOT NULL                COMMENT '作者',
    title       VARCHAR(60)     NOT NULL                COMMENT '标题（4-60 字）',
    content     TEXT            NOT NULL                COMMENT '正文（5-5000 字）',
    category    VARCHAR(16)     NOT NULL DEFAULT '讨论' COMMENT '板块：攻略/评测/讨论/闲聊',
    views       INT             NOT NULL DEFAULT 0      COMMENT '浏览量',
    pinned      TINYINT(1)      NOT NULL DEFAULT 0      COMMENT '是否置顶',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发帖时间',
    PRIMARY KEY (id),
    KEY idx_post_category_time (category, created_at),
    KEY idx_post_author (author_id),
    CONSTRAINT fk_post_author FOREIGN KEY (author_id) REFERENCES app_user (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社区帖子';

-- 评论：挂在帖子下
CREATE TABLE comment (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    post_id     BIGINT UNSIGNED NOT NULL                COMMENT '所属帖子',
    author_id   BIGINT UNSIGNED NOT NULL                COMMENT '评论人',
    content     VARCHAR(500)    NOT NULL                COMMENT '内容',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
    PRIMARY KEY (id),
    KEY idx_comment_post (post_id, created_at),
    CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES post (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_comment_author FOREIGN KEY (author_id) REFERENCES app_user (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='帖子评论';

-- 积分流水：任何积分变动都留痕，便于追溯
CREATE TABLE point_record (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT UNSIGNED NOT NULL                COMMENT '所属用户',
    reason      VARCHAR(32)     NOT NULL                COMMENT '事由：注册/发帖/评论/每日签到',
    delta       INT             NOT NULL                COMMENT '变动值（可为负）',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发生时间',
    PRIMARY KEY (id),
    KEY idx_point_user_time (user_id, created_at),
    CONSTRAINT fk_point_user FOREIGN KEY (user_id) REFERENCES app_user (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分流水';
