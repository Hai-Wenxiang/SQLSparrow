-- SQLSparrow schema s0518 · 领域=政务 · naming=en · comments=no
-- 子域=河长制河道巡查管理（河长体系/巡河记录/问题上报/整改督办/水质监测）
-- >>> DDL
CREATE TABLE rivers (
    river_id INTEGER PRIMARY KEY,
    river_name TEXT NOT NULL,
    river_level TEXT NOT NULL,
    length_km REAL NOT NULL,
    district TEXT NOT NULL,
    water_target TEXT NOT NULL,
    river_status TEXT NOT NULL
);
CREATE TABLE river_chiefs (
    chief_id INTEGER PRIMARY KEY,
    chief_name TEXT NOT NULL,
    chief_type TEXT NOT NULL,
    title TEXT NOT NULL,
    phone TEXT NOT NULL,
    appointed_date TEXT NOT NULL,
    term_years INTEGER NOT NULL,
    river_id INTEGER NOT NULL REFERENCES rivers(river_id)
);
CREATE TABLE patrol_records (
    patrol_id INTEGER PRIMARY KEY,
    chief_id INTEGER NOT NULL REFERENCES river_chiefs(chief_id),
    river_id INTEGER NOT NULL REFERENCES rivers(river_id),
    patrol_date TEXT NOT NULL,
    patrol_type TEXT NOT NULL,
    distance_km REAL NOT NULL,
    issue_found INTEGER NOT NULL DEFAULT 0,
    patrol_result TEXT NOT NULL
);
CREATE TABLE issues (
    issue_id INTEGER PRIMARY KEY,
    patrol_id INTEGER NOT NULL REFERENCES patrol_records(patrol_id),
    river_id INTEGER NOT NULL REFERENCES rivers(river_id),
    issue_type TEXT NOT NULL,
    report_date TEXT NOT NULL,
    severity TEXT NOT NULL,
    penalty_amount REAL NOT NULL DEFAULT 0,
    issue_status TEXT NOT NULL
);
CREATE TABLE rectifications (
    rect_id INTEGER PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES issues(issue_id),
    responsible_unit TEXT NOT NULL,
    deadline TEXT NOT NULL,
    complete_date TEXT,
    rect_measure TEXT NOT NULL,
    cost REAL NOT NULL DEFAULT 0,
    rect_status TEXT NOT NULL
);
CREATE TABLE water_quality (
    sample_id INTEGER PRIMARY KEY,
    river_id INTEGER NOT NULL REFERENCES rivers(river_id),
    sample_date TEXT NOT NULL,
    sample_site TEXT NOT NULL,
    dissolved_oxygen REAL NOT NULL,
    ammonia_nitrogen REAL NOT NULL,
    ph REAL NOT NULL,
    grade TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO rivers VALUES (1, '澜川河', '省级', 87.5, '澜川市', 'Ⅲ类', '正常'), (2, '清溪河', '市级', 42.3, '澜川市', 'Ⅲ类', '正常'), (3, '浣花溪', '县级', 18.6, '青石县', 'Ⅳ类', '治理中'), (4, '皂角河', '市级', 56.1, '皂州镇', 'Ⅳ类', '正常'), (5, '马颊河', '乡级', 12.4, '马颊乡', 'Ⅴ类', '治理中'), (6, '落雁湖环湖河道', '县级', 9.8, '落雁镇', 'Ⅲ类', '正常'), (7, '双洎河', '市级', 63.7, '双洎市', 'Ⅳ类', '警戒'), (8, '柳荫渠', '乡级', 7.2, '柳荫镇', 'Ⅴ类', '正常');
INSERT INTO river_chiefs VALUES (1, '韩沉舟', '总河长', '市水务局局长', '13904281756', '2022-02-10', 5, 1), (2, '沈孤鹜', '总河长', '副市长', '13826509347', '2022-02-10', 5, 2), (3, '竹西畔', '流域河长', '区农业农村局局长', '13782901465', '2023-03-15', 4, 3), (4, '蓝澈', '河段长', '镇长', '13602947831', '2022-06-01', 5, 4), (5, '荀九思', '流域河长', '市生态环境局副局长', '13857106492', '2024-01-08', 3, 5), (6, '燕衔泥', '河段长', '村支书', '13968410275', '2023-05-20', 4, 6), (7, '顾湘帘', '河段长', '街道办主任', '13720459318', '2022-09-12', 5, 7), (8, '霍山明', '流域河长', '县水利局局长', '13890571246', '2023-11-03', 4, 8), (9, '温既明', '河段长', '镇水务站站长', '13675924810', '2024-04-18', 3, 4), (10, '甄落霞', '河段长', '村主任', '13941850762', '2025-02-25', 2, 1);
INSERT INTO patrol_records VALUES (1, 1, 1, '2025-04-12', '例行巡河', 6.2, 0, '正常'), (2, 3, 3, '2025-04-15', '例行巡河', 4.8, 2, '发现问题'), (3, 4, 4, '2025-05-03', '专项巡查', 8.5, 1, '发现问题'), (4, 6, 6, '2025-05-20', '夜间抽查', 3.1, 0, '正常'), (5, 5, 5, '2025-06-08', '例行巡河', 5.6, 3, '发现问题'), (6, 7, 7, '2025-06-19', '例行巡河', 7.4, 1, '发现问题'), (7, 2, 2, '2025-07-02', '例行巡河', 9.0, 0, '正常'), (8, 8, 8, '2025-07-25', '专项巡查', 3.3, 2, '发现问题'), (9, 9, 4, '2025-08-14', '例行巡河', 5.2, 1, '发现问题'), (10, 10, 1, '2025-09-05', '夜间抽查', 4.4, 0, '正常'), (11, 3, 3, '2025-10-11', '例行巡河', 4.6, 0, '正常'), (12, 4, 4, '2025-11-06', '例行巡河', 8.1, 2, '严重问题'), (13, 6, 6, '2025-12-09', '例行巡河', 2.9, 0, '正常'), (14, 5, 5, '2026-01-15', '例行巡河', 5.4, 1, '发现问题'), (15, 7, 7, '2026-02-27', '专项巡查', 6.8, 0, '正常'), (16, 8, 8, '2026-03-18', '例行巡河', 3.5, 1, '发现问题');
INSERT INTO issues VALUES (1, 2, 3, '非法排污', '2025-04-15', '严重', 50000.00, '整改中'), (2, 2, 3, '漂浮垃圾', '2025-04-15', '一般', 0.00, '已办结'), (3, 3, 4, '岸线侵占', '2025-05-03', '较重', 20000.00, '整改中'), (4, 5, 5, '非法排污', '2025-06-08', '严重', 80000.00, '已办结'), (5, 6, 7, '非法捕捞', '2025-06-19', '一般', 3000.00, '已回访'), (6, 8, 8, '违章搭建', '2025-07-25', '较重', 12000.00, '已办结'), (7, 8, 8, '漂浮垃圾', '2025-07-25', '一般', 0.00, '已回访'), (8, 9, 4, '非法捕捞', '2025-08-14', '较重', 8000.00, '已办结'), (9, 12, 4, '非法排污', '2025-11-06', '严重', 100000.00, '整改中'), (10, 12, 4, '岸线侵占', '2025-11-06', '较重', 30000.00, '已办结'), (11, 14, 5, '非法捕捞', '2026-01-15', '一般', 2000.00, '上报'), (12, 16, 8, '漂浮垃圾', '2026-03-18', '一般', 0.00, '整改中');
INSERT INTO rectifications VALUES (1, 1, '青石县生态环境分局', '2025-06-30', '2025-06-18', '封堵排污口并行政处罚', 46.0, '已验收'), (2, 2, '青石县水务局', '2025-05-10', '2025-04-18', '保洁队清捞转运', 1.2, '已验收'), (3, 3, '皂州镇人民政府', '2025-07-15', '2025-06-28', '拆除违建码头并复绿', 18.5, '已验收'), (4, 4, '马颊乡人民政府', '2025-08-20', '2025-07-30', '关停养殖直排口', 62.0, '已验收'), (5, 5, '双洎市公安环食药侦大队', '2025-07-10', '2025-06-24', '收网查处没收渔具', 0.5, '已验收'), (6, 6, '双洎市城市管理局', '2025-09-10', '2025-08-22', '拆除临河棚屋', 9.6, '已验收'), (7, 7, '柳荫镇环卫所', '2025-08-10', '2025-07-26', '河道保洁常态化', 3.0, '已验收'), (8, 8, '皂州镇农业服务中心', '2025-09-30', '2025-08-29', '收缴渔具并普法宣传', 0.8, '已验收'), (9, 9, '皂州镇人民政府', '2026-02-28', NULL, '沿岸截污管网建设', 320.0, '返工'), (10, 10, '皂州镇自然资源所', '2026-01-20', '2025-12-19', '拆解堆场并复绿还岸', 12.0, '待验收');
INSERT INTO water_quality VALUES (1, 1, '2025-03-10', '上游断面', 7.8, 0.32, 7.4, 'Ⅱ类'), (2, 1, '2025-03-10', '下游断面', 6.9, 0.58, 7.2, 'Ⅲ类'), (3, 2, '2025-04-08', '中游断面', 7.2, 0.41, 7.3, 'Ⅱ类'), (4, 3, '2025-04-22', '下游断面', 5.1, 1.26, 6.8, 'Ⅴ类'), (5, 3, '2025-07-22', '下游断面', 5.6, 0.94, 6.9, 'Ⅳ类'), (6, 4, '2025-05-16', '中游断面', 6.4, 0.72, 7.1, 'Ⅲ类'), (7, 4, '2025-11-16', '中游断面', 6.8, 0.65, 7.0, 'Ⅲ类'), (8, 5, '2025-06-18', '下游断面', 4.3, 1.85, 6.5, '劣Ⅴ类'), (9, 5, '2026-02-18', '下游断面', 4.9, 1.42, 6.6, 'Ⅴ类'), (10, 6, '2025-09-12', '环湖断面', 8.2, 0.21, 7.8, 'Ⅱ类'), (11, 7, '2025-10-09', '中游断面', 5.8, 1.05, 6.9, 'Ⅳ类'), (12, 7, '2026-03-12', '中游断面', 6.1, 0.88, 7.0, 'Ⅳ类'), (13, 8, '2025-08-20', '渠尾断面', 4.6, 1.63, 6.7, 'Ⅴ类'), (14, 1, '2026-04-10', '上游断面', 8.0, 0.29, 7.5, 'Ⅱ类');
