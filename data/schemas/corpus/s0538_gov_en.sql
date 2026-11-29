-- SQLSparrow schema s0538 · 领域=政务 · naming=en · comments=no
-- 子域=非物质文化遗产项目与传承人管理（认定评审/传习补助/带徒/传习活动/影像记录）
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    type TEXT NOT NULL,
    population_w REAL NOT NULL
);
CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    annual_fund REAL NOT NULL
);
CREATE TABLE heritage_items (
    item_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    listed_year INTEGER NOT NULL,
    batch INTEGER NOT NULL,
    level TEXT NOT NULL,
    protection_unit TEXT NOT NULL
);
CREATE TABLE inheritors (
    inheritor_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_year INTEGER NOT NULL,
    item_id INTEGER NOT NULL REFERENCES heritage_items(item_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    level TEXT NOT NULL,
    years_practice INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    item_id INTEGER NOT NULL REFERENCES heritage_items(item_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    apply_level TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    status TEXT NOT NULL,
    extra_docs INTEGER NOT NULL
);
CREATE TABLE review_panels (
    panel_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    review_type TEXT NOT NULL,
    convened_date TEXT NOT NULL,
    location TEXT NOT NULL,
    member_count INTEGER NOT NULL
);
CREATE TABLE panel_members (
    member_id INTEGER PRIMARY KEY,
    panel_id INTEGER NOT NULL REFERENCES review_panels(panel_id),
    expert_name TEXT NOT NULL,
    field TEXT NOT NULL,
    affiliation TEXT NOT NULL,
    review_count INTEGER NOT NULL
);
CREATE TABLE review_records (
    review_id INTEGER PRIMARY KEY,
    panel_id INTEGER NOT NULL REFERENCES review_panels(panel_id),
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    score REAL NOT NULL,
    result TEXT NOT NULL,
    opinion TEXT NOT NULL
);
CREATE TABLE subsidies (
    subsidy_id INTEGER PRIMARY KEY,
    inheritor_id INTEGER NOT NULL REFERENCES inheritors(inheritor_id),
    year INTEGER NOT NULL,
    amount REAL NOT NULL,
    purpose TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE subsidy_payments (
    payment_id INTEGER PRIMARY KEY,
    subsidy_id INTEGER NOT NULL REFERENCES subsidies(subsidy_id),
    pay_date TEXT NOT NULL,
    amount REAL NOT NULL,
    channel TEXT NOT NULL
);
CREATE TABLE apprentices (
    apprentice_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    inheritor_id INTEGER NOT NULL REFERENCES inheritors(inheritor_id),
    start_year INTEGER NOT NULL,
    stage TEXT NOT NULL,
    skill_score REAL NOT NULL
);
CREATE TABLE workshops (
    workshop_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    inheritor_id INTEGER NOT NULL REFERENCES inheritors(inheritor_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    opened_year INTEGER NOT NULL,
    type TEXT NOT NULL,
    status TEXT NOT NULL,
    annual_events INTEGER NOT NULL
);
CREATE TABLE activities (
    activity_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    workshop_id INTEGER NOT NULL REFERENCES workshops(workshop_id),
    item_id INTEGER NOT NULL REFERENCES heritage_items(item_id),
    activity_type TEXT NOT NULL,
    held_date TEXT NOT NULL,
    participants INTEGER NOT NULL,
    budget REAL NOT NULL
);
CREATE TABLE activity_feedback (
    feedback_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES activities(activity_id),
    attendee_count INTEGER NOT NULL,
    satisfaction REAL NOT NULL,
    media_count INTEGER NOT NULL
);
CREATE TABLE media_records (
    media_id INTEGER PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES heritage_items(item_id),
    inheritor_id INTEGER NOT NULL REFERENCES inheritors(inheritor_id),
    record_type TEXT NOT NULL,
    title TEXT NOT NULL,
    released_date TEXT NOT NULL,
    duration_min INTEGER NOT NULL,
    views INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO districts VALUES (1,'上城区','杭州','市辖区',73.6),(2,'西湖区','杭州','市辖区',113.0),(3,'余杭区','杭州','市辖区',140.0),(4,'鄞州区','宁波','市辖区',163.0),(5,'慈溪市','宁波','县级市',188.9),(6,'鹿城区','温州','市辖区',119.0),(7,'乐清市','温州','县级市',146.3),(8,'吴兴区','湖州','市辖区',76.7);
INSERT INTO categories VALUES (1,'传统技艺',120.0),(2,'传统戏剧',95.0),(3,'民间文学',45.0),(4,'传统音乐',60.0),(5,'传统美术',80.0),(6,'民俗',55.0),(7,'传统医药',40.0);
INSERT INTO heritage_items VALUES (1,'西湖绸伞制作技艺',1,2,2008,2,'国家级','杭州工艺美术研究院'),(2,'杭罗织造技艺',1,1,2008,2,'国家级','福兴杭罗厂'),(3,'越剧',2,4,2006,1,'国家级','宁波市越剧团'),(4,'宁波走书',2,4,2011,3,'省级','鄞州曲艺协会'),(5,'梁祝传说',3,4,2006,1,'国家级','鄞州区文化馆'),(6,'白蛇传传说',3,2,2006,1,'国家级','杭州民间文艺家协会'),(7,'四明南词',4,4,2008,2,'省级','宁波市文艺团体'),(8,'乐清细纹刻纸',5,7,2006,1,'国家级','乐清市工艺研究所'),(9,'温州瓯塑',5,6,2011,3,'国家级','温州瓯塑艺术研究院'),(10,'湖州湖笔制作技艺',1,8,2006,1,'国家级','湖笔行业协会'),(11,'余杭纸伞制作技艺',1,3,2016,4,'市级','余杭非遗保护中心'),(12,'泽雅屏纸制作技艺',1,6,2011,3,'国家级','泽雅纸文化保护中心');
INSERT INTO inheritors VALUES (1,'陈水琴','女',1946,1,2,'国家级',60,'在传'),(2,'朱炳仁','男',1944,2,1,'国家级',62,'在传'),(3,'赵慧芳','女',1948,3,4,'国家级',58,'年迈'),(4,'沈守良','男',1955,4,4,'省级',49,'在传'),(5,'周静书','男',1950,5,4,'市级',52,'在传'),(6,'王水田','男',1938,6,2,'省级',66,'年迈'),(7,'陈雪芸','女',1962,7,4,'省级',45,'在传'),(8,'林邦栋','男',1929,8,7,'国家级',70,'停传'),(9,'周锦云','男',1956,9,6,'国家级',50,'在传'),(10,'邱昌明','男',1957,10,8,'国家级',52,'在传'),(11,'刘伟学','男',1988,11,3,'市级',18,'在传'),(12,'李道明','男',1946,12,6,'省级',60,'年迈');
INSERT INTO applications VALUES (1,'沈丽华',1,2,'省级','2023-04-12','通过',3),(2,'郑春林',11,3,'市级','2023-05-20','通过',2),(3,'吴美凤',9,6,'国家级','2024-03-15','评审中',4),(4,'陈立人',7,4,'国家级','2024-03-18','驳回',1),(5,'周建平',8,7,'国家级','2024-04-02','公示',3),(6,'许彩娥',12,6,'省级','2024-05-11','通过',2),(7,'方静娴',3,4,'国家级','2025-03-09','评审中',2),(8,'屠洪奎',10,8,'省级','2025-04-22','受理',1),(9,'林雪英',8,7,'国家级','2025-04-30','驳回',2),(10,'金雅芝',5,4,'市级','2025-06-18','通过',3),(11,'应国强',2,1,'省级','2026-03-14','受理',2),(12,'茅丽君',4,4,'省级','2026-04-08','评审中',3);
INSERT INTO review_panels VALUES (1,'2024年省级传承人评审一组','传承人认定','2024-06-10','杭州',9),(2,'2024年国家级项目评审组','项目评审','2024-07-05','宁波',11),(3,'2024年市级传承人评审组','传承人认定','2024-09-12','温州',7),(4,'2025年省级传承人评审组','传承人认定','2025-06-18','杭州',9),(5,'2025年补助资金评审组','补助评审','2025-08-22','湖州',5),(6,'2026年省级传承人评审组','传承人认定','2026-06-20','杭州',9);
INSERT INTO panel_members VALUES (1,1,'徐宏图','戏曲研究','省艺术研究院',6),(2,1,'吴天钧','民俗学','浙大人文学院',4),(3,1,'郑美珠','传统美术','中国美院',5),(4,2,'何晓道','民俗博物馆','宁波博物院',7),(5,2,'赵劲松','民间文学','省社科院',3),(6,3,'林剑丹','书法篆刻','温州书画院',5),(7,3,'钱初熹','艺术教育','温州大学',2),(8,4,'徐宏图','戏曲研究','省艺术研究院',8),(9,5,'马津龙','区域经济','温州大学',4),(10,4,'郑美珠','传统美术','中国美院',7);
INSERT INTO review_records VALUES (1,1,1,92.5,'推荐','技艺传承脉络清晰,建议通过'),(2,1,2,88.0,'推荐','带徒成果显著'),(3,2,3,76.5,'缓议','佐证材料不足,补充后再审'),(4,2,4,58.0,'不推荐','从艺经历存疑'),(5,3,5,90.0,'推荐','刻纸技艺代表性强'),(6,4,8,81.5,'推荐','湖笔工序掌握完整'),(7,4,9,64.0,'不推荐','创新不足'),(8,4,10,85.5,'推荐','传说讲述人有代表性'),(9,5,11,79.0,'缓议','授徒数量待核实'),(10,1,6,87.0,'推荐','炮制技艺保存完整'),(11,2,7,69.5,'不推荐','舞台实践偏少'),(12,4,12,83.0,'推荐','走书曲本整理扎实');
INSERT INTO subsidies VALUES (1,1,2022,20000.00,'传习带徒','已拨付'),(2,1,2023,20000.00,'传习带徒','已拨付'),(3,2,2023,30000.00,'资料整理','已拨付'),(4,3,2022,15000.00,'传习带徒','已拨付'),(5,4,2024,15000.00,'展演活动','已拨付'),(6,5,2024,10000.00,'资料整理','待拨付'),(7,7,2024,15000.00,'传习带徒','已拨付'),(8,9,2025,30000.00,'传习带徒','已拨付'),(9,10,2025,20000.00,'传习带徒','待拨付'),(10,11,2025,8000.00,'研培进修','已拨付'),(11,8,2022,10000.00,'抢救性记录','暂缓'),(12,12,2023,10000.00,'抢救性记录','已拨付');
INSERT INTO subsidy_payments VALUES (1,1,'2022-11-15',20000.00,'国库集中支付'),(2,2,'2023-11-20',20000.00,'国库集中支付'),(3,3,'2023-12-01',30000.00,'国库集中支付'),(4,4,'2022-12-05',15000.00,'国库集中支付'),(5,5,'2024-12-10',15000.00,'国库集中支付'),(6,7,'2024-12-12',15000.00,'国库集中支付'),(7,8,'2025-12-15',30000.00,'国库集中支付'),(8,10,'2025-12-18',8000.00,'银行转账'),(9,12,'2023-12-08',10000.00,'国库集中支付'),(10,1,'2023-05-16',5000.00,'银行转账');
INSERT INTO apprentices VALUES (1,'沈丽华','女',1,2010,'出师',92.0),(2,'郑春林','男',2,2015,'学艺中',74.0),(3,'吴美凤','女',9,2012,'出师',88.5),(4,'陈立人','男',7,2008,'转行',60.0),(5,'周建平','男',8,1998,'出师',95.0),(6,'许彩娥','女',12,2016,'学艺中',71.0),(7,'方静娴','女',3,2018,'学艺中',65.5),(8,'屠洪奎','男',10,2005,'出师',90.0),(9,'林雪英','女',8,2019,'学艺中',68.0),(10,'金雅芝','女',5,2020,'学艺中',72.5),(11,'应国强','男',2,2011,'转行',58.0),(12,'茅丽君','女',4,2014,'出师',86.0);
INSERT INTO workshops VALUES (1,'西湖绸伞传习所',1,2,2012,'传习所','开放',18),(2,'杭罗织造展示馆',2,1,2015,'展馆','开放',12),(3,'越剧传习基地',3,4,2010,'传习所','开放',26),(4,'细纹刻纸工坊',8,7,2008,'工坊','开放',20),(5,'瓯塑艺术工坊',9,6,2016,'工坊','开放',15),(6,'湖笔技艺传习所',10,8,2011,'传习所','改造中',6),(7,'纸伞工坊',11,3,2020,'工坊','开放',9),(8,'屏纸体验馆',12,6,2019,'展馆','关闭',0);
INSERT INTO activities VALUES (1,'绸伞技艺进校园',1,1,'进校园','2023-05-18',120,8000.00),(2,'杭罗织造体验日',2,2,'集市展销','2023-10-21',350,15000.00),(3,'越剧名家传唱课',3,3,'研培班','2024-03-16',60,30000.00),(4,'细纹刻纸冬令营',4,8,'研培班','2024-01-25',45,12000.00),(5,'瓯塑展销市集',5,9,'集市展销','2024-04-20',520,20000.00),(6,'湖笔制作研学',6,10,'进校园','2024-09-12',80,9000.00),(7,'梁祝传说故事会',3,5,'展演活动','2024-06-15',200,8000.00),(8,'纸伞彩绘亲子场',7,11,'进校园','2025-05-24',90,7000.00),(9,'屏纸古法直播',8,12,'直播展演','2025-07-06',5600,6000.00),(10,'走书惠民演出',3,4,'展演活动','2025-09-08',300,14000.00),(11,'刻纸文创市集',4,8,'集市展销','2025-10-02',800,18000.00),(12,'越剧青年演员研培',3,3,'研培班','2026-03-21',40,35000.00),(13,'绸伞非遗公开课',1,1,'进校园','2026-04-18',150,8500.00),(14,'湖笔文化节',6,10,'集市展销','2026-05-10',1500,26000.00);
INSERT INTO activity_feedback VALUES (1,1,112,4.6,15),(2,2,318,4.4,32),(3,3,58,4.9,8),(4,4,43,4.5,10),(5,5,487,4.3,41),(6,6,76,4.7,12),(7,7,186,4.8,20),(8,8,84,4.6,17),(9,9,5100,4.2,56),(10,10,278,4.5,24),(11,11,752,4.1,38),(12,12,39,4.8,6);
INSERT INTO media_records VALUES (1,1,1,'技艺纪录片','一把绸伞的十二道工序','2023-06-12',28,56000),(2,2,2,'抢救性记录','朱炳仁铜艺口述史','2022-11-08',95,12000),(3,3,3,'技艺纪录片','越剧水袖身段教学','2024-02-20',42,88000),(4,5,5,'媒体报道','梁祝传说申遗二十年回访','2026-01-15',12,45000),(5,8,8,'抢救性记录','细纹刻纸图案谱系整理','2022-05-16',88,9000),(6,9,9,'技艺纪录片','瓯塑堆贴技法演示','2024-08-30',35,72000),(7,10,10,'媒体报道','湖笔笔工的一天','2025-04-22',15,38000),(8,11,11,'技艺纪录片','青年纸伞匠人的直播日常','2025-09-14',22,156000),(9,12,12,'抢救性记录','屏纸作坊最后一批纸农','2023-03-05',102,15000),(10,4,4,'媒体报道','走书书场里的老听客','2025-11-02',18,26000),(11,7,7,'技艺纪录片','四明南词弹唱教学','2024-11-11',30,33000),(12,6,6,'媒体报道','白蛇传传说的当代讲述','2026-03-18',14,51000);
