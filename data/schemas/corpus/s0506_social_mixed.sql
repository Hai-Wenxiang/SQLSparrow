-- SQLSparrow schema s0506 · 领域=社交 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "用户表" (
    user_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    gender TEXT NOT NULL,
    city TEXT NOT NULL,
    camera_gear TEXT NOT NULL,
    points INTEGER NOT NULL DEFAULT 0,
    register_date TEXT NOT NULL
);
CREATE TABLE "摄影师认证表" (
    cert_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    specialty TEXT NOT NULL,
    portfolio_url TEXT NOT NULL,
    cert_status TEXT NOT NULL,
    cert_date TEXT NOT NULL
);
CREATE TABLE "话题表" (
    topic_id INTEGER PRIMARY KEY,
    topic_name TEXT NOT NULL,
    description TEXT NOT NULL,
    creator_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    created_date TEXT NOT NULL,
    heat_value INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE "约拍帖表" (
    post_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    poster_role TEXT NOT NULL,
    theme TEXT NOT NULL,
    location_city TEXT NOT NULL,
    shoot_date TEXT NOT NULL,
    fee_type TEXT NOT NULL,
    reward_fee REAL NOT NULL,
    post_status TEXT NOT NULL,
    publish_date TEXT NOT NULL
);
CREATE TABLE "报名表" (
    signup_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES "约拍帖表"(post_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    signup_date TEXT NOT NULL,
    signup_status TEXT NOT NULL
);
CREATE TABLE "帖子话题表" (
    pt_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES "约拍帖表"(post_id),
    topic_id INTEGER NOT NULL REFERENCES "话题表"(topic_id),
    tagged_date TEXT NOT NULL
);
CREATE TABLE "作品表" (
    work_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES "约拍帖表"(post_id),
    photographer_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    title TEXT NOT NULL,
    shoot_date TEXT NOT NULL,
    like_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE "点赞表" (
    like_id INTEGER PRIMARY KEY,
    work_id INTEGER NOT NULL REFERENCES "作品表"(work_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    like_date TEXT NOT NULL
);
CREATE TABLE "互评表" (
    review_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES "约拍帖表"(post_id),
    reviewer_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    reviewee_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    score REAL NOT NULL,
    review_date TEXT NOT NULL
);
CREATE TABLE "群组表" (
    group_id INTEGER PRIMARY KEY,
    group_name TEXT NOT NULL,
    owner_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    city TEXT NOT NULL,
    member_cap INTEGER NOT NULL,
    group_status TEXT NOT NULL,
    created_date TEXT NOT NULL
);
CREATE TABLE "群成员表" (
    member_id INTEGER PRIMARY KEY,
    group_id INTEGER NOT NULL REFERENCES "群组表"(group_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    join_date TEXT NOT NULL,
    member_role TEXT NOT NULL,
    share_count INTEGER NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO "用户表" VALUES (1, '川西拾光', '男', '成都', 'Sony A7M4', 4820, '2022-03-05'), (2, '未晚少女', '女', '杭州', 'Fujifilm X-T5', 2660, '2022-06-12'), (3, '快门手阿哲', '男', '广州', 'Canon R6 II', 1980, '2022-09-23'), (4, '柑橘汽水', '女', '长沙', 'iPhone 15 Pro', 540, '2023-01-14'), (5, '谷雨纪事', '男', '北京', 'Nikon Z6 II', 3140, '2023-04-08'), (6, '三分糖拿铁', '女', '上海', 'Sony A7C II', 1220, '2023-08-19'), (7, '荒野存储卡', '男', '重庆', 'Canon R5', 860, '2023-11-27'), (8, '雾岛听风', '女', '南京', 'Fujifilm X100VI', 730, '2024-03-16'), (9, '白鹿过桥', '男', '深圳', 'Sony A7R5', 1560, '2024-07-02'), (10, '栗子姐姐', '女', '武汉', 'Sony ZV-E1', 610, '2024-10-21'), (11, '半山雾霭', '女', '昆明', 'Canon R8', 890, '2025-02-14'), (12, '熊猫不熬夜', '男', '杭州', 'Fujifilm X-S20', 320, '2025-09-06');
INSERT INTO "摄影师认证表" VALUES (1, 1, '古风汉服', 'https://pic.example.com/cxsg', '已认证', '2022-04-10'), (2, 2, '人像写真', 'https://pic.example.com/wwsn', '已认证', '2022-07-20'), (3, 3, '街头纪实', 'https://pic.example.com/ksaz', '已认证', '2022-10-18'), (4, 5, '婚礼纪实', 'https://pic.example.com/gyjs', '已认证', '2023-05-12'), (5, 7, '商品静物', 'https://pic.example.com/hycck', '已驳回', '2023-12-15'), (6, 9, '商品静物', 'https://pic.example.com/blgq', '已认证', '2024-08-11'), (7, 12, '人像写真', 'https://pic.example.com/xmbyy', '待审核', '2025-10-01'), (8, 6, '人像写真', 'https://pic.example.com/sftnt', '已认证', '2023-09-30');
INSERT INTO "话题表" VALUES (1, '古风汉服约拍', '汉服同好互免与商拍信息集散地', 1, '2022-04-15', 38600), (2, '胶片扫街', '街头胶片作品展示与约拍组队', 3, '2022-11-02', 25400), (3, '职业形象照', '求职照领英头像互助小组', 6, '2023-10-05', 17200), (4, '婚礼跟拍', '备婚新人寻找纪实摄影师', 5, '2024-03-22', 21800), (5, '咖啡店日杂', '小清新场景互免约拍', 4, '2023-06-11', 9800), (6, '静物商拍', '电商商品图接单与经验分享', 9, '2025-07-01', 6400);
INSERT INTO "约拍帖表" VALUES (1, 2, '模特出帖', '日系清新', '杭州', '2022-08-20', '互免', 0.00, '已关闭', '2022-08-01'), (2, 1, '摄影师出帖', '古风汉服', '成都', '2022-10-16', '付费', 300.00, '已成交', '2022-09-25'), (3, 3, '摄影师出帖', '街头胶片', '广州', '2023-02-11', '互免', 0.00, '已成交', '2023-01-20'), (4, 4, '模特出帖', '咖啡店日杂', '长沙', '2023-05-27', 'AA', 120.00, '已关闭', '2023-05-05'), (5, 6, '模特出帖', '职业形象照', '上海', '2023-10-14', '付费', 500.00, '已成交', '2023-09-28'), (6, 5, '摄影师出帖', '婚礼纪实', '北京', '2024-04-30', '付费', 2600.00, '已成交', '2024-03-15'), (7, 7, '摄影师出帖', '商品静物', '重庆', '2024-08-24', '付费', 800.00, '已关闭', '2024-08-02'), (8, 8, '模特出帖', '日系清新', '南京', '2025-03-22', '互免', 0.00, '已成交', '2025-03-01'), (9, 9, '摄影师出帖', '商品静物', '深圳', '2025-06-18', '付费', 1200.00, '已成交', '2025-05-26'), (10, 11, '模特出帖', '古风汉服', '昆明', '2025-11-09', '互免', 0.00, '已关闭', '2025-10-20'), (11, 12, '摄影师出帖', '街头胶片', '杭州', '2026-04-12', '付费', 350.00, '发布中', '2026-03-20'), (12, 10, '模特出帖', '职业形象照', '武汉', '2026-08-30', '付费', 450.00, '发布中', '2026-08-05');
INSERT INTO "报名表" VALUES (1, 2, 2, '2022-09-28', '已选中'), (2, 2, 6, '2022-09-30', '未选中'), (3, 2, 8, '2022-10-01', '未选中'), (4, 3, 10, '2023-01-25', '已选中'), (5, 3, 12, '2023-01-28', '未选中'), (6, 5, 1, '2023-10-02', '已选中'), (7, 5, 3, '2023-10-03', '未选中'), (8, 6, 2, '2024-03-20', '已选中'), (9, 6, 8, '2024-03-22', '未选中'), (10, 8, 2, '2025-03-05', '已选中'), (11, 8, 9, '2025-03-06', '未选中'), (12, 9, 10, '2025-05-30', '已选中'), (13, 11, 4, '2026-03-24', '已报名'), (14, 11, 6, '2026-03-26', '已报名'), (15, 12, 1, '2026-08-08', '已报名'), (16, 12, 9, '2026-08-10', '已报名');
INSERT INTO "帖子话题表" VALUES (1, 2, 1, '2022-09-25'), (2, 3, 2, '2023-01-20'), (3, 5, 3, '2023-09-28'), (4, 6, 4, '2024-03-15'), (5, 9, 6, '2025-05-26'), (6, 4, 5, '2023-05-05'), (7, 12, 3, '2026-08-05'), (8, 11, 2, '2026-03-20'), (9, 10, 1, '2025-10-20'), (10, 8, 5, '2025-03-01');
INSERT INTO "作品表" VALUES (1, 2, 1, '锦官城海棠记', '2022-10-16', 428), (2, 3, 3, '骑楼黄昏胶片志', '2023-02-11', 156), (3, 5, 1, '陆家嘴职业形象九宫格', '2023-10-14', 610), (4, 6, 5, '胡同婚礼纪实全套', '2024-04-30', 892), (5, 8, 2, '鸡鸣寺早樱日系', '2025-03-22', 355), (6, 9, 9, '美妆礼盒静物大片', '2025-06-18', 274), (7, 2, 1, '海棠花下第二辑', '2022-10-16', 231), (8, 3, 3, '城中村扫街拾遗', '2023-02-11', 98), (9, 8, 2, '玄武湖傍晚氛围感', '2025-03-22', 187), (10, 6, 5, '备婚纪实花絮', '2024-04-30', 340);
INSERT INTO "点赞表" VALUES (1, 1, 2, '2022-10-17'), (2, 1, 6, '2022-10-18'), (3, 2, 10, '2023-02-12'), (4, 3, 4, '2023-10-15'), (5, 3, 12, '2023-10-16'), (6, 4, 8, '2024-05-01'), (7, 4, 2, '2024-05-02'), (8, 5, 4, '2025-03-23'), (9, 6, 10, '2025-06-19'), (10, 5, 6, '2025-03-24'), (11, 9, 1, '2025-06-20'), (12, 7, 3, '2022-10-20'), (13, 10, 8, '2024-05-03'), (14, 8, 11, '2025-03-25');
INSERT INTO "互评表" VALUES (1, 2, 2, 1, 5.0, '2022-10-18'), (2, 2, 1, 2, 4.8, '2022-10-18'), (3, 3, 10, 3, 4.9, '2023-02-13'), (4, 5, 6, 1, 5.0, '2023-10-16'), (5, 5, 1, 6, 4.6, '2023-10-16'), (6, 6, 2, 5, 4.9, '2024-05-03'), (7, 9, 10, 9, 4.7, '2025-06-21'), (8, 8, 2, 8, 5.0, '2025-03-24');
INSERT INTO "群组表" VALUES (1, '钱塘江畔摄影小分队', 12, '杭州', 200, '正常', '2025-10-11'), (2, '蓉城汉服互拍基地', 1, '成都', 500, '满员', '2022-05-20'), (3, '珠三角静物商拍接单群', 9, '深圳', 300, '正常', '2024-09-09'), (4, '长三角日系约拍联盟', 2, '杭州', 800, '满员', '2023-02-18'), (5, '星城互免搭子群', 10, '武汉', 150, '已解散', '2024-11-30'), (6, '春城胶片冲扫互助组', 11, '昆明', 100, '正常', '2025-04-27');
INSERT INTO "群成员表" VALUES (1, 1, 12, '2025-10-11', '群主', 210), (2, 1, 2, '2025-10-12', '管理员', 96), (3, 1, 8, '2025-10-15', '成员', 12), (4, 1, 4, '2025-11-02', '成员', 5), (5, 2, 1, '2022-05-20', '群主', 480), (6, 2, 11, '2022-05-21', '管理员', 150), (7, 2, 6, '2022-07-19', '成员', 66), (8, 3, 9, '2024-09-09', '群主', 88), (9, 3, 7, '2024-09-15', '成员', 9), (10, 4, 2, '2023-02-18', '群主', 350), (11, 4, 8, '2023-03-04', '管理员', 120), (12, 4, 12, '2025-10-13', '成员', 18), (13, 5, 10, '2024-11-30', '群主', 45), (14, 5, 4, '2024-12-01', '成员', 6), (15, 6, 11, '2025-04-27', '群主', 72), (16, 6, 9, '2025-05-09', '成员', 14);
