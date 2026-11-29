-- SQLSparrow schema s0327 · 领域=制造 · naming=en · comments=no
-- >>> DDL
CREATE TABLE production_lines (
    line_id INTEGER PRIMARY KEY,
    line_code TEXT NOT NULL,
    line_name TEXT NOT NULL,
    workshop TEXT NOT NULL,
    capacity_per_day INTEGER NOT NULL,
    commissioned_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_code TEXT NOT NULL,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    unit_price REAL NOT NULL
);
CREATE TABLE operators (
    operator_id INTEGER PRIMARY KEY,
    operator_name TEXT NOT NULL,
    line_id INTEGER NOT NULL REFERENCES production_lines(line_id),
    shift TEXT NOT NULL,
    skill_level INTEGER NOT NULL,
    hire_date TEXT NOT NULL
);
CREATE TABLE work_orders (
    wo_id INTEGER PRIMARY KEY,
    wo_no TEXT NOT NULL,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    line_id INTEGER NOT NULL REFERENCES production_lines(line_id),
    planned_qty INTEGER NOT NULL,
    completed_qty INTEGER NOT NULL,
    priority INTEGER NOT NULL,
    start_date TEXT NOT NULL,
    due_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE production_output (
    output_id INTEGER PRIMARY KEY,
    wo_id INTEGER NOT NULL REFERENCES work_orders(wo_id),
    output_date TEXT NOT NULL,
    shift TEXT NOT NULL,
    good_qty INTEGER NOT NULL,
    defective_qty INTEGER NOT NULL
);
CREATE TABLE line_downtime (
    downtime_id INTEGER PRIMARY KEY,
    line_id INTEGER NOT NULL REFERENCES production_lines(line_id),
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    downtime_reason TEXT NOT NULL,
    lost_hours REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO production_lines VALUES (1, 'L-A01', '空调总装一线', '总装车间', 480, '2022-03-18', '运行中'), (2, 'L-A02', '空调总装二线', '总装车间', 450, '2022-09-06', '运行中'), (3, 'L-W01', '洗衣机装配线', '洗衣机车间', 380, '2023-04-12', '运行中'), (4, 'L-R01', '冰箱箱体线', '冰箱车间', 320, '2023-11-08', '检修中'), (5, 'L-H01', '热水器装配线', '热水器车间', 400, '2024-06-25', '运行中'), (6, 'L-M01', '微波炉装配线', '小家电车间', 520, '2025-08-15', '停产改造');
INSERT INTO products VALUES (1, 'KFR-35GW', '变频挂机1.5匹', '家用空调', 3299.00), (2, 'KFR-72LW', '立柜式空调3匹', '家用空调', 6899.00), (3, 'XQG100', '滚筒洗衣机10公斤', '洗衣机', 4299.00), (4, 'BCD450', '风冷冰箱450升', '冰箱', 5199.00), (5, 'F60', '电热水器60升', '热水器', 1899.00), (6, 'MM823', '微波炉23升', '微波炉', 799.00), (7, 'AP35', '空气净化器Pro', '空净', 1499.00), (8, 'RB400', '扫地机器人', '扫地机', 2199.00);
INSERT INTO operators VALUES (1, '陈守业', 1, '白班', 5, '2022-04-01'), (2, '刘彩凤', 1, '白班', 4, '2022-05-16'), (3, '王大山', 1, '夜班', 4, '2022-06-20'), (4, '赵春梅', 2, '白班', 3, '2023-01-09'), (5, '钱志刚', 2, '夜班', 5, '2023-03-13'), (6, '孙玉环', 3, '白班', 4, '2023-05-22'), (7, '李秋生', 3, '夜班', 3, '2024-02-26'), (8, '周慧芳', 4, '白班', 4, '2024-07-08'), (9, '吴俊杰', 5, '白班', 3, '2025-03-03'), (10, '郑小燕', 5, '夜班', 2, '2025-09-15');
INSERT INTO work_orders VALUES (1, 'WO2204-001', 1, 1, 1500, 1515, 2, '2022-04-06', '2022-04-10', '已完成'), (2, 'WO2209-003', 3, 3, 420, 418, 3, '2022-09-12', '2022-09-16', '已完成'), (3, 'WO2303-011', 5, 5, 1200, 1214, 1, '2023-03-06', '2023-03-09', '已完成'), (4, 'WO2306-014', 2, 2, 620, 618, 3, '2023-06-19', '2023-06-25', '已完成'), (5, 'WO2311-002', 4, 4, 500, 513, 2, '2023-11-13', '2023-11-18', '已完成'), (6, 'WO2404-007', 6, 6, 2000, 2028, 1, '2024-04-08', '2024-04-12', '已完成'), (7, 'WO2407-013', 3, 3, 900, 918, 2, '2024-07-15', '2024-07-19', '已完成'), (8, 'WO2410-018', 1, 1, 1800, 1824, 3, '2024-10-14', '2024-10-21', '已完成'), (9, 'WO2503-005', 8, 5, 400, 358, 2, '2025-03-10', '2025-03-14', '已完成'), (10, 'WO2603-004', 1, 1, 900, 824, 2, '2026-03-02', '2026-03-09', '已完成'), (11, 'WO2607-006', 5, 5, 1300, 511, 2, '2026-07-06', '2026-07-15', '已延期'), (12, 'WO2611-002', 3, 3, 850, 310, 2, '2026-11-18', '2026-11-24', '生产中'), (13, 'WO2611-008', 6, 6, 1500, 0, 1, '2026-11-28', '2026-12-05', '待排产');
INSERT INTO production_output VALUES (1, 1, '2022-04-07', '白班', 760, 12), (2, 1, '2022-04-08', '夜班', 731, 12), (3, 2, '2022-09-14', '白班', 410, 8), (4, 3, '2023-03-07', '白班', 620, 10), (5, 3, '2023-03-08', '夜班', 570, 14), (6, 4, '2023-06-21', '白班', 310, 6), (7, 4, '2023-06-23', '白班', 293, 9), (8, 5, '2023-11-15', '白班', 250, 11), (9, 5, '2023-11-16', '夜班', 232, 8), (10, 6, '2024-04-09', '白班', 1010, 18), (11, 6, '2024-04-10', '夜班', 986, 14), (12, 7, '2024-07-16', '白班', 455, 7), (13, 7, '2024-07-17', '夜班', 447, 9), (14, 8, '2024-10-15', '白班', 900, 16), (15, 8, '2024-10-17', '夜班', 896, 12), (16, 9, '2025-03-11', '白班', 352, 6), (17, 10, '2026-03-04', '白班', 810, 14), (18, 11, '2026-07-08', '白班', 502, 9), (19, 12, '2026-11-19', '白班', 305, 5), (20, 5, '2023-11-17', '白班', 12, 0);
INSERT INTO line_downtime VALUES (1, 4, '2024-11-05 08:00', '2024-11-06 16:30', '箱体发泡模具维修', 16.5), (2, 1, '2025-02-14 09:00', '2025-02-14 17:00', '主输送带更换', 8.0), (3, 3, '2025-05-20 13:30', '2025-05-20 20:00', '平衡环卡料', 6.5), (4, 6, '2025-09-01 00:00', '2025-09-10 00:00', '停产改造', 216.0), (5, 2, '2026-01-12 07:30', '2026-01-12 12:00', '电气柜跳闸', 4.5), (6, 5, '2026-03-18 14:00', '2026-03-18 21:30', '内胆焊接机器人故障', 7.5), (7, 1, '2026-04-22 08:30', '2026-04-23 11:00', '年度大保养', 18.5), (8, 4, '2026-06-10 09:00', '2026-06-12 17:00', '箱体线体检修', 56.0), (9, 2, '2026-08-05 10:15', '2026-08-05 15:45', '冷媒泄漏处置', 5.5), (10, 3, '2026-10-14 16:00', '2026-10-14 19:30', '更换减速机', 3.5);
