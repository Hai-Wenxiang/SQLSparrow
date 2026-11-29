-- SQLSparrow schema s0332 · 领域=制造 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE production_plans (
    plan_id INTEGER PRIMARY KEY,
    plan_no TEXT NOT NULL,                    -- 月度主计划号
    plan_month TEXT NOT NULL,                 -- 计划月份 YYYY-MM
    planner TEXT NOT NULL,                    -- 计划员
    status TEXT NOT NULL,                     -- 状态 执行中/已完成/已关闭
    target_qty INTEGER NOT NULL,              -- 计划总量（件）
    remark TEXT                               -- 备注
);
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_code TEXT NOT NULL,               -- 产品编码
    product_name TEXT NOT NULL,               -- 产品名称
    unit TEXT NOT NULL,                       -- 单位
    cycle_time_min REAL NOT NULL              -- 单件加工节拍（分钟）
);
CREATE TABLE machines (
    machine_id INTEGER PRIMARY KEY,
    machine_code TEXT NOT NULL,               -- 机台编码
    machine_name TEXT NOT NULL,               -- 机台名称
    workshop TEXT NOT NULL,                   -- 所属车间
    capacity_per_shift INTEGER NOT NULL,      -- 单班产能（件）
    status TEXT NOT NULL                      -- 机台状态 运行中/检修中
);
CREATE TABLE shifts (
    shift_id INTEGER PRIMARY KEY,
    shift_name TEXT NOT NULL,                 -- 班次名称
    start_time TEXT NOT NULL,                 -- 班次开始时刻
    end_time TEXT NOT NULL,                   -- 班次结束时刻
    headcount INTEGER NOT NULL,               -- 班组人数
    supervisor TEXT NOT NULL                  -- 带班班长
);
CREATE TABLE schedule_entries (
    schedule_id INTEGER PRIMARY KEY,
    plan_id INTEGER NOT NULL REFERENCES production_plans(plan_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    machine_id INTEGER NOT NULL REFERENCES machines(machine_id),
    shift_id INTEGER NOT NULL REFERENCES shifts(shift_id),
    schedule_date TEXT NOT NULL,              -- 排产日期 YYYY-MM-DD
    planned_qty INTEGER NOT NULL,             -- 计划数量（件）
    actual_qty INTEGER NOT NULL               -- 实际完成数量（件）
);
CREATE TABLE changeover_records (
    changeover_id INTEGER PRIMARY KEY,
    machine_id INTEGER NOT NULL REFERENCES machines(machine_id),
    from_product_id INTEGER NOT NULL REFERENCES products(product_id),
    to_product_id INTEGER NOT NULL REFERENCES products(product_id),
    changeover_date TEXT NOT NULL,            -- 换型日期 YYYY-MM-DD
    duration_min REAL NOT NULL,               -- 换型耗时（分钟）
    operator TEXT NOT NULL                    -- 换型负责人
);
-- >>> SEEDS
INSERT INTO production_plans VALUES (1, 'MP-202205', '2022-05', '罗永康', '已完成', 180000, '空调支架外销单'), (2, 'MP-202210', '2022-10', '罗永康', '已完成', 210000, '旺季备货'), (3, 'MP-202303', '2023-03', '沈亚楠', '已完成', 195000, '垫圈大单优先'), (4, 'MP-202309', '2023-09', '沈亚楠', '已完成', 200000, NULL), (5, 'MP-202405', '2024-05', '罗永康', '已完成', 185000, NULL), (6, 'MP-202411', '2024-11', '沈亚楠', '已完成', 230000, '电商挂钩促销'), (7, 'MP-202504', '2025-04', '罗永康', '已完成', 205000, NULL), (8, 'MP-202602', '2026-02', '沈亚楠', '执行中', 175000, '法兰订单追加'), (9, 'MP-202610', '2026-10', '沈亚楠', '执行中', 190000, '端盖新客户试单');
INSERT INTO products VALUES (1, 'P-301', '不锈钢法兰片DN50', '片', 0.45), (2, 'P-302', '不锈钢法兰片DN80', '片', 0.60), (3, 'P-303', '镀锌冲压垫圈M12', '万件', 18.0), (4, 'P-304', '汽车支架冲压件', '件', 1.20), (5, 'P-305', '电机端盖冲压坯', '件', 0.90), (6, 'P-306', '五金挂钩', '件', 0.35);
INSERT INTO machines VALUES (1, 'JC-01', '315T冲床', '冲压一车间', 5200, '运行中'), (2, 'JC-02', '200T冲床', '冲压一车间', 6500, '运行中'), (3, 'JC-03', '110T冲床', '冲压一车间', 8800, '运行中'), (4, 'JC-04', '多工位冲压线', '冲压二车间', 4200, '运行中'), (5, 'JC-05', '160T冲床', '冲压二车间', 7000, '检修中'), (6, 'JC-06', '伺服冲床', '冲压二车间', 5500, '运行中');
INSERT INTO shifts VALUES (1, '早班', '08:00', '16:00', 22, '许建国'), (2, '中班', '16:00', '24:00', 20, '韩雪梅'), (3, '夜班', '00:00', '08:00', 14, '邵伟东'), (4, '长白班', '08:00', '17:30', 9, '蒋一鸣'), (5, '检修班', '08:30', '17:00', 6, '雷振海');
INSERT INTO schedule_entries VALUES (1, 1, 4, 1, 1, '2022-05-09', 20000, 19600), (2, 1, 6, 3, 2, '2022-05-10', 24000, 24100), (3, 2, 3, 3, 3, '2022-10-18', 30000, 29600), (4, 2, 5, 2, 1, '2022-10-19', 18000, 18000), (5, 3, 1, 4, 1, '2023-03-13', 15000, 15000), (6, 3, 3, 3, 2, '2023-03-14', 36000, 35400), (7, 4, 6, 3, 3, '2023-09-11', 26000, 25800), (8, 4, 2, 1, 1, '2023-09-12', 12000, 12100), (9, 5, 4, 4, 1, '2024-05-13', 16000, 15800), (10, 5, 5, 2, 2, '2024-05-14', 17000, 16900), (11, 6, 6, 3, 2, '2024-11-18', 30000, 30400), (12, 6, 3, 3, 3, '2024-11-19', 40000, 39600), (13, 7, 1, 4, 1, '2025-04-14', 16000, 16000), (14, 7, 2, 6, 2, '2025-04-15', 13000, 12800), (15, 8, 1, 4, 1, '2026-02-09', 15000, 14700), (16, 9, 5, 2, 1, '2026-10-12', 19000, 18700);
INSERT INTO changeover_records VALUES (1, 1, 6, 4, '2022-05-09', 45.0, '许建国'), (2, 3, 3, 5, '2022-10-18', 60.0, '韩雪梅'), (3, 1, 2, 6, '2023-09-11', 50.0, '许建国'), (4, 4, 1, 4, '2024-05-13', 75.0, '蒋一鸣'), (5, 3, 6, 3, '2024-11-18', 55.0, '邵伟东'), (6, 6, 2, 1, '2025-04-14', 40.0, '韩雪梅'), (7, 4, 1, 5, '2026-10-11', 70.0, '蒋一鸣');
