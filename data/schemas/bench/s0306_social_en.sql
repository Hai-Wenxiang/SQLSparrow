-- SQLSparrow BENCH schema s0306 · 领域=社交 · naming=en · comments=no
-- 业务子域：创作者图文社区（笔记发布 / 标签 / 收藏夹 / 打赏 / 举报治理），与 B 批匿名树洞错开
-- >>> DDL
CREATE TABLE users (
    user_id INTEGER PRIMARY KEY,
    username TEXT NOT NULL,
    city TEXT NOT NULL,
    joined_date TEXT NOT NULL,
    account_status TEXT NOT NULL
);
CREATE TABLE creator_profiles (
    profile_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    niche TEXT NOT NULL,
    verified INTEGER NOT NULL,
    tier TEXT NOT NULL,
    total_posts INTEGER NOT NULL
);
CREATE TABLE tags (
    tag_id INTEGER PRIMARY KEY,
    tag_name TEXT NOT NULL,
    category TEXT NOT NULL,
    use_count INTEGER NOT NULL
);
CREATE TABLE posts (
    post_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    title TEXT NOT NULL,
    content_type TEXT NOT NULL,
    published_at TEXT NOT NULL,
    word_count INTEGER NOT NULL,
    view_count INTEGER NOT NULL,
    visibility TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE post_tags (
    id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    tag_id INTEGER NOT NULL REFERENCES tags(tag_id)
);
CREATE TABLE comments (
    comment_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    content TEXT NOT NULL,
    commented_at TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE likes (
    like_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    liked_at TEXT NOT NULL
);
CREATE TABLE follows (
    follow_id INTEGER PRIMARY KEY,
    follower_id INTEGER NOT NULL REFERENCES users(user_id),
    followee_id INTEGER NOT NULL REFERENCES users(user_id),
    followed_at TEXT NOT NULL,
    notify INTEGER NOT NULL
);
CREATE TABLE collections (
    collection_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    collection_name TEXT NOT NULL,
    topic TEXT NOT NULL,
    created_at TEXT NOT NULL,
    is_public INTEGER NOT NULL
);
CREATE TABLE collection_items (
    item_id INTEGER PRIMARY KEY,
    collection_id INTEGER NOT NULL REFERENCES collections(collection_id),
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    added_at TEXT NOT NULL,
    note TEXT
);
CREATE TABLE tips (
    tip_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    sender_id INTEGER NOT NULL REFERENCES users(user_id),
    recipient_id INTEGER NOT NULL REFERENCES users(user_id),
    amount REAL NOT NULL,
    tip_at TEXT NOT NULL,
    message TEXT
);
CREATE TABLE reports (
    report_id INTEGER PRIMARY KEY,
    reporter_id INTEGER NOT NULL REFERENCES users(user_id),
    target_type TEXT NOT NULL,
    target_id INTEGER NOT NULL,
    reason TEXT NOT NULL,
    status TEXT NOT NULL,
    action_taken TEXT
);
-- >>> SEEDS
INSERT INTO users VALUES (1, '晚风拾光', '杭州', '2022-02-14', 'active'), (2, '镜头里的雾', '成都', '2022-05-21', 'active'), (3, '键盘侠本侠', '北京', '2022-09-03', 'muted'), (4, '碳水优先', '长沙', '2023-01-17', 'active'), (5, '山系漫步者', '昆明', '2023-04-08', 'active'), (6, '凌晨四点半', '深圳', '2023-08-12', 'suspended'), (7, '胶片未亡人', '上海', '2023-11-25', 'active'), (8, '瑜伽垫上的猫', '杭州', '2024-03-06', 'active'), (9, '代码与猫', '北京', '2024-06-19', 'active'), (10, '一碗热干面', '武汉', '2024-09-28', 'active'), (11, '西北望乡', '兰州', '2025-02-11', 'active'), (12, '酥饼控', '苏州', '2025-05-30', 'active'), (13, '潜水教练阿凯', '三亚', '2025-08-14', 'active'), (14, '夜跑者小周', '南京', '2025-11-02', 'active'), (15, '慢速阅读', '广州', '2026-01-22', 'active');
INSERT INTO creator_profiles VALUES (1, 1, '摄影', 1, '头部创作者', 128), (2, 2, '摄影', 1, '优质创作者', 86), (3, 4, '美食', 1, '优质创作者', 203), (4, 5, '旅行', 0, '普通创作者', 54), (5, 7, '摄影', 1, '优质创作者', 97), (6, 10, '美食', 0, '普通创作者', 41), (7, 13, '旅行', 0, '普通创作者', 33), (8, 9, '科技', 0, '普通创作者', 25);
INSERT INTO tags VALUES (1, '扫街', '风格', 312), (2, '胶片质感', '风格', 265), (3, '城市漫游', '话题', 489), (4, '一人食', '话题', 276), (5, '街边小店', '地点', 198), (6, '高原徒步', '地点', 143), (7, '夜跑', '话题', 87), (8, '桌面好物', '话题', 121), (9, '无人机航拍', '器材', 95), (10, '35mm', '器材', 204), (11, '碳水天堂', '话题', 167), (12, '深夜食堂', '话题', 233);
INSERT INTO posts VALUES (1, 1, '雨后的中山北路，一部手机扫街', '图文', '2025-03-12', 850, 12400, 'public', 'published'), (2, 1, '35mm 定焦头陪我走过的半年', '长文', '2025-06-03', 2400, 8900, 'public', 'published'), (3, 2, '雾都清晨的胶片质感', '图文', '2025-04-18', 620, 15200, 'public', 'published'), (4, 2, '胶卷冲扫避坑指南', '长文', '2025-08-22', 3100, 21000, 'public', 'published'), (5, 4, '长沙米粉地图（2025 修订版）', '图文', '2025-05-27', 1100, 18700, 'public', 'published'), (6, 4, '一人食：深夜蛋炒饭的仪式感', '图文', '2026-01-08', 780, 9600, 'public', 'published'), (7, 5, '虎跳峡两天徒步全记录', '图文', '2025-07-15', 1600, 7800, 'public', 'published'), (8, 5, '高原徒步装备轻量化清单', '图文', '2025-10-02', 1350, 5400, 'public', 'published'), (9, 7, '菜市场的颜色学', '图文', '2025-09-14', 920, 11200, 'public', 'published'), (10, 7, '过期的胶片还能拍吗', '图文', '2026-02-20', 1050, 6800, 'public', 'under_review'), (11, 10, '热干面芝麻酱的灵魂配比', '图文', '2025-11-11', 700, 8300, 'public', 'published'), (12, 13, '蜈支洲岛沉船点潜水记', '图文', '2025-12-06', 1230, 4300, 'public', 'published'), (13, 9, '我的程序员桌面改造实录', '图文', '2026-03-01', 1500, 5200, 'followers_only', 'published'), (14, 3, '随手拍算摄影吗', '图文', '2025-10-30', 400, 2100, 'public', 'hidden'), (15, 4, '碳水天堂巡礼：从武汉到西安', '长文', '2025-12-19', 2800, 7600, 'public', 'published'), (16, 7, '上海弄堂的光影练习', '图文', '2026-03-18', 880, 3100, 'public', 'published');
INSERT INTO post_tags VALUES (1, 1, 1), (2, 1, 10), (3, 1, 3), (4, 2, 10), (5, 2, 8), (6, 3, 2), (7, 3, 3), (8, 4, 2), (9, 5, 11), (10, 5, 4), (11, 6, 4), (12, 6, 12), (13, 7, 6), (14, 8, 6), (15, 9, 5), (16, 9, 12), (17, 11, 11), (18, 12, 3), (19, 15, 11), (20, 16, 1);
INSERT INTO comments VALUES (1, 1, 4, '这条光绝了，求机位', '2025-03-13 09:20', 'visible'), (2, 1, 2, '雨后的路面对比度刚刚好', '2025-03-13 21:45', 'visible'), (3, 1, 7, '同款街区路过', '2025-03-14 08:10', 'visible'), (4, 2, 9, '35mm 是最接近人眼的焦段', '2025-06-04 12:00', 'visible'), (5, 3, 1, '氛围感拉满', '2025-04-19 10:32', 'visible'), (6, 4, 2, '感谢整理，码住', '2025-08-23 18:27', 'visible'), (7, 4, 15, '新手表示看懂了', '2025-08-24 22:03', 'visible'), (8, 5, 10, '作为武汉人认证靠谱', '2025-05-28 11:15', 'visible'), (9, 5, 12, '收藏了周末去', '2025-05-28 20:40', 'visible'), (10, 6, 4, '深夜看饿了', '2026-01-09 00:22', 'visible'), (11, 7, 11, '徒步前辈指路', '2025-07-16 08:55', 'visible'), (12, 8, 13, '轻量化好评', '2025-10-03 14:48', 'visible'), (13, 9, 12, '菜市场的光影最真实', '2025-09-15 17:36', 'visible'), (14, 10, 2, '过期卷冲出来味道很特别', '2026-02-21 19:08', 'hidden'), (15, 11, 4, '麻酱多一勺原则', '2025-11-12 13:04', 'visible'), (16, 12, 5, '海水能见度怎么样', '2025-12-07 09:41', 'visible'), (17, 13, 3, '小白也能抄作业吗', '2026-03-01 20:15', 'visible'), (18, 15, 6, '收藏夹吃灰系列', '2025-12-20 21:33', 'deleted');
INSERT INTO likes VALUES (1, 1, 2, '2025-03-13 09:00'), (2, 1, 4, '2025-03-13 09:15'), (3, 1, 7, '2025-03-14 08:05'), (4, 2, 9, '2025-06-04 11:58'), (5, 3, 1, '2025-04-19 10:30'), (6, 3, 5, '2025-04-19 15:02'), (7, 4, 15, '2025-08-24 22:00'), (8, 4, 9, '2025-08-25 08:12'), (9, 5, 10, '2025-05-28 11:10'), (10, 5, 12, '2025-05-28 20:35'), (11, 5, 1, '2025-05-29 07:44'), (12, 6, 10, '2026-01-09 00:20'), (13, 7, 11, '2025-07-16 08:50'), (14, 8, 13, '2025-10-03 14:45'), (15, 9, 12, '2025-09-15 17:30'), (16, 9, 4, '2025-09-16 09:18'), (17, 11, 4, '2025-11-12 13:00'), (18, 12, 5, '2025-12-07 09:38'), (19, 15, 6, '2025-12-20 21:30'), (20, 16, 1, '2026-03-18 20:12');
INSERT INTO follows VALUES (1, 4, 1, '2023-02-01', 1), (2, 2, 1, '2023-05-10', 1), (3, 7, 1, '2024-01-15', 0), (4, 15, 1, '2026-02-02', 1), (5, 1, 2, '2023-06-11', 1), (6, 5, 2, '2023-09-20', 0), (7, 2, 4, '2023-07-08', 1), (8, 10, 4, '2024-10-01', 1), (9, 12, 4, '2025-06-15', 1), (10, 1, 5, '2023-08-19', 0), (11, 11, 5, '2025-03-04', 1), (12, 1, 7, '2024-02-22', 1), (13, 12, 7, '2025-07-01', 1), (14, 9, 13, '2025-12-10', 1), (15, 4, 10, '2024-11-02', 1), (16, 6, 4, '2023-09-01', 1), (17, 3, 9, '2024-07-07', 0), (18, 5, 13, '2025-12-11', 0);
INSERT INTO collections VALUES (1, 4, '周末探店清单', '美食', '2024-05-06', 1), (2, 4, '碳水研究资料库', '美食', '2025-01-11', 1), (3, 1, '扫街参考', '摄影', '2023-03-18', 1), (4, 2, '冲扫与器材笔记', '摄影', '2023-10-24', 0), (5, 5, '徒步路线库', '旅行', '2024-08-02', 1), (6, 10, '面食大赏', '美食', '2025-03-30', 1), (7, 9, '桌面改造灵感', '科技', '2026-01-05', 1), (8, 7, '光影练习簿', '摄影', '2024-04-19', 0);
INSERT INTO collection_items VALUES (1, 1, 5, '2025-06-01', '排队攻略'), (2, 1, 11, '2025-11-13', NULL), (3, 2, 15, '2026-01-02', '长文慢慢读'), (4, 2, 6, '2026-01-09', NULL), (5, 3, 1, '2025-03-15', NULL), (6, 3, 16, '2026-03-20', '同题材对照'), (7, 4, 3, '2025-04-20', NULL), (8, 4, 4, '2025-08-25', '冲扫避坑'), (9, 4, 2, '2025-06-05', NULL), (10, 5, 7, '2025-07-18', '虎跳峡路线'), (11, 5, 8, '2025-10-04', '装备清单'), (12, 6, 11, '2025-11-12', NULL), (13, 7, 13, '2026-03-02', NULL), (14, 8, 9, '2025-09-16', NULL), (15, 8, 3, '2025-04-21', '雾都晨光'), (16, 2, 4, '2025-08-26', NULL);
INSERT INTO tips VALUES (1, 3, 1, 2, 5.0, '2025-04-19 10:35', '氛围感真好'), (2, 5, 10, 4, 10.0, '2025-05-28 11:20', '感谢地图'), (3, 5, 12, 4, 5.0, '2025-05-28 20:50', NULL), (4, 4, 15, 2, 20.0, '2025-08-25 00:12', '救命指南'), (5, 7, 11, 5, 8.0, '2025-07-16 09:00', '路线太细了'), (6, 9, 12, 7, 10.0, '2025-09-15 18:00', NULL), (7, 11, 4, 10, 5.0, '2025-11-12 13:10', '配比权威'), (8, 13, 3, 9, 15.0, '2026-03-01 20:20', '抄作业成功'), (9, 2, 9, 1, 12.0, '2025-06-04 12:05', NULL), (10, 15, 6, 4, 6.0, '2025-12-20 21:40', '收藏了');
INSERT INTO reports VALUES (1, 5, 'post', 14, '不实信息', 'resolved', 'hidden'), (2, 4, 'comment', 18, '人身攻击', 'resolved', 'deleted'), (3, 7, 'post', 10, '抄袭', 'dismissed', NULL), (4, 9, 'user', 3, '人身攻击', 'resolved', NULL), (5, 12, 'post', 5, '广告引流', 'dismissed', NULL), (6, 2, 'post', 16, '不实信息', 'reviewing', NULL), (7, 15, 'comment', 17, '广告引流', 'reviewing', NULL), (8, 1, 'user', 6, '人身攻击', 'resolved', 'suspended');
