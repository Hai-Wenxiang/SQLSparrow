-- SQLSparrow schema s0576 · 领域=社交 · naming=mixed · comments=no
-- 子域=线上自习室与打卡监督社群（自习打卡/监督结对/契约金挑战/时长排行/代打卡举报）
-- >>> DDL
CREATE TABLE "用户表" (
    user_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    city TEXT NOT NULL,
    occupation TEXT NOT NULL,
    join_date TEXT NOT NULL,
    streak_days INTEGER NOT NULL,
    focus_score INTEGER NOT NULL
);
CREATE TABLE "自习室表" (
    room_id INTEGER PRIMARY KEY,
    room_name TEXT NOT NULL,
    theme TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    is_premium TEXT NOT NULL,
    created_date TEXT NOT NULL,
    room_status TEXT NOT NULL
);
CREATE TABLE "打卡表" (
    checkin_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    room_id INTEGER NOT NULL REFERENCES "自习室表"(room_id),
    checkin_date TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    focus_rating TEXT NOT NULL
);
CREATE TABLE "监督结对表" (
    pair_id INTEGER PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    learner_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    supervision_mode TEXT NOT NULL,
    pair_status TEXT NOT NULL
);
CREATE TABLE "挑战活动表" (
    challenge_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    challenge_type TEXT NOT NULL,
    entry_fee REAL NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    challenge_status TEXT NOT NULL
);
CREATE TABLE "参与表" (
    entry_id INTEGER PRIMARY KEY,
    challenge_id INTEGER NOT NULL REFERENCES "挑战活动表"(challenge_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    join_date TEXT NOT NULL,
    completed_days INTEGER NOT NULL,
    entry_status TEXT NOT NULL
);
CREATE TABLE "契约金流水表" (
    fund_id INTEGER PRIMARY KEY,
    entry_id INTEGER NOT NULL REFERENCES "参与表"(entry_id),
    flow_type TEXT NOT NULL,
    amount REAL NOT NULL,
    flow_date TEXT NOT NULL
);
CREATE TABLE "勋章表" (
    medal_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    medal_name TEXT NOT NULL,
    award_date TEXT NOT NULL,
    medal_level TEXT NOT NULL
);
CREATE TABLE "动态表" (
    post_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    room_id INTEGER NOT NULL REFERENCES "自习室表"(room_id),
    post_type TEXT NOT NULL,
    post_date TEXT NOT NULL,
    likes_count INTEGER NOT NULL
);
CREATE TABLE "举报表" (
    report_id INTEGER PRIMARY KEY,
    reporter_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    target_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    report_reason TEXT NOT NULL,
    report_date TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "用户表" VALUES (1, '凌晨四点的猫', '杭州', '考研党', '2024-09-03', 47, 92), (2, '一页书', '成都', '在职备考', '2023-03-15', 120, 88), (3, '番茄不加糖', '北京', '大学生', '2024-06-20', 35, 76), (4, '上岸密码666', '武汉', '考公党', '2023-11-11', 210, 95), (5, '深海鱼丸', '广州', '职业资格', '2025-01-08', 12, 64), (6, '静音模式', '南京', '考研党', '2024-03-02', 86, 90), (7, '平板撑选手', '西安', '在职备考', '2025-04-19', 8, 58), (8, '星夜赶路人', '上海', '大学生', '2023-07-26', 158, 84), (9, '脆皮鸭学士', '长沙', '考研党', '2025-08-30', 3, 45), (10, '墨水瓶盖', '重庆', '职业资格', '2024-11-05', 29, 71), (11, '南山拾穗', '苏州', '考公党', '2025-02-14', 66, 87), (12, '早八幸存者', '天津', '大学生', '2025-06-21', 19, 62);
INSERT INTO "自习室表" VALUES (1, '云端静音舱', '深夜安静房', 60, '是', '2023-05-01', '开放'), (2, '上岸自习营', '考研上岸', 80, '是', '2023-09-10', '满员'), (3, '晨光早起房', '早起鸟', 45, '否', '2024-02-18', '开放'), (4, '法考啃书屋', '法考必过', 30, '否', '2024-08-22', '开放'), (5, '周末冲刺馆', '考前冲刺', 50, '是', '2025-05-06', '休息中');
INSERT INTO "打卡表" VALUES (1, 1, 2, '2025-03-02', 180, 'A'), (2, 1, 2, '2025-03-03', 210, 'A'), (3, 1, 1, '2025-03-05', 150, 'B'), (4, 2, 1, '2025-03-02', 240, 'A'), (5, 2, 1, '2025-03-08', 195, 'A'), (6, 2, 1, '2025-03-15', 120, 'B'), (7, 3, 3, '2025-03-04', 90, 'C'), (8, 3, 3, '2025-03-06', 75, 'D'), (9, 4, 2, '2025-03-02', 300, 'A'), (10, 4, 2, '2025-03-09', 280, 'A'), (11, 4, 5, '2025-03-16', 260, 'A'), (12, 5, 4, '2025-03-03', 100, 'C'), (13, 5, 4, '2025-03-10', 85, 'D'), (14, 6, 2, '2025-03-05', 220, 'A'), (15, 6, 1, '2025-03-12', 180, 'B'), (16, 7, 3, '2025-03-07', 60, 'D'), (17, 8, 1, '2025-03-04', 200, 'A'), (18, 8, 5, '2025-03-11', 170, 'B'), (19, 6, 2, '2026-06-10', 200, 'A'), (20, 1, 2, '2026-06-11', 190, 'A');
INSERT INTO "监督结对表" VALUES (1, 2, 1, '2025-03-01', '2025-04-01', '铁面监督', '已期满'), (2, 4, 5, '2025-03-02', '2025-04-02', '连坐惩罚', '中途解除'), (3, 6, 3, '2025-03-03', '2025-04-03', '温和提醒', '已期满'), (4, 8, 7, '2025-03-05', '2025-04-05', '铁面监督', '生效中'), (5, 11, 9, '2025-03-06', '2025-04-06', '温和提醒', '生效中'), (6, 1, 12, '2025-03-08', '2025-04-08', '连坐惩罚', '生效中'), (7, 10, 7, '2025-02-01', '2025-03-01', '温和提醒', '中途解除'), (8, 4, 10, '2025-03-10', '2025-04-10', '铁面监督', '生效中');
INSERT INTO "挑战活动表" VALUES (1, '21天早起挑战·春季场', '21天早起', 50.0, '2025-03-01', '2025-03-21', '已结算'), (2, '百小时冲刺·法考特训', '百小时冲刺', 99.0, '2025-03-05', '2025-05-05', '进行中'), (3, '考前30天·全职冲刺', '考前30天', 199.0, '2025-03-10', '2025-04-09', '进行中'), (4, '全勤马拉松·60天', '全勤马拉松', 66.0, '2025-04-01', '2025-05-30', '招募中'), (5, '21天早起挑战·冬季场', '21天早起', 50.0, '2025-12-01', '2025-12-21', '已结算');
INSERT INTO "参与表" VALUES (1, 1, 1, '2025-02-26', 21, '达成'), (2, 1, 3, '2025-02-27', 15, '失败'), (3, 1, 7, '2025-02-28', 9, '失败'), (4, 1, 12, '2025-02-27', 21, '达成'), (5, 2, 5, '2025-03-02', 40, '进行中'), (6, 2, 10, '2025-03-03', 35, '进行中'), (7, 3, 1, '2025-03-08', 18, '进行中'), (8, 3, 6, '2025-03-09', 20, '进行中'), (9, 3, 9, '2025-03-10', 5, '已退款'), (10, 4, 11, '2025-03-20', 0, '进行中'), (11, 5, 2, '2025-11-25', 21, '达成'), (12, 5, 4, '2025-11-26', 21, '达成');
INSERT INTO "契约金流水表" VALUES (1, 1, '入金', 50.0, '2025-02-26'), (2, 1, '达成返现', 65.0, '2025-03-22'), (3, 2, '入金', 50.0, '2025-02-27'), (4, 2, '失败没收', 50.0, '2025-03-22'), (5, 3, '入金', 50.0, '2025-02-28'), (6, 3, '失败没收', 50.0, '2025-03-22'), (7, 4, '入金', 50.0, '2025-02-27'), (8, 4, '达成返现', 65.0, '2025-03-22'), (9, 9, '入金', 199.0, '2025-03-10'), (10, 9, '退款', 199.0, '2025-03-12'), (11, 11, '入金', 50.0, '2025-11-25'), (12, 11, '达成返现', 65.0, '2025-12-22');
INSERT INTO "勋章表" VALUES (1, 1, '早起鸟', '2025-03-22', '银'), (2, 4, '早起鸟', '2025-03-22', '金'), (3, 12, '早起鸟', '2025-03-22', '铜'), (4, 2, '早起鸟', '2025-12-22', '金'), (5, 4, '早起鸟', '2025-12-22', '金'), (6, 2, '监督达人', '2025-04-05', '银'), (7, 4, '监督达人', '2025-05-02', '金'), (8, 8, '全勤之星', '2025-01-15', '金'), (9, 6, '冲刺王', '2025-03-19', '铜'), (10, 11, '早起鸟', '2025-04-01', '铜'), (11, 4, '冲刺王', '2026-01-20', '金');
INSERT INTO "动态表" VALUES (1, 1, 2, '打卡心得', '2025-03-03', 86), (2, 2, 1, '成果晒图', '2025-03-09', 132), (3, 3, 3, '求助提问', '2025-03-04', 15), (4, 4, 2, '打卡心得', '2025-03-10', 210), (5, 5, 4, '求助提问', '2025-03-11', 8), (6, 6, 2, '招募监督', '2025-03-06', 34), (7, 7, 3, '打卡心得', '2025-03-08', 5), (8, 8, 1, '成果晒图', '2025-03-05', 178), (9, 9, 2, '求助提问', '2025-03-15', 21), (10, 10, 4, '招募监督', '2025-03-12', 12), (11, 11, 3, '打卡心得', '2025-03-20', 47), (12, 12, 5, '成果晒图', '2025-03-18', 66);
INSERT INTO "举报表" VALUES (1, 4, 9, '代打卡', '2025-03-16', '已封禁'), (2, 6, 7, '刷时长', '2025-03-09', '已警告'), (3, 2, 5, '广告骚扰', '2025-03-12', '证据不足'), (4, 11, 7, '刷时长', '2025-03-18', '待处理'), (5, 8, 9, '辱骂', '2025-03-17', '已警告'), (6, 1, 10, '代打卡', '2025-03-20', '待处理');
