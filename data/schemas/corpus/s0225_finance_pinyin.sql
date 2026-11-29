-- SQLSparrow schema s0225 · 领域=财务 · naming=pinyin · comments=yes
-- 业务子域：应收票据贴现（承兑汇票/背书/贴现申请/托收/追索/转贴现）
-- >>> DDL
CREATE TABLE qyb (
    qy_id INTEGER PRIMARY KEY,          -- 出票企业ID（chuipiao qiye id）
    qymc TEXT NOT NULL,                 -- 企业名称（qiye mingcheng）
    ssqy TEXT NOT NULL,                 -- 所在区域（suozai quyu）
    xydj TEXT NOT NULL,                 -- 信用等级（xinyong dengji）：AAA/AA/A/B
    zczb REAL NOT NULL                  -- 注册资本（zhuce ziben），万元
);
CREATE TABLE pjzb (
    pj_id INTEGER PRIMARY KEY,          -- 票据ID（piaoju id）
    pjlx TEXT NOT NULL,                 -- 票据类型（piaoju leixing）：银行承兑汇票/商业承兑汇票
    qy_id INTEGER NOT NULL REFERENCES qyb(qy_id), -- 出票企业ID
    pmye REAL NOT NULL,                 -- 票面金额（piaomian jine），元
    cprq TEXT NOT NULL,                 -- 出票日期（chuipiao riqi）YYYY-MM-DD
    dqrq TEXT NOT NULL,                 -- 到期日期（daoqi riqi）YYYY-MM-DD
    pjzt TEXT NOT NULL                  -- 票据状态（piaoju zhuangtai）：在库/已贴现/已背书转让/已质押/已到期托收/拒付
);
CREATE TABLE bsb (
    bs_id INTEGER PRIMARY KEY,          -- 背书ID（beishu id）
    pj_id INTEGER NOT NULL REFERENCES pjzb(pj_id), -- 票据ID
    bslx TEXT NOT NULL,                 -- 背书类型（beishu leixing）：转让背书/质押背书/委托收款
    bsrq TEXT NOT NULL,                 -- 背书日期（beishu riqi）YYYY-MM-DD
    bsr TEXT NOT NULL,                  -- 背书人（beishu ren）
    bbr TEXT NOT NULL,                  -- 被背书人（bei beishu ren）
    bsje REAL NOT NULL                  -- 背书金额（beishu jine），元，可部分质押
);
CREATE TABLE yhb (
    yh_id INTEGER PRIMARY KEY,          -- 贴现银行ID（yinxing id）
    yhmc TEXT NOT NULL,                 -- 银行名称（yinxing mingcheng）
    yhjb TEXT NOT NULL,                 -- 银行层级（yinxing jiceng）：国有大行/股份制银行/城商行
    jdbh REAL NOT NULL,                 -- 基点加点（jidian jiadian），BP
    tbxe REAL NOT NULL                  -- 贴现额度（tiexian e），元
);
CREATE TABLE tbsqb (
    sq_id INTEGER PRIMARY KEY,          -- 贴现申请ID（shenqing id）
    pj_id INTEGER NOT NULL REFERENCES pjzb(pj_id), -- 票据ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 受理银行ID
    sqrq TEXT NOT NULL,                 -- 申请日期（shenqing riqi）YYYY-MM-DD
    tbe REAL NOT NULL,                  -- 贴现净额（tiexian jing'e），元
    tjll REAL NOT NULL,                 -- 贴现利率（tiexian lilv），年化%
    tbts INTEGER NOT NULL,              -- 贴现天数（tiexian tianshu），申请日至到期日
    tbx REAL NOT NULL,                  -- 贴现息（tiexian xi），元
    sqzt TEXT NOT NULL                  -- 审批状态（shenpi zhuangtai）：待审批/已批准/已驳回/已放款
);
CREATE TABLE fkb (
    fk_id INTEGER PRIMARY KEY,          -- 放款ID（fangkuan id）
    sq_id INTEGER NOT NULL REFERENCES tbsqb(sq_id), -- 申请ID
    fkrq TEXT NOT NULL,                 -- 放款日期（fangkuan riqi）YYYY-MM-DD
    skje REAL NOT NULL,                 -- 实付金额（shifu jine），元
    fkzt TEXT NOT NULL                  -- 放款状态（fangkuan zhuangtai）：已放款/已退回/已冲正
);
CREATE TABLE dqb (
    dq_id INTEGER PRIMARY KEY,          -- 托收ID（tuoshou id）
    pj_id INTEGER NOT NULL REFERENCES pjzb(pj_id), -- 票据ID
    tqrq TEXT NOT NULL,                 -- 托收日期（tuoshou riqi）YYYY-MM-DD
    jsje REAL NOT NULL,                 -- 结算金额（jiesuan jine），元
    dqzt TEXT NOT NULL                  -- 托收状态（tuoshou zhuangtai）：已承兑/拒付/处理中
);
CREATE TABLE zsb (
    zs_id INTEGER PRIMARY KEY,          -- 追索ID（zhuisuo id）
    dq_id INTEGER NOT NULL REFERENCES dqb(dq_id), -- 托收ID
    zsyy TEXT NOT NULL,                 -- 追索原因（zhuisuo yuanyin）：承兑人拒付/出票人破产/票据瑕疵
    zsrq TEXT NOT NULL,                 -- 追索日期（zhuisuo riqi）YYYY-MM-DD
    zse REAL NOT NULL,                  -- 追索金额（zhuisuo e），元
    zsjg TEXT NOT NULL                  -- 追索结果（zhuisuo jieguo）：全额受偿/部分受偿/败诉/协商中
);
CREATE TABLE kjpzb (
    pz_id INTEGER PRIMARY KEY,          -- 凭证ID（pingzheng id）
    ywlb TEXT NOT NULL,                 -- 业务类型（yewu leibie）：贴现放款/利息收入/托收回款/追索赔付/冲正
    jfkm TEXT NOT NULL,                 -- 借方科目（jiefang kemu）
    dfkm TEXT NOT NULL,                 -- 贷方科目（daifang kemu）
    je REAL NOT NULL,                   -- 金额（jine），元
    pzrq TEXT NOT NULL,                 -- 凭证日期（pingzheng riqi）YYYY-MM-DD
    shzt TEXT NOT NULL                  -- 审核状态（shenhe zhuangtai）：待复核/已复核/已作废
);
CREATE TABLE ztb (
    zt_id INTEGER PRIMARY KEY,          -- 转贴现ID（zhuantiexian id）
    pj_id INTEGER NOT NULL REFERENCES pjzb(pj_id), -- 票据ID
    ztlx TEXT NOT NULL,                 -- 转贴现类型（leixing）：转贴现卖出/转贴现买入/再贴现
    dsf TEXT NOT NULL,                  -- 对手方（duishou fang）
    txrq TEXT NOT NULL,                 -- 交易日期（jiaoyi riqi）YYYY-MM-DD
    ll REAL NOT NULL,                   -- 利率（lilv），年化%
    je REAL NOT NULL,                   -- 交易金额（jiaoyi jine），元
    ztzt TEXT NOT NULL                  -- 状态（zhuangtai）：已交割/待交割/已撤销
);
-- >>> SEEDS
INSERT INTO qyb VALUES (1,'恒力精密制造股份有限公司','苏州','AA',52000.00),(2,'中州建材集团有限公司','郑州','A',18000.00),(3,'蓝海食品工业有限公司','青岛','AA',36000.00),(4,'天成纺织印染有限公司','绍兴','B',9500.00),(5,'金桥重工机械有限公司','洛阳','AA',47000.00),(6,'昱辉新能源材料有限公司','常州','A',26000.00);
INSERT INTO pjzb VALUES (1,'银行承兑汇票',1,2000000.00,'2025-09-12','2026-03-12','已贴现'),(2,'银行承兑汇票',3,3500000.00,'2025-06-20','2025-12-20','已到期托收'),(3,'商业承兑汇票',4,800000.00,'2025-10-05','2026-04-05','拒付'),(4,'银行承兑汇票',5,5000000.00,'2025-03-18','2025-09-18','已到期托收'),(5,'商业承兑汇票',2,600000.00,'2024-04-22','2024-10-22','已贴现'),(6,'银行承兑汇票',6,1200000.00,'2026-01-15','2026-07-15','已背书转让'),(7,'银行承兑汇票',3,2800000.00,'2025-11-30','2026-05-30','已贴现'),(8,'商业承兑汇票',5,1500000.00,'2026-02-08','2026-08-08','在库'),(9,'银行承兑汇票',1,900000.00,'2022-08-16','2023-02-16','拒付'),(10,'商业承兑汇票',4,450000.00,'2023-05-09','2023-11-09','已背书转让'),(11,'银行承兑汇票',6,2200000.00,'2024-12-03','2025-06-03','已贴现'),(12,'银行承兑汇票',2,700000.00,'2026-04-21','2026-10-21','已质押');
INSERT INTO bsb VALUES (1,6,'转让背书','2026-02-10','昱辉新能源材料有限公司','常州欣联装备有限公司',1200000.00),(2,10,'转让背书','2023-06-15','天成纺织印染有限公司','绍兴华瑞印染助剂厂',450000.00),(3,10,'委托收款','2023-10-20','绍兴华瑞印染助剂厂','招商银行绍兴分行',450000.00),(4,12,'质押背书','2026-05-11','中州建材集团有限公司','中原银行郑州分行',350000.00),(5,5,'转让背书','2024-06-01','中州建材集团有限公司','新乡卫华机械有限公司',600000.00),(6,11,'转让背书','2025-01-09','昱辉新能源材料有限公司','常州天合光能股份有限公司',2200000.00),(7,9,'转让背书','2022-09-20','恒力精密制造股份有限公司','苏州金螳螂建设有限公司',900000.00),(8,8,'转让背书','2026-03-14','金桥重工机械有限公司','洛阳轴承研究所有限公司',1500000.00);
INSERT INTO yhb VALUES (1,'工商银行苏州分行','国有大行',35.0,80000000.00),(2,'招商银行绍兴分行','股份制银行',60.0,45000000.00),(3,'中原银行郑州分行','城商行',85.0,30000000.00),(4,'浦发银行青岛分行','股份制银行',55.0,50000000.00),(5,'宁波银行常州分行','城商行',90.0,25000000.00),(6,'建设银行洛阳分行','国有大行',40.0,60000000.00);
INSERT INTO tbsqb VALUES (1,1,1,'2025-10-20',1981330.56,2.35,143,18669.44,'已放款'),(2,2,4,'2025-06-25',3463658.33,2.10,178,36341.67,'已放款'),(3,3,2,'2025-10-30',783253.33,4.80,157,16746.67,'已驳回'),(4,4,6,'2025-04-20',4959104.17,1.95,151,40895.83,'已放款'),(5,5,2,'2024-07-01',593973.33,3.20,113,6026.67,'已放款'),(6,7,1,'2026-01-12',2776386.67,2.20,138,23613.33,'已放款'),(7,11,5,'2025-01-20',2179527.78,2.50,134,20472.22,'已放款'),(8,8,5,'2026-05-20',1491333.33,2.60,80,8666.67,'待审批'),(9,9,1,'2022-09-01',883830.00,3.85,168,16170.00,'已放款');
INSERT INTO fkb VALUES (1,1,'2025-10-22',1981330.56,'已放款'),(2,2,'2025-06-27',3463658.33,'已放款'),(3,4,'2025-04-22',4959104.17,'已放款'),(4,5,'2024-07-03',593973.33,'已放款'),(5,6,'2026-01-14',2776386.67,'已放款'),(6,7,'2025-01-22',2179527.78,'已放款'),(7,9,'2022-09-03',883830.00,'已冲正');
INSERT INTO dqb VALUES (1,2,'2025-12-18',3500000.00,'已承兑'),(2,4,'2025-09-16',5000000.00,'已承兑'),(3,9,'2023-02-14',900000.00,'拒付'),(4,3,'2026-04-03',800000.00,'拒付'),(5,1,'2026-03-10',2000000.00,'已承兑'),(6,5,'2024-10-20',600000.00,'已承兑');
INSERT INTO zsb VALUES (1,4,'承兑人拒付','2026-04-12',800000.00,'协商中'),(2,3,'承兑人拒付','2023-02-20',900000.00,'部分受偿'),(3,3,'票据瑕疵','2023-06-12',300000.00,'全额受偿'),(4,4,'出票人破产','2026-05-20',800000.00,'败诉'),(5,6,'承兑人拒付','2024-10-25',600000.00,'全额受偿');
INSERT INTO kjpzb VALUES (1,'贴现放款','贴现资产','银行存款',1981330.56,'2025-10-22','已复核'),(2,'利息收入','贴现资产','利息收入',18669.44,'2025-10-22','已复核'),(3,'贴现放款','贴现资产','银行存款',3463658.33,'2025-06-27','已复核'),(4,'利息收入','贴现资产','利息收入',36341.67,'2025-06-27','已复核'),(5,'托收回款','银行存款','贴现资产',3500000.00,'2025-12-18','已复核'),(6,'追索赔付','其他应收款','贴现资产',600000.00,'2023-03-05','已复核'),(7,'冲正','银行存款','贴现资产',883830.00,'2022-09-05','已作废'),(8,'贴现放款','贴现资产','银行存款',593973.33,'2024-07-03','已复核'),(9,'贴现放款','贴现资产','银行存款',2776386.67,'2026-01-14','待复核'),(10,'托收回款','银行存款','贴现资产',5000000.00,'2025-09-16','已复核');
INSERT INTO ztb VALUES (1,11,'转贴现卖出','工商银行苏州分行','2025-02-10',2.05,2200000.00,'已交割'),(2,7,'转贴现卖出','浦发银行青岛分行','2026-02-13',2.15,2800000.00,'已交割'),(3,1,'转贴现卖出','宁波银行常州分行','2025-11-25',2.00,2000000.00,'已交割'),(4,2,'转贴现买入','工商银行苏州分行','2025-07-02',2.08,3500000.00,'已交割'),(5,4,'再贴现','人民银行洛阳中心支行','2025-06-10',1.75,5000000.00,'已交割'),(6,8,'转贴现买入','浦发银行青岛分行','2026-06-01',2.40,1500000.00,'待交割');
