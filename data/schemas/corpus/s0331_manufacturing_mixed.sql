-- SQLSparrow schema s0331 · 领域=制造 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE products (
    "产品ID" INTEGER PRIMARY KEY,
    "产品编码" TEXT NOT NULL,
    "产品名称" TEXT NOT NULL,
    "类别" TEXT NOT NULL,
    "单位" TEXT NOT NULL,
    "标准成本" REAL NOT NULL
);
CREATE TABLE work_centers (
    "中心ID" INTEGER PRIMARY KEY,
    "中心名称" TEXT NOT NULL,
    "所属车间" TEXT NOT NULL,
    "设备台数" INTEGER NOT NULL,
    "班制" TEXT NOT NULL
);
CREATE TABLE components (
    "物料ID" INTEGER PRIMARY KEY,
    "物料编码" TEXT NOT NULL,
    "物料名称" TEXT NOT NULL,
    "类别" TEXT NOT NULL,
    "单位" TEXT NOT NULL,
    "单价" REAL NOT NULL
);
CREATE TABLE bom_headers (
    "BOMID" INTEGER PRIMARY KEY,
    "产品ID" INTEGER NOT NULL REFERENCES products("产品ID"),
    "版本号" TEXT NOT NULL,
    "生效日期" TEXT NOT NULL,
    "状态" TEXT NOT NULL,
    "单台材料成本" REAL NOT NULL
);
CREATE TABLE bom_lines (
    "行ID" INTEGER PRIMARY KEY,
    "BOMID" INTEGER NOT NULL REFERENCES bom_headers("BOMID"),
    "物料ID" INTEGER NOT NULL REFERENCES components("物料ID"),
    "单机用量" REAL NOT NULL,
    "损耗率" REAL NOT NULL
);
CREATE TABLE routings (
    "工序ID" INTEGER PRIMARY KEY,
    "产品ID" INTEGER NOT NULL REFERENCES products("产品ID"),
    "工序号" INTEGER NOT NULL,
    "工序名称" TEXT NOT NULL,
    "工作中心" TEXT NOT NULL,
    "标准工时" REAL NOT NULL,
    "设备要求" TEXT
);
-- >>> SEEDS
INSERT INTO products VALUES (1, 'ET-D01', '单速锂电钻', '家用电动工具', '台', 186.00), (2, 'ET-D02', '双速冲击钻', '家用电动工具', '台', 298.00), (3, 'ET-A03', '角磨机100', '金属切割打磨', '台', 245.00), (4, 'ET-S04', '曲线锯', '木工电动工具', '台', 276.00), (5, 'ET-W05', '锂电扳手', '汽修电动工具', '台', 356.00), (6, 'ET-B06', '锂电池包20V', '配件', '块', 128.00);
INSERT INTO work_centers VALUES (1, '装配一线', '总装车间', 18, '两班制'), (2, '装配二线', '总装车间', 12, '两班制'), (3, '测试区', '品管车间', 6, '白班'), (4, '包装区', '总装车间', 8, '两班制'), (5, '机加区', '结构件车间', 10, '两班制');
INSERT INTO components VALUES (1, 'CP-01', '20V锂电池电芯组', '电气元件', '组', 52.00), (2, 'CP-02', '直流电机总成', '电气元件', '只', 38.00), (3, 'CP-03', '控制电路板', '电气元件', '块', 16.50), (4, 'CP-04', 'LED灯组件', '电气元件', '套', 3.20), (5, 'CP-05', '齿轮箱总成', '机构件', '只', 26.80), (6, 'CP-06', '机壳组件', '机构件', '套', 33.00), (7, 'CP-07', '夹头组件', '机构件', '只', 12.50), (8, 'CP-08', '快充充电器', '电气元件', '只', 22.00), (9, 'CP-09', '彩盒包装', '包材', '套', 4.50), (10, 'CP-10', '配件包（充电器+彩盒+说明书）', '包材', '套', 26.50);
INSERT INTO bom_headers VALUES (1, 1, 'V2.1', '2022-06-01', '使用中', 166.00), (2, 2, 'V1.3', '2023-02-15', '使用中', 152.00), (3, 3, 'V3.0', '2023-08-01', '使用中', 100.00), (4, 5, 'V2.0', '2025-01-20', '使用中', 123.00), (5, 1, 'V1.0', '2022-01-01', '停用', 123.00);
INSERT INTO bom_lines VALUES (1, 1, 1, 1.0, 0.00), (2, 1, 2, 1.0, 0.02), (3, 1, 3, 1.0, 0.00), (4, 1, 6, 1.0, 0.01), (5, 1, 10, 1.0, 0.00), (6, 2, 1, 1.0, 0.00), (7, 2, 2, 1.0, 0.02), (8, 2, 3, 1.0, 0.00), (9, 2, 6, 1.0, 0.01), (10, 2, 7, 1.0, 0.00), (11, 3, 2, 1.0, 0.02), (12, 3, 3, 1.0, 0.00), (13, 3, 6, 1.0, 0.01), (14, 3, 7, 1.0, 0.00), (15, 4, 1, 1.0, 0.00), (16, 4, 2, 1.0, 0.02), (17, 4, 6, 1.0, 0.01), (18, 5, 1, 1.0, 0.00), (19, 5, 2, 1.0, 0.02), (20, 5, 6, 1.0, 0.01);
INSERT INTO routings VALUES (1, 1, 10, '电机压装', '装配一线', 3.5, '电动压装机'), (2, 1, 20, '电芯焊接', '装配一线', 4.2, '超声焊机'), (3, 1, 30, '整机装配', '装配一线', 6.0, '装配台'), (4, 1, 40, '性能测试', '测试区', 2.5, '耐压测试仪'), (5, 1, 50, '包装入库', '包装区', 1.8, '自动封箱机'), (6, 2, 10, '电机压装', '装配一线', 3.5, '电动压装机'), (7, 2, 20, '电芯焊接', '装配一线', 4.2, '超声焊机'), (8, 2, 30, '整机装配', '装配一线', 7.5, '装配台'), (9, 2, 40, '性能测试', '测试区', 3.0, '耐压测试仪'), (10, 3, 10, '整机装配', '装配二线', 5.5, '装配台'), (11, 3, 20, '空载试运转', '测试区', 2.0, '试转台'), (12, 3, 30, '包装入库', '包装区', 1.8, '自动封箱机');
