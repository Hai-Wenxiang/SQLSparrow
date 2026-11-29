-- SQLSparrow schema s0326 · 领域=制造 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL,               -- 供应商名称
    category TEXT NOT NULL,                    -- 供货类别
    city TEXT NOT NULL,                        -- 所在城市
    contact_person TEXT,                       -- 联系人
    phone TEXT,
    cooperation_years INTEGER NOT NULL,        -- 合作年限（年）
    quality_score REAL NOT NULL                -- 质量评分（0~100）
);
CREATE TABLE materials (
    material_id INTEGER PRIMARY KEY,
    material_code TEXT NOT NULL,               -- 物料编码
    material_name TEXT NOT NULL,               -- 物料名称
    category TEXT NOT NULL,                    -- 物料类别
    unit TEXT NOT NULL,                        -- 计量单位
    unit_price REAL NOT NULL,                  -- 参考单价（元）
    safety_stock INTEGER NOT NULL              -- 安全库存
);
CREATE TABLE purchase_orders (
    po_id INTEGER PRIMARY KEY,
    po_no TEXT NOT NULL,                       -- 采购单号
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    order_date TEXT NOT NULL,                  -- 下单日期 YYYY-MM-DD
    expected_date TEXT NOT NULL,               -- 预计到货日期
    status TEXT NOT NULL,                      -- 状态 待审批/执行中/部分到货/已完成/已取消
    total_amount REAL NOT NULL                 -- 订单总金额（元）
);
CREATE TABLE purchase_order_items (
    item_id INTEGER PRIMARY KEY,
    po_id INTEGER NOT NULL REFERENCES purchase_orders(po_id),
    material_id INTEGER NOT NULL REFERENCES materials(material_id),
    quantity REAL NOT NULL,                    -- 采购数量
    unit_price REAL NOT NULL,                  -- 成交单价（元）
    line_amount REAL NOT NULL                  -- 行金额（元）
);
CREATE TABLE incoming_inspections (
    inspection_id INTEGER PRIMARY KEY,
    po_id INTEGER NOT NULL REFERENCES purchase_orders(po_id),
    material_id INTEGER NOT NULL REFERENCES materials(material_id),
    inspect_date TEXT NOT NULL,                -- 检验日期 YYYY-MM-DD
    inspector TEXT NOT NULL,                   -- 检验员
    sampled_qty INTEGER NOT NULL,              -- 抽检数量
    qualified_qty INTEGER NOT NULL,            -- 合格数量
    defective_qty INTEGER NOT NULL,            -- 不合格数量
    result TEXT NOT NULL                       -- 结论 合格/让步接收/不合格
);
CREATE TABLE supplier_payments (
    payment_id INTEGER PRIMARY KEY,
    po_id INTEGER NOT NULL REFERENCES purchase_orders(po_id),
    pay_date TEXT NOT NULL,                    -- 付款日期 YYYY-MM-DD
    amount REAL NOT NULL,                      -- 付款金额（元）
    method TEXT NOT NULL,                      -- 付款方式 电汇/承兑汇票
    status TEXT NOT NULL                       -- 状态 已支付/部分支付
);
CREATE TABLE supplier_evaluations (
    eval_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    eval_year INTEGER NOT NULL,                -- 考核年度
    quality_score REAL NOT NULL,               -- 质量得分
    delivery_score REAL NOT NULL,              -- 交付得分
    price_score REAL NOT NULL,                 -- 价格得分
    service_score REAL NOT NULL,               -- 服务得分
    total_score REAL NOT NULL                  -- 综合得分
);
-- >>> SEEDS
INSERT INTO suppliers VALUES (1, '上海宝钢汽板贸易有限公司', '冷轧钢板', '上海', '周建军', '13701662001', 12, 96.5), (2, '江南铝业股份有限公司', '铝合金', '无锡', '吴国梁', '13905182002', 9, 94.0), (3, '华信紧固件制造有限公司', '紧固件', '宁波', '郑海峰', '13586562003', 7, 91.5), (4, '恒隆橡胶密封件厂', '密封件', '温州', '林巧英', '13606632004', 5, 88.0), (5, '粤美涂料化工有限公司', '涂料', '广州', '陈志明', '13922282005', 6, 90.5), (6, '沈阳标准件供销公司', '紧固件', '沈阳', '王铁柱', '13909882006', 14, 85.5), (7, '苏州线束电子有限公司', '线束', '苏州', '孙立群', '13706162007', 4, 93.0), (8, '浙江天台轴承有限公司', '轴承', '台州', '徐文彪', '13857662008', 8, 92.0);
INSERT INTO materials VALUES (1, 'MAT-SP01', '冷轧钢板SPCC 1.2mm', '冷轧钢板', '吨', 4850.00, 60), (2, 'MAT-AL02', '铝合金锭ADC12', '铝合金', '吨', 18600.00, 25), (3, 'MAT-BT03', '六角螺栓M10×30', '紧固件', '万件', 1250.00, 80), (4, 'MAT-BT04', '法兰螺母M10', '紧固件', '万件', 980.00, 60), (5, 'MAT-SE05', '丁腈橡胶O型圈', '密封件', '万件', 2100.00, 40), (6, 'MAT-PT06', '环氧富锌底漆', '涂料', '桶', 1680.00, 30), (7, 'MAT-PT07', '金属银面漆', '涂料', '桶', 2450.00, 20), (8, 'MAT-WH08', '低压线束总成', '线束', '套', 386.00, 500), (9, 'MAT-BR09', '深沟球轴承6204', '轴承', '千件', 6800.00, 15), (10, 'MAT-AL10', '铝型材6063-T5', '铝合金', '米', 32.50, 800);
INSERT INTO purchase_orders VALUES (1, 'PO-2022-0315', 1, '2022-03-15', '2022-04-05', '已完成', 485000.00), (2, 'PO-2022-0620', 2, '2022-06-20', '2022-07-10', '已完成', 372000.00), (3, 'PO-2022-0910', 3, '2022-09-10', '2022-09-25', '已完成', 98000.00), (4, 'PO-2023-0302', 4, '2023-03-02', '2023-03-20', '已完成', 126000.00), (5, 'PO-2023-0518', 1, '2023-05-18', '2023-06-08', '已完成', 582000.00), (6, 'PO-2023-0825', 5, '2023-08-25', '2023-09-12', '已完成', 84000.00), (7, 'PO-2024-0108', 6, '2024-01-08', '2024-01-30', '已取消', 76000.00), (8, 'PO-2024-0415', 7, '2024-04-15', '2024-05-10', '已完成', 231600.00), (9, 'PO-2024-0903', 8, '2024-09-03', '2024-09-20', '已完成', 204000.00), (10, 'PO-2025-0322', 2, '2025-03-22', '2025-04-15', '部分到货', 465000.00), (11, 'PO-2025-0811', 1, '2025-08-11', '2025-09-01', '已完成', 509250.00), (12, 'PO-2026-0217', 3, '2026-02-17', '2026-03-05', '执行中', 132000.00), (13, 'PO-2026-0906', 4, '2026-09-06', '2026-09-25', '执行中', 108500.00), (14, 'PO-2026-1110', 5, '2026-11-10', '2026-11-28', '待审批', 45900.00);
INSERT INTO purchase_order_items VALUES (1, 1, 1, 100, 4850.00, 485000.00), (2, 2, 2, 20, 18600.00, 372000.00), (3, 3, 3, 40, 1250.00, 50000.00), (4, 3, 4, 48, 1000.00, 48000.00), (5, 4, 5, 60, 2100.00, 126000.00), (6, 5, 1, 120, 4850.00, 582000.00), (7, 6, 6, 30, 1680.00, 50400.00), (8, 6, 7, 14, 2400.00, 33600.00), (9, 7, 3, 40, 1250.00, 50000.00), (10, 7, 4, 26, 1000.00, 26000.00), (11, 8, 8, 600, 386.00, 231600.00), (12, 9, 9, 30, 6800.00, 204000.00), (13, 10, 2, 25, 18600.00, 465000.00), (14, 11, 1, 105, 4850.00, 509250.00), (15, 12, 3, 60, 1250.00, 75000.00), (16, 12, 4, 57, 1000.00, 57000.00), (17, 13, 5, 50, 2170.00, 108500.00), (18, 14, 6, 20, 1680.00, 33600.00), (19, 14, 7, 5, 2460.00, 12300.00);
INSERT INTO incoming_inspections VALUES (1, 1, 1, '2022-04-03', '王丽娟', 5, 5, 0, '合格'), (2, 2, 2, '2022-07-08', '王丽娟', 4, 4, 0, '合格'), (3, 3, 3, '2022-09-22', '马涛', 3, 3, 0, '合格'), (4, 3, 4, '2022-09-22', '马涛', 3, 2, 1, '不合格'), (5, 4, 5, '2023-03-18', '王丽娟', 3, 3, 0, '合格'), (6, 5, 1, '2023-06-05', '马涛', 6, 6, 0, '合格'), (7, 6, 6, '2023-09-10', '李星野', 2, 2, 0, '合格'), (8, 8, 8, '2024-05-06', '王丽娟', 10, 9, 1, '让步接收'), (9, 9, 9, '2024-09-18', '马涛', 3, 3, 0, '合格'), (10, 10, 2, '2025-04-08', '王丽娟', 4, 3, 1, '不合格'), (11, 11, 1, '2025-08-28', '马涛', 5, 5, 0, '合格'), (12, 13, 5, '2026-09-22', '王丽娟', 3, 3, 0, '合格');
INSERT INTO supplier_payments VALUES (1, 1, '2022-04-12', 485000.00, '电汇', '已支付'), (2, 2, '2022-07-15', 372000.00, '承兑汇票', '已支付'), (3, 3, '2022-09-28', 98000.00, '电汇', '已支付'), (4, 4, '2023-03-25', 126000.00, '电汇', '已支付'), (5, 5, '2023-06-12', 582000.00, '电汇', '已支付'), (6, 6, '2023-09-15', 84000.00, '电汇', '已支付'), (7, 8, '2024-05-20', 231600.00, '承兑汇票', '已支付'), (8, 9, '2024-09-25', 204000.00, '电汇', '已支付'), (9, 10, '2025-04-20', 279000.00, '电汇', '部分支付'), (10, 11, '2025-09-02', 509250.00, '电汇', '已支付');
INSERT INTO supplier_evaluations VALUES (1, 1, 2025, 96.0, 93.0, 88.0, 92.0, 92.3), (2, 2, 2025, 95.0, 90.0, 85.0, 90.0, 90.0), (3, 3, 2025, 90.0, 88.0, 92.0, 86.0, 89.0), (4, 4, 2025, 88.0, 85.0, 84.0, 88.0, 86.3), (5, 5, 2025, 91.0, 87.0, 83.0, 89.0, 87.5), (6, 6, 2025, 84.0, 80.0, 90.0, 78.0, 83.0), (7, 7, 2025, 94.0, 92.0, 86.0, 91.0, 90.8), (8, 8, 2025, 93.0, 89.0, 87.0, 88.0, 89.3), (9, 1, 2023, 94.0, 90.0, 87.0, 91.0, 90.5), (10, 3, 2023, 92.0, 89.0, 93.0, 88.0, 90.5), (11, 6, 2023, 86.0, 82.0, 91.0, 80.0, 84.8);
