-- SQLSparrow schema s0053 · 领域=医院 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,               -- 科室名称
    location TEXT NOT NULL,                -- 门诊/住院楼位置
    phone_ext TEXT NOT NULL,               -- 科室电话分机号
    bed_count INTEGER NOT NULL             -- 开放床位数
);
CREATE TABLE doctors (
    doctor_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    doctor_name TEXT NOT NULL,
    title TEXT NOT NULL,                   -- 职称：主任医师/副主任医师/主治医师
    specialty TEXT NOT NULL,               -- 擅长方向
    consultation_fee REAL NOT NULL         -- 门诊挂号费，单位 元
);
CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY,
    patient_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,              -- 格式 YYYY-MM-DD
    phone TEXT NOT NULL,
    city TEXT NOT NULL,
    height_cm REAL NOT NULL,               -- 身高，单位 厘米
    weight_kg REAL NOT NULL                -- 体重，单位 千克
);
CREATE TABLE wards (
    ward_id INTEGER PRIMARY KEY,
    ward_name TEXT NOT NULL,               -- 病区名称
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    floor INTEGER NOT NULL,                -- 所在楼层
    nurse_count INTEGER NOT NULL           -- 病区在岗护士数
);
CREATE TABLE drugs (
    drug_id INTEGER PRIMARY KEY,
    drug_name TEXT NOT NULL,
    manufacturer TEXT NOT NULL,
    category TEXT NOT NULL,                -- 处方药 / 非处方药
    unit_price REAL NOT NULL,              -- 单价，单位 元
    stock_quantity INTEGER NOT NULL        -- 药房库存盒数
);
CREATE TABLE lab_tests (
    test_id INTEGER PRIMARY KEY,
    test_name TEXT NOT NULL,               -- 检验/检查项目名称
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    sample_type TEXT NOT NULL,             -- 标本类型
    price REAL NOT NULL                    -- 项目收费，单位 元
);
CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),
    visit_date TEXT NOT NULL,              -- 就诊日期，跨 2022~2026
    status TEXT NOT NULL,                  -- 已完成 / 已取消 / 待就诊
    fee REAL NOT NULL                      -- 挂号费，单位 元
);
CREATE TABLE admissions (
    admission_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    ward_id INTEGER NOT NULL REFERENCES wards(ward_id),
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),  -- 主治医生
    admit_date TEXT NOT NULL,              -- 入院日期
    discharge_date TEXT,                   -- 出院日期，在院为 NULL
    total_cost REAL NOT NULL               -- 住院总费用，单位 元
);
CREATE TABLE prescriptions (
    prescription_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),
    drug_id INTEGER NOT NULL REFERENCES drugs(drug_id),
    quantity INTEGER NOT NULL,             -- 开药盒数
    amount REAL NOT NULL                   -- 药品金额 = 单价 × 数量
);
CREATE TABLE test_results (
    result_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    test_id INTEGER NOT NULL REFERENCES lab_tests(test_id),
    test_date TEXT NOT NULL,
    result_value REAL NOT NULL,            -- 定量结果数值
    reference_range TEXT NOT NULL,         -- 参考范围，如 4~10
    is_abnormal INTEGER NOT NULL           -- 1 异常 / 0 正常
);
-- >>> SEEDS
INSERT INTO departments VALUES
(1,'心血管内科','门诊楼3层','8301',60),
(2,'呼吸内科','门诊楼3层','8302',55),
(3,'普外科','住院部5层','8501',70),
(4,'骨科','住院部6层','8601',65),
(5,'妇产科','住院部7层','8701',50),
(6,'儿科','门诊楼2层','8201',45);
INSERT INTO doctors VALUES
(1,1,'陈明远','主任医师','冠心病介入',60.0),
(2,1,'林淑芬','副主任医师','高血压',42.0),
(3,2,'赵国栋','主任医师','哮喘与慢阻肺',58.0),
(4,2,'王丽娟','主治医师','慢性咳嗽',30.0),
(5,3,'孙建军','主任医师','腹腔镜微创手术',65.0),
(6,3,'李海燕','副主任医师','甲状腺外科',45.0),
(7,4,'周大伟','主任医师','关节置换',62.0),
(8,5,'吴桂芳','主任医师','产前诊断',60.0),
(9,6,'郑少华','副主任医师','小儿呼吸',40.0),
(10,1,'何俊杰','主治医师','心律失常',32.0);
INSERT INTO patients VALUES
(1,'刘振华','男','1965-03-12','13800001111','北京',172.0,68.5),
(2,'高秀兰','女','1972-08-25','13900002222','上海',160.0,55.0),
(3,'张成业','男','1958-11-03','13700003333','杭州',168.0,74.0),
(4,'王芳菲','女','1990-05-19','13600004444','南京',165.0,50.5),
(5,'陈国平','男','1980-01-30','13500005555','成都',175.0,82.0),
(6,'黄丽敏','女','1985-07-08','13400006666','武汉',158.0,48.0),
(7,'徐建军','男','1975-12-17','13300007777','西安',178.0,85.5),
(8,'宋雅琴','女','2000-09-21','13200008888','重庆',163.0,52.0),
(9,'马跃进','男','1969-04-05','13100009999','北京',170.0,77.0),
(10,'何佩珊','女','1995-02-14','13000010101','广州',166.0,54.5),
(11,'罗天佑','男','2015-06-28','15800011111','苏州',120.0,24.0),
(12,'曹慧敏','女','1988-10-11','18600022222','深圳',170.0,60.0);
INSERT INTO wards VALUES
(1,'心内科一病区',1,3,12),
(2,'呼吸科病区',2,3,10),
(3,'普外一病区',3,5,14),
(4,'骨科病区',4,6,11),
(5,'妇产科病区',5,7,13);
INSERT INTO drugs VALUES
(1,'阿司匹林肠溶片','拜耳医药','处方药',22.50,850),
(2,'阿托伐他汀钙片','辉瑞制药','处方药',48.00,620),
(3,'苯磺酸氨氯地平片','华北制药','处方药',15.80,900),
(4,'布地奈德吸入剂','阿斯利康','处方药',128.00,340),
(5,'头孢克肟胶囊','广州白云山','处方药',32.60,700),
(6,'布洛芬缓释胶囊','中美史克','非处方药',26.90,1100),
(7,'连花清瘟胶囊','以岭药业','非处方药',19.80,1500),
(8,'钙尔奇D片','惠氏制药','非处方药',65.00,480);
INSERT INTO lab_tests VALUES
(1,'血常规五分类',1,'静脉血',35.0),
(2,'血糖检测',1,'静脉血',18.0),
(3,'血脂四项',1,'静脉血',68.0),
(4,'肺功能检查',2,'呼气流速',150.0),
(5,'心电图检查',1,'体表电信号',40.0),
(6,'骨密度检测',4,'超声波',180.0);
INSERT INTO appointments VALUES
(1,1,1,'2022-04-18','已完成',60.0),
(2,2,2,'2022-09-06','已完成',42.0),
(3,3,5,'2023-03-15','已完成',65.0),
(4,4,8,'2023-07-22','已完成',60.0),
(5,5,3,'2023-12-11','已完成',58.0),
(6,6,10,'2024-02-27','已取消',32.0),
(7,7,7,'2024-05-16','已完成',62.0),
(8,8,9,'2024-10-09','已完成',40.0),
(9,9,1,'2025-01-20','已完成',60.0),
(10,10,6,'2025-06-14','已完成',45.0),
(11,11,9,'2025-11-03','已完成',40.0),
(12,12,4,'2026-02-25','已完成',30.0),
(13,5,7,'2026-05-30','已完成',62.0),
(14,2,1,'2026-08-12','已完成',60.0);
INSERT INTO admissions VALUES
(1,1,1,1,'2022-04-20','2022-05-05',29800.00),
(2,3,3,5,'2023-03-18','2023-04-02',38600.00),
(3,5,2,4,'2023-12-15','2023-12-29',21800.00),
(4,7,4,7,'2024-05-20','2024-06-10',45200.00),
(5,6,5,8,'2024-08-02','2024-08-16',19900.00),
(6,9,1,10,'2025-01-22','2025-02-08',26500.00),
(7,3,3,6,'2025-09-10','2025-09-24',24300.00),
(8,12,2,3,'2026-06-15',NULL,9800.00);
INSERT INTO prescriptions VALUES
(1,1,1,2,45.00),
(2,1,2,1,48.00),
(3,2,3,2,31.60),
(4,3,5,2,65.20),
(5,5,4,1,128.00),
(6,7,6,1,26.90),
(7,8,7,2,39.60),
(8,9,1,3,67.50),
(9,12,6,2,53.80),
(10,14,2,2,96.00);
INSERT INTO test_results VALUES
(1,1,5,'2022-04-19',72.0,'60~100',0),
(2,3,1,'2023-03-16',11.2,'4~10',1),
(3,5,2,'2023-12-12',8.9,'3.9~6.1',1),
(4,7,6,'2024-05-18',-2.4,'T值 >= -1.0',1),
(5,9,1,'2025-01-21',6.8,'4~10',0),
(6,2,3,'2022-09-04',5.6,'2.8~5.7',0),
(7,12,2,'2026-06-16',5.2,'3.9~6.1',0),
(8,8,1,'2024-10-07',9.6,'4~10',0),
(9,4,1,'2023-07-20',12.5,'4~10',1),
(10,5,2,'2026-06-01',7.4,'3.9~6.1',1);
