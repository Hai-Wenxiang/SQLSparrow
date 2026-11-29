-- SQLSparrow schema s0328 · 领域=制造 · naming=mixed · comments=yes
-- >>> DDL
CREATE TABLE "产品表" (
    product_id INTEGER PRIMARY KEY,
    product_code TEXT NOT NULL,          -- 成品编码
    product_name TEXT NOT NULL,          -- 成品名称
    category TEXT NOT NULL,              -- 品类
    unit TEXT NOT NULL,                  -- 单位
    unit_price REAL NOT NULL             -- 单价（元）
);
CREATE TABLE "质检员表" (
    inspector_id INTEGER PRIMARY KEY,
    inspector_name TEXT NOT NULL,        -- 质检员姓名
    dept TEXT NOT NULL,                  -- 岗位 IQC/IPQC/OQC
    cert_level INTEGER NOT NULL,         -- 检验员资质等级 1~4
    hire_date TEXT NOT NULL,             -- 入职日期 YYYY-MM-DD
    monthly_batches INTEGER NOT NULL     -- 月均检验批次数
);
CREATE TABLE "缺陷类型表" (
    defect_id INTEGER PRIMARY KEY,
    defect_name TEXT NOT NULL,           -- 缺陷名称
    defect_level INTEGER NOT NULL,       -- 缺陷等级 1轻微 2一般 3严重
    standard_handling TEXT NOT NULL,     -- 标准处置方式
    rework_hours REAL NOT NULL           -- 单件返工工时（小时）
);
CREATE TABLE "质检记录表" (
    qc_id INTEGER PRIMARY KEY,
    qc_no TEXT NOT NULL,                 -- 质检单号
    product_id INTEGER NOT NULL REFERENCES "产品表"(product_id),
    batch_no TEXT NOT NULL,              -- 生产批次号
    inspect_date TEXT NOT NULL,          -- 检验日期 YYYY-MM-DD
    inspector_id INTEGER NOT NULL REFERENCES "质检员表"(inspector_id),
    sample_qty INTEGER NOT NULL,         -- 抽检数量
    defect_qty INTEGER NOT NULL,         -- 缺陷数量
    defect_rate REAL NOT NULL,           -- 缺陷率（%）
    result TEXT NOT NULL                 -- 结论 合格/让步接收/不合格
);
CREATE TABLE "缺陷明细表" (
    detail_id INTEGER PRIMARY KEY,
    qc_id INTEGER NOT NULL REFERENCES "质检记录表"(qc_id),
    defect_id INTEGER NOT NULL REFERENCES "缺陷类型表"(defect_id),
    defect_qty INTEGER NOT NULL,         -- 该缺陷数量
    severity TEXT NOT NULL               -- 严重程度 轻微/一般/严重
);
-- >>> SEEDS
INSERT INTO "产品表" VALUES (1, 'CNR-104', '插针式连接器', '连接器', '千件', 420.00), (2, 'REL-12V', '12V继电器', '继电器', '千件', 980.00), (3, 'SNS-T30', '温度传感器', '传感器', '千件', 1650.00), (4, 'PCB-4L', '四层线路板', '线路板', '片', 38.50), (5, 'CNR-208', '板对板连接器', '连接器', '千件', 1260.00), (6, 'SNS-P50', '压力传感器', '传感器', '千件', 2180.00), (7, 'LED-5730', '贴片LED灯珠', '元器件', '万件', 156.00), (8, 'PCB-2L', '双层线路板', '线路板', '片', 22.00);
INSERT INTO "质检员表" VALUES (1, '何静芳', 'IQC', 4, '2022-03-07', 96), (2, '罗建波', 'IQC', 3, '2022-09-12', 88), (3, '沈月娥', 'IPQC', 4, '2023-02-20', 110), (4, '蒋立诚', 'OQC', 3, '2023-10-09', 92), (5, '陶雅琴', 'IPQC', 2, '2024-06-17', 105), (6, '康志远', 'OQC', 4, '2025-04-21', 85);
INSERT INTO "缺陷类型表" VALUES (1, '端子变形', 2, '返工整形', 0.5), (2, '镀层脱落', 3, '报废', 0.0), (3, '焊点虚焊', 1, '返修重焊', 1.2), (4, '尺寸超差', 2, '挑选使用', 0.8), (5, '绝缘破损', 3, '报废', 0.0), (6, '丝印错位', 2, '重印返工', 0.6), (7, '缺件漏装', 1, '补件重检', 0.4), (8, '包装破损', 1, '更换包装', 0.2);
INSERT INTO "质检记录表" VALUES (1, 'QC22040501', 1, 'B2203-118', '2022-04-05', 1, 200, 3, 1.50, '不合格'), (2, 'QC22071801', 4, 'B2206-042', '2022-07-18', 2, 150, 0, 0.00, '合格'), (3, 'QC22103201', 7, 'B2209-205', '2022-10-13', 1, 500, 6, 1.20, '合格'), (4, 'QC23021801', 2, 'B2301-063', '2023-02-18', 3, 120, 5, 4.17, '不合格'), (5, 'QC23061101', 5, 'B2305-017', '2023-06-11', 3, 80, 1, 1.25, '让步接收'), (6, 'QC23102501', 3, 'B2310-088', '2023-10-25', 2, 60, 0, 0.00, '合格'), (7, 'QC24031701', 8, 'B2402-101', '2024-03-17', 4, 300, 2, 0.67, '合格'), (8, 'QC24072201', 1, 'B2406-230', '2024-07-22', 5, 200, 14, 7.00, '不合格'), (9, 'QC24111801', 6, 'B2411-055', '2024-11-18', 4, 50, 1, 2.00, '让步接收'), (10, 'QC25030901', 2, 'B2502-140', '2025-03-09', 6, 120, 2, 1.67, '合格'), (11, 'QC25082101', 4, 'B2507-338', '2025-08-21', 5, 150, 0, 0.00, '合格'), (12, 'QC26011502', 7, 'B2512-266', '2026-01-15', 6, 500, 11, 2.20, '合格'), (13, 'QC26060301', 5, 'B2605-102', '2026-06-03', 1, 80, 4, 5.00, '不合格'), (14, 'QC26101101', 3, 'B2609-171', '2026-10-11', 3, 60, 0, 0.00, '合格');
INSERT INTO "缺陷明细表" VALUES (1, 1, 1, 2, '一般'), (2, 1, 3, 1, '严重'), (3, 3, 6, 6, '一般'), (4, 4, 3, 3, '严重'), (5, 4, 8, 2, '轻微'), (6, 5, 4, 1, '一般'), (7, 7, 4, 2, '一般'), (8, 8, 1, 9, '一般'), (9, 8, 2, 5, '严重'), (10, 9, 3, 1, '严重'), (11, 10, 8, 2, '轻微'), (12, 12, 6, 11, '一般'), (13, 13, 1, 3, '一般'), (14, 13, 5, 1, '严重'), (15, 4, 2, 2, '严重');
