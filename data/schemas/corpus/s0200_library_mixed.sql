-- SQLSparrow schema s0200 · 领域=图书馆 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE branches (
    branch_id INTEGER PRIMARY KEY,
    "馆区名称" TEXT NOT NULL,
    "馆区地址" TEXT NOT NULL,
    "座位数" INTEGER NOT NULL DEFAULT 0,
    "开放时间" TEXT NOT NULL,
    "联系电话" TEXT NOT NULL
);
CREATE TABLE readers (
    reader_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    "姓名" TEXT NOT NULL,
    "读者类型" TEXT NOT NULL,
    "办证日期" TEXT NOT NULL,
    "信用分" INTEGER NOT NULL DEFAULT 100
);
CREATE TABLE resource_databases (
    database_id INTEGER PRIMARY KEY,
    "资源库名称" TEXT NOT NULL,
    "学科领域" TEXT NOT NULL,
    "出版方" TEXT NOT NULL,
    "订购年份" INTEGER NOT NULL,
    "年费万元" REAL NOT NULL
);
CREATE TABLE access_logs (
    access_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    database_id INTEGER NOT NULL REFERENCES resource_databases(database_id),
    "访问日期" TEXT NOT NULL,
    "访问时长分钟" INTEGER NOT NULL
);
CREATE TABLE events (
    event_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    "活动名称" TEXT NOT NULL,
    "活动类型" TEXT NOT NULL,
    "活动日期" TEXT NOT NULL,
    "名额" INTEGER NOT NULL,
    "报名费" REAL NOT NULL DEFAULT 0
);
CREATE TABLE event_registrations (
    reg_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES events(event_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    "报名时间" TEXT NOT NULL,
    "签到状态" TEXT NOT NULL,
    "携带人数" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE rooms (
    room_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    "场地名称" TEXT NOT NULL,
    "场地类型" TEXT NOT NULL,
    "容纳人数" INTEGER NOT NULL,
    "小时租金" REAL NOT NULL
);
CREATE TABLE room_bookings (
    booking_id INTEGER PRIMARY KEY,
    room_id INTEGER NOT NULL REFERENCES rooms(room_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    "使用日期" TEXT NOT NULL,
    "使用时段" TEXT NOT NULL,
    "费用" REAL NOT NULL,
    "审批状态" TEXT NOT NULL
);
CREATE TABLE volunteers (
    volunteer_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    "姓名" TEXT NOT NULL,
    "岗位" TEXT NOT NULL,
    "累计服务小时" INTEGER NOT NULL DEFAULT 0,
    "加入日期" TEXT NOT NULL,
    "星级" INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE volunteer_shifts (
    shift_id INTEGER PRIMARY KEY,
    volunteer_id INTEGER NOT NULL REFERENCES volunteers(volunteer_id),
    "值班日期" TEXT NOT NULL,
    "岗位" TEXT NOT NULL,
    "服务小时" INTEGER NOT NULL
);
CREATE TABLE fines (
    fine_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    "罚款原因" TEXT NOT NULL,
    "罚款金额" REAL NOT NULL,
    "缴纳日期" TEXT,
    "缴纳状态" TEXT NOT NULL
);
CREATE TABLE book_donations (
    donation_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    "捐赠人" TEXT NOT NULL,
    "捐赠册数" INTEGER NOT NULL,
    "捐赠日期" TEXT NOT NULL,
    "接收状态" TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO branches VALUES (1, '总馆', '文昌路88号', 620, '08:30-21:00', '0512-65120001'), (2, '少儿分馆', '育才巷12号', 180, '09:00-17:30', '0512-65120002'), (3, '东部园区分馆', '桂花大道200号', 260, '08:30-20:30', '0512-65120003'), (4, '古籍专馆', '书院弄5号', 90, '09:00-16:30', '0512-65120004'), (5, '城南分馆', '沧浪巷33号', 150, '08:30-20:00', '0512-65120005');
INSERT INTO readers VALUES (1, 1, '沈砚秋', '普通读者', '2022-03-12', 100), (2, 2, '陆梦恬', '少儿读者', '2022-06-25', 98), (3, 1, '顾云帆', '普通读者', '2022-10-08', 95), (4, 3, '苏梨落', '普通读者', '2023-02-20', 92), (5, 1, '何澍', '普通读者', '2023-07-15', 88), (6, 2, '童星野', '少儿读者', '2023-11-30', 96), (7, 4, '蓝静秋', '研究读者', '2024-04-18', 100), (8, 3, '温亦瑾', '普通读者', '2024-09-05', 85), (9, 1, '简云舟', '普通读者', '2025-03-27', 91), (10, 2, '江晚吟', '少儿读者', '2025-08-14', 97), (11, 3, '白景明', '老年读者', '2026-01-22', 99), (12, 1, '阮朝雨', '普通读者', '2026-07-10', 100);
INSERT INTO resource_databases VALUES (1, '中国知网CNKI', '综合学科', '同方知网', 2022, 18.6), (2, '万方数据', '综合学科', '万方', 2022, 12.4), (3, '维普期刊', '科技期刊', '维普资讯', 2023, 6.8), (4, '读秀学术搜索', '综合学科', '超星', 2022, 9.5), (5, 'IEEE Xplore', '电子工程', 'IEEE', 2023, 26.0), (6, 'JSTOR', '人文社科', 'JSTOR', 2024, 15.2), (7, '起点考试库', '考试培训', '起点教育', 2024, 4.6), (8, 'EBSCO学术期刊', '综合外文', 'EBSCO', 2025, 21.0);
INSERT INTO access_logs VALUES (1, 1, 1, '2022-05-16', 85), (2, 3, 2, '2022-07-08', 60), (3, 1, 4, '2022-09-20', 120), (4, 7, 5, '2023-04-11', 150), (5, 4, 1, '2023-06-02', 45), (6, 3, 3, '2023-08-19', 75), (7, 7, 6, '2024-05-24', 95), (8, 5, 1, '2024-10-12', 55), (9, 8, 7, '2025-01-15', 40), (10, 7, 8, '2025-06-30', 130), (11, 9, 2, '2025-11-05', 65), (12, 7, 5, '2026-03-18', 110), (13, 12, 1, '2026-09-09', 70), (14, 4, 3, '2026-10-21', 50), (15, 11, 8, '2026-11-02', 85);
INSERT INTO events VALUES (1, 1, '城市记忆：老照片里的姑苏', '讲座', '2022-04-23', 120, 0.00), (2, 2, '绘本共读：猜猜我有多爱你', '亲子阅读', '2022-08-06', 30, 0.00), (3, 1, '篆刻入门体验课', '培训', '2023-03-18', 24, 30.00), (4, 1, '江南藏书文化特展', '展览', '2023-09-09', 200, 0.00), (5, 2, '少儿编程启蒙工作坊', '培训', '2024-05-25', 20, 50.00), (6, 1, '敦煌壁画数字复制展', '展览', '2024-10-01', 300, 0.00), (7, 1, '江南水乡摄影讲座', '讲座', '2025-04-19', 100, 0.00), (8, 2, '中英绘本故事会', '亲子阅读', '2025-07-12', 32, 0.00), (9, 3, '论文检索与文献管理培训', '培训', '2025-11-15', 60, 0.00), (10, 4, '古籍修复观摩课', '培训', '2026-03-21', 16, 40.00), (11, 3, '观影会：城南旧事', '观影', '2026-04-23', 80, 0.00), (12, 2, '六一亲子故事剧场', '亲子阅读', '2026-05-30', 40, 0.00), (13, 1, '吴门书画鉴赏讲座', '讲座', '2026-09-13', 90, 0.00);
INSERT INTO event_registrations VALUES (1, 1, 1, '2022-04-10 09:15', '已签到', 0), (2, 1, 3, '2022-04-11 14:02', '已签到', 0), (3, 3, 4, '2023-03-05 10:20', '已签到', 0), (4, 3, 5, '2023-03-06 16:40', '未签到', 0), (5, 4, 7, '2023-08-30 11:05', '已签到', 1), (6, 4, 8, '2023-09-01 09:33', '已签到', 0), (7, 5, 3, '2024-04-28 15:22', '已签到', 1), (8, 6, 9, '2024-09-10 10:08', '已签到', 0), (9, 6, 12, '2024-09-12 13:47', '已签到', 0), (10, 7, 1, '2025-04-02 08:50', '已签到', 0), (11, 8, 4, '2025-06-20 17:12', '已签到', 2), (12, 9, 7, '2025-10-30 09:05', '已签到', 0), (13, 10, 7, '2026-02-15 10:31', '已签到', 0), (14, 11, 11, '2026-04-01 14:20', '已签到', 0), (15, 12, 8, '2026-05-11 11:26', '已签到', 2), (16, 13, 12, '2026-08-25 09:48', '未签到', 0), (17, 13, 9, '2026-08-26 10:15', '已签到', 0);
INSERT INTO rooms VALUES (1, 1, '报告厅A', '报告厅', 220, 300.00), (2, 1, '研讨室一', '研讨室', 12, 40.00), (3, 1, '研讨室二', '研讨室', 12, 40.00), (4, 1, '展厅', '展厅', 500, 800.00), (5, 3, '研讨室三', '研讨室', 10, 30.00), (6, 3, '视听室', '视听室', 40, 120.00), (7, 2, '亲子活动室', '亲子活动室', 50, 100.00);
INSERT INTO room_bookings VALUES (1, 2, 1, '2022-06-11', '14:00-17:00', 120.00, '已通过'), (2, 2, 3, '2023-05-20', '09:00-12:00', 120.00, '已通过'), (3, 1, 7, '2024-03-16', '13:00-17:00', 1200.00, '已通过'), (4, 5, 4, '2024-08-24', '14:00-16:00', 60.00, '已通过'), (5, 6, 9, '2025-02-15', '18:30-21:00', 300.00, '已通过'), (6, 3, 5, '2025-06-07', '09:00-11:00', 80.00, '已驳回'), (7, 7, 12, '2025-10-18', '10:00-11:30', 150.00, '已通过'), (8, 2, 8, '2026-04-12', '14:00-18:00', 160.00, '已通过'), (9, 1, 12, '2026-09-05', '09:00-12:00', 900.00, '待审批'), (10, 5, 9, '2026-10-24', '13:00-15:00', 60.00, '待审批');
INSERT INTO volunteers VALUES (1, 1, '秦望舒', '借还引导', 186, '2022-05-01', 4), (2, 1, '沈亦白', '文献整理', 240, '2022-07-10', 5), (3, 2, '桑晚晴', '活动协助', 132, '2023-03-15', 3), (4, 3, '顾行舟', '自习管理', 98, '2023-09-20', 3), (5, 1, '陆知遥', '朗读志愿者', 156, '2024-04-12', 4), (6, 2, '韩栖迟', '绘本领读', 88, '2024-11-23', 2), (7, 3, '柳梦白', '展览讲解', 120, '2025-05-06', 3), (8, 4, '谢照野', '古籍扫描', 64, '2025-10-18', 2);
INSERT INTO volunteer_shifts VALUES (1, 1, '2022-05-14', '借还引导', 4), (2, 1, '2022-05-21', '借还引导', 4), (3, 2, '2022-07-16', '文献整理', 6), (4, 2, '2022-07-23', '文献整理', 6), (5, 3, '2023-03-18', '活动协助', 5), (6, 3, '2023-03-25', '活动协助', 5), (7, 4, '2023-09-23', '自习管理', 4), (8, 5, '2024-04-14', '朗读志愿者', 3), (9, 5, '2024-04-21', '朗读志愿者', 3), (10, 6, '2024-11-30', '绘本领读', 4), (11, 7, '2025-05-10', '展览讲解', 6), (12, 7, '2025-05-17', '展览讲解', 6), (13, 8, '2025-10-25', '古籍扫描', 5), (14, 1, '2026-06-06', '借还引导', 4), (15, 3, '2026-11-08', '活动协助', 5);
INSERT INTO fines VALUES (1, 4, '图书污损', 15.00, '2023-07-02', '已缴纳'), (2, 5, '逾期归还', 6.00, '2024-11-20', '已缴纳'), (3, 8, '逾期归还', 9.00, '2025-03-15', '已缴纳'), (4, 9, '图书遗失', 38.00, '2025-12-08', '已缴纳'), (5, 12, '逾期归还', 3.00, '2026-08-30', '待缴纳'), (6, 3, '逾期归还', 12.00, '2026-10-19', '已缴纳');
INSERT INTO book_donations VALUES (1, 1, '周慕云', 32, '2022-06-18', '已入藏'), (2, 2, '华英教育集团', 150, '2023-04-25', '已入藏'), (3, 1, '钱宗颐', 12, '2024-02-06', '加工中'), (4, 3, '吴天成', 45, '2024-09-28', '已入藏'), (5, 1, '姚芷若', 8, '2025-05-20', '已入藏'), (6, 2, '明德书院', 200, '2026-03-12', '已入藏'), (7, 1, '江述怀', 26, '2026-10-08', '待整理');
