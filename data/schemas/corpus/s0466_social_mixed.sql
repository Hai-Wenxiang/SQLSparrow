-- SQLSparrow schema s0466 · 领域=社交 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "飞盘会员表" (
    member_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    gender TEXT NOT NULL,
    city TEXT NOT NULL,
    join_date TEXT NOT NULL,
    skill_level TEXT NOT NULL,
    owned_discs INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE "场地表" (
    venue_id INTEGER PRIMARY KEY,
    venue_name TEXT NOT NULL,
    district TEXT NOT NULL,
    field_type TEXT NOT NULL,
    hourly_price REAL NOT NULL,
    light_available TEXT NOT NULL
);
CREATE TABLE "活动局表" (
    game_id INTEGER PRIMARY KEY,
    organizer_id INTEGER NOT NULL REFERENCES "飞盘会员表"(member_id),
    venue_id INTEGER NOT NULL REFERENCES "场地表"(venue_id),
    game_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    fee REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "报名表" (
    signup_id INTEGER PRIMARY KEY,
    game_id INTEGER NOT NULL REFERENCES "活动局表"(game_id),
    member_id INTEGER NOT NULL REFERENCES "飞盘会员表"(member_id),
    signup_date TEXT NOT NULL,
    fee_paid REAL NOT NULL,
    attend_status TEXT NOT NULL
);
CREATE TABLE "装备租借表" (
    rental_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES "飞盘会员表"(member_id),
    gear_name TEXT NOT NULL,
    gear_type TEXT NOT NULL,
    rent_date TEXT NOT NULL,
    return_date TEXT,
    deposit REAL NOT NULL,
    rent_status TEXT NOT NULL
);
CREATE TABLE "比赛成绩表" (
    result_id INTEGER PRIMARY KEY,
    game_id INTEGER NOT NULL REFERENCES "活动局表"(game_id),
    team_a_name TEXT NOT NULL,
    team_b_name TEXT NOT NULL,
    team_a_score INTEGER NOT NULL,
    team_b_score INTEGER NOT NULL,
    mvp_member_id INTEGER NOT NULL REFERENCES "飞盘会员表"(member_id),
    record_note TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "飞盘会员表" VALUES (1, '谢临风', '男', '杭州', '2022-04-16', '资深', 4), (2, '蔡宛瑜', '女', '杭州', '2022-06-08', '进阶', 2), (3, '柴昊东', '男', '宁波', '2022-09-21', '资深', 6), (4, '麦嘉倩', '女', '杭州', '2023-03-12', '新手', 1), (5, '童一鸣', '男', '上海', '2023-05-30', '进阶', 3), (6, '阚清悦', '女', '苏州', '2023-08-19', '新手', 0), (7, '尹浩宇', '男', '杭州', '2023-11-05', '进阶', 2), (8, '荀依诺', '女', '绍兴', '2024-02-27', '新手', 1), (9, '项子睿', '男', '上海', '2024-05-14', '资深', 5), (10, '闵思甜', '女', '杭州', '2024-09-02', '进阶', 2), (11, '岑致远', '男', '宁波', '2025-03-23', '新手', 0), (12, '蔺秋实', '男', '绍兴', '2025-06-17', '进阶', 1), (13, '席语桐', '女', '苏州', '2025-10-09', '新手', 0), (14, '麻晓峰', '男', '杭州', '2022-03-05', '教练', 8);
INSERT INTO "场地表" VALUES (1, '滨江闻涛路草坪', '杭州滨江区', '天然草坪', 240.00, '有'), (2, '奥体外围运动场', '杭州萧山区', '人造草', 320.00, '有'), (3, '黄龙体育中心内场', '杭州西湖区', '人造草', 400.00, '有'), (4, '鄞州公园足球场', '宁波鄞州区', '天然草坪', 260.00, '无'), (5, '金鸡湖畔运动公园', '苏州工业园区', '人造草', 300.00, '有'), (6, '星空室内运动馆', '绍兴越城区', '室内运动馆', 350.00, '有');
INSERT INTO "活动局表" VALUES (1, 14, 1, '2022-05-15', '09:00', 24, 40.00, '已成局'), (2, 1, 1, '2022-08-20', '09:00', 20, 40.00, '已成局'), (3, 3, 4, '2022-11-12', '14:00', 18, 35.00, '已成局'), (4, 2, 2, '2023-04-22', '09:00', 22, 45.00, '已成局'), (5, 9, 5, '2023-07-08', '16:00', 24, 50.00, '已取消'), (6, 14, 3, '2023-10-14', '09:00', 24, 60.00, '已成局'), (7, 5, 6, '2024-03-16', '19:00', 16, 55.00, '已成局'), (8, 10, 2, '2024-06-29', '09:00', 20, 45.00, '已成局'), (9, 14, 1, '2024-12-07', '13:00', 24, 40.00, '已成局'), (10, 7, 3, '2025-05-24', '09:00', 24, 60.00, '报名中'), (11, 12, 6, '2025-11-15', '19:00', 16, 55.00, '已成局'), (12, 14, 1, '2026-04-11', '09:00', 24, 45.00, '报名中');
INSERT INTO "报名表" VALUES (1, 1, 1, '2022-05-02', 40.00, '已到场'), (2, 1, 2, '2022-05-03', 40.00, '已到场'), (3, 1, 3, '2022-05-05', 40.00, '已请假'), (4, 2, 2, '2022-08-01', 40.00, '已到场'), (5, 2, 4, '2022-08-03', 40.00, '未到场'), (6, 3, 6, '2022-10-30', 35.00, '已到场'), (7, 3, 4, '2022-11-01', 35.00, '已到场'), (8, 4, 7, '2023-04-10', 45.00, '已到场'), (9, 4, 10, '2023-04-12', 45.00, '已到场'), (10, 6, 5, '2023-09-28', 60.00, '已到场'), (11, 6, 9, '2023-10-02', 60.00, '已到场'), (12, 8, 11, '2024-06-15', 45.00, '已到场'), (13, 8, 13, '2024-06-18', 45.00, '未到场'), (14, 9, 3, '2024-11-20', 40.00, '已到场'), (15, 9, 12, '2024-11-22', 40.00, '已请假'), (16, 11, 8, '2025-10-30', 55.00, '已到场'), (17, 10, 13, '2025-05-06', 60.00, '已报名'), (18, 12, 6, '2026-03-20', 45.00, '已报名');
INSERT INTO "装备租借表" VALUES (1, 4, '竞速盘 U Nova', '比赛盘', '2023-04-22', '2023-04-22', 50.00, '已归还'), (2, 6, 'Discraft Ultra-Star', '比赛盘', '2022-11-12', '2022-11-12', 50.00, '已归还'), (3, 11, 'Yikun 911', '训练盘', '2024-06-29', '2024-07-02', 40.00, '已归还'), (4, 13, 'GripPro防滑手套', '手套', '2025-05-24', '2025-05-24', 20.00, '已归还'), (5, 8, '运动护膝M码', '护膝', '2025-11-15', NULL, 30.00, '未归还'), (6, 2, '足球钉鞋43码', '钉鞋', '2022-08-20', '2022-08-20', 30.00, '已归还'), (7, 12, 'Yikun 901', '训练盘', '2024-12-07', '2025-01-10', 40.00, '逾期未还'), (8, 5, 'Innova Pulsar', '比赛盘', '2023-10-14', '2023-10-14', 50.00, '已归还');
INSERT INTO "比赛成绩表" VALUES (1, 1, '临风队', '宛瑜队', 15, 12, 1, '顺风局，最后几分连续长传得分'), (2, 2, '宛瑜队', '嘉倩队', 15, 9, 2, '新手局教学赛，攻防转换偏慢'), (3, 3, '清悦队', '嘉倩队', 13, 15, 4, '逆风翻盘局，决胜分靠跨场长传'), (4, 4, '浩宇队', '思甜队', 15, 11, 7, '横穿得分率高，失误控制在个位数'), (5, 6, '一鸣队', '子睿队', 15, 13, 9, '双方比分咬到14平，加时两分取胜'), (6, 9, '昊东队', '秋实队', 15, 8, 3, '冬训友谊赛，重点练了竖排战术');
