-- SQLSparrow schema s0510 · 领域=图书馆 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "自习区表" (
    zone_id INTEGER PRIMARY KEY,
    zone_name TEXT NOT NULL,
    floor TEXT NOT NULL,
    seat_total INTEGER NOT NULL,
    power_supply TEXT NOT NULL,
    manager TEXT NOT NULL
);
CREATE TABLE "座位表" (
    seat_id INTEGER PRIMARY KEY,
    zone_id INTEGER NOT NULL REFERENCES "自习区表"(zone_id),
    seat_no TEXT NOT NULL,
    seat_type TEXT NOT NULL,
    has_power TEXT NOT NULL,
    seat_status TEXT NOT NULL
);
CREATE TABLE "读者表" (
    reader_id INTEGER PRIMARY KEY,
    reader_name TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    credit_score INTEGER NOT NULL,
    register_date TEXT NOT NULL
);
CREATE TABLE "预约记录表" (
    booking_id INTEGER PRIMARY KEY,
    seat_id INTEGER NOT NULL REFERENCES "座位表"(seat_id),
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    book_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    checkin_status TEXT NOT NULL,
    book_channel TEXT NOT NULL
);
CREATE TABLE "违约记录表" (
    violation_id INTEGER PRIMARY KEY,
    booking_id INTEGER NOT NULL REFERENCES "预约记录表"(booking_id),
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    violation_type TEXT NOT NULL,
    violation_date TEXT NOT NULL,
    penalty_points INTEGER NOT NULL,
    handled_by TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "自习区表" VALUES (1, '启真湖静读区', '3F', 120, '是', '吴清越'), (2, '曙光研讨区', '2F', 48, '是', '郑砚秋'), (3, '星空深夜自习区', '1F', 80, '是', '韩叙'), (4, '考研冲刺专区', '4F', 60, '否', '华清晏'), (5, '亲子共读角', '2F', 30, '否', '苏一苇');
INSERT INTO "座位表" VALUES (1, 1, 'A-01', '普通座', '是', '正常'), (2, 1, 'A-02', '普通座', '是', '正常'), (3, 1, 'A-03', '窗边景观座', '是', '正常'), (4, 1, 'A-04', '普通座', '否', '正常'), (5, 2, 'B-01', '研讨卡座', '是', '正常'), (6, 2, 'B-02', '研讨卡座', '是', '正常'), (7, 3, 'C-01', '单人隔间', '是', '正常'), (8, 3, 'C-02', '单人隔间', '是', '正常'), (9, 4, 'D-01', '普通座', '否', '维修中'), (10, 4, 'D-02', '普通座', '否', '正常'), (11, 5, 'E-01', '普通座', '否', '停用'), (12, 5, 'E-02', '普通座', '否', '正常');
INSERT INTO "读者表" VALUES (1, '闻人朗', '在校生', 100, '2022-02-28'), (2, '慕容栀', '教职工', 98, '2022-03-15'), (3, '公冶昔', '在校生', 85, '2022-06-01'), (4, '贲嵩峤', '社会读者', 90, '2022-09-17'), (5, '微生玥', '在校生', 96, '2023-03-08'), (6, '东门藻', '在校生', 78, '2023-05-22'), (7, '颛孙弘文', '社会读者', 88, '2023-10-11'), (8, '澹台西露', '在校生', 92, '2024-04-02'), (9, '子车初阳', '教职工', 95, '2024-08-19'), (10, '令狐苇杭', '在校生', 89, '2025-03-27');
INSERT INTO "预约记录表" VALUES (1, 1, 1, '2022-03-14', '上午场', '已签到', 'APP预约'), (2, 1, 2, '2022-05-20', '晚间场', '已签到', '小程序'), (3, 3, 3, '2022-10-11', '通宵场', '违约', 'APP预约'), (4, 4, 4, '2023-04-18', '下午场', '已签到', '现场终端'), (5, 2, 5, '2023-08-27', '上午场', '已签到', 'APP预约'), (6, 6, 6, '2023-12-08', '晚间场', '已取消', '小程序'), (7, 8, 7, '2024-06-14', '上午场', '违约', 'APP预约'), (8, 5, 2, '2024-09-03', '下午场', '已签到', '小程序'), (9, 10, 8, '2025-01-20', '晚间场', '已签到', 'APP预约'), (10, 11, 9, '2025-05-16', '上午场', '已取消', '现场终端'), (11, 2, 1, '2025-09-09', '下午场', '已签到', '小程序'), (12, 9, 10, '2026-02-25', '晚间场', '已签到', 'APP预约'), (13, 7, 3, '2026-05-11', '通宵场', '违约', 'APP预约'), (14, 12, 4, '2026-08-03', '上午场', '已取消', '小程序'), (15, 4, 6, '2026-10-18', '下午场', '违约', '小程序'), (16, 1, 5, '2026-11-10', '上午场', '已签到', 'APP预约'), (17, 6, 8, '2026-11-15', '晚间场', '违约', 'APP预约');
INSERT INTO "违约记录表" VALUES (1, 3, 3, '超时未签到', '2022-10-11', 3, '吴清越'), (2, 7, 7, '超时未签到', '2024-06-14', 3, '韩叙'), (3, 13, 3, '占座代占', '2026-05-11', 5, '韩叙'), (4, 15, 6, '离场未销退', '2026-10-18', 2, '华清晏'), (5, 17, 8, '超时未签到', '2026-11-15', 3, '郑砚秋');
