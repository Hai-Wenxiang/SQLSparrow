-- SQLSparrow schema s0128 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    authorized_staff INTEGER NOT NULL,
    office_phone TEXT NOT NULL
);
CREATE TABLE service_halls (
    hall_id INTEGER PRIMARY KEY,
    hall_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT NOT NULL,
    window_count INTEGER NOT NULL
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    hall_id INTEGER NOT NULL REFERENCES service_halls(hall_id),
    position TEXT NOT NULL,
    work_years INTEGER NOT NULL
);
CREATE TABLE service_items (
    item_id INTEGER PRIMARY KEY,
    item_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    item_type TEXT NOT NULL,
    processing_days INTEGER NOT NULL,
    fee REAL NOT NULL
);
CREATE TABLE materials (
    material_id INTEGER PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    material_name TEXT NOT NULL,
    copies_required INTEGER NOT NULL
);
CREATE TABLE applications (
    app_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    hall_id INTEGER NOT NULL REFERENCES service_halls(hall_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id),
    submit_date TEXT NOT NULL,
    status TEXT NOT NULL,
    processing_days INTEGER NOT NULL
);
CREATE TABLE approvals (
    approval_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id),
    approval_step TEXT NOT NULL,
    approval_result TEXT NOT NULL,
    approval_date TEXT NOT NULL,
    opinion TEXT NOT NULL
);
CREATE TABLE appointments (
    appt_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    hall_id INTEGER NOT NULL REFERENCES service_halls(hall_id),
    appt_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    queue_no INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE licenses (
    license_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    license_no TEXT NOT NULL,
    issue_date TEXT NOT NULL,
    valid_years INTEGER NOT NULL
);
CREATE TABLE fees_payment (
    payment_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    fee_type TEXT NOT NULL,
    amount REAL NOT NULL,
    pay_date TEXT NOT NULL,
    pay_method TEXT NOT NULL
);
CREATE TABLE satisfaction_surveys (
    survey_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    score INTEGER NOT NULL,
    survey_date TEXT NOT NULL,
    comment TEXT NOT NULL
);
CREATE TABLE complaints (
    complaint_id INTEGER PRIMARY KEY,
    hall_id INTEGER NOT NULL REFERENCES service_halls(hall_id),
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    complainant_name TEXT NOT NULL,
    complaint_type TEXT NOT NULL,
    complaint_content TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    resolution TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE notices (
    notice_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    publish_date TEXT NOT NULL,
    read_count INTEGER NOT NULL
);
CREATE TABLE online_services (
    online_id INTEGER PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    stat_year INTEGER NOT NULL,
    online_count INTEGER NOT NULL,
    online_ratio REAL NOT NULL
);
CREATE TABLE hall_traffic (
    traffic_id INTEGER PRIMARY KEY,
    hall_id INTEGER NOT NULL REFERENCES service_halls(hall_id),
    stat_date TEXT NOT NULL,
    visitor_count INTEGER NOT NULL,
    business_count INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1,'市场监督管理局',120,'0571-88123115'),(2,'出入境管理支队',85,'0571-88123116'),(3,'人力资源和社会保障局',150,'0571-88123117'),(4,'住房和城乡建设局',110,'0571-88123118'),(5,'税务局',130,'0571-88123119'),(6,'卫生健康委员会',95,'0571-88123120'),(7,'交通运输局',100,'0571-88123121'),(8,'民政局',80,'0571-88123122');
INSERT INTO service_halls VALUES (1,'市民中心西厅','西湖区','文一西路100号',42),(2,'市民中心东厅','上城区','解放东路18号',36),(3,'城北分中心','拱墅区','莫干山路1200号',20),(4,'滨江分中心','滨江区','泰安路200号',18),(5,'余杭分中心','余杭区','未来科技城海创园',22),(6,'萧山分中心','萧山区','市心中路1069号',24);
INSERT INTO staff VALUES (1,'张建明',1,1,'首席代表',18),(2,'王雅萍',1,1,'窗口经办',8),(3,'李国栋',2,2,'窗口经办',12),(4,'陈慧敏',3,1,'窗口经办',10),(5,'刘志强',3,3,'窗口经办',6),(6,'赵婷婷',4,2,'窗口经办',9),(7,'孙伟杰',5,1,'窗口经办',7),(8,'周丽娟',5,4,'窗口经办',5),(9,'吴俊杰',6,1,'窗口经办',4),(10,'郑淑芬',6,5,'窗口经办',11),(11,'冯立群',7,2,'窗口经办',13),(12,'高红梅',8,3,'窗口经办',8),(13,'林晓峰',1,5,'窗口经办',3),(14,'徐静怡',3,6,'窗口经办',6),(15,'何伟东',4,6,'窗口经办',15);
INSERT INTO service_items VALUES (1,'营业执照办理',1,'行政许可',3,0.0),(2,'食品经营许可证核发',1,'行政许可',10,0.0),(3,'普通护照签发',2,'行政许可',7,120.0),(4,'港澳通行证签发',2,'行政许可',7,80.0),(5,'社保参保登记',3,'公共服务',1,0.0),(6,'养老保险关系转移',3,'公共服务',15,0.0),(7,'商品房网签备案',4,'公共服务',2,0.0),(8,'公租房申请审核',4,'行政确认',20,0.0),(9,'发票票种核定',5,'行政许可',2,0.0),(10,'完税证明开具',5,'公共服务',1,0.0),(11,'医师执业注册',6,'行政许可',12,0.0),(12,'出生医学证明签发',6,'公共服务',1,0.0),(13,'网约车驾驶员证核发',7,'行政许可',8,20.0),(14,'道路运输经营许可',7,'行政许可',10,0.0),(15,'低收入家庭认定',8,'行政确认',12,0.0);
INSERT INTO materials VALUES (1,1,'公司章程复印件',1),(2,1,'法定代表人身份证明',1),(3,1,'经营场所使用证明',1),(4,2,'经营场所平面图',1),(5,2,'食品安全管理制度文本',1),(6,3,'中国公民出入境证件申请表',1),(7,3,'居民身份证原件',1),(8,5,'居民户口簿复印件',1),(9,6,'社保参保缴费凭证',1),(10,8,'收入证明材料',1),(11,8,'家庭住房状况证明',1),(12,11,'医师资格证书复印件',1),(13,13,'无重大交通责任事故证明',1),(14,14,'车辆行驶证复印件',1),(15,15,'家庭经济状况核对授权书',1),(16,9,'发票票种核定申请表',1);
INSERT INTO applications VALUES (1,'杭州锦程贸易有限公司',1,1,2,'2022-04-11','已办结',2),(2,'陈丽华',3,2,3,'2022-06-20','已办结',5),(3,'王浩然',4,2,3,'2022-09-13','已办结',6),(4,'杭州味央餐饮管理有限公司',2,1,2,'2023-03-06','已办结',9),(5,'刘晓梅',5,1,4,'2023-07-18','已办结',1),(6,'张伟国',8,3,5,'2023-10-24','已办结',18),(7,'杭州云帆网络科技有限公司',1,5,13,'2024-01-16','已办结',3),(8,'李文静',11,1,9,'2024-05-28','已办结',11),(9,'周明辉',13,2,11,'2024-08-09','已办结',7),(10,'郑雅琪',12,1,9,'2024-12-03','已办结',1),(11,'杭州迅达物流有限公司',14,6,15,'2025-02-14','已办结',9),(12,'吴桂芳',15,6,12,'2025-05-06','已办结',11),(13,'孙浩',6,3,5,'2025-08-19','待补正',15),(14,'赵梦洁',10,4,8,'2025-11-27','已办结',1),(15,'杭州新禾农业开发有限公司',1,1,2,'2026-02-10','已办结',4),(16,'林芷萱',3,4,3,'2026-04-22','已办结',6),(17,'徐俊杰',9,2,3,'2026-06-15','审核中',2),(18,'何雨桐',12,1,9,'2026-08-04','已办结',1),(19,'杭州启明医疗器械有限公司',2,1,2,'2026-09-18','待补正',10),(20,'马思远',7,6,15,'2026-10-29','审核中',20);
INSERT INTO approvals VALUES (1,1,2,'受理','通过','2022-04-11','材料齐全符合受理条件'),(2,1,1,'审核决定','通过','2022-04-13','准予登记'),(3,2,3,'受理','通过','2022-06-20','符合受理条件'),(4,2,3,'审核决定','通过','2022-06-25','制证发证'),(5,4,2,'受理','通过','2023-03-06','材料齐全'),(6,4,1,'审核决定','通过','2023-03-15','准予许可'),(7,6,5,'受理','通过','2023-10-24','符合受理条件'),(8,6,5,'审核决定','通过','2023-11-10','经审核符合条件'),(9,7,13,'受理','通过','2024-01-16','符合受理条件'),(10,7,1,'审核决定','通过','2024-01-19','准予登记'),(11,8,9,'受理','通过','2024-05-28','材料齐全'),(12,8,9,'审核决定','通过','2024-06-08','准予注册'),(13,11,15,'受理','通过','2025-02-14','符合受理条件'),(14,11,15,'审核决定','通过','2025-02-23','准予许可'),(15,13,5,'受理','补正告知','2025-08-19','居住地证明材料需补正'),(16,13,5,'审核决定','不予通过','2025-09-10','补正后仍不符合转移条件'),(17,15,2,'受理','通过','2026-02-10','材料齐全'),(18,15,1,'审核决定','通过','2026-02-14','准予登记'),(19,19,2,'受理','补正告知','2026-09-18','食品安全管理制度文本需补正'),(20,20,15,'受理','通过','2026-10-29','符合受理条件');
INSERT INTO appointments VALUES (1,'杜鹏飞','13805711234',1,1,'2022-05-10','09:00-09:30',12,'已取号'),(2,'沈丹萍','13906712345',5,1,'2023-08-02','10:00-10:30',5,'已取号'),(3,'韩志刚','13735678901',3,2,'2023-11-08','14:00-14:30',8,'已取号'),(4,'苏婉宁','13605812345',6,2,'2024-03-15','09:30-10:00',3,'已爽约'),(5,'邵伟民','13506713456',1,5,'2024-06-11','09:00-09:30',21,'已取号'),(6,'雷雨欣','13405821234',11,1,'2024-09-25','10:30-11:00',9,'已取号'),(7,'岳文博','13306715678',14,6,'2025-03-04','14:30-15:00',6,'已取号'),(8,'齐丽丽','13205815678',15,6,'2025-06-17','09:00-09:30',2,'已取号'),(9,'严浩宇','13106716789',9,5,'2025-10-08','10:00-10:30',11,'已取号'),(10,'纪雨彤','13005816789',3,2,'2026-03-12','09:30-10:00',15,'已取号'),(11,'邵国栋','13906717890',1,1,'2026-07-21','09:00-09:30',18,'已取号'),(12,'于欣然','13805718901',10,5,'2026-09-09','10:30-11:00',4,'已取号');
INSERT INTO licenses VALUES (1,1,'91330106MA27GL123X','2022-04-13',10),(2,2,'E33258101','2022-06-25',5),(3,3,'E33258202','2022-09-19',5),(4,4,'91330108MA2FXQ456Y','2023-03-15',10),(5,7,'91330106MA27KP789Z','2024-01-19',10),(6,8,'110330106202400456','2024-06-08',5),(7,9,'3301062024009876','2024-08-16',3),(8,11,'浙交运管许可杭字3301052025号','2025-02-23',4),(9,15,'91330106MA2HB3789K','2026-02-14',10),(10,16,'E33258333','2026-04-28',5);
INSERT INTO fees_payment VALUES (1,2,'证照工本费',120.0,'2022-06-24','移动支付'),(2,3,'证照工本费',80.0,'2022-09-18','移动支付'),(3,9,'证照工本费',20.0,'2024-08-15','移动支付'),(4,16,'证照工本费',120.0,'2026-04-27','移动支付'),(5,2,'证照邮寄费',6.0,'2022-07-01','现场缴费'),(6,9,'证照邮寄费',6.0,'2024-08-20','现场缴费'),(7,16,'证照邮寄费',6.0,'2026-05-02','现场缴费');
INSERT INTO satisfaction_surveys VALUES (1,1,5,'2022-04-14','办理速度快，服务态度好'),(2,2,4,'2022-06-26','整体顺利，排队时间稍长'),(3,3,5,'2022-09-20','一次办好，非常满意'),(4,4,4,'2023-03-16','材料要求提前告知清楚'),(5,5,5,'2023-07-19','当场办结很方便'),(6,6,3,'2023-11-12','补充材料跑了两趟'),(7,7,5,'2024-01-20','网上预审很高效'),(8,8,4,'2024-06-10','窗口人员耐心细致'),(9,9,5,'2024-08-17','流程清晰'),(10,11,4,'2025-02-24','时限内办结'),(11,12,2,'2025-05-17','等待时间太长'),(12,14,5,'2025-11-28','自助机打印很方便'),(13,15,5,'2026-02-15','服务体验好'),(14,16,4,'2026-04-29','建议增加预约时段');
INSERT INTO complaints VALUES (1,1,6,'张伟国','办事体验','投诉窗口引导不清','2023-11-05','已回复解释并增加引导员','已办结'),(2,3,13,'孙浩','办事体验','投诉补正要求告知不及时','2025-09-15','已改进一次性告知单','已办结'),(3,1,12,'吴桂芳','服务效能','投诉等候时间过长','2025-05-20','已增开潮汐窗口','已办结'),(4,2,17,'徐俊杰','服务效能','投诉预约号源紧张','2026-07-01','正在优化号源投放','处理中'),(5,5,19,'杭州启明医疗器械有限公司','材料问题','投诉材料清单公示不完整','2026-09-25','已更新办事指南','处理中'),(6,2,2,'陈丽华','场所设施','投诉停车场车位不足','2022-07-12','已协调周边停车资源','已办结');
INSERT INTO notices VALUES (1,'关于营业执照全程网办的温馨提示',1,'2022-03-15',15680),(2,'春节假期窗口开放时间调整公告',3,'2023-01-18',9840),(3,'市民中心东厅搬迁公告',4,'2024-05-20',12310),(4,'关于推行免申即享服务的通告',3,'2025-04-01',18760),(5,'端午节放假期间业务办理提示',1,'2026-06-18',7320),(6,'城北分中心新增社保自助服务区公告',3,'2026-09-10',6480);
INSERT INTO online_services VALUES (1,1,2022,3200,0.65),(2,1,2023,4100,0.72),(3,1,2024,5350,0.81),(4,1,2025,6900,0.88),(5,1,2026,7480,0.92),(6,5,2023,12600,0.95),(7,5,2024,15800,0.97),(8,5,2025,19300,0.98),(9,3,2024,8600,0.62),(10,3,2026,12400,0.79);
INSERT INTO hall_traffic VALUES (1,1,'2022-06-15',1860,1520),(2,1,'2023-06-15',2010,1740),(3,1,'2024-06-17',1750,1560),(4,1,'2025-06-16',1680,1490),(5,1,'2026-06-15',1590,1470),(6,2,'2024-10-08',1420,1210),(7,2,'2025-10-09',1350,1180),(8,2,'2026-10-12',1280,1120),(9,5,'2026-03-16',980,860),(10,6,'2026-03-17',870,760),(11,3,'2026-03-18',760,690),(12,4,'2026-03-19',640,580);
