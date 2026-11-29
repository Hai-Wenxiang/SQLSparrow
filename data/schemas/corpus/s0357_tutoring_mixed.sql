-- SQLSparrow schema s0357 · 领域=教培 · naming=mixed · comments=yes
-- >>> DDL
CREATE TABLE "校区表" (
    campus_id INTEGER PRIMARY KEY,               -- 校区编号
    campus_name TEXT NOT NULL,                   -- 校区名称
    city TEXT NOT NULL,                          -- 所在城市
    classroom_count INTEGER NOT NULL,            -- 教室数量
    open_date TEXT NOT NULL                      -- 开业日期 YYYY-MM-DD
);
CREATE TABLE "课程包表" (
    package_id INTEGER PRIMARY KEY,              -- 课程包编号
    package_name TEXT NOT NULL,                  -- 课程包名称
    category TEXT NOT NULL,                      -- 品类：思维素养/语文素养/英语/编程科创/幼小衔接/高中学科
    total_sessions INTEGER NOT NULL,             -- 总课次
    list_price REAL NOT NULL,                    -- 挂牌价（元）
    valid_months INTEGER NOT NULL,               -- 有效期（月）
    target_age TEXT NOT NULL                     -- 适用年龄段
);
CREATE TABLE "促销活动表" (
    promo_id INTEGER PRIMARY KEY,                -- 活动编号
    promo_name TEXT NOT NULL,                    -- 活动名称
    promo_type TEXT NOT NULL,                    -- 活动类型：直降/满减/赠课/拼团
    start_date TEXT NOT NULL,                    -- 开始日期
    end_date TEXT NOT NULL,                      -- 结束日期
    discount_rate REAL NOT NULL,                 -- 让利折算比例（0.05 表示让利5%）
    applied_orders INTEGER NOT NULL DEFAULT 0    -- 活动带动订单数
);
CREATE TABLE "学员表" (
    student_id INTEGER PRIMARY KEY,              -- 学员编号
    student_name TEXT NOT NULL,                  -- 学员姓名
    gender TEXT NOT NULL,                        -- 性别
    age INTEGER NOT NULL,                        -- 年龄
    guardian_phone TEXT,                         -- 家长联系电话
    campus_id INTEGER NOT NULL REFERENCES "校区表"(campus_id),
    join_date TEXT NOT NULL                      -- 首次报名日期
);
CREATE TABLE "销售顾问表" (
    advisor_id INTEGER PRIMARY KEY,              -- 顾问编号
    advisor_name TEXT NOT NULL,                  -- 顾问姓名
    campus_id INTEGER NOT NULL REFERENCES "校区表"(campus_id),
    level TEXT NOT NULL,                         -- 顾问层级：实习/正式/资深
    commission_rate REAL NOT NULL,               -- 提成比例
    monthly_quota REAL NOT NULL                  -- 月度业绩指标（元）
);
CREATE TABLE "订单表" (
    order_id INTEGER PRIMARY KEY,                -- 订单编号
    student_id INTEGER NOT NULL REFERENCES "学员表"(student_id),
    package_id INTEGER NOT NULL REFERENCES "课程包表"(package_id),
    advisor_id INTEGER NOT NULL REFERENCES "销售顾问表"(advisor_id),
    campus_id INTEGER NOT NULL REFERENCES "校区表"(campus_id),
    promo_id INTEGER REFERENCES "促销活动表"(promo_id),      -- 参与的促销活动，未参与为 NULL
    order_date TEXT NOT NULL,                    -- 下单日期
    payable REAL NOT NULL,                       -- 应付金额（元）
    paid REAL NOT NULL,                          -- 实付金额（元）
    pay_method TEXT NOT NULL,                    -- 支付方式：微信/支付宝/刷卡/分期
    status TEXT NOT NULL                         -- 订单状态：已支付/部分退费/已退费
);
CREATE TABLE "续费表" (
    renewal_id INTEGER PRIMARY KEY,              -- 续费记录编号
    student_id INTEGER NOT NULL REFERENCES "学员表"(student_id),
    original_order_id INTEGER NOT NULL REFERENCES "订单表"(order_id),   -- 原订单编号
    renewal_order_id INTEGER NOT NULL REFERENCES "订单表"(order_id),    -- 续费生成的新订单编号
    renewal_date TEXT NOT NULL,                  -- 续费日期
    amount REAL NOT NULL                         -- 续费金额（元）
);
CREATE TABLE "退费表" (
    refund_id INTEGER PRIMARY KEY,               -- 退费单编号
    order_id INTEGER NOT NULL REFERENCES "订单表"(order_id),
    refund_date TEXT NOT NULL,                   -- 退费日期
    refund_amount REAL NOT NULL,                 -- 退费金额（元）
    refund_hours REAL NOT NULL,                  -- 退回课时数
    reason TEXT NOT NULL,                        -- 退费原因
    approver TEXT NOT NULL                       -- 审批人姓名
);
-- >>> SEEDS
INSERT INTO "校区表" VALUES (1, '西湖文三校区', '杭州', 8, '2022-01-08'), (2, '滨江江南校区', '杭州', 6, '2022-08-20'), (3, '上海五角场校区', '上海', 7, '2023-03-16'), (4, '南京夫子庙校区', '南京', 5, '2024-05-22'), (5, '苏州狮山校区', '苏州', 6, '2025-09-10');
INSERT INTO "课程包表" VALUES (1, '数学思维年卡', '思维素养', 96, 16800.00, 12, '6-12岁'), (2, '大语文精读年卡', '语文素养', 88, 14800.00, 12, '7-12岁'), (3, '新概念英语青少版', '英语', 120, 19800.00, 15, '8-14岁'), (4, '少儿编程Python进阶包', '编程科创', 64, 12800.00, 10, '9-15岁'), (5, '幼小衔接全能包', '幼小衔接', 72, 9800.00, 8, '5-7岁'), (6, '高中物理专项冲刺包', '高中学科', 48, 9600.00, 6, '15-18岁');
INSERT INTO "促销活动表" VALUES (1, '开学季直降500', '直降', '2023-02-01', '2023-03-15', 0.03, 42), (2, '暑期连报满减', '满减', '2023-06-20', '2023-08-31', 0.05, 68), (3, '老带新双方赠课', '赠课', '2024-03-01', '2024-05-31', 0.02, 35), (4, '双11课时狂欢', '满减', '2024-11-01', '2024-11-15', 0.08, 57), (5, '春季拼团立减', '拼团', '2025-03-05', '2025-04-20', 0.06, 49), (6, '周年庆感恩回馈', '直降', '2026-04-10', '2026-05-10', 0.04, 26);
INSERT INTO "学员表" VALUES (1, '沈星辰', '男', 9, '13805710001', 1, '2022-02-14'), (2, '孟真真', '女', 7, '13805710002', 1, '2022-04-03'), (3, '邵子谦', '男', 11, '13967891003', 1, '2022-09-18'), (4, '曾雨欣', '女', 10, '13705711004', 2, '2023-01-26'), (5, '卢一鸣', '男', 13, '15867891005', 2, '2023-05-09'), (6, '姜若涵', '女', 6, '18905711006', 3, '2023-10-21'), (7, '贺梓萱', '女', 8, '13605711007', 3, '2024-03-08'), (8, '龚浩铭', '男', 15, '18705711008', 4, '2024-07-15'), (9, '阮静姝', '女', 12, '15905711009', 4, '2025-02-27'), (10, '陶乐阳', '男', 9, '13505711010', 5, '2025-06-14'), (11, '孔诗涵', '女', 16, '13857811011', 2, '2026-01-10'), (12, '曹景行', '男', 5, '13906711012', 5, '2026-05-09');
INSERT INTO "销售顾问表" VALUES (1, '苏珊', 1, '资深', 0.045, 180000.00), (2, '金铭', 1, '正式', 0.030, 120000.00), (3, '文清', 2, '资深', 0.042, 160000.00), (4, '穆晓东', 2, '正式', 0.028, 110000.00), (5, '蓝心怡', 3, '正式', 0.030, 115000.00), (6, '樊嘉树', 4, '实习', 0.020, 80000.00), (7, '简安宁', 5, '资深', 0.045, 150000.00);
INSERT INTO "订单表" VALUES (1, 1, 1, 1, 1, 1, '2022-02-14', 16800.00, 16296.00, '微信', '已支付'), (2, 2, 5, 2, 1, NULL, '2022-04-03', 9800.00, 9800.00, '支付宝', '部分退费'), (3, 3, 1, 1, 1, NULL, '2022-09-18', 16800.00, 16800.00, '刷卡', '已支付'), (4, 3, 3, 1, 1, 1, '2023-03-02', 19800.00, 19206.00, '分期', '已支付'), (5, 4, 4, 3, 2, NULL, '2023-01-26', 12800.00, 12800.00, '微信', '已支付'), (6, 5, 6, 3, 2, NULL, '2023-05-09', 9600.00, 9600.00, '支付宝', '部分退费'), (7, 5, 1, 4, 2, 2, '2023-06-25', 16800.00, 15960.00, '微信', '已支付'), (8, 6, 5, 5, 3, NULL, '2023-10-21', 9800.00, 9800.00, '微信', '已支付'), (9, 7, 2, 5, 3, 3, '2024-03-08', 14800.00, 14504.00, '刷卡', '已支付'), (10, 8, 6, 6, 4, NULL, '2024-07-15', 9600.00, 9600.00, '分期', '已退费'), (11, 9, 1, 6, 4, NULL, '2025-02-27', 16800.00, 16800.00, '支付宝', '已支付'), (12, 10, 4, 7, 5, NULL, '2025-06-14', 12800.00, 12800.00, '微信', '部分退费'), (13, 11, 3, 3, 2, NULL, '2026-01-10', 19800.00, 19800.00, '刷卡', '已支付'), (14, 12, 5, 7, 5, 6, '2026-05-09', 9800.00, 9408.00, '微信', '已支付'), (15, 2, 2, 2, 1, 3, '2024-04-12', 14800.00, 14504.00, '支付宝', '已支付'), (16, 5, 4, 4, 2, NULL, '2024-06-30', 12800.00, 12800.00, '微信', '已支付'), (17, 9, 3, 6, 4, NULL, '2026-03-19', 19800.00, 19800.00, '分期', '部分退费'), (18, 4, 2, 3, 2, NULL, '2025-09-06', 14800.00, 14800.00, '微信', '已支付'), (19, 1, 1, 1, 1, NULL, '2024-03-01', 16800.00, 16800.00, '微信', '已支付'), (20, 7, 3, 5, 3, NULL, '2025-05-18', 19800.00, 19800.00, '支付宝', '已支付');
INSERT INTO "续费表" VALUES (1, 2, 2, 15, '2024-04-12', 14504.00), (2, 5, 7, 16, '2024-06-30', 12800.00), (3, 4, 5, 18, '2025-09-06', 14800.00), (4, 9, 11, 17, '2026-03-19', 19800.00), (5, 1, 1, 19, '2024-03-01', 16800.00), (6, 7, 9, 20, '2025-05-18', 19800.00), (7, 3, 3, 4, '2023-03-02', 19206.00);
INSERT INTO "退费表" VALUES (1, 6, '2023-07-18', 7200.00, 12, '效果不满意', '文清'), (2, 12, '2025-11-20', 3200.00, 6, '搬家转学', '简安宁'), (3, 10, '2025-03-04', 9600.00, 0, '课程时间冲突', '樊嘉树'), (4, 17, '2026-08-15', 6600.00, 16, '身体原因休学', '樊嘉树'), (5, 2, '2023-02-10', 4900.00, 24, '孩子不适应', '金铭');
