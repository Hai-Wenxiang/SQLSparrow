-- SQLSparrow schema s0421 · 领域=电商 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE yhb (
    yh_id INTEGER PRIMARY KEY,        -- 用户ID
    yh_xm TEXT NOT NULL,              -- 用户姓名
    sjhm TEXT NOT NULL,               -- 手机号码
    cs TEXT NOT NULL,                 -- 城市
    zcnf TEXT NOT NULL,               -- 注册年月 YYYY-MM
    yeb REAL NOT NULL DEFAULT 0       -- 账户余额（元）
);
CREATE TABLE hssb (
    hss_id INTEGER PRIMARY KEY,       -- 回收商ID
    hss_mc TEXT NOT NULL,             -- 回收商名称
    cs TEXT NOT NULL,                 -- 所在城市
    zzdj TEXT NOT NULL,               -- 资质等级 A+/A/B/C
    hsqy TEXT NOT NULL,               -- 回收品类 手机/平板/笔记本/相机/耳机
    ljhs INTEGER NOT NULL DEFAULT 0   -- 累计回收成交台数
);
CREATE TABLE jxb (
    jx_id INTEGER PRIMARY KEY,        -- 机型ID
    jx_mc TEXT NOT NULL,              -- 机型名称
    lb TEXT NOT NULL,                 -- 类别 手机/平板/笔记本/相机/耳机
    ccnf INTEGER NOT NULL,            -- 出厂年份
    gg TEXT NOT NULL,                 -- 规格颜色
    xrj REAL NOT NULL                 -- 新机指导价（元）
);
CREATE TABLE hsdjb (
    hsd_id INTEGER PRIMARY KEY,       -- 回收单ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id),     -- 用户ID
    jx_id INTEGER NOT NULL REFERENCES jxb(jx_id),     -- 机型ID
    hsrq TEXT NOT NULL,               -- 回收下单日期
    csdj TEXT NOT NULL,               -- 自估成色 九九新/九成新/八成新/明显划痕
    hszt TEXT NOT NULL,               -- 回收状态 待质检/质检中/已报价/已成交/已退回
    yjg REAL,                         -- 平台预估价（元）
    cjjg REAL                         -- 最终成交价（元，未成交为空）
);
CREATE TABLE zjjlb (
    zj_id INTEGER PRIMARY KEY,        -- 质检记录ID
    hsd_id INTEGER NOT NULL REFERENCES hsdjb(hsd_id), -- 回收单ID
    hss_id INTEGER NOT NULL REFERENCES hssb(hss_id),  -- 承检回收商ID
    zjrq TEXT NOT NULL,               -- 质检日期
    dchi INTEGER NOT NULL,            -- 电池效率（%）
    pmqk TEXT NOT NULL,               -- 屏幕情况 无划痕/轻微划痕/明显划痕
    wxs TEXT NOT NULL,                -- 维修史 无/主板维修/外壳更换
    zjjl TEXT NOT NULL                -- 质检结论 通过/降级/不通过
);
CREATE TABLE hsjyb (
    jj_id INTEGER PRIMARY KEY,        -- 竞价ID
    hsd_id INTEGER NOT NULL REFERENCES hsdjb(hsd_id), -- 回收单ID
    hss_id INTEGER NOT NULL REFERENCES hssb(hss_id),  -- 回收商ID
    jjrq TEXT NOT NULL,               -- 竞价日期
    jjjg REAL NOT NULL,               -- 竞价金额（元）
    jjzt TEXT NOT NULL                -- 竞价状态 中标/落标
);
CREATE TABLE hsjsb (
    js_id INTEGER PRIMARY KEY,        -- 回收结算ID
    hsd_id INTEGER NOT NULL REFERENCES hsdjb(hsd_id), -- 回收单ID
    jsrq TEXT NOT NULL,               -- 结算发起日期
    skfs TEXT NOT NULL,               -- 收款方式 支付宝/微信/银行卡
    jsje REAL NOT NULL,               -- 结算金额（元）
    jszt TEXT NOT NULL                -- 结算状态 待打款/已到账/失败
);
CREATE TABLE jmd (
    jm_id INTEGER PRIMARY KEY,        -- 寄卖单ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id),     -- 寄卖用户ID
    jx_id INTEGER NOT NULL REFERENCES jxb(jx_id),     -- 机型ID
    jmrq TEXT NOT NULL,               -- 寄卖日期
    xyj REAL NOT NULL,                -- 期望售价（元）
    yjbl REAL NOT NULL,               -- 平台佣金比例（%）
    jmzt TEXT NOT NULL                -- 寄卖状态 待收货/在售/已售出/已退回
);
CREATE TABLE sjpb (
    sjp_id INTEGER PRIMARY KEY,       -- 上架商品ID
    jm_id INTEGER NOT NULL REFERENCES jmd(jm_id),     -- 寄卖单ID
    sjrq TEXT NOT NULL,               -- 上架日期
    csms TEXT NOT NULL,               -- 成色描述
    xsj REAL NOT NULL,                -- 上架售价（元）
    kczt TEXT NOT NULL                -- 库存状态 在架/已售/下架
);
CREATE TABLE ddb (
    dd_id INTEGER PRIMARY KEY,        -- 订单ID
    sjp_id INTEGER NOT NULL REFERENCES sjpb(sjp_id),  -- 上架商品ID
    gm_yh_id INTEGER NOT NULL REFERENCES yhb(yh_id),  -- 买家用户ID
    ddrq TEXT NOT NULL,               -- 下单日期
    jyje REAL NOT NULL,               -- 交易金额（元）
    ddzt TEXT NOT NULL                -- 订单状态 待发货/已签收/已完成/已取消
);
CREATE TABLE wlb (
    wl_id INTEGER PRIMARY KEY,        -- 寄卖物流ID
    jm_id INTEGER NOT NULL REFERENCES jmd(jm_id),     -- 寄卖单ID
    wldh TEXT NOT NULL,               -- 物流单号
    fhrq TEXT NOT NULL,               -- 发货日期
    dhrq TEXT,                        -- 签收日期（未签收为空）
    wlzt TEXT NOT NULL,               -- 物流状态 已揽收/运输中/已签收/滞留
    yf REAL NOT NULL                  -- 运费（元）
);
CREATE TABLE pjb (
    pj_id INTEGER PRIMARY KEY,        -- 评价ID
    dd_id INTEGER NOT NULL REFERENCES ddb(dd_id),     -- 订单ID
    pjrq TEXT NOT NULL,               -- 评价日期
    pjdf REAL NOT NULL,               -- 评分（1~5）
    pjnr TEXT NOT NULL                -- 评价内容
);
CREATE TABLE tkb (
    tk_id INTEGER PRIMARY KEY,        -- 退款单ID
    dd_id INTEGER NOT NULL REFERENCES ddb(dd_id),     -- 订单ID
    tkrq TEXT NOT NULL,               -- 退款申请日期
    tkyy TEXT NOT NULL,               -- 退款原因 七天无理由/成色不符/描述不符/边框磕碰
    tkje REAL NOT NULL,               -- 退款金额（元）
    tkzt TEXT NOT NULL                -- 退款状态 审核中/已退款/已驳回
);
CREATE TABLE txsqb (
    tx_id INTEGER PRIMARY KEY,        -- 提现申请ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id),     -- 用户ID
    tqrq TEXT NOT NULL,               -- 提现申请日期
    txje REAL NOT NULL,               -- 提现金额（元）
    txzt TEXT NOT NULL                -- 提现状态 待处理/已到账/已驳回
);
CREATE TABLE jfjlb (
    jf_id INTEGER PRIMARY KEY,        -- 积分记录ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id),     -- 用户ID
    jfrq TEXT NOT NULL,               -- 积分日期
    jflx TEXT NOT NULL,               -- 积分类型 回收奖励/交易奖励/签到/活动赠送
    jfsl INTEGER NOT NULL,            -- 积分数量
    jfsm TEXT NOT NULL                -- 积分说明
);
-- >>> SEEDS
INSERT INTO yhb VALUES (1,'王浩宇','13868112345','杭州','2022-06',860.50),(2,'林晓梦','13907712345','成都','2022-09',432.00),(3,'陈志远','13718012345','北京','2022-03',1289.00),(4,'黄诗涵','15890312345','广州','2022-12',158.20),(5,'徐子墨','13655412345','上海','2023-07',96.00),(6,'郑一鸣','15922012345','南京','2023-05',540.00);
INSERT INTO hssb VALUES (1,'极客严选回收','北京','A','手机、平板',1860),(2,'爱闪优品回收','深圳','A+','手机、笔记本',2210),(3,'换新优品服务','上海','B','相机、平板',980),(4,'闪回收科技','广州','A','手机、相机、耳机',1540),(5,'极修哥数码服务','成都','B','手机、平板',640);
INSERT INTO jxb VALUES (1,'iPhone 13 Pro','手机',2021,'256G 暗夜紫',7999.00),(2,'华为 Mate 40 Pro','手机',2020,'8+256G 秘银色',6499.00),(3,'小米 12S Ultra','手机',2022,'512G 冷杉绿',5999.00),(4,'iPad Pro 11英寸','平板',2021,'2021款 深空灰',6199.00),(5,'联想拯救者 R9000P','笔记本',2021,'16+512G 灰色',8299.00),(6,'索尼 A7M4','相机',2021,'28-70套机 黑色',16999.00),(7,'佳能 EOS R6 II','相机',2022,'单机身 黑色',15999.00),(8,'AirPods Pro 2','耳机',2022,'USB-C 白色',1899.00);
INSERT INTO hsdjb VALUES (1,1,1,'2022-03-12','九成新','已成交',4250.00,4180.00),(2,3,2,'2022-07-05','九九新','已成交',3900.00,3950.00),(3,2,8,'2022-11-20','九九新','已成交',1150.00,1120.00),(4,4,4,'2023-02-14','明显划痕','已退回',2800.00,NULL),(5,5,5,'2023-06-08','九成新','已成交',5300.00,5150.00),(6,6,6,'2023-09-30','九九新','已成交',12200.00,12500.00),(7,1,3,'2024-01-18','九成新','已成交',3450.00,3380.00),(8,2,1,'2024-05-22','九九新','已报价',4600.00,NULL),(9,4,7,'2024-10-11','明显划痕','质检中',13500.00,NULL),(10,5,2,'2025-04-19','八成新','已成交',2850.00,2790.00),(11,3,4,'2025-12-06','九九新','待质检',4800.00,NULL),(12,6,1,'2026-08-15','九成新','质检中',4100.00,NULL);
INSERT INTO zjjlb VALUES (1,1,1,'2022-03-14',88,'无划痕','无','通过'),(2,2,2,'2022-07-06',95,'轻微划痕','无','通过'),(3,3,1,'2022-11-22',99,'无划痕','无','通过'),(4,4,3,'2023-02-16',71,'明显划痕','主板维修','不通过'),(5,5,4,'2023-06-10',82,'明显划痕','外壳更换','降级'),(6,6,3,'2023-10-02',98,'无划痕','无','通过'),(7,7,2,'2024-01-20',90,'轻微划痕','无','通过'),(8,8,1,'2024-05-24',97,'无划痕','无','通过'),(9,9,2,'2024-10-13',76,'明显划痕','主板维修','降级'),(10,10,4,'2025-04-21',85,'轻微划痕','无','通过'),(11,12,1,'2026-08-17',93,'轻微划痕','无','通过');
INSERT INTO hsjyb VALUES (1,1,1,'2022-03-15',4180.00,'中标'),(2,1,2,'2022-03-15',4100.00,'落标'),(3,2,2,'2022-07-07',3950.00,'中标'),(4,3,1,'2022-11-23',1120.00,'中标'),(5,5,4,'2023-06-12',5150.00,'中标'),(6,5,3,'2023-06-12',5050.00,'落标'),(7,6,3,'2023-10-03',12500.00,'中标'),(8,7,2,'2024-01-22',3380.00,'中标'),(9,10,4,'2025-04-22',2790.00,'中标');
INSERT INTO hsjsb VALUES (1,1,'2022-03-16','支付宝',4180.00,'已到账'),(2,2,'2022-07-08','微信',3950.00,'已到账'),(3,3,'2022-11-24','银行卡',1120.00,'已到账'),(4,5,'2023-06-13','支付宝',5150.00,'已到账'),(5,6,'2023-10-05','银行卡',12500.00,'已到账'),(6,7,'2024-01-23','微信',3380.00,'已到账'),(7,10,'2025-04-23','支付宝',2790.00,'失败'),(8,10,'2025-04-26','支付宝',2790.00,'待打款');
INSERT INTO jmd VALUES (1,1,1,'2023-03-02',4988.00,8,'已售出'),(2,2,2,'2023-08-14',3188.00,8,'已退回'),(3,3,8,'2023-12-01',1250.00,10,'已售出'),(4,4,4,'2024-03-27',5100.00,8,'在售'),(5,5,3,'2024-08-09',3688.00,10,'已售出'),(6,6,5,'2025-02-16',6188.00,8,'已售出'),(7,2,1,'2025-07-25',4888.00,8,'已售出'),(8,6,7,'2026-06-20',11200.00,10,'待收货');
INSERT INTO sjpb VALUES (1,1,'2023-03-05','九九新 无维修',4988.00,'已售'),(2,3,'2023-12-04','九九新 无维修',1250.00,'已售'),(3,4,'2024-03-30','九成新 屏幕轻微划痕',5100.00,'在架'),(4,5,'2024-08-12','九成新 无维修',3688.00,'已售'),(5,6,'2025-02-20','九五新 无维修',6188.00,'已售'),(6,7,'2025-07-28','九九新 电池效率95%',4888.00,'已售'),(7,2,'2023-08-16','九五新 外壳轻微磨损',3188.00,'下架');
INSERT INTO ddb VALUES (1,1,5,'2023-03-18',4988.00,'已完成'),(2,2,6,'2023-12-08',1250.00,'已完成'),(3,4,1,'2024-08-15',3688.00,'已完成'),(4,3,2,'2024-04-05',5100.00,'已取消'),(5,6,4,'2025-08-02',4888.00,'已完成'),(6,5,3,'2026-01-19',6188.00,'已签收'),(7,3,6,'2025-03-11',5100.00,'已取消'),(8,3,5,'2025-06-22',5150.00,'已取消');
INSERT INTO wlb VALUES (1,1,'YT4321887654321','2023-03-03','2023-03-05','已签收',12.00),(2,2,'SF102938475610','2023-08-16','2023-08-18','已签收',15.00),(3,2,'SF102938475620','2023-09-02','2023-09-04','已签收',15.00),(4,3,'SF105948372610','2023-12-02','2023-12-04','已签收',15.00),(5,4,'YT987654321098','2024-03-31','2024-04-02','已签收',12.00),(6,6,'SF309182736450','2025-02-18','2025-02-20','已签收',15.00),(7,5,'YT483920175638','2024-08-11','2024-08-13','已签收',12.00),(8,7,'SF409182736450','2025-07-26',NULL,'已揽收',15.00),(9,8,'JD221384756102','2026-06-22',NULL,'滞留',15.00);
INSERT INTO pjb VALUES (1,1,'2023-03-20',5.0,'电池效率93%，成色比描述还好，回购第二次了'),(2,2,'2023-12-10',4.0,'降噪不错，就是包装有点旧'),(3,3,'2024-08-17',5.0,'快充头原装都在，价格实惠'),(4,5,'2025-08-04',3.0,'边框有磕碰，描述里没写清楚'),(5,6,'2026-01-21',5.0,'屏幕无划痕，验机报告很专业'),(6,6,'2026-02-15',5.0,'追评：用了半个月，电池稳定在91%，好评');
INSERT INTO tkb VALUES (1,4,'2024-04-06','七天无理由',5100.00,'已退款'),(2,7,'2025-03-12','成色不符',5100.00,'已退款'),(3,8,'2025-06-23','描述不符',5150.00,'已退款'),(4,5,'2025-08-05','边框磕碰',4888.00,'审核中'),(5,6,'2026-01-22','成色不符',6188.00,'已驳回');
INSERT INTO txsqb VALUES (1,1,'2023-04-02',800.00,'已到账'),(2,3,'2024-09-01',1000.00,'已到账'),(3,2,'2025-09-10',300.00,'已到账'),(4,5,'2025-06-18',500.00,'已驳回'),(5,4,'2026-11-01',150.00,'待处理');
INSERT INTO jfjlb VALUES (1,1,'2022-03-18','回收奖励',88,'首次回收奖励'),(2,3,'2022-07-10','回收奖励',120,'Mate40回收成交'),(3,2,'2023-12-12','交易奖励',45,'购买AirPods Pro 2'),(4,1,'2024-06-01','签到',5,'连续签到7天'),(5,6,'2025-08-05','回收奖励',150,'iPhone 13 Pro 成交'),(6,4,'2026-10-20','活动赠送',30,'双11以旧换新活动');
