-- SQLSparrow schema s0442 · 领域=教务 · naming=en · comments=no
-- 子域=中小学校车运营管理
-- >>> DDL
CREATE TABLE school_buses (
    bus_id INTEGER PRIMARY KEY,
    plate_no TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    driver_name TEXT NOT NULL,
    driver_phone TEXT NOT NULL,
    inspection_due TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE routes (
    route_id INTEGER PRIMARY KEY,
    route_name TEXT NOT NULL,
    start_point TEXT NOT NULL,
    end_point TEXT NOT NULL,
    distance_km REAL NOT NULL,
    stop_count INTEGER NOT NULL,
    morning_depart TEXT NOT NULL,
    afternoon_depart TEXT NOT NULL,
    assigned_bus_id INTEGER NOT NULL REFERENCES school_buses(bus_id)
);
CREATE TABLE daily_runs (
    run_id INTEGER PRIMARY KEY,
    route_id INTEGER NOT NULL REFERENCES routes(route_id),
    bus_id INTEGER NOT NULL REFERENCES school_buses(bus_id),
    run_date TEXT NOT NULL,
    shift TEXT NOT NULL,
    depart_time TEXT,
    arrive_time TEXT,
    riders INTEGER NOT NULL,
    fuel_cost REAL NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO school_buses VALUES (1, '浙A·D2288', 45, '马建国', '13805718990', '2026-05-31', '运营中'), (2, '浙A·E5177', 52, '赵德海', '13906820315', '2025-11-30', '运营中'), (3, '浙A·F3366', 38, '钱有志', '18657205584', '2026-08-31', '维修中'), (4, '浙A·G7122', 45, '孙长顺', '13566794208', '2026-12-31', '停运'), (5, '浙A·H5566', 38, '唐卫东', '13906820071', '2026-10-31', '运营中');
INSERT INTO routes VALUES (1, '滨江1线', '滨盛路地铁站', '江南实验学校', 8.5, 6, '07:10', '16:30', 1), (2, '城西2线', '蒋村花园', '江南实验学校', 12.3, 9, '06:50', '16:30', 2), (3, '钱江3线', '钱江世纪城', '江南实验学校', 10.1, 7, '07:00', '17:10', 2), (4, '运河4线', '拱宸桥东', '江南实验学校', 9.4, 8, '07:20', '16:45', 3), (5, '临平5线', '临平南站', '江南实验学校', 18.6, 11, '06:40', '16:15', 1);
INSERT INTO daily_runs VALUES (1, 1, 1, '2022-03-14', '早班', '07:12', '07:58', 41, 32.5, '准点'), (2, 1, 1, '2022-03-14', '晚班', '16:31', '17:15', 38, 30.0, '准点'), (3, 2, 2, '2022-03-14', '早班', '06:53', '07:44', 47, 45.8, '准点'), (4, 3, 2, '2022-11-08', '早班', '07:03', '07:55', 35, 37.2, '延误'), (5, 4, 3, '2023-04-17', '早班', '07:22', '08:10', 29, 34.6, '准点'), (6, 4, 3, '2023-04-17', '晚班', '16:46', '17:32', 26, 33.1, '准点'), (7, 5, 1, '2023-10-09', '早班', '06:42', '07:36', 44, 62.4, '准点'), (8, 5, 1, '2024-03-11', '晚班', '16:18', '17:08', 40, 60.9, '延误'), (9, 1, 1, '2024-09-02', '早班', '07:11', '07:56', 43, 33.0, '准点'), (10, 2, 2, '2024-09-02', '早班', '06:51', '07:45', 50, 45.5, '准点'), (11, 3, 2, '2025-04-21', '早班', '07:01', '07:49', 33, 36.8, '准点'), (12, 3, 2, '2025-04-21', '晚班', NULL, NULL, 0, 0.0, '取消'), (13, 1, 1, '2025-11-10', '早班', '07:15', '08:05', 42, 33.8, '延误'), (14, 2, 2, '2026-03-02', '早班', '06:52', '07:43', 48, 46.2, '准点'), (15, 5, 1, '2026-03-02', '早班', '06:41', '07:37', 45, 63.5, '准点'), (16, 4, 3, '2026-09-07', '早班', NULL, NULL, 0, 0.0, '取消'), (17, 5, 1, '2026-10-12', '晚班', '16:16', '17:05', 42, 61.8, '准点'), (18, 2, 2, '2026-11-16', '晚班', '16:31', '17:22', 44, 45.5, '延误');
