-- SQLSparrow schema s0240 · 领域=图书馆 · naming=mixed · comments=no
-- 业务子域：图书馆数字资源订购与访问（订购资源/读者访问日志/文献传递/订购评审/培训讲座/故障工单）
-- >>> DDL
CREATE TABLE "数字资源表" (
    resource_id INTEGER PRIMARY KEY,
    resource_name TEXT NOT NULL,
    resource_type TEXT NOT NULL,
    vendor TEXT NOT NULL,
    annual_fee REAL NOT NULL,
    subscribe_start TEXT NOT NULL,
    subscribe_end TEXT NOT NULL,
    access_status TEXT NOT NULL
);
CREATE TABLE "读者表" (
    reader_id INTEGER PRIMARY KEY,
    reader_name TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    department TEXT NOT NULL,
    card_no TEXT NOT NULL,
    register_date TEXT NOT NULL,
    daily_quota INTEGER NOT NULL DEFAULT 200
);
CREATE TABLE "访问日志表" (
    log_id INTEGER PRIMARY KEY,
    resource_id INTEGER NOT NULL REFERENCES "数字资源表"(resource_id),
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    access_date TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    download_count INTEGER NOT NULL DEFAULT 0,
    access_way TEXT NOT NULL
);
CREATE TABLE "文献传递表" (
    request_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    resource_id INTEGER NOT NULL REFERENCES "数字资源表"(resource_id),
    request_title TEXT NOT NULL,
    request_date TEXT NOT NULL,
    deliver_days INTEGER,
    fee REAL NOT NULL DEFAULT 0,
    request_status TEXT NOT NULL
);
CREATE TABLE "订购评审表" (
    review_id INTEGER PRIMARY KEY,
    resource_id INTEGER NOT NULL REFERENCES "数字资源表"(resource_id),
    review_year INTEGER NOT NULL,
    usage_count INTEGER NOT NULL,
    teacher_feedback TEXT NOT NULL,
    committee_member TEXT NOT NULL,
    decision TEXT NOT NULL
);
CREATE TABLE "培训讲座表" (
    training_id INTEGER PRIMARY KEY,
    resource_id INTEGER NOT NULL REFERENCES "数字资源表"(resource_id),
    training_title TEXT NOT NULL,
    training_date TEXT NOT NULL,
    lecturer TEXT NOT NULL,
    register_count INTEGER NOT NULL DEFAULT 0,
    room_name TEXT NOT NULL
);
CREATE TABLE "故障工单表" (
    incident_id INTEGER PRIMARY KEY,
    resource_id INTEGER NOT NULL REFERENCES "数字资源表"(resource_id),
    report_date TEXT NOT NULL,
    fault_type TEXT NOT NULL,
    downtime_hours REAL NOT NULL DEFAULT 0,
    resolve_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "数字资源表" VALUES (1,'中国知网(CNKI)','期刊数据库','同方知网',580000.0,'2022-01-01','2026-12-31','正常开通'), (2,'万方数据知识服务平台','期刊数据库','万方数据',420000.0,'2022-01-01','2026-12-31','正常开通'), (3,'Elsevier ScienceDirect','期刊数据库','爱思唯尔',960000.0,'2022-01-01','2026-12-31','正常开通'), (4,'Web of Science核心合集','索引文摘库','科睿唯安',520000.0,'2022-01-01','2025-12-31','暂停访问'), (5,'超星汇雅电子书','电子书库','超星集团',180000.0,'2022-03-01','2026-08-31','正常开通'), (6,'ProQuest学位论文库','学位论文库','ProQuest',350000.0,'2022-01-01','2024-12-31','已停订'), (7,'EBSCO ASP','期刊数据库','EBSCO',260000.0,'2023-01-01','2026-12-31','正常开通'), (8,'JSTOR过刊库','期刊数据库','JSTOR',150000.0,'2024-01-01','2025-12-31','试用中'), (9,'Springer电子图书','电子书库','施普林格',310000.0,'2023-01-01','2026-12-31','正常开通'), (10,'Ovid多媒体医学库','多媒体学习库','Ovid',200000.0,'2025-06-01','2026-05-31','试用中');
INSERT INTO "读者表" VALUES (1,'沈书涵','本科生','汉语言文学系','R22010012','2022-09-01',200), (2,'陆佳宁','研究生','材料科学与工程学院','R22010033','2022-09-01',500), (3,'柏延松','教职工','经济学院','T18030056','2018-03-15',1000), (4,'简语彤','本科生','外国语学院','R23010021','2023-09-01',200), (5,'麦俊贤','研究生','计算机学院','R23010044','2023-09-01',500), (6,'屠维亚','教职工','医学院','T16090010','2016-09-01',1000), (7,'池雨桐','本科生','法学院','R24010017','2024-09-01',200), (8,'蒲思远','研究生','化学化工学院','R24010028','2024-09-01',500), (9,'别雪梅','教职工','马克思主义学院','T20030039','2020-03-01',1000), (10,'桂临风','校外访客','继续教育学院','R25010007','2025-03-10',50), (11,'云思齐','本科生','建筑学院','R25010051','2025-09-01',200), (12,'麻锦程','研究生','生命科学学院','R26010015','2026-09-01',500);
INSERT INTO "访问日志表" VALUES (1,1,1,'2022-10-12',45,3,'校园网'), (2,1,2,'2022-11-03',120,12,'校园网'), (3,3,3,'2022-12-15',200,35,'馆内IP'), (4,3,2,'2023-03-20',90,15,'VPN'), (5,2,5,'2023-04-11',150,8,'校园网'), (6,1,4,'2023-05-09',60,4,'CARSI联盟'), (7,5,4,'2023-10-18',35,2,'校园网'), (8,4,6,'2024-01-22',180,20,'馆内IP'), (9,3,8,'2024-03-15',210,28,'校园网'), (10,6,5,'2024-05-06',80,6,'VPN'), (11,9,5,'2024-09-12',95,10,'校园网'), (12,7,11,'2025-04-08',70,5,'CARSI联盟'), (13,8,12,'2025-06-20',65,3,'校园网'), (14,10,9,'2025-08-14',55,2,'馆内IP'), (15,1,7,'2025-11-30',40,2,'校园网'), (16,3,12,'2026-03-12',175,22,'校园网');
INSERT INTO "文献传递表" VALUES (1,2,1,'基于机器学习的合金疲劳寿命预测研究','2022-11-10',3,5.0,'已传递'), (2,3,3,'平台经济的垄断认定与规制路径','2023-01-15',2,5.0,'已传递'), (3,5,6,'深度学习驱动的代码缺陷检测综述','2024-05-08',4,8.0,'已传递'), (4,4,1,'认知语言学视角下的二语习得研究','2023-05-20',2,5.0,'已传递'), (5,8,9,'金属有机框架材料气体吸附机理','2024-03-25',3,5.0,'已传递'), (6,7,2,'法官员额制改革的实证分析','2025-01-12',5,5.0,'无法获取'), (7,10,7,'供应链韧性与数字化转型的关联研究','2025-04-22',3,5.0,'已传递'), (8,11,5,'古镇聚落形态的基因图谱分析','2025-10-15',NULL,8.0,'受理中'), (9,12,3,'单细胞测序数据整合方法比较','2026-04-06',NULL,5.0,'受理中'), (10,9,4,'Web of Science高被引论文计量分析','2025-11-08',NULL,5.0,'已取消');
INSERT INTO "订购评审表" VALUES (1,1,2023,4820,'师生使用率高，全文保障主力','陈砚秋','续订'), (2,3,2023,2610,'理工科核心资源，预算偏高','陈砚秋','续订'), (3,4,2024,1150,'使用量逐年下滑','傅青蘅','停订'), (4,2,2024,2050,'中文文献互补来源稳定','傅青蘅','续订'), (5,6,2024,640,'学位论文需求可由开放渠道替代','傅青蘅','停订'), (6,7,2025,1420,'外文一般期刊覆盖良好','陈砚秋','调整套餐'), (7,8,2025,890,'过刊有独特价值，建议继续观察','陈砚秋','转按次付费'), (8,10,2026,520,'医学多媒体需求上升','傅青蘅','续订');
INSERT INTO "培训讲座表" VALUES (1,1,'知网高级检索与量化分析实操','2022-10-20','馆员许宁宁',86,'二楼培训室'), (2,3,'ScienceDirect文献调研技巧','2023-03-16','厂商讲师王珂',64,'二楼培训室'), (3,5,'超星电子书与移动阅读入门','2023-10-25','馆员许宁宁',52,'一楼视听室'), (4,4,'Web of Science选题与投稿分析','2024-03-14','厂商讲师周沐',71,'三楼研讨厅'), (5,9,'Springer电子书批量引用指南','2024-10-18','馆员阮清',45,'二楼培训室'), (6,7,'EBSCO外文期刊高效检索','2025-04-10','厂商讲师王珂',58,'一楼视听室'), (7,8,'JSTOR过刊资源在史学论文中的应用','2025-05-22','馆员阮清',39,'三楼研讨厅'), (8,10,'Ovid医学库循证检索专题','2026-04-16','厂商讲师周沐',66,'二楼培训室');
INSERT INTO "故障工单表" VALUES (1,1,'2022-11-05','检索超时',4.5,'已解决'), (2,3,'2023-02-18','全文下载失败',8.0,'已上报厂商'), (3,5,'2023-08-22','页面乱码',2.0,'已解决'), (4,4,'2024-06-30','无法登录',26.0,'已解决'), (5,2,'2024-11-12','检索超时',1.5,'已解决'), (6,3,'2025-05-06','全文下载失败',12.0,'待复测'), (7,9,'2025-10-09','无法登录',6.0,'处理中'), (8,7,'2026-02-25','页面乱码',3.5,'已解决');
