-- SQLSparrow schema s0346 · 领域=保险 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,               -- 客户姓名
    phone TEXT,                                -- 联系电话
    city TEXT,                                 -- 所在城市
    driving_years INTEGER NOT NULL DEFAULT 0   -- 驾龄（年）
);
CREATE TABLE vehicles (
    vehicle_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    plate_no TEXT NOT NULL,                    -- 车牌号
    brand TEXT NOT NULL,                       -- 品牌厂牌
    model TEXT,                                -- 车型
    purchase_year INTEGER,                     -- 购车年份
    assessed_value REAL NOT NULL               -- 车辆评估价值（元）
);
CREATE TABLE policies (
    policy_id INTEGER PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    coverage_type TEXT NOT NULL,               -- 险种 compulsory/third_party/comprehensive
    start_date TEXT NOT NULL,                  -- 起保日期 YYYY-MM-DD，跨 2022~2026
    end_date TEXT NOT NULL,                    -- 到期日期
    premium REAL NOT NULL,                     -- 保费（元）
    coverage_limit REAL NOT NULL,              -- 保额（元）
    status TEXT NOT NULL                       -- 保单状态 active/expired/cancelled
);
CREATE TABLE claims (
    claim_id INTEGER PRIMARY KEY,
    policy_id INTEGER NOT NULL REFERENCES policies(policy_id),
    accident_date TEXT NOT NULL,               -- 出险日期
    accident_city TEXT,                        -- 出险城市
    accident_type TEXT NOT NULL,               -- 事故类型 collision/theft/natural_disaster/scratch/single_vehicle
    loss_amount REAL NOT NULL,                 -- 报损金额（元）
    settled_amount REAL NOT NULL DEFAULT 0,    -- 赔付金额（元）
    status TEXT NOT NULL                       -- 案件状态 settled/investigating/rejected
);
CREATE TABLE premium_payments (
    payment_id INTEGER PRIMARY KEY,
    policy_id INTEGER NOT NULL REFERENCES policies(policy_id),
    pay_date TEXT NOT NULL,                    -- 缴费日期
    amount REAL NOT NULL,                      -- 缴费金额（元）
    channel TEXT                               -- 缴费渠道 bank_transfer/alipay/wechat/credit_card
);
CREATE TABLE violations (
    violation_id INTEGER PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id),
    violation_date TEXT NOT NULL,              -- 违章日期
    violation_type TEXT NOT NULL,              -- 违章类型 speeding/red_light/illegal_parking/phone_while_driving/no_seatbelt
    fine_amount REAL NOT NULL,                 -- 罚款金额（元）
    points INTEGER NOT NULL DEFAULT 0          -- 记分
);
-- >>> SEEDS
INSERT INTO customers VALUES (1, 'Zhang Wei', '13801012233', 'Beijing', 12), (2, 'Li Na', '13912348765', 'Shanghai', 6), (3, 'Wang Lei', '13655667788', 'Shenzhen', 3), (4, 'Chen Jing', '13599884432', 'Hangzhou', 9), (5, 'Liu Yang', '13722119090', 'Chengdu', 1), (6, 'Zhao Min', '15833445566', 'Wuhan', 15), (7, 'Sun Qiang', '18677881234', 'Beijing', 20), (8, 'Zhou Fang', '19944556677', 'Xiamen', 2);
INSERT INTO vehicles VALUES (1, 1, '京A·D8921', 'Toyota', 'Camry', 2019, 168000.00), (2, 1, '京B·K3320', 'BYD', 'Han EV', 2022, 235000.00), (3, 2, '沪C·M7788', 'Volkswagen', 'Lavida', 2020, 118000.00), (4, 3, '粤B·F5210', 'Tesla', 'Model 3', 2023, 268000.00), (5, 4, '浙A·H6660', 'Audi', 'A4L', 2018, 226000.00), (6, 5, '川A·T2288', 'Changan', 'CS75', 2021, 108000.00), (7, 6, '鄂A·W9001', 'BMW', 'X3', 2020, 345000.00), (8, 7, '京A·Q1177', 'Hongqi', 'H5', 2022, 189000.00), (9, 8, '闽D·L5566', 'Nissan', 'Sylphy', 2017, 92000.00), (10, 2, '沪A·S2210', 'NIO', 'ES6', 2024, 338000.00);
INSERT INTO policies VALUES (1, 1, 1, 'compulsory', '2025-03-08', '2026-03-07', 950.00, 122000.00, 'active'), (2, 1, 1, 'third_party', '2025-03-08', '2026-03-07', 1450.00, 1000000.00, 'active'), (3, 2, 1, 'comprehensive', '2024-06-12', '2025-06-11', 5200.00, 235000.00, 'expired'), (4, 3, 2, 'third_party', '2025-08-01', '2026-07-31', 1680.00, 2000000.00, 'active'), (5, 4, 3, 'comprehensive', '2025-01-15', '2026-01-14', 6350.00, 268000.00, 'active'), (6, 5, 4, 'comprehensive', '2023-11-20', '2024-11-19', 5800.00, 226000.00, 'expired'), (7, 5, 4, 'compulsory', '2024-11-20', '2025-11-19', 950.00, 122000.00, 'expired'), (8, 6, 5, 'comprehensive', '2025-05-06', '2026-05-05', 3400.00, 108000.00, 'active'), (9, 7, 6, 'comprehensive', '2024-04-18', '2025-04-17', 7100.00, 345000.00, 'expired'), (10, 7, 6, 'compulsory', '2025-04-18', '2026-04-17', 950.00, 122000.00, 'active'), (11, 8, 7, 'third_party', '2026-01-10', '2026-12-31', 1520.00, 1500000.00, 'active'), (12, 9, 8, 'comprehensive', '2025-09-22', '2026-09-21', 2600.00, 92000.00, 'active'), (13, 10, 2, 'comprehensive', '2026-03-01', '2026-12-31', 7450.00, 338000.00, 'active');
INSERT INTO claims VALUES (1, 3, '2024-08-15', 'Shanghai', 'collision', 18600.00, 17200.00, 'settled'), (2, 5, '2025-02-03', 'Shenzhen', 'collision', 43200.00, 41000.00, 'settled'), (3, 6, '2024-05-28', 'Hangzhou', 'natural_disaster', 12600.00, 11800.00, 'settled'), (4, 9, '2024-12-19', 'Wuhan', 'collision', 58700.00, 55200.00, 'settled'), (5, 1, '2026-01-25', 'Beijing', 'scratch', 2600.00, 2300.00, 'settled'), (6, 4, '2025-10-08', 'Shanghai', 'theft', 9200.00, 0.00, 'investigating'), (7, 8, '2025-07-14', 'Chengdu', 'collision', 12400.00, 11700.00, 'settled'), (8, 2, '2026-03-11', 'Beijing', 'single_vehicle', 8800.00, 0.00, 'investigating'), (9, 12, '2025-11-30', 'Xiamen', 'natural_disaster', 15300.00, 14400.00, 'settled');
INSERT INTO premium_payments VALUES (1, 1, '2025-03-08', 950.00, 'bank_transfer'), (2, 2, '2025-03-08', 1450.00, 'wechat'), (3, 3, '2024-06-12', 5200.00, 'alipay'), (4, 4, '2025-08-01', 1680.00, 'bank_transfer'), (5, 5, '2025-01-15', 6350.00, 'credit_card'), (6, 6, '2023-11-20', 5800.00, 'bank_transfer'), (7, 7, '2024-11-20', 950.00, 'alipay'), (8, 8, '2025-05-06', 3400.00, 'wechat'), (9, 9, '2024-04-18', 7100.00, 'bank_transfer'), (10, 10, '2025-04-18', 950.00, 'alipay'), (11, 11, '2026-01-12', 1520.00, 'wechat'), (12, 12, '2025-09-22', 2600.00, 'alipay'), (13, 13, '2026-03-01', 7450.00, 'credit_card');
INSERT INTO violations VALUES (1, 1, '2024-07-11', 'speeding', 200.00, 3), (2, 3, '2023-12-02', 'red_light', 200.00, 6), (3, 3, '2025-04-19', 'illegal_parking', 150.00, 0), (4, 4, '2025-09-08', 'speeding', 200.00, 3), (5, 5, '2023-05-14', 'red_light', 200.00, 6), (6, 6, '2026-02-27', 'no_seatbelt', 50.00, 0), (7, 7, '2024-10-30', 'speeding', 500.00, 6), (8, 7, '2025-06-16', 'phone_while_driving', 200.00, 3), (9, 9, '2025-01-22', 'illegal_parking', 150.00, 0), (10, 2, '2025-08-05', 'speeding', 200.00, 3);
