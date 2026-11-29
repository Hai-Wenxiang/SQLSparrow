-- SQLSparrow schema s0296 · 领域=社交 · naming=mixed · comments=no
-- 业务子域：明星粉丝应援打投（应援站组织/站员分工/打榜任务与打投记录/集资应援/应援物制作发放/线下活动/贡献积分与月度排行/违规举报）
-- >>> DDL
CREATE TABLE "明星表" (
    star_id INTEGER PRIMARY KEY,
    star_name TEXT NOT NULL,
    agency TEXT NOT NULL,
    debut_year INTEGER NOT NULL,
    star_type TEXT NOT NULL
);
CREATE TABLE "应援站表" (
    station_id INTEGER PRIMARY KEY,
    star_id INTEGER NOT NULL REFERENCES "明星表"(star_id),
    station_name TEXT NOT NULL,
    leader TEXT NOT NULL,
    founded_date TEXT NOT NULL,
    station_level TEXT NOT NULL,
    member_count INTEGER NOT NULL
);
CREATE TABLE "站员表" (
    member_id INTEGER PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES "应援站表"(station_id),
    fan_nickname TEXT NOT NULL,
    join_date TEXT NOT NULL,
    duty TEXT NOT NULL,
    contribution_value INTEGER NOT NULL
);
CREATE TABLE "打投任务表" (
    task_id INTEGER PRIMARY KEY,
    star_id INTEGER NOT NULL REFERENCES "明星表"(star_id),
    task_name TEXT NOT NULL,
    platform TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    target_votes INTEGER NOT NULL,
    task_status TEXT NOT NULL
);
CREATE TABLE "打投记录表" (
    record_id INTEGER PRIMARY KEY,
    task_id INTEGER NOT NULL REFERENCES "打投任务表"(task_id),
    member_id INTEGER NOT NULL REFERENCES "站员表"(member_id),
    vote_count INTEGER NOT NULL,
    vote_date TEXT NOT NULL,
    channel TEXT NOT NULL
);
CREATE TABLE "集资项目表" (
    project_id INTEGER PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES "应援站表"(station_id),
    project_name TEXT NOT NULL,
    purpose TEXT NOT NULL,
    goal_amount REAL NOT NULL,
    raised_amount REAL NOT NULL,
    funding_status TEXT NOT NULL
);
CREATE TABLE "集资明细表" (
    detail_id INTEGER PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES "集资项目表"(project_id),
    member_id INTEGER NOT NULL REFERENCES "站员表"(member_id),
    amount REAL NOT NULL,
    fund_date TEXT NOT NULL,
    anonymous TEXT NOT NULL
);
CREATE TABLE "线下活动表" (
    activity_id INTEGER PRIMARY KEY,
    star_id INTEGER NOT NULL REFERENCES "明星表"(star_id),
    activity_name TEXT NOT NULL,
    city TEXT NOT NULL,
    activity_date TEXT NOT NULL,
    budget REAL NOT NULL,
    activity_status TEXT NOT NULL
);
CREATE TABLE "应援物表" (
    item_id INTEGER PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES "应援站表"(station_id),
    item_name TEXT NOT NULL,
    item_type TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unit_cost REAL NOT NULL,
    item_status TEXT NOT NULL
);
CREATE TABLE "发放记录表" (
    dist_id INTEGER PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES "应援物表"(item_id),
    activity_id INTEGER REFERENCES "线下活动表"(activity_id),
    distribute_date TEXT NOT NULL,
    distribute_count INTEGER NOT NULL,
    receiver TEXT NOT NULL
);
CREATE TABLE "活动签到表" (
    checkin_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "线下活动表"(activity_id),
    member_id INTEGER NOT NULL REFERENCES "站员表"(member_id),
    checkin_time TEXT NOT NULL,
    serve_hours REAL NOT NULL,
    role TEXT NOT NULL
);
CREATE TABLE "贡献积分表" (
    log_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES "站员表"(member_id),
    source TEXT NOT NULL,
    points INTEGER NOT NULL,
    log_date TEXT NOT NULL
);
CREATE TABLE "月度排行表" (
    rank_id INTEGER PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES "应援站表"(station_id),
    rank_month TEXT NOT NULL,
    station_points INTEGER NOT NULL,
    fan_rank INTEGER NOT NULL,
    reward TEXT NOT NULL
);
CREATE TABLE "违规举报表" (
    report_id INTEGER PRIMARY KEY,
    reporter_id INTEGER NOT NULL REFERENCES "站员表"(member_id),
    target_station_id INTEGER NOT NULL REFERENCES "应援站表"(station_id),
    report_type TEXT NOT NULL,
    report_date TEXT NOT NULL,
    evidence_count INTEGER NOT NULL,
    handle_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "明星表" VALUES (1, '陆星延', '星阔娱乐', 2018, '歌手'), (2, '纪云深', '声浪文化', 2020, '歌手'), (3, '温以霏', '映月传媒', 2019, '演员'), (4, '雾屿少年团', '星阔娱乐', 2021, '偶像团体'), (5, '南栀和弦', '声浪文化', 2022, '偶像团体'), (6, '洛神一号', '元极科技', 2023, '虚拟偶像');
INSERT INTO "应援站表" VALUES (1, 1, '陆星延全球后援会', '迟屿', '2021-05-20', '一级站', 3200), (2, 1, '陆星延青柠站', '纪疏影', '2022-03-14', '二级站', 860), (3, 2, '纪云深数据站', '沈渡', '2021-11-08', '一级站', 2400), (4, 3, '温以霏影迷联盟', '苏晚棠', '2022-06-30', '二级站', 1100), (5, 4, '雾屿少年团联合站', '顾南帧', '2022-09-15', '一级站', 4100), (6, 4, '雾屿小星星站', '夏栀', '2023-04-22', '二级站', 750), (7, 5, '南栀和弦音乐站', '程既明', '2023-08-11', '二级站', 920), (8, 6, '洛神一号数据阁', '甄拾', '2024-01-26', '个人站', 300);
INSERT INTO "站员表" VALUES (1, 1, '阿柠', '2021-06-01', '站长', 8600), (2, 1, '南风知我意', '2021-08-15', '数据组', 4200), (3, 1, '青柚', '2022-01-20', '美工组', 3100), (4, 2, '拿铁不加糖', '2022-04-10', '文案组', 1500), (5, 3, '深水鱼雷', '2021-12-03', '站长', 7800), (6, 3, '白鹭', '2022-02-18', '数据组', 5100), (7, 4, '晚风信箱', '2022-07-12', '站长', 3600), (8, 5, '屿舟', '2022-10-05', '站长', 9200), (9, 5, '小雾灯', '2023-01-16', '美工组', 4800), (10, 6, '栀夏', '2023-05-30', '数据组', 2200), (11, 7, '和声练习生', '2023-09-08', '站长', 2900), (12, 8, '拾光者', '2024-02-14', '站长', 1800);
INSERT INTO "打投任务表" VALUES (1, 1, '新专辑首周打榜', '网易云音乐', '2023-05-12', '2023-05-19', 500000, '已达成'), (2, 1, '生日应援数据冲刺', '微博打榜', '2024-03-01', '2024-03-10', 800000, '已达成'), (3, 2, '年度男歌手投票', '腾讯视频', '2024-11-15', '2024-12-31', 1000000, '已结束'), (4, 4, '出道两周年庆打投', '微博打榜', '2023-09-01', '2023-09-15', 1200000, '已达成'), (5, 4, '暑期档团体热度战', '腾讯视频', '2024-07-01', '2024-08-15', 2000000, '已结束'), (6, 5, '新歌音源组队打投', '网易云音乐', '2025-04-18', '2025-04-30', 600000, '进行中'), (7, 3, '剧集角色人气榜', '微博打榜', '2025-09-05', '2025-09-20', 450000, '中止'), (8, 6, '虚拟偶像人气周赛', '抖音挑战赛', '2026-02-01', '2026-02-28', 300000, '进行中');
INSERT INTO "打投记录表" VALUES (1, 1, 2, 56000, '2023-05-13', '组队打投'), (2, 1, 3, 38000, '2023-05-14', '手动打投'), (3, 2, 1, 120000, '2024-03-05', '组队打投'), (4, 2, 4, 45000, '2024-03-07', '手动打投'), (5, 3, 6, 210000, '2024-11-20', '代投平台'), (6, 3, 5, 180000, '2024-12-02', '组队打投'), (7, 4, 8, 260000, '2023-09-03', '组队打投'), (8, 4, 9, 150000, '2023-09-08', '手动打投'), (9, 5, 9, 300000, '2024-07-12', '组队打投'), (10, 5, 10, 90000, '2024-07-20', '代投平台'), (11, 6, 11, 85000, '2025-04-20', '手动打投'), (12, 6, 6, 76000, '2025-04-25', '组队打投'), (13, 7, 7, 30000, '2025-09-08', '手动打投'), (14, 8, 12, 52000, '2026-02-10', '代投平台');
INSERT INTO "集资项目表" VALUES (1, 1, '陆星延2024生日地铁广告', '生日应援', 150000, 168000, '已结算'), (2, 3, '纪云深新专团购打榜', '专辑打榜', 200000, 232000, '已结算'), (3, 5, '雾屿两周年灯光秀', '广告投放', 260000, 265000, '已结算'), (4, 4, '温以霏新剧开屏广告', '广告投放', 120000, 98000, '已停止'), (5, 6, '雾屿山区图书角', '公益应援', 60000, 73000, '已结算'), (6, 7, '南栀新歌打投基金', '专辑打榜', 80000, 52000, '募集中'), (7, 8, '洛神一周年展台', '周边制作', 45000, 45000, '已达标'), (8, 1, '陆星延巡演花墙', '周边制作', 100000, 116000, '募集中');
INSERT INTO "集资明细表" VALUES (1, 1, 1, 2000, '2024-01-15', '否'), (2, 1, 2, 1500, '2024-01-18', '否'), (3, 1, 3, 800, '2024-01-22', '是'), (4, 2, 5, 3000, '2024-10-02', '否'), (5, 2, 6, 2500, '2024-10-05', '否'), (6, 3, 8, 5000, '2023-08-20', '否'), (7, 3, 9, 1200, '2023-08-25', '是'), (8, 4, 7, 1000, '2024-06-11', '否'), (9, 5, 10, 600, '2024-03-08', '否'), (10, 5, 11, 450, '2024-03-15', '是'), (11, 6, 11, 2000, '2025-04-12', '否'), (12, 7, 12, 1000, '2026-01-20', '否'), (13, 8, 1, 1800, '2026-03-01', '否'), (14, 8, 4, 900, '2026-03-05', '是');
INSERT INTO "线下活动表" VALUES (1, 1, '2024生日应援会', '上海', '2024-03-09', 60000, '已完成'), (2, 2, '新专签售应援', '北京', '2024-11-17', 45000, '已完成'), (3, 4, '两周年游园会', '广州', '2023-09-16', 80000, '已完成'), (4, 4, '暑期观剧包场', '成都', '2024-07-20', 55000, '已完成'), (5, 5, '新歌试听会', '杭州', '2025-04-26', 38000, '已完成'), (6, 3, '剧集收官应援', '长沙', '2025-09-18', 30000, '已取消'), (7, 6, '一周年科技展台', '深圳', '2026-03-14', 50000, '筹备中'), (8, 1, '巡演站子联动', '南京', '2026-05-02', 65000, '筹备中');
INSERT INTO "应援物表" VALUES (1, 1, '星延蓝灯牌', '灯牌', 800, 45.00, '已发放'), (2, 3, '深蓝手幅套装', '手幅', 2000, 3.50, '已发放'), (3, 5, '雾屿应援棒', '应援棒', 3000, 58.00, '已发放'), (4, 1, '生日地铁大屏', '生日大屏', 1, 88000.00, '已发放'), (5, 4, '剧集应援咖啡车', '咖啡车', 2, 26000.00, '已发放'), (6, 6, '山区图书角书架', '公益物资', 20, 650.00, '已发放'), (7, 8, '巡演荧光花墙', '巡演花墙', 1, 75000.00, '制作中'), (8, 7, '南栀手幅第三弹', '手幅', 1500, 3.20, '已入库');
INSERT INTO "发放记录表" VALUES (1, 1, 1, '2024-03-09', 760, '现场粉丝'), (2, 2, 2, '2024-11-17', 1900, '现场粉丝'), (3, 3, 3, '2023-09-16', 2800, '现场粉丝'), (4, 4, 1, '2024-03-01', 1, '站员'), (5, 5, 4, '2024-07-19', 2, '站员'), (6, 6, NULL, '2024-04-02', 20, '合作站'), (7, 2, 4, '2024-07-20', 300, '合作站');
INSERT INTO "活动签到表" VALUES (1, 1, 1, '2024-03-08 18:20', 6.5, '负责'), (2, 1, 2, '2024-03-08 19:05', 5.0, '协助'), (3, 1, 3, '2024-03-09 07:40', 7.2, '协助'), (4, 2, 5, '2024-11-16 16:30', 4.5, '负责'), (5, 2, 6, '2024-11-16 17:10', 5.5, '协助'), (6, 3, 8, '2023-09-15 15:00', 8.0, '负责'), (7, 3, 9, '2023-09-15 16:22', 6.0, '协助'), (8, 4, 9, '2024-07-19 14:45', 3.5, '负责'), (9, 5, 11, '2025-04-25 10:15', 4.0, '负责'), (10, 4, 10, '2024-07-19 15:02', 2.0, '观演');
INSERT INTO "贡献积分表" VALUES (1, 1, '打投', 50, '2024-03-06'), (2, 2, '打投', 35, '2023-05-14'), (3, 3, '打投', 20, '2023-05-14'), (4, 5, '集资', 60, '2024-10-02'), (5, 8, '活动出勤', 100, '2023-09-16'), (6, 9, '内容产出', 40, '2024-01-12'), (7, 6, '打投', 80, '2024-12-02'), (8, 11, '打投', 30, '2025-04-20'), (9, 10, '活动出勤', 15, '2024-07-20'), (10, 12, '内容产出', 45, '2026-02-10'), (11, 4, '内容产出', 25, '2024-03-07'), (12, 7, '内容产出', 10, '2025-08-30');
INSERT INTO "月度排行表" VALUES (1, 1, '2023-05', 9200, 2, '周边礼盒'), (2, 3, '2023-05', 8600, 3, '周边礼盒'), (3, 5, '2023-09', 12800, 1, '应援基金'), (4, 1, '2024-03', 15400, 1, '应援基金'), (5, 3, '2024-11', 11200, 2, '应援基金'), (6, 5, '2024-07', 10100, 3, '周边礼盒'), (7, 7, '2025-04', 5400, 5, '流媒体会员'), (8, 2, '2024-03', 4800, 6, '流媒体会员'), (9, 6, '2024-03', 3900, 8, '无'), (10, 8, '2026-02', 2600, 9, '无');
INSERT INTO "违规举报表" VALUES (1, 2, 3, '数据造假', '2024-12-05', 3, '已驳回'), (2, 5, 8, '冒充官方', '2024-02-16', 5, '已处理'), (3, 7, 1, '集资不透明', '2024-03-20', 2, '已驳回'), (4, 9, 6, '数据造假', '2024-08-11', 4, '已处理'), (5, 10, 4, '集资不透明', '2024-06-28', 1, '待核实'), (6, 11, 5, '数据造假', '2025-05-02', 2, '已驳回'), (7, 12, 7, '冒充官方', '2026-01-12', 3, '待核实');
