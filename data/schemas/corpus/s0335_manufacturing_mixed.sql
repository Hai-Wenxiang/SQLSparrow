-- SQLSparrow schema s0335 · 领域=制造 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE workshops (
    workshop_id INTEGER PRIMARY KEY,
    workshop_name TEXT NOT NULL,
    manager TEXT NOT NULL,
    headcount INTEGER NOT NULL,
    location TEXT NOT NULL
);
CREATE TABLE materials (
    material_id INTEGER PRIMARY KEY,
    material_code TEXT NOT NULL,
    material_name TEXT NOT NULL,
    category TEXT NOT NULL,
    unit TEXT NOT NULL,
    unit_price REAL NOT NULL
);
CREATE TABLE "领料单表" (
    "领料ID" INTEGER PRIMARY KEY,
    "领料单号" TEXT NOT NULL,
    "车间ID" INTEGER NOT NULL REFERENCES workshops(workshop_id),
    "领料日期" TEXT NOT NULL,
    "领料人" TEXT NOT NULL,
    "用途" TEXT NOT NULL,
    "总金额" REAL NOT NULL
);
CREATE TABLE "领料明细表" (
    "明细ID" INTEGER PRIMARY KEY,
    "领料ID" INTEGER NOT NULL REFERENCES "领料单表"("领料ID"),
    "物料ID" INTEGER NOT NULL REFERENCES materials(material_id),
    "数量" REAL NOT NULL,
    "单价" REAL NOT NULL,
    "金额" REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO workshops VALUES (1, '装配一车间', '龚志明', 86, '1号厂房东侧'), (2, '装配二车间', '白雪芹', 54, '1号厂房西侧'), (3, '涂装车间', '侯立业', 32, '2号厂房'), (4, '包装车间', '屠丽芳', 28, '3号厂房'), (5, '成品仓储部', '姚启明', 22, '成品仓库');
INSERT INTO materials VALUES (1, 'FR-X01', '铝合金车架总成', '车架', '副', 178.00), (2, 'FR-C02', '城市车钢制车架', '车架', '副', 145.00), (3, 'FK-101', '前叉总成', '前叉', '副', 86.00), (4, 'WH-201', '26寸双层轮组', '轮组', '只', 42.00), (5, 'WH-202', '28寸辐条轮组', '轮组', '只', 58.00), (6, 'CH-301', '变速链条', '链条', '条', 17.20), (7, 'SD-401', '禧玛诺变速套件', '传动', '套', 1450.00), (8, 'SD-402', '8速变速套件', '传动', '套', 320.00), (9, 'MT-501', '锂电助力电机', '电气', '只', 420.00), (10, 'ST-601', '座垫总成', '座垫', '只', 95.00);
INSERT INTO "领料单表" VALUES (1, 'LL220315-01', 1, '2022-03-15', '何俊杰', '山地车X1批量装配50台', 17400.00), (2, 'LL220926-01', 2, '2022-09-26', '郑雅琴', '城市车C2样车试制', 581.00), (3, 'LL231012-01', 2, '2023-10-12', '吕文瀚', '电动助力车E3装配20台', 13640.00), (4, 'LL240603-01', 1, '2024-06-03', '郑雅琴', '旅行车T5批量装配100台', 34700.00), (5, 'LL250324-01', 1, '2025-03-24', '何俊杰', '山地车X2升级款装配80台', 46560.00), (6, 'LL261028-01', 2, '2026-10-28', '吕文瀚', '电动助力车E4装配30台', 20520.00);
INSERT INTO "领料明细表" VALUES (1, 1, 1, 50, 178.00, 8900.00), (2, 1, 3, 50, 86.00, 4300.00), (3, 1, 4, 100, 42.00, 4200.00), (4, 2, 2, 1, 145.00, 145.00), (5, 2, 5, 2, 58.00, 116.00), (6, 2, 8, 1, 320.00, 320.00), (7, 3, 1, 20, 178.00, 3560.00), (8, 3, 4, 40, 42.00, 1680.00), (9, 3, 9, 20, 420.00, 8400.00), (10, 4, 2, 100, 145.00, 14500.00), (11, 4, 3, 100, 86.00, 8600.00), (12, 4, 5, 200, 58.00, 11600.00), (13, 5, 1, 80, 178.00, 14240.00), (14, 5, 4, 160, 42.00, 6720.00), (15, 5, 8, 80, 320.00, 25600.00), (16, 6, 1, 30, 178.00, 5340.00), (17, 6, 3, 30, 86.00, 2580.00), (18, 6, 9, 30, 420.00, 12600.00);
