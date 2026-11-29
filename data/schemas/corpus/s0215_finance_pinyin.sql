-- SQLSparrow schema s0215 · 领域=财务 · naming=pinyin · comments=yes
-- 业务子域：全面预算管理与执行控制
-- >>> DDL
CREATE TABLE bmb (
    bm_id INTEGER PRIMARY KEY,          -- 部门ID（bumen id）
    bmmc TEXT NOT NULL,                 -- 部门名称（bumen mingcheng）
    bmfzr TEXT NOT NULL,                -- 部门负责人（fuzeren）
    sszx TEXT NOT NULL,                 -- 所属中心（suoshu zhongxin）：职能中心/研发中心/营销中心/制造中心
    czrq TEXT NOT NULL                  -- 成立日期（chengli riqi）YYYY-MM-DD
);
CREATE TABLE kmb (
    km_id INTEGER PRIMARY KEY,          -- 科目ID（kemu id）
    kmmc TEXT NOT NULL,                 -- 科目名称（kemu mingcheng）
    kmfl TEXT NOT NULL,                 -- 科目分类（fenlei）：支出-费用/支出-资本性/收入
    sxkm_id INTEGER NOT NULL DEFAULT 0  -- 上级科目ID（shangji kemu），0 表示一级科目
);
CREATE TABLE bbglb (
    bb_id INTEGER PRIMARY KEY,          -- 版本ID（banben id）
    nd INTEGER NOT NULL,                -- 预算年度（niandu）
    bbmc TEXT NOT NULL,                 -- 版本名称（banben mingcheng）：年初预算/年中调整版/追加预算版
    shzt TEXT NOT NULL,                 -- 审批状态（shenpi zhuangtai）：草稿/审批中/已批准/已驳回
    pdrq TEXT                           -- 批准日期（pizhun riqi），未批准为空
);
CREATE TABLE ysmxb (
    mx_id INTEGER PRIMARY KEY,          -- 明细ID（mingxi id）
    bb_id INTEGER NOT NULL REFERENCES bbglb(bb_id), -- 版本ID
    bm_id INTEGER NOT NULL REFERENCES bmb(bm_id), -- 部门ID
    km_id INTEGER NOT NULL REFERENCES kmb(km_id), -- 科目ID
    yse REAL NOT NULL,                  -- 预算额（yusuan e），元
    bz TEXT NOT NULL                    -- 用途说明（beizhu）
);
CREATE TABLE ystzb (
    tz_id INTEGER PRIMARY KEY,          -- 调整ID（tiaozheng id）
    mx_id INTEGER NOT NULL REFERENCES ysmxb(mx_id), -- 预算明细ID
    tzrq TEXT NOT NULL,                 -- 调整日期（tiaozheng riqi）YYYY-MM-DD
    tzje REAL NOT NULL,                 -- 调整金额（jine），正数调增负数调减
    tzyy TEXT NOT NULL,                 -- 调整原因（yuanyin）
    spr TEXT NOT NULL,                  -- 审批人（shenpi ren）
    zt TEXT NOT NULL                    -- 审批状态（zhuangtai）：待审批/已通过/已驳回
);
CREATE TABLE zyzdb (
    zy_id INTEGER PRIMARY KEY,          -- 占用ID（zhanyong id）
    mx_id INTEGER NOT NULL REFERENCES ysmxb(mx_id), -- 预算明细ID
    ywrq TEXT NOT NULL,                 -- 业务日期（yewu riqi）YYYY-MM-DD
    ywdh TEXT NOT NULL,                 -- 业务单号（danhao）
    zyje REAL NOT NULL,                 -- 占用金额（zhanyong jine），元
    zt TEXT NOT NULL                    -- 占用状态（zhuangtai）：占用中/已释放/已转报销
);
CREATE TABLE bxjlb (
    bx_id INTEGER PRIMARY KEY,          -- 报销ID（baoxiao id）
    bm_id INTEGER NOT NULL REFERENCES bmb(bm_id), -- 部门ID
    mx_id INTEGER NOT NULL REFERENCES ysmxb(mx_id), -- 预算明细ID
    bxr TEXT NOT NULL,                  -- 报销人（baoxiao ren）
    bxrq TEXT NOT NULL,                 -- 报销日期（baoxiao riqi）YYYY-MM-DD
    bxje REAL NOT NULL,                 -- 报销金额（baoxiao jine），元
    bxlx TEXT NOT NULL,                 -- 报销类型（leixing）：差旅费/办公费/招待费/培训费/开发费/推广费/材料款
    bxzt TEXT NOT NULL                  -- 报销状态（zhuangtai）：待审核/审核通过/已付款/已退回
);
CREATE TABLE fkjlb (
    fk_id INTEGER PRIMARY KEY,          -- 付款ID（fukuan id）
    bx_id INTEGER NOT NULL REFERENCES bxjlb(bx_id), -- 报销ID
    fkrq TEXT NOT NULL,                 -- 付款日期（fukuan riqi）YYYY-MM-DD
    fkje REAL NOT NULL,                 -- 付款金额（fukuan jine），元
    dfdw TEXT NOT NULL,                 -- 对方单位（duifang danwei）
    fkfs TEXT NOT NULL,                 -- 付款方式（fangshi）：网银/转账/票据
    fkzt TEXT NOT NULL                  -- 付款状态（zhuangtai）：待付款/已付款/付款失败
);
CREATE TABLE srjlb (
    sr_id INTEGER PRIMARY KEY,          -- 收入ID（shouru id）
    bb_id INTEGER NOT NULL REFERENCES bbglb(bb_id), -- 版本ID
    bm_id INTEGER NOT NULL REFERENCES bmb(bm_id), -- 部门ID
    km_id INTEGER NOT NULL REFERENCES kmb(km_id), -- 科目ID
    ywrq TEXT NOT NULL,                 -- 业务日期（yewu riqi）YYYY-MM-DD
    srje REAL NOT NULL,                 -- 收入金额（shouru jine），元
    ywly TEXT NOT NULL,                 -- 业务来源（laiyuan）：大客户直销/渠道分销/电商平台
    htmc TEXT NOT NULL                  -- 合同名称（hetong mingcheng）
);
CREATE TABLE yszxb (
    zx_id INTEGER PRIMARY KEY,          -- 执行ID（zhixing id）
    mx_id INTEGER NOT NULL REFERENCES ysmxb(mx_id), -- 预算明细ID
    nd INTEGER NOT NULL,                -- 年度（niandu）
    yf INTEGER NOT NULL,                -- 月份（yuefen），1~12
    zxje REAL NOT NULL,                 -- 当月执行额（zhixing jine），元
    zxl REAL NOT NULL                   -- 累计执行率（zhixing lv），0~1
);
CREATE TABLE jcztb (
    jz_id INTEGER PRIMARY KEY,          -- 结转ID（jiezhuan id）
    mx_id INTEGER NOT NULL REFERENCES ysmxb(mx_id), -- 预算明细ID
    nd INTEGER NOT NULL,                -- 结转年度（niandu）
    jzrq TEXT NOT NULL,                 -- 结转日期（jiezhuan riqi）YYYY-MM-DD
    jzje REAL NOT NULL,                 -- 结转金额（jiezhuan jine），元
    jzlx TEXT NOT NULL,                 -- 结转类型（leixing）：年终结转/项目结转/专项结转
    zt TEXT NOT NULL                    -- 结转状态（zhuangtai）：待结转/已结转
);
CREATE TABLE ysbgc (
    bg_id INTEGER PRIMARY KEY,          -- 报告ID（baogao id）
    bb_id INTEGER NOT NULL REFERENCES bbglb(bb_id), -- 版本ID
    bgrq TEXT NOT NULL,                 -- 报告日期（baogao riqi）YYYY-MM-DD
    bgmc TEXT NOT NULL,                 -- 报告名称（baogao mingcheng）
    fbr TEXT NOT NULL,                  -- 发布人（fabu ren）
    zxl REAL NOT NULL,                  -- 总执行率（zhixing lv），0~1
    bgzt TEXT NOT NULL                  -- 报告状态（zhuangtai）：编制中/已发布
);
-- >>> SEEDS
INSERT INTO bmb VALUES (1,'财务部','钱思远','职能中心','2022-01-01'),(2,'人力资源部','沈书仪','职能中心','2022-01-01'),(3,'行政部','唐启超','职能中心','2022-01-01'),(4,'研发一部','罗培风','研发中心','2022-01-01'),(5,'研发二部','谢芷晴','研发中心','2022-01-01'),(6,'市场部','韩东旭','营销中心','2022-01-01'),(7,'销售部','蒋一帆','营销中心','2022-01-01'),(8,'制造部','闻立诚','制造中心','2022-01-01');
INSERT INTO kmb VALUES (1,'办公费','支出-费用',0),(2,'差旅费','支出-费用',0),(3,'宣传推广费','支出-费用',0),(4,'培训费','支出-费用',0),(5,'业务招待费','支出-费用',0),(6,'设备购置','支出-资本性',0),(7,'软件开发费','支出-资本性',0),(8,'原材料采购','支出-费用',0),(9,'产品销售收入','收入',0),(10,'技术服务收入','收入',0);
INSERT INTO bbglb VALUES (1,2025,'年初预算','已批准','2025-01-05'),(2,2025,'年中调整版','已批准','2025-07-20'),(3,2026,'年初预算','已批准','2026-01-04'),(4,2026,'追加预算版','审批中',NULL),(5,2024,'年初预算','已批准','2024-01-05');
INSERT INTO ysmxb VALUES (1,1,1,1,180000.00,'日常办公与文印'),(2,1,1,2,120000.00,'部门差旅额度'),(3,1,2,4,150000.00,'年度培训计划'),(4,1,3,1,90000.00,'行政办公用品'),(5,1,4,7,1800000.00,'PLM系统二期开发'),(6,1,4,6,650000.00,'仿真工作站采购'),(7,1,5,6,480000.00,'测试台架设备'),(8,1,6,3,2200000.00,'全年品牌推广投放'),(9,1,7,2,300000.00,'客户拜访差旅'),(10,1,7,5,180000.00,'客户招待用度'),(11,1,8,8,5200000.00,'主料采购额度'),(12,1,7,9,8800000.00,'销售收入目标'),(13,2,6,3,600000.00,'下半年追加投放'),(14,2,4,6,350000.00,'追加GPU服务器'),(15,3,6,3,2400000.00,'全年品牌推广投放'),(16,3,7,10,1200000.00,'技术服务收入目标'),(17,3,1,1,195000.00,'日常办公与文印'),(18,3,8,8,5600000.00,'主料采购额度');
INSERT INTO ystzb VALUES (1,13,'2025-06-30',600000.00,'双十一投放追加','钱思远','已通过'),(2,14,'2025-06-30',350000.00,'AI训练算力扩容','钱思远','已通过'),(3,9,'2025-08-15',-50000.00,'差旅预算调剂至市场部','钱思远','已通过'),(4,16,'2026-02-10',200000.00,'运维服务合同涨价','钱思远','待审批'),(5,5,'2026-03-05',-150000.00,'PLM二期范围调整','钱思远','已通过'),(6,11,'2026-04-20',400000.00,'原材料价格上涨','钱思远','已驳回'),(7,15,'2026-01-10',-100000.00,'年度推广策略优化','钱思远','待审批'),(8,10,'2025-05-18',30000.00,'华东客户答谢会','钱思远','已通过');
INSERT INTO zyzdb VALUES (1,11,'2025-02-14','PO2025-0207',860000.00,'已转报销'),(2,11,'2025-04-18','PO2025-0412',920000.00,'已转报销'),(3,11,'2025-06-25','PO2025-0633',1100000.00,'已转报销'),(4,11,'2025-09-10','PO2025-0925',850000.00,'占用中'),(5,5,'2025-05-09','PO2025-0511',420000.00,'已转报销'),(6,5,'2025-08-22','PO2025-0830',560000.00,'已释放'),(7,8,'2025-03-20','GY2025-0078',450000.00,'已转报销'),(8,8,'2025-07-08','GY2025-0156',380000.00,'占用中'),(9,15,'2026-02-17','GY2026-0033',300000.00,'占用中'),(10,16,'2026-03-29','HT2026-0045',250000.00,'已释放');
INSERT INTO bxjlb VALUES (1,1,2,'钱思远','2025-03-12',4680.00,'差旅费','已付款'),(2,1,1,'钱思远','2025-04-02',2156.50,'办公费','已付款'),(3,2,3,'沈书仪','2025-05-20',12800.00,'培训费','已付款'),(4,7,10,'蒋一帆','2025-06-08',3660.00,'招待费','已退回'),(5,7,9,'蒋一帆','2025-07-15',5240.00,'差旅费','已付款'),(6,6,8,'韩东旭','2025-08-30',26800.00,'推广费','已付款'),(7,4,5,'罗培风','2025-09-12',42300.00,'开发费','已付款'),(8,8,11,'闻立诚','2025-10-08',91500.00,'材料款','已付款'),(9,3,4,'唐启超','2026-01-15',1899.00,'办公费','待审核'),(10,1,17,'钱思远','2026-03-02',2345.00,'办公费','待审核'),(11,5,7,'谢芷晴','2026-04-11',7600.00,'培训费','审核通过'),(12,7,10,'蒋一帆','2026-05-06',2880.00,'招待费','已退回');
INSERT INTO fkjlb VALUES (1,1,'2025-03-18',4680.00,'国网商旅','网银','已付款'),(2,2,'2025-04-10',2156.50,'得力办公用品','转账','已付款'),(3,3,'2025-05-28',12800.00,'云学堂科技','转账','已付款'),(4,5,'2025-07-25',5240.00,'汉庭酒店集团','网银','已付款'),(5,6,'2025-09-05',26800.00,'分众传媒','转账','已付款'),(6,7,'2025-09-20',42300.00,'软通动力','转账','已付款'),(7,8,'2025-10-20',91500.00,'中铝华东铝业','转账','已付款'),(8,11,'2026-04-25',7600.00,'云学堂科技','转账','待付款'),(9,4,'2025-06-20',3660.00,'顺峰海鲜酒楼','网银','付款失败'),(10,12,'2026-05-15',2880.00,'顺峰海鲜酒楼','网银','待付款');
INSERT INTO srjlb VALUES (1,1,7,9,'2025-02-20',620000.00,'大客户直销','华东电网年度框架A'),(2,1,7,9,'2025-05-16',480000.00,'渠道分销','华南代理季度采购'),(3,1,7,9,'2025-08-11',750000.00,'电商平台','618大促订单'),(4,1,7,9,'2025-11-06',980000.00,'电商平台','双十一预售'),(5,2,7,9,'2025-12-19',560000.00,'大客户直销','年末冲量订单'),(6,3,7,9,'2026-01-28',430000.00,'渠道分销','春节备货批次'),(7,3,7,10,'2026-03-12',260000.00,'大客户直销','智能巡检系统运维合同'),(8,3,7,9,'2026-05-09',390000.00,'电商平台','五一促销活动'),(9,1,7,9,'2025-03-27',350000.00,'渠道分销','西南省代首批订单'),(10,3,7,10,'2026-06-02',180000.00,'大客户直销','数据中台扩容服务');
INSERT INTO yszxb VALUES (1,11,2025,1,980000.00,0.19),(2,11,2025,2,1210000.00,0.23),(3,11,2025,3,1050000.00,0.20),(4,11,2025,4,1760000.00,0.34),(5,8,2025,1,260000.00,0.12),(6,8,2025,6,310000.00,0.20),(7,8,2025,11,640000.00,0.43),(8,5,2025,6,420000.00,0.23),(9,5,2025,12,560000.00,0.54),(10,15,2026,2,300000.00,0.13),(11,16,2026,3,260000.00,0.22),(12,17,2026,4,48900.00,0.25);
INSERT INTO jcztb VALUES (1,5,2025,'2026-01-03',820000.00,'项目结转','已结转'),(2,7,2025,'2026-01-03',210000.00,'项目结转','已结转'),(3,8,2025,'2026-01-03',190000.00,'年终结转','已结转'),(4,2,2025,'2026-01-03',35000.00,'年终结转','已结转'),(5,6,2025,'2026-01-03',130000.00,'项目结转','待结转'),(6,15,2026,'2026-10-15',150000.00,'专项结转','待结转');
INSERT INTO ysbgc VALUES (1,1,'2025-07-10','2025年上半年预算执行分析','钱思远',0.46,'已发布'),(2,1,'2026-01-08','2025年度预算执行总结','钱思远',0.87,'已发布'),(3,3,'2026-07-06','2026年上半年预算执行分析','钱思远',0.38,'已发布'),(4,3,'2026-10-12','2026年前三季度预算回顾','钱思远',0.55,'编制中'),(5,2,'2025-08-05','2025年中调整版预算说明','钱思远',0.10,'已发布');
