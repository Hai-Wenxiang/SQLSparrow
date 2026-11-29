-- SQLSparrow schema s0220 · 领域=图书馆 · naming=mixed · comments=no
-- 业务子域：馆际互借与文献传递
-- >>> DDL
CREATE TABLE branch_library (
    branch_id INTEGER PRIMARY KEY,
    "分馆名称" TEXT NOT NULL,
    "城市" TEXT NOT NULL,
    "馆类型" TEXT NOT NULL,
    "馆藏量" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE patron (
    patron_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branch_library(branch_id),
    "姓名" TEXT NOT NULL,
    "读者证号" TEXT NOT NULL,
    "读者身份" TEXT NOT NULL,
    "邮箱" TEXT NOT NULL,
    "欠费金额" REAL NOT NULL DEFAULT 0
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branch_library(branch_id),
    "姓名" TEXT NOT NULL,
    "岗位" TEXT NOT NULL,
    "入职日期" TEXT NOT NULL,
    "年处理量" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE supply_agreement (
    agreement_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branch_library(branch_id),
    "生效日期" TEXT NOT NULL,
    "到期日期" TEXT NOT NULL,
    "年度互借配额" INTEGER NOT NULL,
    "已用配额" INTEGER NOT NULL DEFAULT 0,
    "结算方式" TEXT NOT NULL,
    "协议状态" TEXT NOT NULL
);
CREATE TABLE ill_request (
    req_id INTEGER PRIMARY KEY,
    patron_id INTEGER NOT NULL REFERENCES patron(patron_id),
    "文献题名" TEXT NOT NULL,
    "著者" TEXT NOT NULL,
    "文献类型" TEXT NOT NULL,
    supply_branch_id INTEGER NOT NULL REFERENCES branch_library(branch_id),
    "请求日期" TEXT NOT NULL,
    "保证金" REAL NOT NULL DEFAULT 0,
    "请求状态" TEXT NOT NULL
);
CREATE TABLE shipment (
    ship_id INTEGER PRIMARY KEY,
    req_id INTEGER NOT NULL REFERENCES ill_request(req_id),
    "承运方" TEXT NOT NULL,
    "寄出日期" TEXT NOT NULL,
    "送达日期" TEXT,
    "运费" REAL NOT NULL DEFAULT 0,
    "运输状态" TEXT NOT NULL
);
CREATE TABLE return_record (
    ret_id INTEGER PRIMARY KEY,
    req_id INTEGER NOT NULL REFERENCES ill_request(req_id),
    "归还日期" TEXT NOT NULL,
    "逾期天数" INTEGER NOT NULL DEFAULT 0,
    "逾期费" REAL NOT NULL DEFAULT 0,
    "归还方式" TEXT NOT NULL
);
CREATE TABLE doc_delivery (
    dd_id INTEGER PRIMARY KEY,
    patron_id INTEGER NOT NULL REFERENCES patron(patron_id),
    "文献题名" TEXT NOT NULL,
    "来源出处" TEXT NOT NULL,
    "页数" INTEGER NOT NULL,
    "传递方式" TEXT NOT NULL,
    "完成日期" TEXT,
    "收费金额" REAL NOT NULL DEFAULT 0,
    "传递状态" TEXT NOT NULL
);
CREATE TABLE copyright_review (
    cr_id INTEGER PRIMARY KEY,
    dd_id INTEGER NOT NULL REFERENCES doc_delivery(dd_id),
    "复制比例" REAL NOT NULL,
    "审核人" TEXT NOT NULL,
    "审核日期" TEXT NOT NULL,
    "审核结论" TEXT NOT NULL
);
CREATE TABLE billing (
    bill_id INTEGER PRIMARY KEY,
    req_id INTEGER REFERENCES ill_request(req_id),
    dd_id INTEGER REFERENCES doc_delivery(dd_id),
    "费用类型" TEXT NOT NULL,
    "金额" REAL NOT NULL,
    "缴费状态" TEXT NOT NULL,
    "缴费日期" TEXT
);
CREATE TABLE appeal (
    appeal_id INTEGER PRIMARY KEY,
    req_id INTEGER NOT NULL REFERENCES ill_request(req_id),
    "申诉类型" TEXT NOT NULL,
    "申诉日期" TEXT NOT NULL,
    "涉及金额" REAL NOT NULL DEFAULT 0,
    "处理结论" TEXT NOT NULL,
    "处理日期" TEXT NOT NULL,
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id)
);
-- >>> SEEDS
INSERT INTO branch_library VALUES (1,'南京图书馆','南京','公共馆',1680000),(2,'浙江大学图书馆','杭州','高校馆',1560000),(3,'苏州图书馆','苏州','公共馆',980000),(4,'中科院文献情报中心','北京','科研馆',1150000),(5,'上海图书馆','上海','公共馆',2240000),(6,'东南大学图书馆','南京','高校馆',1280000),(7,'南京大学图书馆','南京','高校馆',1350000);
INSERT INTO patron VALUES (1,2,'柳望舒','ZJU22010432','本科生','wshliu@zju.edu.cn',0.00),(2,2,'贺兰笙','ZJU21102265','研究生','lshhe@zju.edu.cn',0.00),(3,1,'华清越','NT32015870','社会读者','hqy_nj@163.com',0.00),(4,6,'席慕深','SEU22201153','研究生','mshen@seu.edu.cn',0.00),(5,1,'封若昭','NT32021099','本科生','frz_nj@126.com',0.00),(6,6,'宿铭轩','SEU22301066','教师','mxsuan@seu.edu.cn',0.00),(7,3,'岑嘉禾','SU32004421','社会读者','jhcen@suda.edu.cn',10.00),(8,5,'唐雅南','SH32007783','研究生','yntang@tongji.edu.cn',0.00),(9,5,'晏成蹊','SH32012055','教师','cx_yan@fudan.edu.cn',0.00),(10,4,'蒯乐瑶','CAS32001984','研究生','lykuai@cas.cn',0.00);
INSERT INTO staff VALUES (1,1,'郁嘉树','借阅审核岗','2022-03-15',3200),(2,2,'米景行','文献传递岗','2022-06-01',4100),(3,1,'涂雅雯','物流收发岗','2022-09-20',2800),(4,5,'鱼清让','借阅审核岗','2023-02-13',3600),(5,5,'阚清野','文献传递岗','2023-05-08',3800),(6,3,'姒静好','结算岗','2022-11-30',3100),(7,4,'贝聿清','文献传递岗','2024-04-15',3900),(8,2,'扶疏影','物流收发岗','2024-08-01',2900);
INSERT INTO supply_agreement VALUES (1,1,'2025-01-01','2026-12-31',400,317,'年度结算','生效中'),(2,2,'2025-01-01','2026-12-31',600,482,'免费互惠','生效中'),(3,3,'2024-01-01','2025-12-31',300,286,'按单结算','已到期'),(4,3,'2026-01-01','2026-12-31',300,145,'按单结算','生效中'),(5,4,'2025-01-01','2026-12-31',500,391,'年度结算','生效中'),(6,5,'2025-01-01','2026-12-31',800,604,'免费互惠','生效中'),(7,6,'2025-01-01','2026-12-31',400,288,'按单结算','生效中');
INSERT INTO ill_request VALUES (1,2,'图像识别中的对抗鲁棒性研究','黄沐晖','期刊论文',5,'2026-09-08',0.00,'检索中'),(2,1,'《宋元戏曲史》','王国维','图书',1,'2026-03-04',30.00,'已归还'),(3,4,'《城市地下空间规划设计》','吕承汉','图书',1,'2026-04-12',30.00,'到馆可取'),(4,3,'《明清江南市镇志考》','范金民','图书',5,'2025-10-20',30.00,'已归还'),(5,5,'南京云锦织造技艺档案汇编','南京市档案馆','图书',1,'2025-06-15',30.00,'已归还'),(6,6,'《钢结构稳定设计原理》','陈绍蕃','图书',3,'2026-05-28',30.00,'已寄出'),(7,7,'《吴门医派源流考》','葛惠芩','图书',1,'2024-11-02',30.00,'已归还'),(8,8,'《当代法国社会学理论》','谢立中','图书',6,'2026-08-30',30.00,'已取消'),(9,9,'高等教育质量评估专题论文集','中国高教学会','会议论文',4,'2026-02-17',0.00,'无法满足'),(10,10,'石墨烯量子点制备方法综述','崔梦洁','期刊论文',5,'2026-09-26',0.00,'检索中'),(11,2,'《微分几何中的李群方法》','陈维桓','图书',4,'2025-12-08',30.00,'已归还'),(12,4,'《桥梁风工程导论》','项海帆','图书',2,'2026-07-19',30.00,'待审核'),(13,10,'《蛋白质组学实验指南》','钱小红','学位论文',6,'2026-08-11',0.00,'已归还'),(14,3,'苏州评弹老唱片图录','苏州评弹博物馆','图书',5,'2024-05-23',30.00,'已归还');
INSERT INTO shipment VALUES (1,2,'省馆际物流专线','2026-03-10','2026-03-13',0.00,'已签收'),(2,3,'馆内自送','2026-04-14','2026-04-15',0.00,'已签收'),(3,4,'顺丰速运','2025-10-22','2025-10-24',26.00,'已签收'),(4,5,'省馆际物流专线','2025-06-18','2025-06-21',0.00,'已签收'),(5,6,'邮政EMS','2026-06-02',NULL,0.00,'在途'),(6,7,'顺丰速运','2024-11-05','2024-11-08',28.00,'已签收'),(7,11,'馆内自送','2025-12-10','2025-12-12',0.00,'已签收'),(8,13,'馆内自送','2026-08-14','2026-08-16',0.00,'已签收'),(9,14,'省馆际物流专线','2024-05-26','2024-05-30',0.00,'已签收'),(10,8,'顺丰速运','2026-09-01','2026-09-04',30.00,'已退回');
INSERT INTO return_record VALUES (1,2,'2026-04-08',0,0.00,'读者自还'),(2,4,'2025-11-18',12,24.00,'馆际物流回寄'),(3,5,'2025-07-15',0,0.00,'读者自还'),(4,7,'2024-12-20',5,10.00,'馆际物流回寄'),(5,11,'2026-01-09',0,0.00,'读者自还'),(6,13,'2026-09-10',3,6.00,'馆际物流回寄'),(7,14,'2024-06-28',0,0.00,'读者自还');
INSERT INTO doc_delivery VALUES (1,2,'生成式模型水印技术综述','《计算机学报》',14,'邮箱发送','2026-09-12',12.00,'已完成'),(2,4,'超大跨径桥梁颤振控制','《土木工程学报》',18,'平台下载','2026-06-20',15.00,'已完成'),(3,8,'家庭养老与代际支持','《社会学研究》',22,'邮箱发送',NULL,0.00,'处理中'),(4,1,'良渚玉器纹饰分期研究','《东南文化》',12,'邮箱发送','2026-05-06',10.00,'已完成'),(5,10,'肠道菌群与代谢性疾病','《中华内分泌代谢杂志》',16,'平台下载','2026-08-25',14.00,'已完成'),(6,5,'宋代海外贸易瓷研究','《考古》',20,'邮箱发送','2025-09-14',16.00,'已完成'),(7,6,'预应力CFRP加固混凝土柱','《建筑结构学报》',15,'扫描件','2026-04-28',12.00,'已完成'),(8,9,'深度强化学习路径规划','《自动化学报》',13,'邮箱发送','2025-03-21',10.00,'已完成'),(9,3,'苏州古城水系变迁考','《中国历史地理论丛》',17,'邮箱发送','2024-07-30',14.00,'已完成'),(10,7,'表观遗传学与衰老干预','《生物化学与生物物理进展》',11,'邮箱发送',NULL,0.00,'无法获取');
INSERT INTO copyright_review VALUES (1,1,0.28,'米景行','2026-09-11','通过'),(2,2,0.35,'贝聿清','2026-06-19','通过'),(3,4,0.24,'米景行','2026-05-05','通过'),(4,5,0.31,'阚清野','2026-08-24','通过'),(5,6,0.32,'贝聿清','2025-09-12','通过'),(6,10,0.55,'阚清野','2026-08-20','超量退回'),(7,7,0.30,'米景行','2026-04-27','通过'),(8,9,0.26,'贝聿清','2025-03-20','通过');
INSERT INTO billing VALUES (1,2,NULL,'服务费',5.00,'已缴','2026-03-05'),(2,NULL,1,'复制费',12.00,'已缴','2026-09-12'),(3,4,NULL,'逾期费',24.00,'已缴','2025-11-20'),(4,5,NULL,'服务费',5.00,'已缴','2025-06-16'),(5,7,NULL,'逾期费',10.00,'未缴',NULL),(6,NULL,5,'复制费',14.00,'已缴','2026-08-25'),(7,13,NULL,'逾期费',6.00,'已缴','2026-09-10'),(8,NULL,6,'复制费',16.00,'已缴','2025-09-15'),(9,NULL,7,'复制费',12.00,'已缴','2026-04-28'),(10,NULL,9,'复制费',10.00,'已减免','2025-03-25'),(11,3,NULL,'押金',30.00,'已缴','2026-04-12'),(12,6,NULL,'押金',30.00,'已缴','2026-05-28');
INSERT INTO appeal VALUES (1,4,'逾期费争议','2025-11-25',24.00,'退费','2025-12-01',1),(2,7,'逾期费争议','2024-12-24',10.00,'驳回','2024-12-28',6),(3,8,'未收到书','2026-09-05',30.00,'补寄','2026-09-08',2),(4,9,'服务投诉','2026-02-20',0.00,'致歉','2026-02-25',1),(5,13,'费用多扣','2026-09-12',6.00,'退费','2026-09-15',6),(6,14,'未收到书','2024-06-01',30.00,'驳回','2024-06-05',8),(7,5,'服务投诉','2025-07-02',0.00,'致歉','2025-07-04',5),(8,3,'服务投诉','2026-04-18',0.00,'致歉','2026-04-20',2);
