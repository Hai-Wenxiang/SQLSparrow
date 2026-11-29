-- SQLSparrow schema s0405 · 领域=财务 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE dwb (
    dw_id INTEGER PRIMARY KEY,          -- 单位ID
    dwmc TEXT NOT NULL,                 -- 单位名称
    frdb TEXT NOT NULL,                 -- 法定代表人
    zczb REAL NOT NULL,                 -- 注册资本（万元）
    ssbk TEXT NOT NULL                  -- 上市板块 主板/创业板/科创板/未上市
);
CREATE TABLE dbhtb (
    dbht_id INTEGER PRIMARY KEY,        -- 担保合同ID
    dbdw_id INTEGER NOT NULL REFERENCES dwb(dw_id), -- 担保方单位ID
    bdbdw_id INTEGER NOT NULL REFERENCES dwb(dw_id), -- 被担保方单位ID
    dbje REAL NOT NULL,                 -- 担保金额（万元）
    dblx TEXT NOT NULL,                 -- 担保类型 连带责任保证/一般保证/抵押担保
    dbqsrq TEXT NOT NULL,               -- 担保起始日期 YYYY-MM-DD
    dbjzrq TEXT NOT NULL,               -- 担保到期日期 YYYY-MM-DD
    htzt TEXT NOT NULL                  -- 合同状态 履行中/已到期/已解除
);
CREATE TABLE dyzywb (
    dyzw_id INTEGER PRIMARY KEY,        -- 抵押质押物ID
    dbht_id INTEGER NOT NULL REFERENCES dbhtb(dbht_id), -- 关联担保合同ID
    zwmc TEXT NOT NULL,                 -- 担保物名称
    zwlb TEXT NOT NULL,                 -- 担保物类别 不动产/机器设备/股权/存货/收益权
    pgjz REAL NOT NULL,                 -- 评估价值（万元）
    zwzt TEXT NOT NULL                  -- 担保物状态 在押/已解押/已处置
);
CREATE TABLE ssajb (
    ssaj_id INTEGER PRIMARY KEY,        -- 诉讼案件ID
    dw_id INTEGER NOT NULL REFERENCES dwb(dw_id),   -- 当事单位ID
    ajmc TEXT NOT NULL,                 -- 案件名称
    ajlb TEXT NOT NULL,                 -- 案件类别 合同纠纷/劳动争议/知识产权/侵权责任
    ssje REAL NOT NULL,                 -- 涉案金额（万元）
    larq TEXT NOT NULL,                 -- 立案日期 YYYY-MM-DD
    ajzt TEXT NOT NULL                  -- 案件状态 一审审理中/二审审理中/已判决待执行/已执行/已和解
);
CREATE TABLE lsswb (
    ls_id INTEGER PRIMARY KEY,          -- 律所ID
    lssmc TEXT NOT NULL,                -- 律所名称
    szcs TEXT NOT NULL,                 -- 所在城市
    zyly TEXT NOT NULL,                 -- 主要业务领域
    hzpf REAL NOT NULL DEFAULT 0        -- 合作评分 0~5
);
CREATE TABLE lsfejlb (
    lfjl_id INTEGER PRIMARY KEY,        -- 律师费记录ID
    ssaj_id INTEGER NOT NULL REFERENCES ssajb(ssaj_id), -- 关联案件ID
    ls_id INTEGER NOT NULL REFERENCES lsswb(ls_id), -- 律所ID
    fyje REAL NOT NULL,                 -- 费用金额（万元）
    fyri TEXT NOT NULL,                 -- 费用发生日期 YYYY-MM-DD
    fylx TEXT NOT NULL                  -- 费用类型 前期顾问/代理费/专家论证
);
CREATE TABLE yjfzb (
    yjf_id INTEGER PRIMARY KEY,         -- 预计负债计提ID
    ssaj_id INTEGER REFERENCES ssajb(ssaj_id),      -- 关联诉讼案件ID 可空
    dbht_id INTEGER REFERENCES dbhtb(dbht_id),      -- 关联担保合同ID 可空
    jtje REAL NOT NULL,                 -- 计提金额（万元）
    jtrq TEXT NOT NULL,                 -- 计提日期 YYYY-MM-DD
    jtzt TEXT NOT NULL                  -- 计提状态 已计提/已结转/已冲销
);
CREATE TABLE cnsxb (
    cnx_id INTEGER PRIMARY KEY,         -- 承诺事项ID
    dw_id INTEGER NOT NULL REFERENCES dwb(dw_id),   -- 承诺单位ID
    cnxmc TEXT NOT NULL,                -- 承诺名称
    cnlb TEXT NOT NULL,                 -- 承诺类别 资本支出承诺/对外捐赠承诺/研发投入承诺/购买承诺
    cnje REAL NOT NULL,                 -- 承诺金额（万元）
    cnrq TEXT NOT NULL,                 -- 承诺日期 YYYY-MM-DD
    zxzt TEXT NOT NULL                  -- 履行状态 未履行/部分履行/已履行
);
CREATE TABLE cpzjb (
    zbj_id INTEGER PRIMARY KEY,         -- 质保金记录ID
    dw_id INTEGER NOT NULL REFERENCES dwb(dw_id),   -- 单位ID
    nd INTEGER NOT NULL,                -- 年度
    cppz TEXT NOT NULL,                 -- 产品品种
    jtje REAL NOT NULL,                 -- 本期计提金额（万元）
    syje REAL NOT NULL,                 -- 本期使用金额（万元）
    yje REAL NOT NULL                   -- 期末余额（万元）
);
CREATE TABLE fxpjb (
    fpj_id INTEGER PRIMARY KEY,         -- 风险评级ID
    dw_id INTEGER NOT NULL REFERENCES dwb(dw_id),   -- 被评级单位ID
    pcyf TEXT NOT NULL,                 -- 评定月份 YYYY-MM
    dj TEXT NOT NULL,                   -- 评级等级 低/中低/中/中高/高
    fxz INTEGER NOT NULL,               -- 风险值 0~100
    pjry TEXT NOT NULL                  -- 评级人员
);
CREATE TABLE jajlb (
    jajl_id INTEGER PRIMARY KEY,        -- 结案解除记录ID
    ssaj_id INTEGER REFERENCES ssajb(ssaj_id),      -- 关联诉讼案件ID 可空
    dbht_id INTEGER REFERENCES dbhtb(dbht_id),      -- 关联担保合同ID 可空
    jarq TEXT NOT NULL,                 -- 结案日期 YYYY-MM-DD
    jafs TEXT NOT NULL,                 -- 结案方式 调解结案/判决执行结案/担保期满结清/担保期满解除
    sfze REAL NOT NULL                  -- 实付总额（万元）
);
CREATE TABLE plxmb (
    pljl_id INTEGER PRIMARY KEY,        -- 披露记录ID
    dw_id INTEGER NOT NULL REFERENCES dwb(dw_id),   -- 披露主体单位ID
    nd INTEGER NOT NULL,                -- 披露年度
    plcsm TEXT NOT NULL,                -- 披露事项说明
    jzje REAL NOT NULL,                 -- 涉及金额（万元）
    bblx TEXT NOT NULL,                 -- 报表类别 年报/半年报/一季报/审计报告
    plzt TEXT NOT NULL                  -- 披露状态 已披露/待披露/延期披露
);
CREATE TABLE dbfjlb (
    dbf_id INTEGER PRIMARY KEY,         -- 担保费记录ID
    dbht_id INTEGER NOT NULL REFERENCES dbhtb(dbht_id), -- 关联担保合同ID
    fjje REAL NOT NULL,                 -- 担保费用（万元）
    fjri TEXT NOT NULL,                 -- 费用缴纳日期 YYYY-MM-DD
    jfzt TEXT NOT NULL                  -- 缴纳状态 未缴纳/已缴纳/分期中
);
-- >>> SEEDS
INSERT INTO dwb VALUES (1, '华澜重工集团股份有限公司', '唐建军', 86000.00, '主板'), (2, '华澜环保科技有限公司', '骆文萱', 15000.00, '科创板'), (3, '华澜新材料股份有限公司', '白书豪', 32000.00, '创业板'), (4, '华澜置业发展有限公司', '邱子昂', 56000.00, '未上市'), (5, '华澜国际贸易有限公司', '蒋一鸣', 8000.00, '未上市'), (6, '华澜水务运营有限公司', '施晓峰', 21000.00, '主板');
INSERT INTO dbhtb VALUES (1, 1, 2, 12000.00, '连带责任保证', '2022-03-15', '2025-03-14', '已到期'), (2, 1, 3, 18000.00, '连带责任保证', '2022-09-20', '2026-09-19', '履行中'), (3, 2, 5, 4500.00, '一般保证', '2023-01-10', '2025-01-09', '已到期'), (4, 6, 4, 22000.00, '抵押担保', '2023-07-08', '2026-11-30', '履行中'), (5, 1, 4, 26000.00, '连带责任保证', '2024-02-18', '2026-12-15', '履行中'), (6, 3, 5, 6000.00, '一般保证', '2024-05-30', '2026-05-29', '履行中'), (7, 6, 2, 9000.00, '抵押担保', '2022-11-12', '2024-11-11', '已解除'), (8, 3, 2, 12000.00, '连带责任保证', '2025-08-25', '2026-10-31', '履行中');
INSERT INTO dyzywb VALUES (1, 4, '滨江水务大厦裙楼3层', '不动产', 31000.00, '在押'), (2, 4, '中心城区供水管网收益权', '收益权', 18000.00, '在押'), (3, 7, '临港二号线水厂设备', '机器设备', 12500.00, '已解押'), (4, 2, '全资子公司28%股权', '股权', 20500.00, '在押'), (5, 8, '甬江新材料产业园B2厂房', '不动产', 16000.00, '在押'), (6, 3, '漳州镁合金库存批次', '存货', 4800.00, '已处置');
INSERT INTO ssajb VALUES (1, 4, '翡翠湾项目施工合同纠纷', '合同纠纷', 5800.00, '2022-05-12', '已和解'), (2, 5, '进口锰矿石货损索赔', '合同纠纷', 1250.00, '2022-08-30', '已执行'), (3, 2, '老厂房拆除劳务纠纷', '劳动争议', 320.00, '2023-02-14', '已和解'), (4, 3, '稀土永磁材料专利侵权案', '知识产权', 9800.00, '2023-06-05', '二审审理中'), (5, 4, '购房业主逾期交付索赔', '合同纠纷', 2400.00, '2024-03-21', '已判决待执行'), (6, 1, '焊接设备供应商质量侵权', '侵权责任', 1600.00, '2024-09-10', '一审审理中'), (7, 6, '排污相邻权纠纷', '侵权责任', 750.00, '2025-04-18', '二审审理中'), (8, 5, '商标被抢注异议案', '知识产权', 180.00, '2025-11-02', '已判决待执行'), (9, 3, '高管竞业限制争议', '劳动争议', 450.00, '2026-02-27', '一审审理中');
INSERT INTO lsswb VALUES (1, '浙江天册律师事务所', '杭州', '商事诉讼', 4.8), (2, '北京中伦（杭州）分所', '杭州', '知识产权', 4.6), (3, '上海锦天城（杭州）分所', '杭州', '公司合规', 4.5), (4, '国浩律师（杭州）事务所', '杭州', '劳动人事', 4.2), (5, '浙江泽大律师事务所', '杭州', '建工房地产', 4.3);
INSERT INTO lsfejlb VALUES (1, 1, 5, 28.0, '2022-06-20', '代理费'), (2, 2, 1, 15.0, '2022-09-25', '前期顾问'), (3, 3, 4, 6.5, '2023-03-10', '代理费'), (4, 4, 2, 45.0, '2023-07-15', '代理费'), (5, 4, 2, 12.0, '2024-03-08', '专家论证'), (6, 5, 5, 22.0, '2024-04-22', '代理费'), (7, 6, 3, 14.0, '2024-10-11', '代理费'), (8, 7, 5, 9.0, '2025-05-06', '前期顾问'), (9, 8, 1, 5.5, '2025-11-20', '代理费'), (10, 9, 4, 4.8, '2026-03-15', '前期顾问');
INSERT INTO yjfzb VALUES (1, 1, NULL, 3500.00, '2022-12-31', '已结转'), (2, 2, NULL, 800.00, '2022-12-31', '已计提'), (3, NULL, 2, 4200.00, '2023-12-31', '已计提'), (4, 3, NULL, 260.00, '2023-12-31', '已结转'), (5, 4, NULL, 5200.00, '2024-12-31', '已计提'), (6, NULL, 5, 9800.00, '2024-12-31', '已计提'), (7, 5, NULL, 2400.00, '2025-06-30', '已结转'), (8, 6, NULL, 620.00, '2025-12-31', '已计提'), (9, NULL, 6, 2500.00, '2025-12-31', '已冲销'), (10, 7, NULL, 380.00, '2025-12-31', '已计提'), (11, 8, NULL, 120.00, '2026-06-30', '已计提');
INSERT INTO cnsxb VALUES (1, 1, '智能焊接产线扩建投资承诺', '资本支出承诺', 42000.00, '2022-04-15', '已履行'), (2, 2, '农村污水治理设备捐赠承诺', '对外捐赠承诺', 800.00, '2023-03-28', '已履行'), (3, 4, '人才公寓二期建设承诺', '资本支出承诺', 26000.00, '2023-10-09', '部分履行'), (4, 3, '镍氢电池材料研发投入承诺', '研发投入承诺', 9500.00, '2024-01-19', '部分履行'), (5, 6, '引黄入企节水改造承诺', '资本支出承诺', 13000.00, '2024-08-02', '未履行'), (6, 5, '进口大豆采购预付承诺', '购买承诺', 7200.00, '2025-05-16', '部分履行'), (7, 2, '碳中和示范园区共建承诺', '资本支出承诺', 5600.00, '2025-09-24', '未履行'), (8, 1, '助学基金续捐承诺', '对外捐赠承诺', 1200.00, '2026-01-08', '已履行');
INSERT INTO cpzjb VALUES (1, 1, 2022, '桥式起重机', 1800.00, 1250.00, 550.00), (2, 1, 2023, '桥式起重机', 2000.00, 1900.00, 650.00), (3, 3, 2023, '镁合金板材', 1400.00, 900.00, 500.00), (4, 2, 2024, '一体化污水处理设备', 1100.00, 620.00, 480.00), (5, 3, 2024, '镁合金板材', 1500.00, 1350.00, 650.00), (6, 6, 2025, '智能供水机组', 900.00, 480.00, 420.00), (7, 1, 2025, '盾构机', 2600.00, 1500.00, 1100.00), (8, 3, 2025, '镁合金板材', 1600.00, 1450.00, 800.00), (9, 2, 2026, '一体化污水处理设备', 1200.00, 300.00, 1380.00);
INSERT INTO fxpjb VALUES (1, 1, '2023-06', '中', 42, '费慧敏'), (2, 2, '2023-06', '中低', 31, '费慧敏'), (3, 4, '2023-12', '中高', 68, '郭云舟'), (4, 5, '2023-12', '中', 45, '郭云舟'), (5, 3, '2024-06', '中', 48, '费慧敏'), (6, 4, '2024-12', '高', 82, '郭云舟'), (7, 6, '2024-12', '中低', 28, '费慧敏'), (8, 1, '2025-06', '中低', 33, '郭云舟'), (9, 5, '2025-06', '中高', 71, '费慧敏'), (10, 2, '2025-12', '中', 40, '郭云舟'), (11, 4, '2026-06', '高', 88, '费慧敏'), (12, 6, '2026-06', '低', 15, '郭云舟');
INSERT INTO jajlb VALUES (1, 1, NULL, '2022-11-26', '调解结案', 4100.00), (2, 3, NULL, '2023-08-02', '调解结案', 210.00), (3, 2, NULL, '2024-06-30', '判决执行结案', 1180.00), (4, NULL, 7, '2024-10-15', '担保期满解除', 0.00), (5, NULL, 3, '2025-01-09', '担保期满结清', 0.00), (6, NULL, 1, '2025-03-14', '担保期满结清', 0.00);
INSERT INTO plxmb VALUES (1, 1, 2022, '对华澜环保借款担保事项', 12000.00, '年报', '已披露'), (2, 4, 2022, '翡翠湾项目预计负债计提', 3500.00, '年报', '已披露'), (3, 5, 2022, '锰矿石货损索赔诉讼', 1250.00, '半年报', '延期披露'), (4, 2, 2023, '对华澜国贸一般保证事项', 4500.00, '年报', '已披露'), (5, 3, 2023, '镁合金板材质保准备金计提', 1400.00, '年报', '已披露'), (6, 4, 2024, '购房业主索赔判决事项', 2400.00, '审计报告', '已披露'), (7, 6, 2024, '对华澜置业抵押担保事项', 22000.00, '年报', '待披露'), (8, 5, 2025, '商标异议案件风险敞口', 180.00, '半年报', '待披露'), (9, 1, 2025, '盾构机质保准备金余额', 1100.00, '年报', '已披露'), (10, 3, 2026, '高管竞业限制争议案件', 450.00, '一季报', '已披露'), (11, 4, 2026, '翡翠湾后续赔偿安排', 1600.00, '审计报告', '待披露');
INSERT INTO dbfjlb VALUES (1, 1, 96.00, '2022-04-10', '已缴纳'), (2, 2, 144.00, '2022-10-20', '已缴纳'), (3, 3, 27.00, '2023-02-08', '已缴纳'), (4, 4, 176.00, '2023-08-05', '分期中'), (5, 5, 208.00, '2024-03-15', '已缴纳'), (6, 6, 42.00, '2024-06-12', '未缴纳'), (7, 7, 54.00, '2022-12-01', '已缴纳'), (8, 8, 84.00, '2025-09-18', '分期中');
