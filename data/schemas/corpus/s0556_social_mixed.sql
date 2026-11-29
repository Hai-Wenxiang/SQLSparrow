-- SQLSparrow schema s0556 · 领域=社交 · naming=mixed · comments=no
-- 子域=播客音频社区（电台订阅/收听记录/评论点赞/打赏/付费专辑/举报拉黑/线下活动）
-- >>> DDL
CREATE TABLE "用户表" (
    user_id INTEGER PRIMARY KEY,
    user_name TEXT NOT NULL,
    city TEXT NOT NULL,
    register_date TEXT NOT NULL,
    user_level INTEGER NOT NULL,
    total_listen_hours REAL NOT NULL
);
CREATE TABLE "主播表" (
    host_id INTEGER PRIMARY KEY,
    host_name TEXT NOT NULL,
    category TEXT NOT NULL,
    certification TEXT NOT NULL,
    fans_count INTEGER NOT NULL,
    join_date TEXT NOT NULL
);
CREATE TABLE "电台表" (
    radio_id INTEGER PRIMARY KEY,
    host_id INTEGER NOT NULL REFERENCES "主播表"(host_id),
    radio_name TEXT NOT NULL,
    category TEXT NOT NULL,
    update_frequency TEXT NOT NULL,
    radio_status TEXT NOT NULL,
    episode_count INTEGER NOT NULL
);
CREATE TABLE "单集表" (
    episode_id INTEGER PRIMARY KEY,
    radio_id INTEGER NOT NULL REFERENCES "电台表"(radio_id),
    episode_no INTEGER NOT NULL,
    title TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    publish_date TEXT NOT NULL,
    is_paid TEXT NOT NULL
);
CREATE TABLE "订阅表" (
    sub_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    radio_id INTEGER NOT NULL REFERENCES "电台表"(radio_id),
    sub_date TEXT NOT NULL,
    push_enabled TEXT NOT NULL,
    sub_status TEXT NOT NULL
);
CREATE TABLE "收听记录表" (
    listen_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    episode_id INTEGER NOT NULL REFERENCES "单集表"(episode_id),
    listen_date TEXT NOT NULL,
    listen_minutes INTEGER NOT NULL,
    finish_ratio REAL NOT NULL
);
CREATE TABLE "评论表" (
    comment_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    episode_id INTEGER NOT NULL REFERENCES "单集表"(episode_id),
    comment_date TEXT NOT NULL,
    content TEXT NOT NULL,
    like_count INTEGER NOT NULL
);
CREATE TABLE "点赞表" (
    like_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    comment_id INTEGER NOT NULL REFERENCES "评论表"(comment_id),
    like_date TEXT NOT NULL
);
CREATE TABLE "打赏表" (
    tip_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    episode_id INTEGER NOT NULL REFERENCES "单集表"(episode_id),
    tip_date TEXT NOT NULL,
    tip_amount REAL NOT NULL,
    tip_message TEXT NOT NULL
);
CREATE TABLE "付费专辑表" (
    album_id INTEGER PRIMARY KEY,
    radio_id INTEGER NOT NULL REFERENCES "电台表"(radio_id),
    album_name TEXT NOT NULL,
    price REAL NOT NULL,
    episode_count INTEGER NOT NULL,
    release_date TEXT NOT NULL,
    album_status TEXT NOT NULL
);
CREATE TABLE "专辑购买表" (
    purchase_id INTEGER PRIMARY KEY,
    album_id INTEGER NOT NULL REFERENCES "付费专辑表"(album_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    purchase_date TEXT NOT NULL,
    pay_amount REAL NOT NULL,
    pay_channel TEXT NOT NULL
);
CREATE TABLE "举报表" (
    report_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    target_type TEXT NOT NULL,
    target_id INTEGER NOT NULL,
    report_reason TEXT NOT NULL,
    report_date TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
CREATE TABLE "黑名单表" (
    block_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    blocked_id INTEGER NOT NULL,
    block_date TEXT NOT NULL,
    block_scope TEXT NOT NULL
);
CREATE TABLE "线下活动表" (
    event_id INTEGER PRIMARY KEY,
    radio_id INTEGER NOT NULL REFERENCES "电台表"(radio_id),
    event_name TEXT NOT NULL,
    city TEXT NOT NULL,
    venue TEXT NOT NULL,
    event_date TEXT NOT NULL,
    ticket_price REAL NOT NULL,
    capacity INTEGER NOT NULL,
    enrolled INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO "用户表" VALUES (1, '舟中望岳', '杭州', '2022-01-15', 5, 1246.5), (2, '林间小雨', '上海', '2022-03-22', 4, 862.0), (3, '北岸听风', '北京', '2022-07-09', 3, 430.5), (4, '晚照里', '广州', '2022-11-30', 2, 215.0), (5, '山月不知', '成都', '2023-02-18', 3, 517.5), (6, '一苇渡江', '武汉', '2023-06-04', 1, 96.0), (7, '拾穗人', '南京', '2023-10-27', 4, 753.0), (8, '长风渡', '深圳', '2024-01-12', 2, 188.5), (9, '雾岛谈', '杭州', '2024-05-25', 1, 74.0), (10, '砚边人', '西安', '2024-09-08', 3, 341.0), (11, '南枝向暖', '重庆', '2025-03-16', 2, 205.5), (12, '旧年信使', '天津', '2025-08-21', 1, 58.0);
INSERT INTO "主播表" VALUES (1, '老烟斗聊科技', '科技', '机构认证', 865000, '2022-01-05'), (2, '浮生六记FM', '文化', '个人认证', 432000, '2022-04-18'), (3, '深夜情感诊所', '情感', '个人认证', 678000, '2022-08-11'), (4, '生意与生意人', '商业', '机构认证', 295000, '2023-03-06'), (5, '片场-rest', '影视', '个人认证', 381000, '2023-07-23'), (6, '山野电台', '文化', '无认证', 54000, '2024-02-14');
INSERT INTO "电台表" VALUES (1, 1, '芯片战争启示录', '科技', '周更', '连载中', 58), (2, 1, 'AI 浪潮观察', '科技', '双周更', '连载中', 31), (3, 2, '宋人风雅录', '文化', '周更', '已完结', 96), (4, 3, '午夜心事收容所', '情感', '日更', '连载中', 412), (5, 4, '生意经漫谈', '商业', '周更', '连载中', 72), (6, 5, '片场往事', '影视', '双周更', '停更', 44), (7, 6, '进山指南', '文化', '不定期', '连载中', 23), (8, 3, '情感诊所·午后版', '情感', '周更', '连载中', 65);
INSERT INTO "单集表" VALUES (1, 1, 52, '光刻机围城', 85, '2026-01-08', '否'), (2, 1, 53, '存储器的百年战争', 92, '2026-01-15', '否'), (3, 1, 54, 'EDA 三巨头', 78, '2026-01-22', '是'), (4, 2, 29, '大模型会取代程序员吗', 64, '2026-02-03', '否'), (5, 2, 30, '开源与商业的拉扯', 71, '2026-02-17', '否'), (6, 3, 90, '东京梦华录里的夜市', 66, '2025-11-20', '否'), (7, 3, 91, '宋人的茶百戏', 58, '2025-11-27', '否'), (8, 3, 92, '汴京的雪与炭', 61, '2025-12-04', '是'), (9, 3, 96, '外一篇·苏轼的俸禄', 54, '2025-12-25', '否'), (10, 4, 398, '异地恋如何自处', 43, '2026-03-02', '否'), (11, 4, 399, '把分手说清楚', 47, '2026-03-03', '否'), (12, 4, 400, '听众来信·裸辞之后', 52, '2026-03-04', '是'), (13, 5, 68, '小生意的现金流', 69, '2025-09-11', '否'), (14, 5, 69, '加盟还是直营', 73, '2025-09-18', '否'), (15, 5, 70, '供应链压款之痛', 66, '2025-09-25', '是'), (16, 6, 44, '杀青之后', 58, '2024-08-16', '否'), (17, 7, 21, '重装徒步入门', 82, '2025-05-06', '否'), (18, 7, 22, '露营装备断舍离', 64, '2025-07-19', '否'), (19, 7, 23, '山径上的植物课', 77, '2026-04-23', '否'), (20, 8, 60, '午后的信箱', 39, '2026-05-28', '否');
INSERT INTO "订阅表" VALUES (1, 1, 1, '2022-02-10', '是', '订阅中'), (2, 1, 5, '2023-04-06', '是', '订阅中'), (3, 1, 3, '2022-06-15', '否', '已取消'), (4, 2, 3, '2022-05-20', '是', '订阅中'), (5, 2, 4, '2023-01-11', '是', '订阅中'), (6, 3, 1, '2023-03-08', '是', '订阅中'), (7, 3, 8, '2024-02-14', '否', '订阅中'), (8, 4, 4, '2023-11-22', '是', '订阅中'), (9, 5, 1, '2023-08-30', '是', '订阅中'), (10, 5, 5, '2025-10-01', '是', '订阅中'), (11, 6, 7, '2024-03-15', '否', '订阅中'), (12, 7, 3, '2022-07-19', '是', '订阅中'), (13, 7, 5, '2023-12-01', '是', '订阅中'), (14, 7, 1, '2024-06-08', '是', '已取消'), (15, 10, 3, '2025-01-25', '是', '订阅中');
INSERT INTO "收听记录表" VALUES (1, 1, 1, '2026-01-09', 85, 1.00), (2, 1, 2, '2026-01-16', 60, 0.65), (3, 1, 3, '2026-01-23', 78, 1.00), (4, 1, 13, '2025-09-12', 69, 1.00), (5, 2, 6, '2025-11-21', 58, 1.00), (6, 2, 7, '2025-11-28', 30, 0.52), (7, 2, 10, '2026-03-03', 43, 1.00), (8, 3, 1, '2026-01-10', 40, 0.47), (9, 3, 4, '2026-02-05', 64, 1.00), (10, 3, 17, '2025-05-08', 82, 1.00), (11, 4, 11, '2026-03-04', 47, 1.00), (12, 5, 2, '2026-01-17', 92, 1.00), (13, 5, 14, '2025-09-19', 73, 1.00), (14, 6, 17, '2025-05-10', 41, 0.50), (15, 7, 6, '2025-11-22', 66, 1.00), (16, 7, 8, '2025-12-06', 61, 1.00), (17, 7, 13, '2025-09-13', 69, 1.00), (18, 10, 9, '2025-12-28', 54, 1.00), (19, 11, 10, '2026-03-05', 20, 0.43), (20, 12, 20, '2026-06-01', 39, 1.00);
INSERT INTO "评论表" VALUES (1, 1, 1, '2026-01-09', '光刻机这期信息密度太高了，二刷', 312), (2, 2, 6, '2025-11-21', '夜市那一段配的背景乐很妙', 158), (3, 3, 4, '2026-02-06', '听完安心去改bug了', 203), (4, 4, 11, '2026-03-04', '分开说得体面，是对彼此的尊重', 97), (5, 5, 2, '2026-01-18', '存储这期涨知识', 121), (6, 6, 17, '2025-05-11', '装备清单已抄作业', 64), (7, 7, 8, '2025-12-07', '雪夜听这期太应景了', 289), (8, 7, 13, '2025-09-14', '现金流这期救了我', 176), (9, 8, 15, '2025-09-26', '被压款这段太真实了', 88), (10, 9, 20, '2026-06-02', '午后版适合下饭', 23), (11, 10, 9, '2025-12-29', '苏轼的俸禄换算有趣', 142), (12, 11, 10, '2026-03-06', '异地三年，这期听哭了', 167), (13, 12, 19, '2026-04-25', '植物课长知识了', 31), (14, 1, 15, '2025-09-27', '供应链这期建议加长', 55), (15, 3, 9, '2025-12-30', '短小但精彩', 47), (16, 5, 7, '2025-11-30', '茶百戏想现场看一次', 93);
INSERT INTO "点赞表" VALUES (1, 2, 1, '2026-01-10'), (2, 3, 1, '2026-01-11'), (3, 5, 7, '2025-12-08'), (4, 7, 2, '2025-11-23'), (5, 1, 8, '2025-09-15'), (6, 8, 12, '2026-03-07'), (7, 10, 11, '2026-01-02'), (8, 11, 4, '2026-03-08'), (9, 4, 16, '2025-12-01'), (10, 6, 13, '2026-04-26'), (11, 9, 3, '2026-02-08'), (12, 12, 9, '2025-09-28');
INSERT INTO "打赏表" VALUES (1, 1, 3, '2026-01-24', 50.00, '干货满满'), (2, 7, 8, '2025-12-08', 88.00, '陪我又一年'), (3, 2, 9, '2025-12-26', 30.00, '番外也精彩'), (4, 5, 15, '2025-09-28', 66.00, '受教了'), (5, 3, 4, '2026-02-06', 20.00, '声嘶力竭支持'), (6, 10, 9, '2025-12-29', 18.00, '哈哈有趣'), (7, 11, 12, '2026-03-06', 99.00, '谢谢你们'), (8, 4, 11, '2026-03-05', 66.00, '释怀了'), (9, 6, 19, '2026-04-26', 15.00, '下次进山带我一个'), (10, 8, 13, '2025-09-16', 200.00, '小生意人前来致敬');
INSERT INTO "付费专辑表" VALUES (1, 1, '芯片风云·进阶篇', 129.00, 24, '2025-06-01', '销售中'), (2, 3, '宋人生活图鉴', 99.00, 36, '2024-10-01', '销售中'), (3, 4, '情感急救手册', 69.00, 20, '2025-03-14', '销售中'), (4, 5, '生意人访谈精选集', 149.00, 30, '2023-12-08', '下架'), (5, 2, '风雅录·典藏版', 199.00, 40, '2025-08-20', '销售中');
INSERT INTO "专辑购买表" VALUES (1, 2, 2, '2024-10-03', 99.00, '微信支付'), (2, 2, 7, '2024-10-05', 99.00, '支付宝'), (3, 1, 3, '2025-06-02', 129.00, '苹果内购'), (4, 1, 5, '2025-06-15', 129.00, '微信支付'), (5, 3, 4, '2025-03-15', 69.00, '支付宝'), (6, 3, 11, '2025-04-02', 69.00, '微信支付'), (7, 4, 1, '2023-12-10', 149.00, '微信支付'), (8, 5, 10, '2025-08-22', 199.00, '苹果内购');
INSERT INTO "举报表" VALUES (1, 3, '评论', 15, '低俗内容', '2026-01-05', '已处理'), (2, 7, '评论', 12, '引战谩骂', '2026-03-10', '已处理'), (3, 1, '单集', 12, '内容与标题不符', '2026-03-06', '已驳回'), (4, 9, '电台', 6, '长期停更未声明', '2024-09-01', '已处理'), (5, 5, '评论', 3, '广告引流', '2026-02-09', '待处理'), (6, 11, '单集', 16, '侵权使用素材', '2024-08-20', '已处理');
INSERT INTO "黑名单表" VALUES (1, 1, 9, '2026-01-12', '评论区'), (2, 7, 6, '2025-12-20', '全部'), (3, 3, 12, '2026-02-15', '评论区'), (4, 5, 4, '2026-03-09', '私信'), (5, 10, 11, '2025-12-30', '全部');
INSERT INTO "线下活动表" VALUES (1, 3, '午夜心事·线下倾诉夜', '杭州', '酒窟 Livehouse', '2025-04-12', 88.00, 120, 120), (2, 1, '芯片圆桌·听众专场', '深圳', '南山书城报告厅', '2025-11-08', 59.00, 200, 164), (3, 5, '小生意人市集夜谈', '成都', '东郊记忆剧场', '2026-03-21', 69.00, 150, 97), (4, 2, '宋风雅集·点茶体验', '杭州', '清河坊茶馆', '2026-04-18', 129.00, 40, 40), (5, 7, '进山计划·春季徒步', '杭州', '九溪集合', '2026-04-05', 99.00, 60, 52), (6, 4, '午后来信·读信会', '上海', '思南文学之家', '2026-06-14', 49.00, 100, 35);
