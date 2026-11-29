-- SQLSparrow schema s0246 · 领域=社交 · naming=mixed · comments=no
-- 业务子域：读书会社群（读书会/会员/书目/共读活动/打卡/话题/回复/线下聚会/评分/换书/荐书投票）
-- >>> DDL
CREATE TABLE "读书会表" (
    club_id INTEGER PRIMARY KEY,
    club_name TEXT NOT NULL,
    city TEXT NOT NULL,
    founder TEXT NOT NULL,
    create_date TEXT NOT NULL,
    max_members INTEGER NOT NULL
);
CREATE TABLE "会员表" (
    member_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES "读书会表"(club_id),
    member_name TEXT NOT NULL,
    join_date TEXT NOT NULL,
    role TEXT NOT NULL,
    status TEXT NOT NULL,
    points INTEGER NOT NULL
);
CREATE TABLE "书目表" (
    book_id INTEGER PRIMARY KEY,
    book_title TEXT NOT NULL,
    author TEXT NOT NULL,
    publisher TEXT NOT NULL,
    pages INTEGER NOT NULL,
    category TEXT NOT NULL
);
CREATE TABLE "共读活动表" (
    activity_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES "读书会表"(club_id),
    book_id INTEGER NOT NULL REFERENCES "书目表"(book_id),
    start_date TEXT NOT NULL,
    duration_days INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "打卡表" (
    checkin_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "共读活动表"(activity_id),
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    checkin_date TEXT NOT NULL,
    word_count INTEGER NOT NULL,
    checkin_type TEXT NOT NULL
);
CREATE TABLE "话题表" (
    topic_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "共读活动表"(activity_id),
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    topic_title TEXT NOT NULL,
    launch_date TEXT NOT NULL,
    reply_count INTEGER NOT NULL,
    like_count INTEGER NOT NULL
);
CREATE TABLE "回复表" (
    reply_id INTEGER PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES "话题表"(topic_id),
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    content TEXT NOT NULL,
    reply_date TEXT NOT NULL,
    like_count INTEGER NOT NULL
);
CREATE TABLE "线下聚会表" (
    meetup_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES "读书会表"(club_id),
    meetup_date TEXT NOT NULL,
    venue TEXT NOT NULL,
    attendees INTEGER NOT NULL,
    fee_per_person REAL NOT NULL
);
CREATE TABLE "评分表" (
    rating_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "共读活动表"(activity_id),
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    score INTEGER NOT NULL,
    short_comment TEXT NOT NULL,
    rating_date TEXT NOT NULL
);
CREATE TABLE "换书表" (
    swap_id INTEGER PRIMARY KEY,
    from_member INTEGER NOT NULL REFERENCES "会员表"(member_id),
    to_member INTEGER NOT NULL REFERENCES "会员表"(member_id),
    book_id INTEGER NOT NULL REFERENCES "书目表"(book_id),
    swap_date TEXT NOT NULL,
    swap_status TEXT NOT NULL
);
CREATE TABLE "荐书投票表" (
    vote_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES "读书会表"(club_id),
    book_id INTEGER NOT NULL REFERENCES "书目表"(book_id),
    proposer_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    deadline TEXT NOT NULL,
    yes_votes INTEGER NOT NULL,
    no_votes INTEGER NOT NULL,
    vote_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "读书会表" VALUES (1, '晚安书屋', '杭州', '夏栀', '2022-02-14', 60), (2, '深潜读书会', '深圳', '陈默', '2022-06-20', 100), (3, '胶囊书房', '上海', '林晚舟', '2023-03-11', 50), (4, '城南旧事读书会', '成都', '苏禾', '2023-09-08', 40), (5, '拾贝共读社', '青岛', '姜屿', '2024-04-19', 45), (6, '巷子口书友会', '长沙', '唐果', '2025-05-23', 35);
INSERT INTO "会员表" VALUES (1, 1, '夏栀', '2022-02-14', '会长', '活跃', 980), (2, 1, '阿澈', '2022-03-02', '领读人', '活跃', 640), (3, 1, '慢速快递', '2022-05-18', '普通会员', '潜水', 210), (4, 1, '乌桕', '2022-08-09', '记录员', '活跃', 505), (5, 2, '陈默', '2022-06-20', '会长', '活跃', 1120), (6, 2, '北纬二十五', '2022-07-15', '领读人', '活跃', 730), (7, 2, '一杯美式', '2022-10-01', '普通会员', '已退出', 180), (8, 3, '林晚舟', '2023-03-11', '会长', '活跃', 860), (9, 3, '栗子酥', '2023-04-25', '普通会员', '活跃', 390), (10, 3, '海上生明月', '2023-07-30', '领读人', '潜水', 445), (11, 4, '苏禾', '2023-09-08', '会长', '活跃', 670), (12, 4, '阿枣', '2023-12-12', '普通会员', '活跃', 260), (13, 5, '姜屿', '2024-04-19', '会长', '活跃', 540), (14, 6, '唐果', '2025-05-23', '会长', '活跃', 320);
INSERT INTO "书目表" VALUES (1, '百年孤独', '加西亚·马尔克斯', '南海出版公司', 415, '外国文学'), (2, '红楼梦', '曹雪芹', '人民文学出版社', 1200, '中国古典'), (3, '三体', '刘慈欣', '重庆出版社', 302, '科幻'), (4, '活着', '余华', '作家出版社', 191, '当代文学'), (5, '万历十五年', '黄仁宇', '生活·读书·新知三联书店', 320, '历史'), (6, '月亮与六便士', '毛姆', '上海译文出版社', 308, '外国文学'), (7, '围城', '钱锺书', '人民文学出版社', 359, '当代文学'), (8, '沙丘', '弗兰克·赫伯特', '江苏凤凰文艺出版社', 704, '科幻'), (9, '乡土中国', '费孝通', '北京大学出版社', 176, '社会学'), (10, '白鹿原', '陈忠实', '人民文学出版社', 663, '当代文学');
INSERT INTO "共读活动表" VALUES (1, 1, 1, '2022-04-06', 30, '已完结'), (2, 1, 2, '2022-09-05', 60, '已完结'), (3, 2, 3, '2023-05-08', 21, '已完结'), (4, 3, 6, '2023-08-14', 28, '已完结'), (5, 4, 9, '2024-03-18', 14, '已完结'), (6, 2, 8, '2024-10-14', 45, '已完结'), (7, 5, 5, '2025-06-09', 21, '共读中'), (8, 6, 4, '2026-03-02', 14, '报名中'), (9, 3, 7, '2026-11-09', 21, '共读中');
INSERT INTO "打卡表" VALUES (1, 1, 1, '2022-04-08', 1200, '章节笔记'), (2, 1, 2, '2022-04-09', 850, '读后感'), (3, 1, 3, '2022-04-10', 300, '金句摘抄'), (4, 1, 4, '2022-04-11', 950, '章节笔记'), (5, 2, 1, '2022-09-20', 1500, '读后感'), (6, 2, 4, '2022-10-05', 800, '章节笔记'), (7, 3, 5, '2023-05-12', 1100, '章节笔记'), (8, 3, 6, '2023-05-15', 760, '读后感'), (9, 4, 8, '2023-08-20', 680, '金句摘抄'), (10, 5, 11, '2024-03-25', 900, '章节笔记'), (11, 6, 5, '2024-11-03', 1300, '读后感'), (12, 8, 14, '2026-03-04', 220, '金句摘抄');
INSERT INTO "话题表" VALUES (1, 1, 2, '布恩迪亚家族的名字到底怎么记', '2022-04-12', 15, 86), (2, 1, 1, '马尔克斯的魔幻和现实边界在哪', '2022-04-19', 9, 54), (3, 2, 4, '红楼梦前八十回和后四十回的落差', '2022-09-28', 21, 130), (4, 3, 6, '三体的黑暗森林法则你信吗', '2023-05-20', 18, 105), (5, 4, 8, '毛姆笔下的理想主义是逃避吗', '2023-08-22', 7, 41), (6, 5, 11, '乡土中国的差序格局过时了吗', '2024-03-26', 12, 63), (7, 6, 5, '沙丘的生态隐喻读起来像纪录片', '2024-11-10', 6, 38), (8, 8, 14, '活着的苦难叙事会不会太刻意', '2026-03-06', 3, 12);
INSERT INTO "回复表" VALUES (1, 1, 1, '先记辈分再记名字，画个族谱图就顺了', '2022-04-12', 22), (2, 1, 3, '我是直接跳过名字抓情节，看完再看人物表', '2022-04-13', 8), (3, 2, 4, '魔幻是外壳，拉美史才是内核', '2022-04-20', 15), (4, 3, 5, '落差是叙事者换成续写者的原因', '2022-09-29', 31), (5, 3, 6, '程高本也有可读性，别一棍子打死', '2022-09-30', 12), (6, 4, 5, '信不信不重要，推演自洽就很吓人', '2023-05-21', 26), (7, 5, 10, '他不是逃避，是付不起月亮的代价', '2023-08-23', 9), (8, 6, 12, '差序格局在家族群里还活着', '2024-03-27', 18), (9, 7, 13, '沙漠生态那章确实硬核', '2024-11-11', 5), (10, 8, 14, '刻意，但余华就是要你痛', '2026-03-06', 2);
INSERT INTO "线下聚会表" VALUES (1, 1, '2022-05-15', '杭州拱墅运河书局', 18, 45), (2, 2, '2023-06-10', '深圳南山时间咖啡馆', 26, 58), (3, 3, '2023-09-17', '上海静安图书馆自修室', 15, 30), (4, 4, '2024-04-21', '成都玉林老茶馆', 12, 35), (5, 5, '2025-07-06', '青岛八大关海滨野读会', 10, 25), (6, 1, '2025-12-20', '杭州滨江钟书阁', 22, 50);
INSERT INTO "评分表" VALUES (1, 1, 1, 9, '叙事像潮水，读完被卷走', '2022-05-06'), (2, 1, 2, 10, '重读依然震撼', '2022-05-06'), (3, 1, 4, 8, '人名劝退但值得', '2022-05-07'), (4, 2, 1, 10, '常读常新的百科全书', '2022-11-05'), (5, 3, 5, 9, '想象力的天花板', '2023-06-02'), (6, 4, 8, 7, '月亮与六便士，全都要?', '2023-09-11'), (7, 5, 11, 8, '小书大格局', '2024-04-08'), (8, 6, 5, 6, '设定宏大节奏偏慢', '2024-12-02'), (9, 7, 13, 9, '万历十五年是历史写作范本', '2025-07-01'), (10, 4, 9, 8, '六便士捡得心安理得也挺好', '2023-09-11');
INSERT INTO "换书表" VALUES (1, 1, 9, 6, '2023-04-15', '已完成'), (2, 2, 10, 1, '2023-10-08', '已完成'), (3, 5, 11, 5, '2024-05-20', '已完成'), (4, 4, 12, 9, '2024-09-14', '待确认'), (5, 6, 13, 2, '2025-03-30', '已取消'), (6, 3, 8, 9, '2025-08-18', '已完成');
INSERT INTO "荐书投票表" VALUES (1, 1, 7, 2, '2023-01-10', 24, 3, '已通过'), (2, 2, 9, 6, '2023-11-05', 31, 8, '已通过'), (3, 3, 8, 10, '2024-01-20', 12, 15, '已否决'), (4, 4, 10, 12, '2024-06-11', 9, 2, '已通过'), (5, 5, 3, 13, '2025-02-17', 14, 6, '已通过'), (6, 6, 2, 14, '2025-08-09', 11, 9, '进行中'), (7, 1, 9, 1, '2026-01-15', 7, 4, '进行中');
