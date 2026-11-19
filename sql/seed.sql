-- 3A 小游戏社区 —— 演示数据（与内存版 DataStore.seedIfEmpty() 的账号一致）
-- 密码一律为 123456 / admin123 的 PBKDF2 哈希占位，实际迁移时用 PasswordUtil 重新生成。
USE jaee_lab;

INSERT INTO app_user (username, nickname, password, points, role) VALUES
('admin',      '社区管理员',   'pbkdf2$120000$demo$admin',   3210, 'ADMIN'),
('zelda_fan',  '塞尔达老猎人', 'pbkdf2$120000$demo$user1',   1860, 'USER'),
('wuya',       '乌鸦哥',       'pbkdf2$120000$demo$user2',   1240, 'USER'),
('nova',       '新星玩家',     'pbkdf2$120000$demo$user3',    760, 'USER');

INSERT INTO post (author_id, title, content, category, views, pinned) VALUES
(1, '《黑神话：悟空》二周目配装与打法整理',
    '二周目建议保留定身术+分身，棍法优先点满立棍；打完白骨夫人可以回土地庙洗点，推荐金箍棒 + 披挂（攻击+暴击）。',
    '攻略', 18, 1),
(2, '《艾尔登法环》开荒路线推荐：从宁姆格福到王城',
    '第一次开荒不建议硬刚大树守卫，先绕行拿马，再按 宁姆格福 → 灵庙 → 湖区 → 王城 的顺序推进。',
    '攻略', 42, 0),
(3, '《赛博朋克 2077》1.6 版近战流还能玩吗',
    '近战流在 1.6 里被削了一轮，但配好义体后依旧强势，分享一下我的加点。',
    '讨论', 25, 0),
(4, '本期新作评价：美术拉满、优化一般',
    '画面确实是本世代水准，但 1080P 下帧数波动明显，建议等优化补丁。',
    '评测', 9, 0);

INSERT INTO comment (post_id, author_id, content) VALUES
(1, 2, '这套配装打黄眉老祖确实稳，我照着打过了。'),
(1, 3, '请问洗点次数有没有限制？'),
(2, 4, '湖区那段建议补一句陷阱位置。');

INSERT INTO point_record (user_id, reason, delta) VALUES
(1, '发帖', 10),
(1, '每日签到', 20),
(2, '注册', 100),
(2, '发帖', 10),
(3, '评论', 5),
(4, '每日签到', 20);