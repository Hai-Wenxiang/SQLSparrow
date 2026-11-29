-- SQLSparrow schema s0345 · 领域=能源 · naming=en · comments=yes
-- 子域：重点排放企业碳排放核算与配额交易
-- >>> DDL
CREATE TABLE enterprises (
    enterprise_id INTEGER PRIMARY KEY,  -- 企业ID
    enterprise_name TEXT NOT NULL,      -- 企业名称
    industry TEXT NOT NULL,             -- 行业 火电/水泥/钢铁/化工/电解铝
    province TEXT NOT NULL,             -- 所在省份
    quota_tco2 REAL NOT NULL            -- 年度碳配额（吨CO2）
);
CREATE TABLE emission_records (
    record_id INTEGER PRIMARY KEY,      -- 记录ID
    enterprise_id INTEGER NOT NULL REFERENCES enterprises(enterprise_id),   -- 企业ID
    stat_year INTEGER NOT NULL,         -- 统计年度
    scope1_tco2 REAL NOT NULL,          -- 直接排放（范围一，吨CO2）
    scope2_tco2 REAL NOT NULL,          -- 间接排放（范围二，吨CO2）
    verify_status TEXT NOT NULL         -- 核查状态 已核查/待核查/复核中
);
CREATE TABLE energy_consumption (
    record_id INTEGER PRIMARY KEY,      -- 记录ID
    enterprise_id INTEGER NOT NULL REFERENCES enterprises(enterprise_id),   -- 企业ID
    stat_month TEXT NOT NULL,           -- 统计月份 YYYY-MM
    raw_coal_t REAL NOT NULL,           -- 原煤消耗（吨）
    electricity_mwh REAL NOT NULL,      -- 外购电量（MWh）
    natural_gas_km3 REAL NOT NULL,      -- 天然气消耗（万立方米）
    steam_t REAL NOT NULL               -- 外购蒸汽（吨）
);
CREATE TABLE allowance_trades (
    trade_id INTEGER PRIMARY KEY,       -- 交易ID
    seller_id INTEGER NOT NULL REFERENCES enterprises(enterprise_id),   -- 卖方企业ID
    buyer_id INTEGER NOT NULL REFERENCES enterprises(enterprise_id),    -- 买方企业ID
    trade_date TEXT NOT NULL,           -- 成交日期 YYYY-MM-DD
    volume_tco2 REAL NOT NULL,          -- 成交量（吨CO2）
    price REAL NOT NULL                 -- 成交价（元/吨CO2）
);
CREATE TABLE ccus_projects (
    project_id INTEGER PRIMARY KEY,     -- 项目ID
    enterprise_id INTEGER NOT NULL REFERENCES enterprises(enterprise_id),   -- 企业ID
    project_name TEXT NOT NULL,         -- 项目名称
    capture_tco2_year REAL NOT NULL,    -- 年捕集能力（吨CO2/年）
    commission_date TEXT NOT NULL,      -- 投运日期 YYYY-MM-DD
    status TEXT NOT NULL                -- 项目状态 运行中/中试/调试/建设中
);
CREATE TABLE verification_audits (
    audit_id INTEGER PRIMARY KEY,       -- 审核ID
    enterprise_id INTEGER NOT NULL REFERENCES enterprises(enterprise_id),   -- 企业ID
    audit_year INTEGER NOT NULL,        -- 审核年度
    audit_agency TEXT NOT NULL,         -- 第三方核查机构
    compliance TEXT NOT NULL,           -- 合规结论 合规/限期整改/不合规
    adjustment_tco2 REAL NOT NULL       -- 排放调增减量（吨CO2，负值为核减）
);
-- >>> SEEDS
INSERT INTO enterprises VALUES (1, '徐州华鑫发电有限公司', '火电', '江苏', 2860000.0), (2, '海螺水泥枞阳公司', '水泥', '安徽', 1560000.0), (3, '马钢合肥钢铁公司', '钢铁', '安徽', 4120000.0), (4, '湖北宜化化工股份有限公司', '化工', '湖北', 2380000.0), (5, '神火新疆铝业公司', '电解铝', '新疆', 5640000.0), (6, '金隅冀东唐山水泥', '水泥', '河北', 1180000.0), (7, '浙能嘉兴发电有限公司', '火电', '浙江', 3250000.0), (8, '宝武太钢集团公司', '钢铁', '山西', 5870000.0);
INSERT INTO emission_records VALUES (1, 1, 2022, 2650000.0, 210000.0, '已核查'), (2, 1, 2023, 2710000.0, 225000.0, '已核查'), (3, 1, 2024, 2580000.0, 232000.0, '已核查'), (4, 2, 2022, 1240000.0, 318000.0, '已核查'), (5, 2, 2023, 1310000.0, 332000.0, '已核查'), (6, 2, 2024, 1270000.0, 345000.0, '复核中'), (7, 3, 2022, 3480000.0, 742000.0, '已核查'), (8, 3, 2023, 3620000.0, 768000.0, '已核查'), (9, 3, 2024, 3550000.0, 795000.0, '已核查'), (10, 4, 2022, 1980000.0, 465000.0, '已核查'), (11, 4, 2023, 2050000.0, 481000.0, '已核查'), (12, 4, 2025, 1990000.0, 502000.0, '待核查'), (13, 5, 2023, 4890000.0, 652000.0, '已核查'), (14, 5, 2024, 5120000.0, 688000.0, '已核查'), (15, 6, 2023, 965000.0, 214000.0, '已核查'), (16, 6, 2024, 1010000.0, 228000.0, '待核查'), (17, 7, 2024, 2940000.0, 318000.0, '已核查'), (18, 8, 2024, 5210000.0, 606000.0, '复核中');
INSERT INTO energy_consumption VALUES (1, 1, '2024-05', 118000.0, 9800.0, 0.0, 0.0), (2, 1, '2024-08', 124500.0, 10400.0, 0.0, 0.0), (3, 1, '2025-01', 116200.0, 9200.0, 0.0, 0.0), (4, 2, '2024-06', 92000.0, 21000.0, 0.0, 0.0), (5, 2, '2024-11', 88500.0, 19800.0, 0.0, 0.0), (6, 3, '2024-09', 132000.0, 36000.0, 320.0, 5200.0), (7, 3, '2025-04', 128600.0, 34200.0, 300.0, 4900.0), (8, 4, '2024-07', 48000.0, 15600.0, 19500.0, 38000.0), (9, 4, '2025-02', 46500.0, 14800.0, 21000.0, 35600.0), (10, 4, '2025-09', 51000.0, 16500.0, 18800.0, 41200.0), (11, 5, '2024-10', 12500.0, 415000.0, 0.0, 0.0), (12, 5, '2025-03', 11800.0, 398000.0, 0.0, 0.0), (13, 5, '2025-08', 12200.0, 432000.0, 0.0, 0.0), (14, 6, '2025-05', 64500.0, 43000.0, 0.0, 0.0), (15, 6, '2025-12', 69800.0, 45600.0, 0.0, 0.0), (16, 7, '2025-06', 142000.0, 8900.0, 0.0, 0.0), (17, 7, '2025-10', 138500.0, 8500.0, 0.0, 0.0), (18, 7, '2026-03', 136200.0, 8300.0, 0.0, 0.0), (19, 8, '2025-07', 156000.0, 92000.0, 410.0, 6800.0), (20, 8, '2026-02', 162500.0, 88600.0, 390.0, 6400.0);
INSERT INTO allowance_trades VALUES (1, 1, 3, '2023-05-12', 20000.0, 58.5), (2, 2, 3, '2023-10-26', 12000.0, 63.2), (3, 7, 5, '2024-03-15', 30000.0, 71.8), (4, 1, 8, '2024-08-20', 15000.0, 78.4), (5, 2, 4, '2024-12-11', 8000.0, 84.6), (6, 7, 3, '2025-04-16', 26000.0, 89.2), (7, 6, 5, '2025-09-09', 5000.0, 93.5), (8, 1, 4, '2026-01-14', 18000.0, 96.8), (9, 7, 8, '2026-05-21', 24000.0, 101.2), (10, 2, 5, '2026-08-13', 10000.0, 104.6), (11, 6, 3, '2026-10-15', 6000.0, 102.8), (12, 1, 5, '2026-11-18', 22000.0, 105.3);
INSERT INTO ccus_projects VALUES (1, 2, '水泥窑尾气碳捕集示范', 150000.0, '2023-06-20', '运行中'), (2, 4, '化工尾气CO2回收利用', 92000.0, '2022-11-05', '运行中'), (3, 3, '钢厂煤气精脱碳中试', 8000.0, '2024-05-16', '中试'), (4, 1, '电厂烟气碳捕集中试', 6000.0, '2025-03-11', '调试'), (5, 6, '水泥厂矿化利用示范', 26000.0, '2024-10-22', '运行中'), (6, 8, '钢渣矿化固碳示范', 18000.0, '2025-08-08', '建设中');
INSERT INTO verification_audits VALUES (1, 1, 2022, '中国质量认证中心', '合规', 0.0), (2, 3, 2022, '中环联合认证中心', '合规', -12500.0), (3, 2, 2023, '北京中创碳投科技', '合规', 8600.0), (4, 4, 2023, '中国质量认证中心', '限期整改', -42000.0), (5, 5, 2023, 'SGS通标标准', '合规', 15600.0), (6, 3, 2024, '中环联合认证中心', '合规', -9800.0), (7, 7, 2024, '中国质量认证中心', '合规', 5200.0), (8, 6, 2024, '北京中创碳投科技', '不合规', -68000.0), (9, 1, 2025, '中环联合认证中心', '合规', 4300.0), (10, 8, 2025, 'SGS通标标准', '限期整改', -28000.0);
