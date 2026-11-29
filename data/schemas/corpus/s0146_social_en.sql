-- SQLSparrow schema s0146 · 领域=社交 · naming=en · comments=no
-- >>> DDL
CREATE TABLE users (
    user_id INTEGER PRIMARY KEY,
    username TEXT NOT NULL,
    gender TEXT,
    city TEXT,
    joined_date TEXT NOT NULL,
    follower_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE topics (
    topic_id INTEGER PRIMARY KEY,
    topic_name TEXT NOT NULL,
    description TEXT
);
CREATE TABLE posts (
    post_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    title TEXT NOT NULL,
    content TEXT,
    post_date TEXT NOT NULL,
    like_count INTEGER NOT NULL DEFAULT 0,
    view_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE post_topics (
    id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    topic_id INTEGER NOT NULL REFERENCES topics(topic_id)
);
CREATE TABLE comments (
    comment_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    comment_date TEXT NOT NULL,
    content TEXT NOT NULL
);
CREATE TABLE likes (
    like_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    like_date TEXT NOT NULL
);
CREATE TABLE follows (
    follow_id INTEGER PRIMARY KEY,
    follower_id INTEGER NOT NULL REFERENCES users(user_id),
    followee_id INTEGER NOT NULL REFERENCES users(user_id),
    follow_date TEXT NOT NULL
);
CREATE TABLE interest_groups (
    group_id INTEGER PRIMARY KEY,
    group_name TEXT NOT NULL,
    category TEXT,
    member_count INTEGER NOT NULL DEFAULT 0,
    created_date TEXT NOT NULL
);
CREATE TABLE group_members (
    member_id INTEGER PRIMARY KEY,
    group_id INTEGER NOT NULL REFERENCES interest_groups(group_id),
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    role TEXT NOT NULL,
    join_date TEXT NOT NULL
);
CREATE TABLE messages (
    message_id INTEGER PRIMARY KEY,
    sender_id INTEGER NOT NULL REFERENCES users(user_id),
    receiver_id INTEGER NOT NULL REFERENCES users(user_id),
    send_date TEXT NOT NULL,
    content TEXT NOT NULL,
    is_read INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE bookmarks (
    bookmark_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    created_date TEXT NOT NULL
);
CREATE TABLE reports (
    report_id INTEGER PRIMARY KEY,
    reporter_id INTEGER NOT NULL REFERENCES users(user_id),
    post_id INTEGER NOT NULL REFERENCES posts(post_id),
    reason TEXT NOT NULL,
    report_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO users VALUES (1, '晚风轻拾', '女', '杭州', '2022-01-14', 1280), (2, '山月不知', '男', '北京', '2022-03-27', 3405), (3, '一颗柚子茶', '女', '成都', '2022-06-09', 866), (4, '清风绕竹', '男', '上海', '2022-10-21', 2410), (5, '南屿向北', '男', '广州', '2023-02-08', 154), (6, '阿茶不加糖', '女', '南京', '2023-05-30', 972), (7, '拾光者老周', '男', '深圳', '2023-08-12', 4560), (8, '木子李在跑', '女', '武汉', '2023-11-25', 218), (9, '雾岛听风', '男', '西安', '2024-03-06', 733), (10, '栗子熟了', '女', '重庆', '2024-07-18', 1120), (11, '深海漫步者', '男', '青岛', '2024-12-02', 345), (12, '青柠气泡水', '女', '长沙', '2025-04-22', 508), (13, '山海皆可平', '男', '苏州', '2025-09-15', 199), (14, '云朵贩卖机', '女', '厦门', '2026-01-08', 260), (15, '慢慢来比较快', '男', '郑州', '2026-05-11', 87);
INSERT INTO topics VALUES (1, '城市漫步', '记录城市角落的散步路线与见闻'), (2, '家常菜谱', '分享日常在家做饭的菜谱心得'), (3, '露营日记', '帐篷营地推荐与户外装备讨论'), (4, '读书笔记', '每月共读计划与书评分享'), (5, '健身打卡', '撸铁跑步减脂增肌日常打卡'), (6, '数码评测', '手机耳机电脑等数码产品评测'), (7, '观影手记', '院线新片与经典老片观后感'), (8, '理财杂谈', '储蓄基金股票的普通人心得');
INSERT INTO posts VALUES (1, 1, '西湖西线人少路线分享', '从杨公堤到茅家埠，全程几乎没人挤人，文末附路线图', '2022-02-18', 342, 5210), (2, 2, '一锅冬阴功的失败实录', '第一次做冬阴功汤，椰浆放多了，酸辣味全被盖住', '2022-05-06', 128, 2103), (3, 3, '周末去龙泉山露营', '帐篷、天幕、卡式炉清单都放在文末，新手照抄就行', '2022-08-23', 260, 4180), (4, 5, '考研倒计时100天', '每天雷打不动六点半起床背书，打卡第100天', '2022-12-01', 89, 1520), (5, 4, '百年孤独第三次重读', '马尔克斯的循环叙事每次读都有新感受', '2023-03-14', 415, 6890), (6, 6, '栀子花酥的做法', '把可食用栀子花瓣裹进酥皮里，烤出来有淡淡花香', '2023-06-27', 176, 2870), (7, 7, '旗舰手机发热横评', '三台旗舰机连续游戏两小时温度记录，数据都在图里', '2023-10-10', 890, 15420), (8, 8, '五公里跑进30分钟', '从配速8分到6分，用了整整四个月', '2024-01-22', 233, 3960), (9, 9, '城墙根下的早市', '清晨六点的西安早市烟火气十足', '2024-04-19', 154, 2480), (10, 10, '基金定投两年复盘', '定投两年收益曲线和心态变化记录', '2024-07-31', 367, 7204), (11, 11, '崂山仰口线徒步', '全程9公里，风景最好的是八水河段', '2024-11-05', 121, 2042), (12, 12, '奥本海默观后感', '三个小时完全不觉得长，声音设计太顶了', '2025-02-27', 512, 9330), (13, 13, '苏州评弹初体验', '平江路听了一场评弹，吴侬软语很治愈', '2025-05-15', 98, 1740), (14, 4, '旧书市集淘书记', '五块钱淘到一本1982年的散文集', '2025-08-08', 287, 4615), (15, 1, '桂花季citywalk路线', '满觉陇到杨梅岭一路都是桂花香', '2025-10-20', 604, 11250), (16, 14, '鼓浪屿避开人流攻略', '早上七点前上岛，全岛都是你的', '2026-01-31', 245, 5108), (17, 7, '折叠屏一年使用报告', '从尝鲜到日用，聊聊优缺点', '2026-04-17', 736, 13890), (18, 15, '郑东新区夜骑', '沿如意湖夜骑十公里，夜景值得', '2026-07-09', 67, 1290);
INSERT INTO post_topics VALUES (1, 1, 1), (2, 2, 2), (3, 3, 3), (4, 5, 4), (5, 6, 2), (6, 7, 6), (7, 8, 5), (8, 9, 1), (9, 10, 8), (10, 11, 3), (11, 12, 7), (12, 13, 1), (13, 14, 4), (14, 15, 1), (15, 16, 1), (16, 17, 6), (17, 18, 1), (18, 3, 6);
INSERT INTO comments VALUES (1, 1, 3, '2022-02-19', '茅家埠那段真的出片'), (2, 1, 9, '2022-02-20', '收藏了，周末就去'), (3, 2, 6, '2022-05-07', '椰浆少放一罐试试'), (4, 3, 11, '2022-08-24', '卡式炉记得带防风板'), (5, 5, 10, '2023-03-15', '重读的时候会做人物笔记吗'), (6, 5, 15, '2023-03-18', '第四代人的名字总能对上'), (7, 7, 2, '2023-10-11', '发热数据太实用了'), (8, 7, 4, '2023-10-13', '求游戏时长分布图'), (9, 8, 12, '2024-01-23', '配速8分真实了，是我本人'), (10, 10, 6, '2024-08-02', '定投两年收益多少个点'), (11, 11, 5, '2024-11-06', '八水河那段涨潮要小心'), (12, 12, 13, '2025-02-28', '中间高潮段落有点密'), (13, 13, 1, '2025-05-16', '评弹一定要听开篇'), (14, 14, 3, '2025-08-09', '1982年的版本品相怎么样'), (15, 15, 14, '2025-10-21', '满觉陇现在人也不少了'), (16, 16, 8, '2026-02-01', '七点的轮渡票好买吗'), (17, 17, 9, '2026-04-18', '折痕处确实容易积灰'), (18, 18, 10, '2026-07-10', '如意湖夜景一绝'), (19, 2, 4, '2022-05-08', '下次试试少盐多酸'), (20, 9, 7, '2024-04-20', '胡辣汤哪家最正宗');
INSERT INTO likes VALUES (1, 3, 1, '2022-02-19'), (2, 9, 1, '2022-02-20'), (3, 6, 2, '2022-05-07'), (4, 4, 2, '2022-05-08'), (5, 11, 3, '2022-08-24'), (6, 10, 5, '2023-03-15'), (7, 15, 5, '2023-03-18'), (8, 2, 7, '2023-10-11'), (9, 4, 7, '2023-10-13'), (10, 12, 8, '2024-01-23'), (11, 6, 10, '2024-08-02'), (12, 5, 11, '2024-11-06'), (13, 13, 12, '2025-02-28'), (14, 1, 13, '2025-05-16'), (15, 3, 14, '2025-08-09'), (16, 14, 15, '2025-10-21'), (17, 8, 16, '2026-02-01'), (18, 7, 18, '2026-07-10');
INSERT INTO follows VALUES (1, 3, 1, '2022-02-19'), (2, 9, 1, '2022-02-21'), (3, 6, 3, '2022-08-25'), (4, 11, 3, '2022-08-26'), (5, 10, 2, '2023-03-16'), (6, 15, 2, '2023-03-20'), (7, 2, 7, '2023-10-15'), (8, 4, 7, '2023-10-16'), (9, 12, 8, '2024-01-25'), (10, 6, 10, '2024-08-03'), (11, 5, 11, '2024-11-07'), (12, 13, 4, '2025-03-01'), (13, 1, 4, '2025-05-17'), (14, 14, 1, '2025-10-22'), (15, 8, 14, '2026-02-02'), (16, 10, 7, '2026-07-11');
INSERT INTO interest_groups VALUES (1, '江浙沪徒步小分队', '户外', 4620, '2022-05-16'), (2, '一人食研究所', '美食', 12800, '2022-11-03'), (3, '早起读书会', '读书', 8900, '2023-04-21'), (4, '配速7分俱乐部', '运动', 3560, '2024-02-14'), (5, '胶片摄影互勉群', '摄影', 5230, '2024-09-08'), (6, '城市咖啡馆地图', '美食', 7120, '2025-06-30');
INSERT INTO group_members VALUES (1, 1, 1, 'admin', '2022-05-16'), (2, 1, 11, 'moderator', '2024-11-08'), (3, 1, 13, 'member', '2025-09-16'), (4, 2, 3, 'admin', '2022-11-03'), (5, 2, 6, 'member', '2023-06-01'), (6, 3, 5, 'member', '2023-04-22'), (7, 3, 2, 'moderator', '2023-05-04'), (8, 3, 10, 'member', '2024-08-01'), (9, 4, 8, 'admin', '2024-02-14'), (10, 4, 12, 'member', '2025-04-23'), (11, 5, 9, 'admin', '2024-09-08'), (12, 5, 4, 'member', '2025-03-02'), (13, 6, 12, 'member', '2025-07-01'), (14, 6, 14, 'moderator', '2026-01-09');
INSERT INTO messages VALUES (1, 3, 1, '2022-02-19', '这条路线乘公交怎么过去呀', 1), (2, 1, 3, '2022-02-19', '地铁1号线转87路，终点站下车', 1), (3, 9, 1, '2022-02-22', '路线里有没有可以露营的草坪', 1), (4, 2, 7, '2023-10-16', '下一期发热横评测游戏本吗', 1), (5, 7, 2, '2023-10-17', '在准备了，大概月底发', 1), (6, 12, 8, '2024-01-24', '下周一起跑吗', 1), (7, 8, 12, '2024-01-24', '好啊，周六早上六点滨江大道', 1), (8, 6, 10, '2024-08-03', '定投的第一笔买的是什么', 1), (9, 10, 6, '2024-08-03', '沪深300指数基金', 1), (10, 13, 4, '2025-03-01', '旧书市集下个月还开吗', 1), (11, 4, 13, '2025-03-02', '开的，我到时候叫你', 1), (12, 14, 1, '2025-10-23', '桂花路线带小朋友能走吗', 0), (13, 5, 11, '2024-11-08', '仰口线要预约门票吗', 1), (14, 11, 5, '2024-11-08', '不用，直接去就行', 1), (15, 15, 10, '2026-07-12', '夜骑几点出发比较凉快', 0), (16, 8, 14, '2026-02-03', '轮渡票可以在公众号买', 0);
INSERT INTO bookmarks VALUES (1, 9, 1, '2022-02-20'), (2, 6, 10, '2024-08-02'), (3, 13, 14, '2025-03-02'), (4, 12, 8, '2024-01-24'), (5, 2, 7, '2023-10-15'), (6, 14, 15, '2025-10-23'), (7, 8, 16, '2026-02-02'), (8, 15, 18, '2026-07-12'), (9, 4, 5, '2023-03-20'), (10, 10, 12, '2025-02-28');
INSERT INTO reports VALUES (1, 5, 7, '数据来源没有标注', '2023-10-14', 'dismissed'), (2, 10, 10, '疑似推荐高风险产品', '2024-08-05', 'resolved'), (3, 6, 3, '图片盗用他人素材', '2022-08-30', 'resolved'), (4, 12, 12, '剧透未加提醒', '2025-03-01', 'dismissed'), (5, 8, 16, '包含商业推广未声明', '2026-02-04', 'pending'), (6, 1, 18, '夜骑路线安全提示不足', '2026-07-13', 'pending');
