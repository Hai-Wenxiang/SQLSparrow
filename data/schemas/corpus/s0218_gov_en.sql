-- SQLSparrow schema s0218 · 领域=政务 · naming=en · comments=no
-- 业务子域：民政智慧养老服务平台
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    district_name TEXT NOT NULL,
    city TEXT NOT NULL,
    elder_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE communities (
    community_id INTEGER PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    community_name TEXT NOT NULL,
    address TEXT NOT NULL,
    contact_phone TEXT NOT NULL,
    registered_elders INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE elderly (
    elder_id INTEGER PRIMARY KEY,
    community_id INTEGER NOT NULL REFERENCES communities(community_id),
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    living_status TEXT NOT NULL,
    care_level TEXT NOT NULL,
    pension REAL NOT NULL DEFAULT 0,
    phone TEXT NOT NULL
);
CREATE TABLE subsidy_policies (
    policy_id INTEGER PRIMARY KEY,
    policy_name TEXT NOT NULL,
    applicable_level TEXT NOT NULL,
    monthly_amount REAL NOT NULL,
    effective_year INTEGER NOT NULL,
    policy_status TEXT NOT NULL
);
CREATE TABLE subsidy_grants (
    grant_id INTEGER PRIMARY KEY,
    elder_id INTEGER NOT NULL REFERENCES elderly(elder_id),
    policy_id INTEGER NOT NULL REFERENCES subsidy_policies(policy_id),
    grant_month TEXT NOT NULL,
    amount REAL NOT NULL,
    pay_status TEXT NOT NULL,
    pay_date TEXT
);
CREATE TABLE care_institutions (
    inst_id INTEGER PRIMARY KEY,
    inst_name TEXT NOT NULL,
    inst_type TEXT NOT NULL,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    bed_count INTEGER NOT NULL DEFAULT 0,
    star_rating INTEGER NOT NULL DEFAULT 0,
    fee_range REAL NOT NULL
);
CREATE TABLE check_ins (
    checkin_id INTEGER PRIMARY KEY,
    elder_id INTEGER NOT NULL REFERENCES elderly(elder_id),
    inst_id INTEGER NOT NULL REFERENCES care_institutions(inst_id),
    checkin_date TEXT NOT NULL,
    checkout_date TEXT,
    care_grade TEXT NOT NULL,
    monthly_fee REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE care_workers (
    worker_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    cert_level TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    inst_id INTEGER NOT NULL REFERENCES care_institutions(inst_id),
    base_salary REAL NOT NULL
);
CREATE TABLE home_service_orders (
    order_id INTEGER PRIMARY KEY,
    elder_id INTEGER NOT NULL REFERENCES elderly(elder_id),
    worker_id INTEGER NOT NULL REFERENCES care_workers(worker_id),
    service_type TEXT NOT NULL,
    service_date TEXT NOT NULL,
    service_hours REAL NOT NULL,
    fee REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE meal_records (
    meal_id INTEGER PRIMARY KEY,
    elder_id INTEGER NOT NULL REFERENCES elderly(elder_id),
    meal_date TEXT NOT NULL,
    meal_type TEXT NOT NULL,
    meal_fee REAL NOT NULL,
    subsidy_used REAL NOT NULL DEFAULT 0,
    canteen_name TEXT NOT NULL
);
CREATE TABLE visit_records (
    visit_id INTEGER PRIMARY KEY,
    elder_id INTEGER NOT NULL REFERENCES elderly(elder_id),
    visitor_name TEXT NOT NULL,
    visit_date TEXT NOT NULL,
    systolic INTEGER NOT NULL,
    diastolic INTEGER NOT NULL,
    risk_flag TEXT NOT NULL,
    visit_note TEXT NOT NULL
);
CREATE TABLE emergency_calls (
    call_id INTEGER PRIMARY KEY,
    elder_id INTEGER NOT NULL REFERENCES elderly(elder_id),
    call_time TEXT NOT NULL,
    call_type TEXT NOT NULL,
    response_minutes INTEGER NOT NULL,
    handle_status TEXT NOT NULL
);
CREATE TABLE volunteers (
    volunteer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    org_name TEXT NOT NULL,
    skill_tag TEXT NOT NULL,
    join_date TEXT NOT NULL,
    total_hours REAL NOT NULL DEFAULT 0
);
CREATE TABLE volunteer_activities (
    activity_id INTEGER PRIMARY KEY,
    activity_name TEXT NOT NULL,
    community_id INTEGER NOT NULL REFERENCES communities(community_id),
    activity_date TEXT NOT NULL,
    planned_count INTEGER NOT NULL DEFAULT 0,
    actual_count INTEGER NOT NULL DEFAULT 0,
    lead_volunteer_id INTEGER NOT NULL REFERENCES volunteers(volunteer_id)
);
-- >>> SEEDS
INSERT INTO districts VALUES (1,'朝阳区','北京',386000),(2,'海淀区','北京',355000),(3,'浦东新区','上海',412000),(4,'鼓楼区','南京',198000),(5,'武侯区','成都',216000);
INSERT INTO communities VALUES (1,1,'望京西园社区','广顺北大街26号院物业楼','010-64782233',3820),(2,1,'劲松北社区','劲松路甲10号居委会','010-67715522',2450),(3,2,'中关村南里社区','中关村南大街12号','010-62557731',2980),(4,2,'学院路六道口社区','学院路30号','010-62328845',2130),(5,3,'陆家嘴市新社区','浦东南路1450号','021-58823310',3360),(6,3,'梅园新村社区','浦东大道1740弄','021-58810021',2810),(7,4,'湖南路傅厚岗社区','湖南路傅厚岗1号','025-83226600',1720),(8,5,'棕北桐梓林社区','棕竹街2号','028-85219933',2040);
INSERT INTO elderly VALUES (1,1,'何凤仪','女','1940-03-12','独居','失能',4850.00,'139****0451'),(2,1,'庄世昌','男','1938-11-25','独居','失能',5260.00,'137****2388'),(3,2,'富丽华','女','1946-06-18','与子女同住','自理',3980.00,'136****7789'),(4,3,'温伯贤','男','1942-09-04','养老机构','失能',6120.00,'135****6620'),(5,3,'荀玉茹','女','1950-01-30','独居','自理',4470.00,'158****9012'),(6,4,'阚泽民','男','1937-07-22','与子女同住','半失能',3920.00,'139****4477'),(7,5,'云若楠','女','1948-05-16','独居','半失能',4160.00,'187****3345'),(8,5,'于振海','男','1944-12-08','与子女同住','自理',5230.00,'133****5510'),(9,6,'尉迟雪梅','女','1935-04-27','养老机构','失智',4890.00,'159****8823'),(10,7,'厉承志','男','1953-10-14','独居','自理',6350.00,'150****6698'),(11,8,'扈春兰','女','1941-08-09','与子女同住','半失能',4020.00,'138****7721'),(12,8,'宰仁杰','男','1947-02-03','独居','自理',5410.00,'136****3390');
INSERT INTO subsidy_policies VALUES (1,'高龄津贴','全部',300.00,2022,'执行中'),(2,'失能老人护理补贴','失能及以上',600.00,2022,'执行中'),(3,'居家养老服务券','半失能及以上',200.00,2023,'执行中'),(4,'困难老人救助金','全部',500.00,2024,'修订中'),(5,'独居老人安全关怀补贴','独居',100.00,2025,'执行中');
INSERT INTO subsidy_grants VALUES (1,1,2,'2026-09',600.00,'已发放','2026-09-15'),(2,1,1,'2026-09',300.00,'已发放','2026-09-15'),(3,2,2,'2026-09',600.00,'已发放','2026-09-16'),(4,2,5,'2026-09',100.00,'已发放','2026-09-16'),(5,3,1,'2026-09',300.00,'已发放','2026-09-17'),(6,4,2,'2026-09',600.00,'待复核',NULL),(7,5,1,'2026-09',300.00,'已发放','2026-09-18'),(8,5,5,'2026-09',100.00,'已发放','2026-09-18'),(9,7,3,'2026-09',200.00,'已发放','2026-09-19'),(10,7,5,'2026-09',100.00,'已发放','2026-09-19'),(11,1,2,'2026-08',600.00,'已发放','2026-08-14'),(12,6,3,'2026-08',200.00,'已停发',NULL),(13,9,2,'2026-08',600.00,'已发放','2026-08-16'),(14,10,5,'2026-08',100.00,'待发放',NULL),(15,12,1,'2026-08',300.00,'已发放','2026-08-15'),(16,11,3,'2026-08',200.00,'待复核',NULL);
INSERT INTO care_institutions VALUES (1,'望京夕阳红养老院','养老机构',1,120,4,5800.00),(2,'乐龄日间照料中心','日间照料中心',1,40,3,1200.00),(3,'金鹤养老院','养老机构',3,280,5,8800.00),(4,'梅园颐养院','养老机构',3,150,4,6500.00),(5,'鼓楼区居家养老服务中心','居家养老服务站',4,20,3,800.00),(6,'桐梓林康养中心','养老机构',5,200,4,7200.00);
INSERT INTO check_ins VALUES (1,1,1,'2024-06-10',NULL,'特级',8800.00,'在住'),(2,4,3,'2023-10-15',NULL,'特级',9800.00,'在住'),(3,9,4,'2024-03-20',NULL,'一级',7300.00,'在住'),(4,2,2,'2025-01-08','2025-06-30','二级',2200.00,'已退住'),(5,6,2,'2026-03-01',NULL,'二级',2400.00,'在住'),(6,11,6,'2025-09-12',NULL,'三级',6800.00,'在住'),(7,12,2,'2026-08-15',NULL,'三级',1800.00,'试住'),(8,5,2,'2025-04-01','2025-12-20','一级',2600.00,'已退住');
INSERT INTO care_workers VALUES (1,'麻俊杰','男','初级护理员','2023-04-01',1,4800.00),(2,'逄晓丽','女','中级护理员','2022-09-15',1,5600.00),(3,'昝春华','女','高级护理员','2022-03-15',1,6800.00),(4,'井文轩','男','中级护理员','2023-08-25',3,5600.00),(5,'苌丽娟','女','中级护理员','2022-05-10',3,5600.00),(6,'秋思远','男','初级护理员','2024-02-18',4,4800.00),(7,'厍欣欣','女','养老护理师','2022-02-25',4,7600.00),(8,'冼婉婷','女','中级护理员','2023-12-01',6,5600.00);
INSERT INTO home_service_orders VALUES (1,1,2,'助浴','2026-09-03',1.5,150.00,'已完成'),(2,1,2,'助洁','2026-09-10',2.0,120.00,'已完成'),(3,2,1,'助行','2026-08-20',2.0,100.00,'已完成'),(4,5,1,'助餐','2026-10-08',0.5,25.00,'已完成'),(5,5,1,'助餐','2026-10-09',0.5,25.00,'已完成'),(6,3,3,'助医','2026-09-15',3.0,240.00,'已完成'),(7,6,6,'助洁','2026-10-05',2.0,120.00,'服务中'),(8,8,6,'助急','2026-09-28',1.0,200.00,'已完成'),(9,10,6,'助行','2026-10-02',2.0,100.00,'已取消'),(10,11,8,'助浴','2026-10-01',1.5,150.00,'已完成'),(11,12,7,'助医','2026-10-06',3.5,280.00,'待上门'),(12,10,8,'助洁','2026-09-22',2.0,120.00,'已评价');
INSERT INTO meal_records VALUES (1,5,'2026-10-08','午餐',18.00,8.00,'社区食堂-市新店'),(2,5,'2026-10-09','午餐',18.00,8.00,'社区食堂-市新店'),(3,8,'2026-10-09','午餐',15.00,8.00,'社区食堂-市新店'),(4,8,'2026-10-10','午餐',15.00,8.00,'社区食堂-市新店'),(5,12,'2026-10-08','晚餐',16.00,6.00,'社区食堂-桐梓林店'),(6,12,'2026-10-09','晚餐',16.00,6.00,'社区食堂-桐梓林店'),(7,11,'2026-10-09','午餐',15.00,6.00,'社区食堂-桐梓林店'),(8,10,'2026-09-25','午餐',14.00,6.00,'社区食堂-傅厚岗店'),(9,10,'2026-09-26','午餐',14.00,6.00,'社区食堂-傅厚岗店'),(10,3,'2026-10-10','午餐',16.00,8.00,'社区食堂-劲松店');
INSERT INTO visit_records VALUES (1,1,'走访员-麻晓峰','2026-09-12',152,92,'高风险','血压偏高，已提醒按时服药'),(2,2,'走访员-麻晓峰','2026-09-14',138,85,'中风险','血压临界，预约社区随访'),(3,3,'走访员-麻晓峰','2026-09-20',128,78,'无风险','精神状态良好'),(4,6,'走访员-车丽娜','2026-10-06',145,88,'中风险','腿脚不便，建议加装扶手'),(5,8,'走访员-车丽娜','2026-10-08',126,76,'无风险','老两口生活规律'),(6,10,'走访员-车丽娜','2026-09-28',120,74,'无风险','独居但身体硬朗'),(7,12,'走访员-巫晨曦','2026-10-10',118,72,'无风险','新独居户，已留联系卡'),(8,5,'走访员-巫晨曦','2026-10-11',134,82,'低风险','关节不适，已登记助行需求'),(9,11,'走访员-巫晨曦','2026-09-30',158,94,'高风险','血压明显偏高，通知家属'),(10,7,'走访员-巫晨曦','2025-11-15',142,86,'中风险','冬季取暖安全隐患排查');
INSERT INTO emergency_calls VALUES (1,1,'2026-08-30 05:42','跌倒',12,'已处置'),(2,4,'2026-07-18 22:15','突发疾病',8,'转送医院'),(3,9,'2026-06-02 14:03','走失',45,'已处置'),(4,6,'2026-05-21 09:37','生活求助',20,'已处置'),(5,10,'2026-04-15 16:52','火情报警',6,'误报'),(6,2,'2026-03-08 07:26','跌倒',15,'已处置'),(7,5,'2025-12-20 18:44','生活求助',25,'已处置'),(8,12,'2025-09-17 11:08','突发疾病',9,'转送医院'),(9,8,'2025-06-11 13:29','火情报警',5,'误报'),(10,7,'2024-10-26 20:17','生活求助',18,'处理中');
INSERT INTO volunteers VALUES (1,'覃雨航','138****7712','朝阳志愿者协会','理发','2023-03-15',86.0),(2,'亢书瑶','139****2264','朝阳志愿者协会','陪聊','2023-05-20',64.5),(3,'邴天佑','137****9845','北京中医药大学志愿队','医务','2022-10-08',142.0),(4,'廖芷若','186****5530','海淀志愿联合会','维修','2023-08-12',58.0),(5,'邝俊熙','135****7702','南京大学志愿队','陪聊','2024-03-01',96.5),(6,'滑依晨','158****2211','武侯区义工联合会','理发','2022-05-18',120.0),(7,'昝明浩','151****8899','武侯区义工联合会','医务','2023-11-26',77.5),(8,'都岚','187****4400','浦东公益服务队','陪聊','2024-06-15',45.0);
INSERT INTO volunteer_activities VALUES (1,'重阳节慰问演出',1,'2026-10-18',50,46,1),(2,'社区义诊日',1,'2026-09-05',40,38,3),(3,'理发进社区',2,'2026-08-22',30,27,1),(4,'高血压知识讲座',3,'2026-07-15',45,41,3),(5,'独居老人陪伴日',5,'2026-06-20',25,20,8),(6,'夏季家电义务维修',4,'2026-07-06',35,29,4),(7,'防诈骗宣传周',7,'2026-05-18',60,52,5),(8,'中秋包饺子送温暖',8,'2025-10-05',40,35,6),(9,'冬季健康筛查',8,'2025-12-14',50,44,7),(10,'春节写春联送福',2,'2025-01-18',30,22,2);
