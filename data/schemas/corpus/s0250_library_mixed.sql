-- SQLSparrow schema s0250 · 领域=图书馆 · naming=mixed · comments=no
-- 业务子域：经典阅读推广（经典书目/推广活动/参与读者/阅读打卡/借阅榜单）
-- >>> DDL
CREATE TABLE "经典书目表" (
    classic_id INTEGER PRIMARY KEY,
    书名 TEXT NOT NULL,
    作者 TEXT NOT NULL,
    category TEXT NOT NULL,
    era TEXT NOT NULL,
    pages INTEGER NOT NULL,
    copies INTEGER NOT NULL
);
CREATE TABLE "推广活动表" (
    activity_id INTEGER PRIMARY KEY,
    classic_id INTEGER NOT NULL REFERENCES "经典书目表"(classic_id),
    activity_name TEXT NOT NULL,
    activity_type TEXT NOT NULL,
    activity_date TEXT NOT NULL,
    venue TEXT NOT NULL,
    signup_limit INTEGER NOT NULL,
    signup_count INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "参与读者表" (
    record_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "推广活动表"(activity_id),
    reader_name TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    signup_date TEXT NOT NULL,
    attended TEXT NOT NULL,
    feedback_score REAL
);
CREATE TABLE "阅读打卡表" (
    log_id INTEGER PRIMARY KEY,
    reader_name TEXT NOT NULL,
    classic_id INTEGER NOT NULL REFERENCES "经典书目表"(classic_id),
    log_date TEXT NOT NULL,
    reading_minutes INTEGER NOT NULL,
    note_words INTEGER NOT NULL
);
CREATE TABLE "借阅榜单表" (
    rank_id INTEGER PRIMARY KEY,
    classic_id INTEGER NOT NULL REFERENCES "经典书目表"(classic_id),
    stat_month TEXT NOT NULL,
    borrow_count INTEGER NOT NULL,
    avg_rating REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO "经典书目表" VALUES (1, '红楼梦', '曹雪芹', '中国古典', '清代', 1200, 12), (2, '西游记', '吴承恩', '中国古典', '明代', 860, 10), (3, '论语', '孔子弟子及再传弟子', '诸子百家', '春秋战国', 260, 15), (4, '唐诗三百首', '蘅塘退士编选', '唐诗宋词', '清代', 420, 18), (5, '呐喊', '鲁迅', '红色经典', '近代', 240, 9), (6, '钢铁是怎样炼成的', '奥斯特洛夫斯基', '红色经典', '苏联时期', 438, 8), (7, '简·爱', '夏洛蒂·勃朗特', '外国经典', '维多利亚时代', 560, 11), (8, '老人与海', '海明威', '外国经典', '现代', 132, 14);
INSERT INTO "推广活动表" VALUES (1, 1, '《红楼梦》人物关系导读讲座', '名著导读讲座', '2022-04-23', '一号报告厅', 120, 118, '已结束'), (2, 4, '春日经典诵读会', '经典诵读会', '2022-09-10', '庭院朗读角', 60, 55, '已结束'), (3, 5, '鲁迅作品读书征文', '读书征文', '2023-05-18', '线上征集', 200, 176, '已结束'), (4, 7, '《简·爱》观影分享会', '观影分享会', '2023-11-05', '多媒体厅', 80, 74, '已结束'), (5, 3, '亲子共读《论语》', '亲子共读', '2024-04-20', '少儿馆活动室', 40, 38, '已结束'), (6, 2, '《西游记》整本书阅读讲座', '名著导读讲座', '2024-10-13', '一号报告厅', 150, 132, '已结束'), (7, 8, '海明威短篇共读周', '经典诵读会', '2025-06-21', '庭院朗读角', 50, 49, '已结束'), (8, 4, '中秋诗词之夜', '经典诵读会', '2026-12-05', '庭院朗读角', 70, 68, '报名中'), (9, 3, '《论语》晨读营', '经典诵读会', '2026-11-09', '庭院朗读角', 45, 44, '进行中');
INSERT INTO "参与读者表" VALUES (1, 1, '钱进', '在职青年', '2022-04-01', '是', 4.5), (2, 1, '吴亚男', '退休读者', '2022-04-02', '是', 5.0), (3, 1, '郑楚楚', '学生', '2022-04-05', '否', NULL), (4, 2, '冯书瑶', '学生', '2022-08-25', '是', 4.0), (5, 2, '高翔宇', '亲子家庭', '2022-08-30', '是', 4.8), (6, 3, '许诺言', '学生', '2023-04-10', '是', 4.2), (7, 3, '沈佳音', '在职青年', '2023-04-28', '是', 3.9), (8, 4, '曹心怡', '在职青年', '2023-10-12', '是', 4.6), (9, 5, '卢小满', '亲子家庭', '2024-03-15', '是', 4.9), (10, 5, '丁一诺', '亲子家庭', '2024-03-22', '是', 4.7), (11, 6, '裴少卿', '学生', '2024-09-20', '是', 4.1), (12, 7, '邹晴岚', '退休读者', '2025-05-25', '是', 4.4), (13, 8, '韦梦祺', '在职青年', '2026-11-02', '是', 4.3), (14, 9, '孟繁星', '学生', '2026-11-08', '是', 4.6);
INSERT INTO "阅读打卡表" VALUES (1, '钱进', 1, '2022-05-03', 45, 320), (2, '钱进', 1, '2022-05-04', 30, 150), (3, '吴亚男', 4, '2022-09-20', 60, 410), (4, '许诺言', 5, '2023-06-01', 40, 260), (5, '沈佳音', 7, '2023-11-20', 35, 180), (6, '曹心怡', 7, '2023-11-21', 50, 220), (7, '卢小满', 3, '2024-05-06', 25, 90), (8, '裴少卿', 2, '2024-11-10', 55, 300), (9, '裴少卿', 2, '2024-11-11', 60, 350), (10, '邹晴岚', 8, '2025-07-05', 30, 130), (11, '韦梦祺', 4, '2026-10-20', 45, 200), (12, '孟繁星', 3, '2026-11-12', 40, 240);
INSERT INTO "借阅榜单表" VALUES (1, 1, '2024-04', 26, 4.6), (2, 2, '2024-04', 18, 4.4), (3, 3, '2024-10', 21, 4.5), (4, 4, '2025-03', 24, 4.7), (5, 5, '2025-05', 15, 4.3), (6, 6, '2025-09', 9, 4.0), (7, 7, '2025-11', 14, 4.5), (8, 8, '2026-02', 17, 4.6), (9, 1, '2026-04', 23, 4.8), (10, 4, '2026-08', 20, 4.5);
