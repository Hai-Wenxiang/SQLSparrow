-- SQLSparrow schema s0135 · 领域=财务 · naming=pinyin · comments=yes
-- 命名规则：组织/实体类表取拼音缩写+b后缀（bmb=部门表, ygb=员工表, khb=客户表, gysb=供应商表），科目/账户/单据类用缩写（km=科目, zjzh=资金账户, htb=合同, fpb=发票, skd=收款单, fkd=付款单, pzb=凭证, pzmx=凭证明细），全库规则一致
-- >>> DDL
CREATE TABLE bmb (
    bmid INTEGER PRIMARY KEY,                      -- bmid=部门ID
    bmmc TEXT NOT NULL,                            -- bmmc=部门名称
    bmjl TEXT NOT NULL,                            -- bmjl=部门经理姓名
    ndys REAL NOT NULL                             -- ndys=年度预算(万元)
);
CREATE TABLE ygb (
    ygid INTEGER PRIMARY KEY,                      -- ygid=员工ID
    bmid INTEGER NOT NULL REFERENCES bmb(bmid),    -- bmid=所属部门ID
    ygxm TEXT NOT NULL,                            -- ygxm=员工姓名
    zw TEXT NOT NULL,                              -- zw=职位
    rzrq TEXT NOT NULL,                            -- rzrq=入职日期(YYYY-MM-DD)
    yxz REAL NOT NULL                              -- yxz=月薪(元)
);
CREATE TABLE khb (
    khid INTEGER PRIMARY KEY,                      -- khid=客户ID
    khmc TEXT NOT NULL,                            -- khmc=客户名称
    ssqy TEXT NOT NULL,                            -- ssqy=所属区域
    xydj TEXT NOT NULL,                            -- xydj=信用等级(AAA/AA/A/B)
    xyed REAL NOT NULL                             -- xyed=信用额度(万元)
);
CREATE TABLE gysb (
    gsid INTEGER PRIMARY KEY,                      -- gsid=供应商ID
    gsmc TEXT NOT NULL,                            -- gsmc=供应商名称
    ssdq TEXT NOT NULL,                            -- ssdq=所在地区
    hzfs TEXT NOT NULL,                            -- hzfs=合作方式(月结30天/月结60天/货到付款/预付款)
    hznx INTEGER NOT NULL                          -- hznx=合作年限(年)
);
CREATE TABLE km (
    kmid INTEGER PRIMARY KEY,                      -- kmid=科目ID
    kmdm INTEGER NOT NULL,                         -- kmdm=科目代码
    kmmc TEXT NOT NULL,                            -- kmmc=科目名称
    kmfl TEXT NOT NULL,                            -- kmfl=科目类别(资产/负债/损益)
    jdfd TEXT NOT NULL                             -- jdfd=记账方向(借/贷)
);
CREATE TABLE zjzh (
    zhid INTEGER PRIMARY KEY,                      -- zhid=资金账户ID
    zhmc TEXT NOT NULL,                            -- zhmc=账户名称
    zhlx TEXT NOT NULL,                            -- zhlx=账户类型(基本户/一般户/备用金)
    khyh TEXT NOT NULL,                            -- khyh=开户银行
    zhye REAL NOT NULL,                            -- zhye=账户余额(元)
    zhzt TEXT NOT NULL                             -- zhzt=账户状态(正常/冻结)
);
CREATE TABLE htb (
    htid INTEGER PRIMARY KEY,                      -- htid=合同ID
    khid INTEGER NOT NULL REFERENCES khb(khid),    -- khid=签约客户ID
    htmc TEXT NOT NULL,                            -- htmc=合同名称
    htje REAL NOT NULL,                            -- htje=合同金额(万元)
    qdrq TEXT NOT NULL,                            -- qdrq=签订日期(YYYY-MM-DD)
    dqrq TEXT NOT NULL,                            -- dqrq=到期日期(YYYY-MM-DD)
    htzt TEXT NOT NULL                             -- htzt=合同状态(履行中/已到期/已终止)
);
CREATE TABLE fpb (
    fpid INTEGER PRIMARY KEY,                      -- fpid=发票ID
    htid INTEGER NOT NULL REFERENCES htb(htid),    -- htid=关联合同ID
    khid INTEGER NOT NULL REFERENCES khb(khid),    -- khid=开票客户ID
    fplb TEXT NOT NULL,                            -- fplb=发票类型(增值税专用发票/增值税普通发票)
    fpje REAL NOT NULL,                            -- fpje=发票金额(万元)
    kprq TEXT NOT NULL,                            -- kprq=开票日期(YYYY-MM-DD)
    fpzt TEXT NOT NULL                             -- fpzt=发票状态(已开具/已作废)
);
CREATE TABLE skd (
    skid INTEGER PRIMARY KEY,                      -- skid=收款单ID
    khid INTEGER NOT NULL REFERENCES khb(khid),    -- khid=付款客户ID
    zhid INTEGER NOT NULL REFERENCES zjzh(zhid),   -- zhid=入账账户ID
    skje REAL NOT NULL,                            -- skje=收款金额(元)
    skrq TEXT NOT NULL,                            -- skrq=收款日期(YYYY-MM-DD)
    skfs TEXT NOT NULL                             -- skfs=收款方式(银行转账/承兑汇票)
);
CREATE TABLE fkd (
    fkid INTEGER PRIMARY KEY,                      -- fkid=付款单ID
    gsid INTEGER NOT NULL REFERENCES gysb(gsid),   -- gsid=收款供应商ID
    zhid INTEGER NOT NULL REFERENCES zjzh(zhid),   -- zhid=出账账户ID
    fkje REAL NOT NULL,                            -- fkje=付款金额(元)
    fkrq TEXT NOT NULL,                            -- fkrq=付款日期(YYYY-MM-DD)
    fkyt TEXT NOT NULL                             -- fkyt=付款用途
);
CREATE TABLE pzb (
    pzid INTEGER PRIMARY KEY,                      -- pzid=凭证ID
    pzrq TEXT NOT NULL,                            -- pzrq=凭证日期(YYYY-MM-DD)
    zy TEXT NOT NULL,                              -- zy=摘要
    ygid INTEGER NOT NULL REFERENCES ygb(ygid),    -- ygid=制单人ID
    pzje REAL NOT NULL                             -- pzje=凭证金额(元)
);
CREATE TABLE pzmx (
    mxid INTEGER PRIMARY KEY,                      -- mxid=凭证明细ID
    pzid INTEGER NOT NULL REFERENCES pzb(pzid),    -- pzid=所属凭证ID
    kmid INTEGER NOT NULL REFERENCES km(kmid),     -- kmid=科目ID
    jfje REAL NOT NULL,                            -- jfje=借方金额(元)
    dfje REAL NOT NULL                             -- dfje=贷方金额(元)
);
-- >>> SEEDS
INSERT INTO bmb VALUES (1,'财务部','钱慧敏',85.00),(2,'销售部','马腾宇',120.00),(3,'采购部','郑海峰',95.00),(4,'人力资源部','吴雪梅',45.00),(5,'行政部','刘志成',38.00),(6,'技术部','高翔',150.00);
INSERT INTO ygb VALUES (1,1,'钱慧敏','财务经理','2018-03-12',18000.00),(2,1,'周文静','会计','2019-06-20',9500.00),(3,1,'吴晓芬','出纳','2021-01-11',7800.00),(4,2,'马腾宇','销售总监','2017-09-01',22000.00),(5,2,'罗俊杰','销售主管','2020-05-18',12000.00),(6,3,'郑海峰','采购经理','2019-11-25',15000.00),(7,3,'田雨萌','采购专员','2022-04-06',7200.00),(8,4,'吴雪梅','人事主管','2020-08-03',13000.00),(9,5,'刘志成','行政专员','2021-12-13',6500.00),(10,6,'高翔','技术总监','2018-05-21',25000.00),(11,6,'蒋明轩','软件工程师','2022-07-15',16000.00),(12,2,'沈佳琪','销售代表','2023-03-27',8000.00);
INSERT INTO khb VALUES (1,'杭州联盛商贸有限公司','华东','AAA',200.00),(2,'南京恒达实业有限公司','华东','AA',150.00),(3,'苏州蓝天机械设备厂','华东','A',100.00),(4,'合肥皖星科技有限公司','华东','A',100.00),(5,'深圳市迅捷电子有限公司','华南','AA',180.00),(6,'北京中科同创信息技术有限公司','华北','AAA',250.00),(7,'武汉江城贸易有限公司','华中','B',60.00),(8,'成都锦程物流设备有限公司','西南','A',90.00);
INSERT INTO gysb VALUES (1,'浙江华青原材料有限公司','杭州','月结30天',6),(2,'江苏永昌五金制品厂','无锡','月结60天',4),(3,'安徽皖北钢材贸易公司','合肥','货到付款',3),(4,'上海申联包装材料有限公司','上海','月结30天',8),(5,'广东东莞精工轴承有限公司','东莞','预付款',5);
INSERT INTO km VALUES (1,1001,'库存现金','资产','借'),(2,1002,'银行存款','资产','借'),(3,1122,'应收账款','资产','借'),(4,2202,'应付账款','负债','贷'),(5,6001,'主营业务收入','损益','贷'),(6,6401,'主营业务成本','损益','借'),(7,6601,'销售费用','损益','借'),(8,6602,'管理费用','损益','借');
INSERT INTO zjzh VALUES (1,'工行基本存款账户','基本户','中国工商银行杭州分行',1856000.00,'正常'),(2,'建行一般户','一般户','中国建设银行杭州分行',862000.00,'正常'),(3,'招行一般户','一般户','招商银行杭州分行',452000.00,'正常'),(4,'中行外币户','一般户','中国银行杭州分行',128000.00,'正常'),(5,'采购备用金账户','备用金','中国工商银行杭州分行',50000.00,'正常'),(6,'投标保证金账户','一般户','中国建设银行杭州分行',200000.00,'冻结');
INSERT INTO htb VALUES (1,1,'2024年度产品供货框架合同',320.00,'2024-01-08','2024-12-31','已到期'),(2,2,'软件定制开发服务合同',86.00,'2024-03-15','2025-03-14','已到期'),(3,5,'2025年度电子元器件采购合同',260.00,'2025-02-10','2025-12-31','已到期'),(4,6,'数据中心建设项目合同',480.00,'2025-05-20','2026-05-19','履行中'),(5,1,'2025年度产品供货框架合同',350.00,'2025-01-10','2025-12-31','已到期'),(6,3,'设备维保服务合同',45.00,'2025-09-01','2026-08-31','履行中'),(7,6,'2026年度运维服务合同',120.00,'2026-01-15','2026-12-31','履行中'),(8,7,'物流设备租赁合同',30.00,'2024-06-01','2025-05-31','已终止');
INSERT INTO fpb VALUES (1,1,1,'增值税专用发票',96.00,'2024-04-10','已开具'),(2,1,1,'增值税专用发票',105.00,'2024-08-12','已开具'),(3,2,2,'增值税专用发票',43.00,'2024-09-05','已开具'),(4,5,1,'增值税专用发票',120.00,'2025-05-08','已开具'),(5,3,5,'增值税专用发票',130.00,'2025-07-20','已开具'),(6,4,6,'增值税专用发票',160.00,'2025-11-03','已开具'),(7,7,6,'增值税专用发票',60.00,'2026-04-15','已开具'),(8,6,3,'增值税普通发票',15.00,'2025-12-10','已开具'),(9,8,7,'增值税专用发票',12.00,'2024-10-08','已作废');
INSERT INTO skd VALUES (1,1,1,960000.00,'2024-04-25','银行转账'),(2,1,1,1050000.00,'2024-08-30','银行转账'),(3,2,2,430000.00,'2024-09-20','承兑汇票'),(4,5,3,1300000.00,'2025-08-05','银行转账'),(5,6,1,1600000.00,'2025-11-28','银行转账'),(6,1,1,1200000.00,'2025-05-26','银行转账'),(7,6,1,600000.00,'2026-05-10','银行转账'),(8,3,2,150000.00,'2025-12-22','银行转账');
INSERT INTO fkd VALUES (1,1,5,380000.00,'2024-05-15','原材料采购款'),(2,2,5,260000.00,'2024-07-03','五金配件款'),(3,3,1,520000.00,'2024-09-12','钢材采购款'),(4,4,5,180000.00,'2024-11-20','包装材料款'),(5,5,5,95000.00,'2025-03-08','轴承预付款'),(6,1,2,450000.00,'2025-06-16','原材料采购款'),(7,4,2,210000.00,'2025-10-09','包装材料款'),(8,3,1,380000.00,'2026-03-18','钢材采购款');
INSERT INTO pzb VALUES (1,'2024-04-25','收到杭州联盛货款',2,960000.00),(2,'2024-05-15','支付华青原材料货款',3,380000.00),(3,'2024-08-30','收到杭州联盛货款',2,1050000.00),(4,'2024-09-12','支付皖北钢材货款',3,520000.00),(5,'2025-03-08','预付东莞精工轴承款',3,95000.00),(6,'2025-05-26','收到杭州联盛货款',2,1200000.00),(7,'2025-08-05','收到深圳迅捷货款',2,1300000.00),(8,'2025-10-09','支付申联包装材料款',3,210000.00),(9,'2025-12-22','收到苏州蓝天货款',2,150000.00),(10,'2026-03-18','支付皖北钢材货款',3,380000.00);
INSERT INTO pzmx VALUES (1,1,2,960000.00,0.00),(2,1,3,0.00,960000.00),(3,2,4,380000.00,0.00),(4,2,2,0.00,380000.00),(5,3,2,1050000.00,0.00),(6,3,3,0.00,1050000.00),(7,4,4,520000.00,0.00),(8,4,2,0.00,520000.00),(9,5,4,95000.00,0.00),(10,5,2,0.00,95000.00),(11,6,2,1200000.00,0.00),(12,6,3,0.00,1200000.00),(13,7,2,1300000.00,0.00),(14,7,3,0.00,1300000.00),(15,8,4,210000.00,0.00),(16,8,2,0.00,210000.00),(17,9,2,150000.00,0.00),(18,9,3,0.00,150000.00),(19,10,4,380000.00,0.00),(20,10,2,0.00,380000.00);
