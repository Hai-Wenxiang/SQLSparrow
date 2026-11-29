-- SQLSparrow schema s0522 · 领域=教务 · naming=en · comments=no
-- 子域=中小学教材征订与发放（学期征订/到货验收/班级发放/旧书回收/免费教材补贴）
-- >>> DDL
CREATE TABLE publisher (
    pub_id INTEGER PRIMARY KEY,
    pub_name TEXT NOT NULL,
    city TEXT NOT NULL,
    contact_person TEXT NOT NULL,
    phone TEXT NOT NULL
);
CREATE TABLE textbook (
    book_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    subject TEXT NOT NULL,
    grade_level TEXT NOT NULL,
    pub_id INTEGER NOT NULL REFERENCES publisher(pub_id),
    unit_price REAL NOT NULL,
    edition TEXT NOT NULL
);
CREATE TABLE semester (
    sem_id INTEGER PRIMARY KEY,
    sem_name TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    sem_status TEXT NOT NULL
);
CREATE TABLE class (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    grade TEXT NOT NULL,
    student_count INTEGER NOT NULL,
    head_teacher TEXT NOT NULL
);
CREATE TABLE class_order (
    order_id INTEGER PRIMARY KEY,
    sem_id INTEGER NOT NULL REFERENCES semester(sem_id),
    class_id INTEGER NOT NULL REFERENCES class(class_id),
    book_kinds INTEGER NOT NULL,
    total_copies INTEGER NOT NULL,
    total_amount REAL NOT NULL,
    submit_date TEXT NOT NULL,
    order_status TEXT NOT NULL
);
CREATE TABLE delivery (
    batch_id INTEGER PRIMARY KEY,
    sem_id INTEGER NOT NULL REFERENCES semester(sem_id),
    pub_id INTEGER NOT NULL REFERENCES publisher(pub_id),
    arrival_date TEXT NOT NULL,
    total_copies INTEGER NOT NULL,
    damaged_copies INTEGER NOT NULL,
    qc_status TEXT NOT NULL
);
CREATE TABLE stock (
    stock_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES textbook(book_id),
    warehouse TEXT NOT NULL,
    in_stock INTEGER NOT NULL,
    reserved INTEGER NOT NULL,
    min_threshold INTEGER NOT NULL,
    check_date TEXT NOT NULL
);
CREATE TABLE issue (
    issue_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES class_order(order_id),
    issue_date TEXT NOT NULL,
    issued_qty INTEGER NOT NULL,
    receiver TEXT NOT NULL,
    issue_status TEXT NOT NULL
);
CREATE TABLE teacher_book (
    tid INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES textbook(book_id),
    teacher_name TEXT NOT NULL,
    subject TEXT NOT NULL,
    grade TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    issue_date TEXT NOT NULL,
    purpose TEXT NOT NULL
);
CREATE TABLE recycled (
    rec_id INTEGER PRIMARY KEY,
    class_id INTEGER NOT NULL REFERENCES class(class_id),
    sem_id INTEGER NOT NULL REFERENCES semester(sem_id),
    recycle_date TEXT NOT NULL,
    recycled_qty INTEGER NOT NULL,
    quality TEXT NOT NULL,
    credit_amount REAL NOT NULL
);
CREATE TABLE payment (
    pay_id INTEGER PRIMARY KEY,
    pub_id INTEGER NOT NULL REFERENCES publisher(pub_id),
    sem_id INTEGER NOT NULL REFERENCES semester(sem_id),
    pay_date TEXT NOT NULL,
    amount REAL NOT NULL,
    invoice_no TEXT NOT NULL,
    pay_status TEXT NOT NULL
);
CREATE TABLE shortage (
    sh_id INTEGER PRIMARY KEY,
    class_id INTEGER NOT NULL REFERENCES class(class_id),
    book_id INTEGER NOT NULL REFERENCES textbook(book_id),
    report_date TEXT NOT NULL,
    shortage_qty INTEGER NOT NULL,
    reason TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
CREATE TABLE subsidy (
    sub_id INTEGER PRIMARY KEY,
    class_id INTEGER NOT NULL REFERENCES class(class_id),
    sem_id INTEGER NOT NULL REFERENCES semester(sem_id),
    subsidized_qty INTEGER NOT NULL,
    subsidy_amount REAL NOT NULL,
    funding_source TEXT NOT NULL,
    audit_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO publisher VALUES (1,'人民教育出版社','北京','编务中心·刘敏','010-58759301'),(2,'高等教育出版社','北京','教材部·陈立','010-58581234'),(3,'华东师范大学出版社','上海','教辅分社·赵雯','021-62865537'),(4,'江苏凤凰教育出版社','南京','市场部·孙倩','025-83657750'),(5,'浙江教育出版社','杭州','教材中心·李航','0571-85176532'),(6,'科学普及出版社','北京','发行部·王铮','010-63205678');
INSERT INTO textbook VALUES (1,'语文(七年级上册)','语文','七年级',1,9.60,'2024年版'),(2,'数学(七年级上册)','数学','七年级',1,10.80,'2024年版'),(3,'英语(七年级上册)','英语','七年级',3,12.50,'2024年版'),(4,'科学(七年级上册)','科学','七年级',5,11.20,'2024年版'),(5,'道德与法治(七年级上册)','道法','七年级',1,8.50,'2024年版'),(6,'语文(八年级下册)','语文','八年级',1,10.20,'2024年版'),(7,'物理(八年级下册)','物理','八年级',1,9.90,'2024年版'),(8,'历史(八年级下册)','历史','八年级',4,9.30,'2024年版'),(9,'地理(八年级下册)','地理','八年级',5,9.80,'2024年版'),(10,'语文(九年级上册)','语文','九年级',1,10.60,'2025年版'),(11,'化学(九年级上册)','化学','九年级',1,10.10,'2025年版'),(12,'数学(高一上册)','数学','高一',2,15.60,'2024年版'),(13,'物理(高一下册)','物理','高一',2,14.80,'2024年版'),(14,'信息技术(高一全一册)','信息技术','高一',6,18.00,'2025年版'),(15,'生物(高二选择性必修1)','生物','高二',2,16.40,'2024年版'),(16,'语文(高三总复习)','语文','高三',4,26.80,'2025年版');
INSERT INTO semester VALUES (1,'2024-2025学年第一学期','2024-09-01','2025-01-17','已结清'),(2,'2024-2025学年第二学期','2025-02-17','2025-06-27','已结清'),(3,'2025-2026学年第一学期','2025-09-01','2026-01-16','已结清'),(4,'2025-2026学年第二学期','2026-03-02','2026-07-03','发放中'),(5,'2026-2027学年第一学期','2026-09-01','2027-01-22','征订中');
INSERT INTO class VALUES (1,'初一(1)班','七年级',42,'吴雅婷'),(2,'初一(2)班','七年级',41,'郑凯文'),(3,'初二(1)班','八年级',44,'罗文静'),(4,'初二(2)班','八年级',43,'冯建成'),(5,'初三(1)班','九年级',45,'许海峰'),(6,'初三(2)班','九年级',44,'蒋一凡'),(7,'高一(1)班','高一',47,'沈丽君'),(8,'高一(2)班','高一',46,'曹志强'),(9,'高二(1)班','高二',48,'姜梦琪'),(10,'高二(2)班','高二',47,'魏东来'),(11,'高三(1)班','高三',49,'方雪松'),(12,'高三(2)班','高三',48,'聂春华');
INSERT INTO class_order VALUES (1,1,1,5,210,2209.20,'2024-08-20','已收货'),(2,1,2,5,205,2156.60,'2024-08-20','已收货'),(3,1,3,4,176,1724.80,'2024-08-21','已收货'),(4,1,4,4,172,1685.60,'2024-08-21','已收货'),(5,1,5,2,90,931.50,'2024-08-22','已收货'),(6,1,6,2,88,910.80,'2024-08-22','已收货'),(7,1,7,3,141,2274.80,'2024-08-23','已收货'),(8,1,8,3,138,2226.40,'2024-08-23','已收货'),(9,1,9,1,48,787.20,'2024-08-24','已收货'),(10,1,10,1,47,770.80,'2024-08-24','已收货'),(11,1,11,1,49,1313.20,'2024-08-25','已收货'),(12,1,12,1,48,1286.40,'2024-08-25','已收货'),(13,3,1,5,210,2209.20,'2025-08-18','已收货'),(14,3,2,5,205,2156.60,'2025-08-18','已收货'),(15,3,3,4,176,1724.80,'2025-08-19','已收货'),(16,3,4,4,172,1685.60,'2025-08-19','已收货'),(17,3,5,2,90,931.50,'2025-08-20','已审核'),(18,3,6,2,88,910.80,'2025-08-20','已提交');
INSERT INTO delivery VALUES (1,1,1,'2024-08-26',1580,36,'部分破损'),(2,1,3,'2024-08-27',180,0,'验收合格'),(3,1,2,'2024-08-29',560,12,'部分破损'),(4,3,1,'2025-08-24',1610,8,'退换处理中'),(5,3,5,'2025-08-26',348,0,'验收合格'),(6,2,4,'2025-02-26',96,0,'验收合格');
INSERT INTO stock VALUES (1,1,'总库',120,60,80,'2026-09-01'),(2,2,'总库',85,41,80,'2026-09-01'),(3,3,'总库',46,20,50,'2026-09-01'),(4,6,'总库',210,0,100,'2026-06-30'),(5,7,'分库A',55,12,40,'2026-06-30'),(6,11,'总库',95,22,60,'2025-12-20'),(7,12,'总库',60,35,50,'2026-06-30'),(8,14,'分库A',38,8,30,'2026-06-30'),(9,15,'总库',72,0,40,'2026-03-15'),(10,16,'总库',30,25,35,'2026-09-10');
INSERT INTO issue VALUES (1,1,'2024-08-31',210,'吴雅婷','完整发放'),(2,2,'2024-08-31',205,'郑凯文','完整发放'),(3,3,'2024-09-01',176,'罗文静','已补发完成'),(4,4,'2024-09-01',170,'冯建成','短少补发中'),(5,5,'2024-09-02',90,'许海峰','完整发放'),(6,6,'2024-09-02',88,'蒋一凡','完整发放'),(7,7,'2024-09-02',141,'沈丽君','完整发放'),(8,8,'2024-09-03',138,'曹志强','已补发完成'),(9,9,'2024-09-03',48,'姜梦琪','完整发放'),(10,10,'2024-09-03',47,'魏东来','完整发放'),(11,11,'2024-09-04',49,'方雪松','完整发放'),(12,12,'2024-09-04',48,'聂春华','完整发放'),(13,13,'2025-08-30',210,'吴雅婷','完整发放'),(14,15,'2025-08-31',176,'罗文静','完整发放');
INSERT INTO teacher_book VALUES (1,1,'吴雅婷','语文','七年级',2,'2024-08-28','备课'),(2,2,'郑凯文','数学','七年级',1,'2024-08-28','备课'),(3,7,'冯建成','物理','八年级',2,'2025-02-20','教研活动'),(4,12,'沈丽君','数学','高一',3,'2024-09-05','备课'),(5,14,'曹志强','信息技术','高一',1,'2025-09-08','教研活动'),(6,15,'姜梦琪','生物','高二',2,'2024-09-06','命题参考'),(7,16,'方雪松','语文','高三',4,'2025-09-10','备课'),(8,11,'蒋一凡','化学','九年级',2,'2025-09-09','备课');
INSERT INTO recycled VALUES (1,5,2,'2025-06-28',88,'可再利用',132.00),(2,6,2,'2025-06-28',85,'仅回收',42.50),(3,11,2,'2025-06-30',96,'可再利用',210.00),(4,12,2,'2025-06-30',94,'仅回收',47.00),(5,3,3,'2026-01-15',90,'仅回收',45.00),(6,4,3,'2026-01-15',12,'报废',0.00),(7,7,3,'2026-01-16',140,'可再利用',168.00),(8,9,3,'2026-01-16',30,'报废',0.00);
INSERT INTO payment VALUES (1,1,1,'2024-11-15',6985.20,'FP2024-1101','已付清'),(2,3,1,'2024-11-20',2156.60,'FP2024-1122','已付清'),(3,2,1,'2024-12-05',2226.40,'FP2024-1203','部分付款'),(4,1,3,'2025-11-18',7130.40,'FP2025-1118','已付清'),(5,5,3,'2025-11-25',910.80,'FP2025-1125','已付清'),(6,4,3,'2025-12-02',1177.10,'FP2025-1202','挂账'),(7,2,3,'2025-12-10',2962.10,'FP2025-1210','部分付款'),(8,4,2,'2025-05-12',892.80,'FP2025-0512','未付款');
INSERT INTO shortage VALUES (1,4,7,'2024-09-05',2,'到货短少','已到货'),(2,8,12,'2024-09-06',3,'追加人数','已补订'),(3,1,3,'2025-09-02',2,'版本错发','已到货'),(4,11,16,'2025-09-08',5,'追加人数','待补订'),(5,6,11,'2025-09-03',1,'到货短少','已补订'),(6,2,4,'2026-03-05',3,'版本错发','已到货');
INSERT INTO subsidy VALUES (1,1,1,210,2209.20,'区财政','已通过'),(2,2,1,205,2156.60,'区财政','已通过'),(3,3,1,176,1724.80,'市教育局专项','审计中'),(4,4,1,172,1685.60,'区财政','已通过'),(5,5,3,90,931.50,'市教育局专项','已通过'),(6,6,3,88,910.80,'区财政','待审计');
