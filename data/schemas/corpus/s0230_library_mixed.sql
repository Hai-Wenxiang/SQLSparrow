-- SQLSparrow schema s0230 · 领域=图书馆 · naming=mixed · comments=no
-- 业务子域：流动书车服务（书车排班/车载馆藏/借阅/预约点书/破损/车边活动）
-- >>> DDL
CREATE TABLE bookmobile (
    car_id INTEGER PRIMARY KEY,
    "车牌号" TEXT NOT NULL,
    "车型" TEXT NOT NULL,
    "藏书容量" INTEGER NOT NULL,
    "启用日期" TEXT NOT NULL,
    "车辆状态" TEXT NOT NULL
);
CREATE TABLE stop_site (
    site_id INTEGER PRIMARY KEY,
    "停靠点名称" TEXT NOT NULL,
    "乡镇街道" TEXT NOT NULL,
    "站点类型" TEXT NOT NULL,
    "离馆距离" REAL NOT NULL,
    "每周班次" INTEGER NOT NULL,
    "站点状态" TEXT NOT NULL
);
CREATE TABLE schedule (
    sched_id INTEGER PRIMARY KEY,
    car_id INTEGER NOT NULL REFERENCES bookmobile(car_id),
    site_id INTEGER NOT NULL REFERENCES stop_site(site_id),
    "服务日期" TEXT NOT NULL,
    "出发时间" TEXT NOT NULL,
    "停靠时长" INTEGER NOT NULL,
    "车次状态" TEXT NOT NULL
);
CREATE TABLE car_stock (
    stock_id INTEGER PRIMARY KEY,
    car_id INTEGER NOT NULL REFERENCES bookmobile(car_id),
    "书名" TEXT NOT NULL,
    "分类" TEXT NOT NULL,
    "出版社" TEXT NOT NULL,
    "册数" INTEGER NOT NULL,
    "单价" REAL NOT NULL,
    "上车日期" TEXT NOT NULL,
    "流转状态" TEXT NOT NULL
);
CREATE TABLE reader (
    reader_id INTEGER PRIMARY KEY,
    "姓名" TEXT NOT NULL,
    "读者类型" TEXT NOT NULL,
    site_id INTEGER NOT NULL REFERENCES stop_site(site_id),
    "办证日期" TEXT NOT NULL,
    "押金" REAL NOT NULL
);
CREATE TABLE loan (
    loan_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES reader(reader_id),
    stock_id INTEGER NOT NULL REFERENCES car_stock(stock_id),
    "借出日期" TEXT NOT NULL,
    "应还日期" TEXT NOT NULL,
    "实还日期" TEXT,
    "续借次数" INTEGER NOT NULL DEFAULT 0,
    "借阅状态" TEXT NOT NULL
);
CREATE TABLE reservation (
    res_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES reader(reader_id),
    "预约书名" TEXT NOT NULL,
    "预约册数" INTEGER NOT NULL,
    "预约日期" TEXT NOT NULL,
    "到书日期" TEXT,
    "预约状态" TEXT NOT NULL
);
CREATE TABLE damage (
    damage_id INTEGER PRIMARY KEY,
    stock_id INTEGER NOT NULL REFERENCES car_stock(stock_id),
    "发现日期" TEXT NOT NULL,
    "破损类型" TEXT NOT NULL,
    "赔偿金额" REAL NOT NULL DEFAULT 0,
    "处理结果" TEXT NOT NULL
);
CREATE TABLE activity (
    act_id INTEGER PRIMARY KEY,
    car_id INTEGER NOT NULL REFERENCES bookmobile(car_id),
    site_id INTEGER NOT NULL REFERENCES stop_site(site_id),
    "活动名称" TEXT NOT NULL,
    "活动日期" TEXT NOT NULL,
    "参与人数" INTEGER NOT NULL,
    "物料成本" REAL NOT NULL,
    "活动效果" TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO bookmobile VALUES (1,'苏A·LC108','大型书车',6000,'2022-04-18','在役'),(2,'苏A·LC206','中型书车',3500,'2023-05-26','在役'),(3,'苏B·LC315','大型书车',6000,'2024-09-12','维修'),(4,'苏A·LC420','中型书车',3500,'2025-06-30','停用'),(5,'苏B·LC502','中型书车',3500,'2026-04-16','在役');
INSERT INTO stop_site VALUES (1,'黄埭镇文化站','黄埭镇','村文化站',12.5,2,'正常服务'),(2,'望亭镇人民广场','望亭镇','社区广场',15.8,1,'正常服务'),(3,'北桥街道灵峰村','北桥街道','社区广场',9.6,1,'正常服务'),(4,'阳澄湖镇莲花岛','阳澄湖镇','社区广场',22.3,1,'暂停'),(5,'漕湖学校','漕湖街道','学校',11.2,2,'正常服务'),(6,'苏州高铁新城产业园','高铁新城','企业园区',6.8,1,'撤销');
INSERT INTO schedule VALUES (1,1,1,'2026-09-02','09:00',120,'按时'),(2,1,5,'2026-09-02','14:00',90,'按时'),(3,2,2,'2026-09-04','09:30',100,'延误'),(4,2,3,'2026-09-05','09:00',110,'按时'),(5,1,1,'2026-09-09','09:00',120,'按时'),(6,1,5,'2026-09-09','14:00',90,'取消'),(7,2,2,'2026-09-11','09:30',100,'按时'),(8,1,1,'2025-01-15','09:00',120,'按时'),(9,3,6,'2025-11-20','09:30',90,'取消'),(10,4,4,'2026-03-08','10:00',80,'取消');
INSERT INTO car_stock VALUES (1,1,'平凡的世界（全三册）','文学','北京十月文艺出版社',5,108.00,'2025-03-10','在车'),(2,1,'水稻种植实用技术问答','农业技术','中国农业出版社',8,28.00,'2025-03-10','在车'),(3,1,'民法典伴你生活','法律','法律出版社',6,46.00,'2024-05-12','在车'),(4,1,'米小圈上学记（一年级）','少儿','四川少年儿童出版社',10,25.00,'2026-02-14','在车'),(5,2,'三体','文学','重庆出版社',6,23.00,'2024-05-12','在车'),(6,2,'常见病家庭用药指南','医疗保健','人民卫生出版社',7,39.00,'2025-08-20','在车'),(7,2,'昆虫记','少儿','浙江文艺出版社',8,32.00,'2026-02-14','在车'),(8,2,'劳动合同法解读','法律','中国法制出版社',5,36.00,'2023-09-08','剔旧'),(9,1,'我们爱科学（合订本）','科普','中国少年儿童出版社',6,60.00,'2025-08-20','在车'),(10,2,'三毛流浪记','少儿','少年儿童出版社',8,30.00,'2025-03-10','在车'),(11,3,'大国重器','科普','上海科学技术出版社',5,88.00,'2025-09-14','在车'),(12,3,'二十四节气农事历','农业技术','农村读物出版社',7,25.00,'2025-09-14','已调拨'),(13,1,'活着','文学','作家出版社',6,45.00,'2026-04-11','在车'),(14,4,'时间简史（儿童版）','科普','湖南科学技术出版社',4,68.00,'2025-07-01','在车');
INSERT INTO reader VALUES (1,'陈阿大','老人',1,'2022-06-12',50.00),(2,'王秀兰','村民',1,'2023-03-18',50.00),(3,'李想','学生',5,'2023-09-01',30.00),(4,'沈桂花','老人',2,'2024-04-22',50.00),(5,'周子墨','学生',5,'2024-09-02',30.00),(6,'钱伟明','职工',6,'2025-05-16',80.00),(7,'张春花','村民',3,'2025-10-08',50.00),(8,'顾小满','学生',5,'2026-03-02',30.00);
INSERT INTO loan VALUES (1,1,2,'2025-04-20','2025-05-20','2025-05-18',0,'已还'),(2,2,1,'2025-05-06','2025-06-05','2025-06-01',0,'已还'),(3,3,4,'2026-03-10','2026-04-09',NULL,1,'在借'),(4,4,6,'2025-09-12','2025-10-12','2025-10-10',0,'已还'),(5,5,10,'2026-03-15','2026-04-14',NULL,0,'在借'),(6,6,3,'2025-06-10','2025-07-10',NULL,0,'逾期未还'),(7,7,13,'2026-05-20','2026-06-19',NULL,0,'在借'),(8,8,4,'2026-03-05','2026-04-04','2026-04-02',0,'已还'),(9,1,5,'2024-06-18','2024-07-18','2024-07-15',0,'已还'),(10,2,10,'2025-08-22','2025-09-21',NULL,0,'丢失赔偿'),(11,7,7,'2026-06-01','2026-07-01',NULL,0,'在借'),(12,3,7,'2025-10-10','2025-11-09','2025-11-08',1,'已还');
INSERT INTO reservation VALUES (1,3,'海底两万里',1,'2026-03-12','2026-03-26','已取书'),(2,7,'优质水稻高产栽培技术',2,'2026-05-18','2026-06-01','已取书'),(3,8,'哈利·波特与魔法石',1,'2026-04-08','2026-04-22','已到车'),(4,2,'江村经济',1,'2026-06-10',NULL,'调书中'),(5,5,'小狗钱钱',1,'2026-01-15','2026-02-10','已取消'),(6,4,'高血压饮食调养',1,'2026-06-20',NULL,'调书中');
INSERT INTO damage VALUES (1,8,'2024-04-15','封面脱落',0,'下架剔旧'),(2,10,'2025-09-25','水渍',30.00,'读者赔偿'),(3,1,'2026-02-10','缺页',0,'修补回架'),(4,3,'2025-05-30','涂画',10.00,'读者赔偿'),(5,6,'2026-04-18','水渍',0,'修补回架'),(6,12,'2025-12-12','缺页',0,'下架剔旧');
INSERT INTO activity VALUES (1,1,1,'绘本故事会·夏夜','2026-07-18',45,320.00,'优秀'),(2,1,5,'开学季安全知识讲座','2025-09-05',120,180.00,'良好'),(3,2,2,'普法进乡村·赡养与继承','2026-08-15',60,260.00,'良好'),(4,2,3,'农技专家面对面','2025-05-20',85,400.00,'优秀'),(5,1,1,'少儿手工坊·中秋节','2024-09-14',38,280.00,'一般'),(6,2,2,'湖畔读书会','2026-03-15',35,150.00,'一般');
