-- SQLSparrow schema s0238 · 领域=政务 · naming=en · comments=no
-- 业务子域：城市公共自行车系统（站点车辆/市民卡/租借骑行/维修调度/违约投诉巡检）
-- >>> DDL
CREATE TABLE stations (
    station_id INTEGER PRIMARY KEY,
    station_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT NOT NULL,
    dock_count INTEGER NOT NULL,
    open_date TEXT NOT NULL
);
CREATE TABLE bikes (
    bike_id INTEGER PRIMARY KEY,
    bike_no TEXT NOT NULL,
    bike_type TEXT NOT NULL,
    station_id INTEGER NOT NULL REFERENCES stations(station_id),
    purchase_date TEXT NOT NULL,
    bike_status TEXT NOT NULL
);
CREATE TABLE citizens (
    citizen_id INTEGER PRIMARY KEY,
    citizen_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    card_type TEXT NOT NULL,
    register_date TEXT NOT NULL,
    deposit REAL NOT NULL DEFAULT 200,
    account_balance REAL NOT NULL DEFAULT 0
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    staff_name TEXT NOT NULL,
    district TEXT NOT NULL,
    job_role TEXT NOT NULL,
    hire_date TEXT NOT NULL
);
CREATE TABLE rentals (
    rental_id INTEGER PRIMARY KEY,
    citizen_id INTEGER NOT NULL REFERENCES citizens(citizen_id),
    bike_id INTEGER NOT NULL REFERENCES bikes(bike_id),
    borrow_station_id INTEGER NOT NULL REFERENCES stations(station_id),
    return_station_id INTEGER REFERENCES stations(station_id),
    borrow_time TEXT NOT NULL,
    return_time TEXT,
    ride_minutes INTEGER,
    ride_fee REAL
);
CREATE TABLE repairs (
    repair_id INTEGER PRIMARY KEY,
    bike_id INTEGER NOT NULL REFERENCES bikes(bike_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id),
    report_date TEXT NOT NULL,
    fault_type TEXT NOT NULL,
    repair_cost REAL NOT NULL DEFAULT 0,
    repair_status TEXT NOT NULL
);
CREATE TABLE relocations (
    reloc_id INTEGER PRIMARY KEY,
    bike_id INTEGER NOT NULL REFERENCES bikes(bike_id),
    from_station_id INTEGER NOT NULL REFERENCES stations(station_id),
    to_station_id INTEGER NOT NULL REFERENCES stations(station_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id),
    reloc_date TEXT NOT NULL,
    reloc_reason TEXT NOT NULL,
    reloc_cost REAL NOT NULL DEFAULT 0
);
CREATE TABLE penalties (
    penalty_id INTEGER PRIMARY KEY,
    citizen_id INTEGER NOT NULL REFERENCES citizens(citizen_id),
    rental_id INTEGER NOT NULL REFERENCES rentals(rental_id),
    penalty_type TEXT NOT NULL,
    penalty_amount REAL NOT NULL,
    issue_date TEXT NOT NULL,
    pay_status TEXT NOT NULL
);
CREATE TABLE complaints (
    complaint_id INTEGER PRIMARY KEY,
    citizen_id INTEGER NOT NULL REFERENCES citizens(citizen_id),
    station_id INTEGER NOT NULL REFERENCES stations(station_id),
    complaint_type TEXT NOT NULL,
    complaint_date TEXT NOT NULL,
    handle_status TEXT NOT NULL,
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id)
);
CREATE TABLE station_checks (
    check_id INTEGER PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES stations(station_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id),
    check_date TEXT NOT NULL,
    fault_bike_count INTEGER NOT NULL DEFAULT 0,
    check_result TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO stations VALUES (1,'宝石山下站','西湖区','北山街32号',40,'2022-03-01'), (2,'武林广场东站','拱墅区','展览东路18号',60,'2022-03-01'), (3,'湖滨银泰站','上城区','延安路98号',50,'2022-05-15'), (4,'滨江星光大道站','滨江区','江南大道228号',45,'2022-09-20'), (5,'黄龙体育中心站','西湖区','黄龙路1号',55,'2023-04-10'), (6,'运河文化广场站','拱墅区','金华路56号',35,'2023-08-25'), (7,'钱江新城市民中心站','上城区','新业路3号',70,'2024-03-18'), (8,'西溪湿地南站','余杭区','五常大道21号',30,'2024-07-06'), (9,'滨江体育馆站','滨江区','滨盛路120号',40,'2025-05-12'), (10,'未来科技城海创园站','余杭区','文一西路998号',50,'2025-10-08');
INSERT INTO bikes VALUES (1,'HZ-0001','普通车',1,'2022-02-20','可借出'), (2,'HZ-0002','普通车',1,'2022-02-20','可借出'), (3,'HZ-0003','亲子车',2,'2022-06-11','已借出'), (4,'HZ-0004','普通车',2,'2022-06-11','维修中'), (5,'HZ-0005','山地车',5,'2023-03-12','可借出'), (6,'HZ-0006','普通车',5,'2023-03-12','已借出'), (7,'HZ-0007','普通车',3,'2022-05-10','已报废'), (8,'HZ-0008','亲子车',3,'2022-05-10','可借出'), (9,'HZ-0009','普通车',4,'2022-09-12','可借出'), (10,'HZ-0010','普通车',4,'2022-09-12','已借出'), (11,'HZ-0011','山地车',7,'2024-03-05','可借出'), (12,'HZ-0012','普通车',7,'2024-03-05','可借出'), (13,'HZ-0013','普通车',6,'2023-08-18','维修中'), (14,'HZ-0014','亲子车',8,'2024-07-01','可借出'), (15,'HZ-0015','普通车',9,'2025-05-08','可借出'), (16,'HZ-0016','山地车',10,'2025-10-01','可借出');
INSERT INTO citizens VALUES (1,'陈志强','13905710011','普通卡','2022-03-05',200.0,86.5), (2,'王雅芳','13805710022','普通卡','2022-04-12',200.0,45.0), (3,'李文博','15957120033','学生卡','2022-09-08',100.0,30.0), (4,'张淑媛','13606530044','老年卡','2022-06-20',0.0,0.0), (5,'刘俊逸','18768100055','普通卡','2023-02-14',200.0,120.0), (6,'黄美琪','15068710066','普通卡','2023-05-30',200.0,68.0), (7,'吴建军','13587010077','普通卡','2023-11-21',200.0,15.0), (8,'赵晓萍','13656890088','爱心卡','2024-01-15',0.0,0.0), (9,'孙浩然','15868120099','学生卡','2024-09-01',100.0,42.5), (10,'周丽娜','18058790110','普通卡','2025-03-18',200.0,95.0), (11,'徐承宗','17706810121','普通卡','2025-08-06',200.0,58.0), (12,'何静怡','18857670132','普通卡','2026-04-25',200.0,20.0);
INSERT INTO staff VALUES (1,'郑大山','西湖区','维修技工','2022-02-20'), (2,'钱小虎','拱墅区','调度司机','2022-03-01'), (3,'沈丽萍','上城区','站点站长','2022-04-15'), (4,'韩志明','滨江区','巡检员','2022-09-18'), (5,'冯国庆','西湖区','调度司机','2023-03-06'), (6,'曹慧芳','余杭区','站点站长','2024-07-10'), (7,'潘俊凯','拱墅区','维修技工','2023-08-21'), (8,'姚雪琴','上城区','巡检员','2025-04-02');
INSERT INTO rentals VALUES (1,1,1,1,2,'2022-03-06 08:20','2022-03-06 08:45',25,0.0), (2,2,2,2,2,'2022-04-15 09:10','2022-04-15 09:35',25,0.0), (3,3,3,2,5,'2022-09-10 07:30','2022-09-10 08:10',40,0.0), (4,4,8,3,3,'2022-06-25 06:50','2022-06-25 07:20',30,0.0), (5,5,5,5,1,'2023-02-18 13:05','2023-02-18 14:35',90,1.0), (6,6,6,5,7,'2023-06-02 18:20','2023-06-02 19:05',45,0.0), (7,7,9,4,4,'2023-12-08 07:55','2023-12-08 09:10',75,1.0), (8,9,10,4,6,'2024-09-03 08:00','2024-09-03 08:40',40,0.0), (9,10,11,7,7,'2025-03-20 12:15','2025-03-20 12:50',35,0.0), (10,11,12,7,10,'2025-08-10 17:40','2025-08-10 18:25',45,0.0), (11,1,14,8,8,'2026-04-26 07:05','2026-04-26 07:50',45,0.0), (12,12,15,9,9,'2026-05-02 09:30','2026-05-02 10:45',75,1.0), (13,5,16,10,10,'2026-06-15 16:00','2026-06-15 18:05',125,2.0), (14,6,1,1,4,'2026-08-22 08:10','2026-08-22 09:25',75,1.0), (15,9,6,5,NULL,'2026-11-10 08:30',NULL,NULL,NULL), (16,2,3,4,NULL,'2026-11-12 07:50',NULL,NULL,NULL), (17,10,10,6,NULL,'2026-11-13 08:05',NULL,NULL,NULL);
INSERT INTO repairs VALUES (1,4,1,'2023-05-14','刹车失灵',45.0,'已修复'), (2,13,7,'2024-06-02','轮胎漏气',30.0,'已修复'), (3,7,1,'2023-01-08','链条脱落',25.0,'无法修复'), (4,1,1,'2024-04-18','车筐松动',10.0,'已修复'), (5,13,7,'2025-01-15','刹车失灵',60.0,'维修中'), (6,5,1,'2023-11-20','轮胎漏气',20.0,'已修复'), (7,9,7,'2025-06-08','车锁故障',15.0,'已修复'), (8,12,1,'2025-09-30','轮胎漏气',20.0,'待维修'), (9,14,7,'2026-03-18','车筐松动',10.0,'已修复');
INSERT INTO relocations VALUES (1,1,1,2,2,'2022-04-01','潮汐调度',15.0), (2,6,5,7,5,'2023-06-05','潮汐调度',18.0), (3,10,4,6,2,'2024-09-06','潮汐调度',18.0), (4,4,2,6,7,'2023-05-20','故障转运',25.0), (5,13,6,2,7,'2024-06-10','故障转运',25.0), (6,14,8,7,6,'2024-08-15','活动保障',20.0), (7,5,5,1,5,'2023-04-28','潮汐调度',15.0), (8,16,10,9,6,'2025-11-03','活动保障',20.0);
INSERT INTO penalties VALUES (1,7,7,'超24小时未还',30.0,'2023-12-09','已缴纳'), (2,3,3,'车辆损坏',80.0,'2022-09-11','已缴纳'), (3,5,5,'违规骑行',20.0,'2023-02-19','申诉中'), (4,9,8,'车辆丢失',380.0,'2024-09-05','已缴纳'), (5,12,12,'违规骑行',20.0,'2026-05-03','未缴纳'), (6,11,10,'车辆损坏',50.0,'2025-08-11','申诉中'), (7,1,14,'车辆损坏',60.0,'2026-04-27','已减免');
INSERT INTO complaints VALUES (1,2,1,'无车可借','2022-04-03','已办结',3), (2,4,3,'无桩可还','2022-07-01','回访满意',3), (3,6,5,'车辆破损','2023-06-10','已办结',8), (4,8,4,'站点卫生差','2024-02-22','回访不满意',4), (5,9,4,'无车可借','2024-09-04','已办结',8), (6,10,10,'无桩可还','2025-08-12','处理中',8), (7,12,9,'车辆破损','2026-05-04','待受理',8), (8,5,8,'站点卫生差','2026-07-19','回访满意',6);
INSERT INTO station_checks VALUES (1,1,4,'2022-04-02',0,'状态正常'), (2,2,4,'2022-04-02',1,'需维修'), (3,5,8,'2023-04-12',0,'状态正常'), (4,4,8,'2023-04-12',2,'需调运'), (5,7,8,'2024-03-20',1,'需维修'), (6,3,8,'2024-03-20',0,'需保洁'), (7,6,8,'2024-08-01',0,'状态正常'), (8,8,8,'2024-07-08',1,'需调运'), (9,9,8,'2025-05-14',0,'状态正常'), (10,10,8,'2025-10-09',2,'需维修');
