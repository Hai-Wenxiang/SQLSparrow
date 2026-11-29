-- SQLSparrow schema s0353 · 领域=保险 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE policyholders (
    policyholder_id INTEGER PRIMARY KEY,
    policyholder_name TEXT NOT NULL,           -- 投保人姓名
    age INTEGER NOT NULL,                      -- 年龄
    phone TEXT,                                -- 联系电话
    city TEXT                                  -- 所在城市
);
CREATE TABLE policies (
    policy_id INTEGER PRIMARY KEY,
    policyholder_id INTEGER NOT NULL REFERENCES policyholders(policyholder_id),
    product_name TEXT NOT NULL,                -- 产品名称
    product_type TEXT NOT NULL,                -- 产品类型 whole_life/term_life/endowment/annuity/medical
    effective_date TEXT NOT NULL,              -- 生效日期 YYYY-MM-DD，跨 2022~2026
    annual_premium REAL NOT NULL,              -- 年缴保费（元）
    total_paid_premium REAL NOT NULL,          -- 累计已缴保费（元）
    current_cash_value REAL NOT NULL,          -- 当前现金价值（元）
    status TEXT NOT NULL                       -- 保单状态 active/lapsed
);
CREATE TABLE surrender_applications (
    surrender_id INTEGER PRIMARY KEY,
    policy_id INTEGER NOT NULL REFERENCES policies(policy_id),
    apply_date TEXT NOT NULL,                  -- 申请日期
    surrender_type TEXT NOT NULL,              -- 退保类型 cooling_off/full/partial
    surrender_amount REAL NOT NULL,            -- 退保金额（元）
    penalty_amount REAL NOT NULL DEFAULT 0,    -- 退保手续费（元）
    approve_status TEXT NOT NULL,              -- 审批状态 approved/rejected/pending
    approve_date TEXT                          -- 审批日期
);
CREATE TABLE refunds (
    refund_id INTEGER PRIMARY KEY,
    surrender_id INTEGER NOT NULL REFERENCES surrender_applications(surrender_id),
    refund_date TEXT NOT NULL,                 -- 到账日期
    refund_amount REAL NOT NULL,               -- 实退金额（元）
    refund_channel TEXT NOT NULL,              -- 退款渠道 bank_transfer/original_channel
    refund_status TEXT NOT NULL                -- 退款状态 completed/processing
);
-- >>> SEEDS
INSERT INTO policyholders VALUES (1, 'Tang Wenhua', 47, '13901668877', 'Shanghai'), (2, 'Xu Lan', 35, '13855669900', 'Suzhou'), (3, 'He Junhao', 52, '13712233445', 'Guangzhou'), (4, 'Pan Yuxin', 29, '18699887766', 'Hangzhou'), (5, 'Deng Zitong', 41, '13566778899', 'Chengdu'), (6, 'Fang Yaoyao', 38, '18822334455', 'Wuhan'), (7, 'Cui Haisheng', 56, '15977889900', 'Qingdao'), (8, 'Luo Sihan', 33, '17766554433', 'Nanjing');
INSERT INTO policies VALUES (1, 1, 'Huixiang Annuity Elite', 'annuity', '2023-03-12', 32000.00, 96000.00, 88500.00, 'active'), (2, 1, 'Care Whole Life', 'whole_life', '2022-08-25', 15600.00, 62400.00, 51200.00, 'active'), (3, 2, 'Guardian Term Plan', 'term_life', '2024-05-18', 4800.00, 9600.00, 6300.00, 'active'), (4, 3, 'Wealth Two-in-One (Par)', 'endowment', '2022-11-06', 28000.00, 112000.00, 96800.00, 'active'), (5, 3, 'Care Whole Life', 'whole_life', '2023-07-02', 9800.00, 39200.00, 30500.00, 'lapsed'), (6, 4, 'Medical Shield Million', 'medical', '2025-02-14', 866.00, 866.00, 120.00, 'active'), (7, 5, 'Education Savings Endowment', 'endowment', '2023-09-20', 18000.00, 54000.00, 46800.00, 'active'), (8, 6, 'Guardian Term Plan', 'term_life', '2023-04-15', 6200.00, 18600.00, 15800.00, 'active'), (9, 7, 'Huixiang Annuity Elite', 'annuity', '2022-05-30', 50000.00, 200000.00, 187600.00, 'active'), (10, 8, 'Wealth Two-in-One (Par)', 'endowment', '2024-10-11', 15000.00, 30000.00, 22400.00, 'active'), (11, 2, 'Medical Shield Million', 'medical', '2025-06-01', 820.00, 820.00, 96.00, 'active'), (12, 5, 'Care Whole Life', 'whole_life', '2022-03-08', 12200.00, 61000.00, 48900.00, 'active');
INSERT INTO surrender_applications VALUES (1, 1, '2025-06-20', 'full', 88500.00, 0.00, 'approved', '2025-06-23'), (2, 2, '2026-03-08', 'partial', 20000.00, 0.00, 'approved', '2026-03-10'), (3, 4, '2025-11-15', 'full', 96800.00, 0.00, 'approved', '2025-11-18'), (4, 5, '2025-01-20', 'full', 30500.00, 0.00, 'approved', '2025-01-22'), (5, 11, '2025-06-05', 'cooling_off', 820.00, 0.00, 'approved', '2025-06-06'), (6, 8, '2026-11-18', 'full', 15800.00, 0.00, 'pending', NULL), (7, 10, '2025-09-03', 'partial', 10000.00, 0.00, 'approved', '2025-09-05'), (8, 6, '2025-02-20', 'cooling_off', 866.00, 0.00, 'approved', '2025-02-21'), (9, 12, '2026-08-15', 'full', 48900.00, 0.00, 'approved', '2026-08-18');
INSERT INTO refunds VALUES (1, 1, '2025-06-25', 88500.00, 'bank_transfer', 'completed'), (2, 2, '2026-03-12', 20000.00, 'bank_transfer', 'completed'), (3, 3, '2025-11-21', 96800.00, 'bank_transfer', 'completed'), (4, 4, '2025-01-24', 30500.00, 'bank_transfer', 'completed'), (5, 5, '2025-06-08', 820.00, 'original_channel', 'completed'), (6, 7, '2025-09-08', 10000.00, 'bank_transfer', 'completed'), (7, 8, '2025-02-24', 866.00, 'original_channel', 'completed'), (8, 9, '2026-08-21', 48900.00, 'bank_transfer', 'processing');
