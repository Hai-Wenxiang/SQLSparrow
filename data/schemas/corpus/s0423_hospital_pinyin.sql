-- SQLSparrow schema s0423 · 领域=医院 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE ycfb (
    ycf_id INTEGER PRIMARY KEY,       -- 孕产妇ID
    ycf_xm TEXT NOT NULL,             -- 孕产妇姓名
    nl INTEGER NOT NULL,              -- 年龄（岁）
    cs TEXT NOT NULL,                 -- 居住城市
    xh TEXT NOT NULL,                 -- 血型 A/B/O/AB
    sg INTEGER NOT NULL,              -- 身高（cm）
    tz REAL NOT NULL                  -- 孕前体重（kg）
);
CREATE TABLE ycshb (
    ycs_id INTEGER PRIMARY KEY,       -- 孕产史ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    ycs INTEGER NOT NULL,             -- 孕次（含本次）
    ccs INTEGER NOT NULL,             -- 产次
    lcs INTEGER NOT NULL,             -- 流产引产次数
    jwfs TEXT NOT NULL                -- 既往分娩方式 无/顺产/剖宫产
);
CREATE TABLE jdb (
    jd_id INTEGER PRIMARY KEY,        -- 建档ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    jdrq TEXT NOT NULL,               -- 建档日期
    yz INTEGER NOT NULL,              -- 建档时孕周（周）
    ycq TEXT NOT NULL,                -- 预产期
    fxjb TEXT NOT NULL                -- 风险分级 绿/黄/橙/红
);
CREATE TABLE cpxmb (
    cpx_id INTEGER PRIMARY KEY,       -- 产检项目ID
    xmmc TEXT NOT NULL,               -- 项目名称
    zq INTEGER NOT NULL,              -- 建议孕周（周）
    fy REAL NOT NULL,                 -- 项目费用（元）
    kbx TEXT NOT NULL                 -- 是否需空腹 是/否
);
CREATE TABLE cjjlb (
    cjl_id INTEGER PRIMARY KEY,       -- 产检记录ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    cpx_id INTEGER NOT NULL REFERENCES cpxmb(cpx_id), -- 产检项目ID
    cjrq TEXT NOT NULL,               -- 产检日期
    yz INTEGER NOT NULL,              -- 实际孕周（周）
    cjzt TEXT NOT NULL,               -- 检查结论 正常/异常/低风险/高风险/贫血/妊娠期糖尿病/糖代谢异常
    fy REAL NOT NULL,                 -- 实付费用（元）
    ysy TEXT NOT NULL                 -- 检查医生
);
CREATE TABLE csjlb (
    csjl_id INTEGER PRIMARY KEY,      -- 超声记录ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    csrq TEXT NOT NULL,               -- 超声日期
    yz INTEGER NOT NULL,              -- 孕周（周）
    bpd REAL NOT NULL,                -- 双顶径（mm）
    fl REAL NOT NULL,                 -- 股骨长（mm）
    afi REAL NOT NULL,                -- 羊水指数（mm）
    tw TEXT NOT NULL                  -- 胎位 头位/臀位/横位
);
CREATE TABLE txjlb (
    txj_id INTEGER PRIMARY KEY,       -- 胎心监护ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    jcrq TEXT NOT NULL,               -- 监护日期
    jcsj INTEGER NOT NULL,            -- 监护时长（分钟）
    tdf INTEGER NOT NULL,             -- 监护评分（8~10）
    zt TEXT NOT NULL                  -- 监护结果 正常/需复查/异常
);
CREATE TABLE fmb (
    fm_id INTEGER PRIMARY KEY,        -- 分娩记录ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    fmrq TEXT NOT NULL,               -- 分娩日期
    fmfs TEXT NOT NULL,               -- 分娩方式 顺产/剖宫产/产钳助产
    nxc REAL NOT NULL,                -- 产程时长（小时）
    cxqk TEXT NOT NULL                -- 产妇情况 良好/轻度撕裂/会阴II度裂伤/产后出血
);
CREATE TABLE xseb (
    xse_id INTEGER PRIMARY KEY,       -- 新生儿ID
    fm_id INTEGER NOT NULL REFERENCES fmb(fm_id),     -- 分娩记录ID
    xb TEXT NOT NULL,                 -- 性别 男/女
    cszlg REAL NOT NULL,              -- 出生体重（g）
    shcm REAL NOT NULL,               -- 身长（cm）
    pg1 INTEGER NOT NULL,             -- Apgar评分（1分钟）
    pg5 INTEGER NOT NULL,             -- Apgar评分（5分钟）
    zzt TEXT NOT NULL                 -- 新生儿状态 健康/转儿科/早产儿监护
);
CREATE TABLE csfwb (
    fs_id INTEGER PRIMARY KEY,        -- 产后访视ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    fsrq TEXT NOT NULL,               -- 访视日期
    fsfs TEXT NOT NULL,               -- 访视方式 上门/电话/门诊
    mtqk TEXT NOT NULL,               -- 母乳喂养情况 纯母乳/混合喂养/配方奶
    yyypd INTEGER NOT NULL,           -- 产后抑郁量表评分（0~30）
    fjg TEXT NOT NULL                 -- 访视结论 正常/黄疸偏高/乳汁淤积/需复查
);
CREATE TABLE cwb (
    cw_id INTEGER PRIMARY KEY,        -- 床位ID
    cwbh TEXT NOT NULL,               -- 床位编号
    cwlb TEXT NOT NULL,               -- 床位类别 待产床/产床/母婴同室床
    zt TEXT NOT NULL,                 -- 床位状态 空闲/占用/消毒中/维修
    zyycf_id INTEGER REFERENCES ycfb(ycf_id),         -- 占用孕产妇ID（空闲为空）
    rczj REAL NOT NULL                -- 日租金（元）
);
CREATE TABLE jsb (
    js_id INTEGER PRIMARY KEY,        -- 结算ID
    ycf_id INTEGER NOT NULL REFERENCES ycfb(ycf_id),  -- 孕产妇ID
    jsrq TEXT NOT NULL,               -- 结算日期
    zfy REAL NOT NULL,                -- 总费用（元）
    ybzf REAL NOT NULL,               -- 医保支付（元）
    grzf REAL NOT NULL,               -- 个人支付（元）
    jszt TEXT NOT NULL                -- 结算状态 待结算/已结算/已退费
);
-- >>> SEEDS
INSERT INTO ycfb VALUES (1,'沈丽娜',28,'杭州','O',163,54.0),(2,'高一凡',31,'苏州','A',168,60.0),(3,'宋雨桐',26,'合肥','B',158,52.0),(4,'马嘉怡',33,'南京','AB',165,58.0),(5,'唐梦洁',24,'无锡','O',160,50.0),(6,'韩笑',35,'上海','A',170,65.0),(7,'秦子涵',29,'杭州','B',162,56.0),(8,'顾凌薇',32,'宁波','O',167,62.0);
INSERT INTO ycshb VALUES (1,1,1,0,0,'无'),(2,2,2,1,0,'无'),(3,3,1,0,1,'无'),(4,4,3,2,1,'剖宫产'),(5,5,1,0,0,'无'),(6,6,2,1,1,'顺产'),(7,7,1,0,0,'无'),(8,8,3,2,2,'剖宫产');
INSERT INTO jdb VALUES (1,1,'2022-06-10',12,'2022-12-23','绿'),(2,2,'2022-09-20',12,'2023-04-03','黄'),(3,3,'2023-06-02',12,'2023-12-15','绿'),(4,4,'2023-11-30',11,'2024-06-27','橙'),(5,5,'2024-08-16',12,'2025-02-28','绿'),(6,6,'2025-01-24',12,'2025-08-16','红'),(7,7,'2025-08-05',14,'2026-02-26','黄'),(8,8,'2026-06-19',12,'2026-12-31','黄');
INSERT INTO cpxmb VALUES (1,'NT超声检查',12,220.00,'否'),(2,'唐氏血清学筛查',16,380.00,'否'),(3,'大排畸系统超声',22,460.00,'否'),(4,'糖耐量试验(OGTT)',25,180.00,'是'),(5,'血常规',30,45.00,'是'),(6,'胎心监护',34,60.00,'否'),(7,'尿常规',28,30.00,'否'),(8,'B族链球菌筛查',36,120.00,'否');
INSERT INTO cjjlb VALUES (1,1,1,'2022-06-10',12,'正常',220.00,'林芳'),(2,1,2,'2022-07-08',16,'低风险',380.00,'林芳'),(3,1,3,'2022-08-19',22,'正常',460.00,'沈建平'),(4,2,1,'2022-09-20',12,'正常',220.00,'林芳'),(5,3,1,'2023-06-02',12,'正常',220.00,'林芳'),(6,4,3,'2024-03-01',23,'异常',460.00,'沈建平'),(7,4,4,'2024-03-29',27,'妊娠期糖尿病',180.00,'沈建平'),(8,5,1,'2024-08-16',12,'正常',220.00,'林芳'),(9,5,4,'2024-11-15',25,'正常',180.00,'沈建平'),(10,6,1,'2025-01-24',12,'正常',220.00,'林芳'),(11,6,5,'2025-02-14',15,'贫血',45.00,'沈建平'),(12,7,3,'2025-09-30',22,'正常',460.00,'沈建平'),(13,7,6,'2026-01-20',38,'正常',60.00,'林芳'),(14,8,1,'2026-06-20',12,'正常',220.00,'林芳'),(15,8,2,'2026-07-17',16,'高风险',380.00,'沈建平'),(16,2,4,'2022-12-20',25,'糖代谢异常',180.00,'沈建平');
INSERT INTO csjlb VALUES (1,1,'2022-06-10',12,19.0,8.0,125.0,'头位'),(2,1,'2022-08-19',22,55.0,38.0,142.0,'头位'),(3,2,'2022-09-20',12,20.0,9.0,130.0,'头位'),(4,3,'2023-06-02',12,27.0,14.0,128.0,'头位'),(5,4,'2024-03-01',23,56.0,40.0,95.0,'臀位'),(6,5,'2024-08-16',12,20.0,8.0,138.0,'头位'),(7,7,'2025-09-30',22,54.0,39.0,110.0,'横位'),(8,8,'2026-06-20',12,21.0,9.0,133.0,'头位');
INSERT INTO txjlb VALUES (1,6,'2025-06-13',35,8,'需复查'),(2,6,'2025-06-17',40,9,'正常'),(3,6,'2025-07-04',40,8,'需复查'),(4,4,'2024-05-25',35,10,'正常'),(5,7,'2026-01-13',40,9,'正常'),(6,8,'2026-11-10',40,10,'正常'),(7,2,'2023-02-28',35,9,'正常'),(8,5,'2025-01-24',35,7,'异常');
INSERT INTO fmb VALUES (1,1,'2022-12-20','顺产',11.5,'轻度撕裂'),(2,2,'2023-04-01','剖宫产',4.0,'良好'),(3,3,'2023-12-12','顺产',9.0,'良好'),(4,4,'2024-06-25','剖宫产',3.5,'良好'),(5,5,'2025-03-02','顺产',13.0,'轻度撕裂'),(6,6,'2025-08-14','剖宫产',5.0,'产后出血'),(7,7,'2026-02-28','产钳助产',12.0,'会阴II度裂伤'),(8,8,'2026-11-17','顺产',10.5,'良好');
INSERT INTO xseb VALUES (1,1,'男',3320,50.0,9,10,'健康'),(2,2,'男',3610,51.0,9,10,'健康'),(3,3,'女',3140,49.0,9,10,'健康'),(4,4,'女',2890,47.0,8,9,'转儿科'),(5,5,'男',3405,50.0,9,10,'健康'),(6,6,'女',2450,45.0,7,8,'早产儿监护'),(7,7,'男',3280,50.0,8,9,'健康'),(8,8,'女',3220,50.0,9,10,'健康');
INSERT INTO csfwb VALUES (1,1,'2022-12-27','上门','纯母乳',6,'黄疸偏高'),(2,2,'2023-04-08','电话','混合喂养',4,'正常'),(3,3,'2023-12-18','上门','纯母乳',5,'正常'),(4,4,'2024-07-02','门诊','配方奶',9,'需复查'),(5,5,'2025-03-09','上门','纯母乳',7,'乳汁淤积'),(6,6,'2025-08-21','电话','混合喂养',8,'正常'),(7,7,'2026-03-05','上门','混合喂养',5,'正常'),(8,8,'2026-11-19','上门','纯母乳',3,'正常');
INSERT INTO cwb VALUES (1,'LD-01','待产床','空闲',NULL,180.00),(2,'LD-02','待产床','空闲',NULL,180.00),(3,'LD-03','待产床','维修',NULL,180.00),(4,'CC-01','产床','空闲',NULL,480.00),(5,'CC-02','产床','消毒中',NULL,480.00),(6,'MY-01','母婴同室床','空闲',NULL,260.00),(7,'MY-02','母婴同室床','消毒中',NULL,260.00),(8,'MY-03','母婴同室床','占用',8,260.00);
INSERT INTO jsb VALUES (1,1,'2022-12-23',6800.00,4520.00,2280.00,'已结算'),(2,2,'2023-04-05',9200.00,6100.00,3100.00,'已结算'),(3,3,'2023-12-15',6500.00,4390.00,2110.00,'已结算'),(4,4,'2024-06-29',12800.00,8500.00,4300.00,'已结算'),(5,5,'2025-03-04',7000.00,4680.00,2320.00,'已结算'),(6,6,'2025-08-18',18600.00,12000.00,6600.00,'已结算'),(7,7,'2026-03-02',8400.00,5600.00,2800.00,'已结算'),(8,8,'2026-11-18',3600.00,0.00,3600.00,'待结算'),(9,2,'2023-04-10',300.00,200.00,100.00,'已退费');
