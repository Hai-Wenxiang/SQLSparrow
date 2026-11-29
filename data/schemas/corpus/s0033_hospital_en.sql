-- SQLSparrow schema s0033 · 领域=医院 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,               -- 科室编号
    dept_name TEXT NOT NULL,                   -- 科室名称
    floor TEXT NOT NULL,                       -- 所在楼层
    director TEXT NOT NULL                     -- 科室主任
);
CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY,            -- 患者编号
    full_name TEXT NOT NULL,                   -- 患者姓名
    gender TEXT NOT NULL,                      -- 性别 M/F
    birth_date TEXT NOT NULL,                  -- 出生日期 YYYY-MM-DD
    phone TEXT NOT NULL,                       -- 联系电话
    blood_type TEXT NOT NULL,                  -- 血型
    city TEXT NOT NULL                         -- 常住城市
);
CREATE TABLE beds (
    bed_id INTEGER PRIMARY KEY,                -- 床位编号
    ward TEXT NOT NULL,                        -- 所属病区
    bed_no TEXT NOT NULL,                      -- 床号
    status TEXT NOT NULL                       -- 床位状态 available/occupied
);
CREATE TABLE doctors (
    doctor_id INTEGER PRIMARY KEY,             -- 医生编号
    full_name TEXT NOT NULL,                   -- 医生姓名
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id), -- 所属科室
    title TEXT NOT NULL,                       -- 职称
    specialty TEXT NOT NULL,                   -- 擅长方向
    hire_date TEXT NOT NULL                    -- 入职日期
);
CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,        -- 预约编号
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id), -- 患者ID
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),    -- 医生ID
    appointment_date TEXT NOT NULL,            -- 预约就诊日期
    status TEXT NOT NULL,                      -- 状态 completed/cancelled/no-show/pending
    visit_type TEXT NOT NULL                   -- 初诊initial/复诊follow-up
);
CREATE TABLE medical_records (
    record_id INTEGER PRIMARY KEY,             -- 病历编号
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),
    visit_date TEXT NOT NULL,                  -- 就诊日期
    diagnosis TEXT NOT NULL,                   -- 诊断结论
    treatment_plan TEXT NOT NULL               -- 治疗方案
);
CREATE TABLE prescriptions (
    prescription_id INTEGER PRIMARY KEY,       -- 处方编号
    record_id INTEGER NOT NULL REFERENCES medical_records(record_id), -- 关联病历
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    issue_date TEXT NOT NULL,                  -- 开具日期
    status TEXT NOT NULL                       -- 状态 dispensed/pending/cancelled
);
CREATE TABLE medications (
    medication_id INTEGER PRIMARY KEY,         -- 药品编号
    med_name TEXT NOT NULL,                    -- 药品名称
    manufacturer TEXT NOT NULL,                -- 生产厂商
    unit_price REAL NOT NULL,                  -- 单价（美元）
    stock_qty INTEGER NOT NULL                 -- 药房库存
);
CREATE TABLE prescription_items (
    item_id INTEGER PRIMARY KEY,               -- 明细编号
    prescription_id INTEGER NOT NULL REFERENCES prescriptions(prescription_id),
    medication_id INTEGER NOT NULL REFERENCES medications(medication_id),
    dosage TEXT NOT NULL,                      -- 用法用量
    days INTEGER NOT NULL,                     -- 用药天数
    quantity INTEGER NOT NULL,                 -- 药品数量
    price REAL NOT NULL                        -- 金额（美元）
);
CREATE TABLE lab_tests (
    test_id INTEGER PRIMARY KEY,               -- 检查编号
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    test_name TEXT NOT NULL,                   -- 检查项目名称
    test_date TEXT NOT NULL,                   -- 检查日期
    result_value TEXT NOT NULL,                -- 结果值
    is_abnormal INTEGER NOT NULL               -- 是否异常 1异常 0正常
);
CREATE TABLE admissions (
    admission_id INTEGER PRIMARY KEY,          -- 住院编号
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),
    bed_id INTEGER NOT NULL REFERENCES beds(bed_id),  -- 占用床位
    admit_date TEXT NOT NULL,                  -- 入院日期
    discharge_date TEXT,                       -- 出院日期，未出院为空
    total_fee REAL                             -- 住院总费用（美元），未结算为空
);
CREATE TABLE invoices (
    invoice_id INTEGER PRIMARY KEY,            -- 账单编号
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    visit_date TEXT NOT NULL,                  -- 结算日期
    amount REAL NOT NULL,                      -- 账单金额（美元）
    pay_method TEXT NOT NULL,                  -- 支付方式
    settlement_type TEXT NOT NULL              -- 费用类型 consultation/lab/pharmacy/inpatient settlement
);
CREATE TABLE vaccinations (
    vacc_id INTEGER PRIMARY KEY,               -- 接种记录编号
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    vaccine_name TEXT NOT NULL,                -- 疫苗名称
    dose_no INTEGER NOT NULL,                  -- 剂次
    vacc_date TEXT NOT NULL,                   -- 接种日期
    batch_no TEXT NOT NULL                     -- 疫苗批号
);
-- >>> SEEDS
INSERT INTO departments VALUES
(1,'Cardiology','5F','Dr. Evelyn Hart'),
(2,'Neurology','4F','Dr. Marcus Reed'),
(3,'Pediatrics','3F','Dr. Sofia Lane'),
(4,'Orthopedics','6F','Dr. Henry Cole'),
(5,'Internal Medicine','2F','Dr. Amara Patel'),
(6,'Emergency','1F','Dr. Grace Kim');
INSERT INTO patients VALUES
(1,'Emily Carter','F','1985-03-22','555-0101','A+','Boston'),
(2,'James Miller','M','1978-11-05','555-0102','O+','New York'),
(3,'Sophia Nguyen','F','1992-07-14','555-0103','A-','Chicago'),
(4,'Daniel Brown','M','1969-01-30','555-0104','B+','Houston'),
(5,'Olivia Davis','F','2001-09-18','555-0105','AB+','Seattle'),
(6,'Ethan Wilson','M','1995-04-02','555-0106','O-','Denver'),
(7,'Ava Martinez','F','1988-12-11','555-0107','A+','Miami'),
(8,'Liam Anderson','M','1974-06-27','555-0108','B-','Portland'),
(9,'Mia Taylor','F','1998-02-08','555-0109','O+','Phoenix'),
(10,'Lucas Thomas','M','1962-10-19','555-0110','AB-','Dallas'),
(11,'Isabella Moore','F','1990-05-16','555-0111','A+','Atlanta'),
(12,'Mason Jackson','M','1983-08-23','555-0112','O+','Boston'),
(13,'Amelia White','F','2015-03-05','555-0113','B+','Chicago'),
(14,'Charlotte Harris','F','1975-12-01','555-0114','A+','New York'),
(15,'Benjamin Clark','M','2000-07-21','555-0115','O+','Denver');
INSERT INTO beds VALUES
(1,'Ward A','A-01','available'),
(2,'Ward A','A-02','available'),
(3,'Ward A','A-03','occupied'),
(4,'Ward B','B-01','available'),
(5,'Ward B','B-02','available'),
(6,'Ward B','B-03','available'),
(7,'ICU','ICU-01','occupied'),
(8,'ICU','ICU-02','available');
INSERT INTO doctors VALUES
(1,'Evelyn Hart',1,'Chief Physician','arrhythmia','2005-06-12'),
(2,'Noah Whitman',1,'Attending Physician','hypertension','2013-09-03'),
(3,'Marcus Reed',2,'Chief Physician','stroke','2007-04-18'),
(4,'Lily Chen',2,'Attending Physician','epilepsy','2015-11-20'),
(5,'Sofia Lane',3,'Attending Physician','pediatric respiratory','2012-02-14'),
(6,'Henry Cole',4,'Chief Physician','joint replacement','2004-08-25'),
(7,'Owen Brooks',4,'Attending Physician','sports injury','2016-05-30'),
(8,'Amara Patel',5,'Chief Physician','diabetes','2006-10-09'),
(9,'Ethan Ross',5,'Attending Physician','gastritis','2018-03-22'),
(10,'Grace Kim',6,'Attending Physician','emergency care','2011-07-15');
INSERT INTO appointments VALUES
(1,1,1,'2024-02-15','completed','follow-up'),
(2,2,1,'2024-01-05','completed','initial'),
(3,3,5,'2024-05-11','completed','initial'),
(4,4,8,'2024-03-18','completed','initial'),
(5,5,5,'2024-09-02','completed','follow-up'),
(6,6,8,'2024-12-20','cancelled','initial'),
(7,7,2,'2024-07-10','completed','initial'),
(8,8,6,'2024-10-29','completed','initial'),
(9,9,4,'2025-03-14','no-show','initial'),
(10,10,3,'2025-02-10','completed','initial'),
(11,11,9,'2025-06-25','completed','initial'),
(12,12,9,'2025-05-08','completed','follow-up'),
(13,13,5,'2026-02-09','completed','initial'),
(14,14,1,'2025-10-06','completed','initial'),
(15,15,7,'2026-09-30','pending','initial');
INSERT INTO medical_records VALUES
(1,2,1,'2024-01-06','Hypertension stage 2','lifestyle modification and antihypertensive therapy'),
(2,1,1,'2024-02-16','Paroxysmal atrial fibrillation','rate control and anticoagulation'),
(3,4,8,'2024-03-20','Type 2 diabetes','metformin regimen and diet plan'),
(4,3,5,'2024-05-12','Acute bronchitis','rest and symptomatic relief'),
(5,7,2,'2024-07-11','Migraine','trigger avoidance and prophylaxis'),
(6,8,6,'2024-10-30','Osteoarthritis of right knee','physiotherapy and NSAIDs'),
(7,10,3,'2025-02-11','Acute ischemic stroke','thrombolysis and rehabilitation'),
(8,11,9,'2025-06-26','Chronic gastritis','PPI therapy and H. pylori eradication'),
(9,12,9,'2025-05-09','GERD','acid suppression and lifestyle changes'),
(10,5,5,'2024-09-03','Allergic rhinitis','antihistamines and nasal spray'),
(11,13,5,'2026-02-10','Recurrent wheezing','inhaled corticosteroids'),
(12,14,1,'2025-10-07','Palpitations','Holter monitoring and beta blocker trial');
INSERT INTO prescriptions VALUES
(1,1,2,'2024-01-06','dispensed'),
(2,2,1,'2024-02-16','dispensed'),
(3,3,4,'2024-03-20','dispensed'),
(4,6,8,'2024-10-30','dispensed'),
(5,7,10,'2025-02-11','dispensed'),
(6,8,11,'2025-06-26','dispensed'),
(7,11,13,'2026-02-10','pending'),
(8,10,5,'2024-09-03','cancelled');
INSERT INTO medications VALUES
(1,'Amlodipine 5mg','Pfizer',12.50,480),
(2,'Metoprolol 50mg','AstraZeneca',18.00,320),
(3,'Warfarin 3mg','Bristol-Myers Squibb',25.00,150),
(4,'Metformin 500mg','Merck',8.20,600),
(5,'Amoxicillin 500mg','GSK',6.80,520),
(6,'Omeprazole 20mg','Takeda',9.50,410),
(7,'Ibuprofen 400mg','Bayer',5.60,700),
(8,'Fluticasone Nasal Spray','GSK',45.00,180),
(9,'Enoxaparin Injection','Sanofi',98.00,90),
(10,'Montelukast 10mg','MSD',32.00,220);
INSERT INTO prescription_items VALUES
(1,1,1,'5mg once daily',30,30,375.00),
(2,1,2,'50mg twice daily',30,60,1080.00),
(3,2,2,'50mg once daily',30,30,540.00),
(4,2,3,'3mg once daily',28,28,700.00),
(5,3,4,'500mg twice daily',90,180,1476.00),
(6,4,7,'400mg twice daily',14,28,156.80),
(7,5,9,'40mg once daily',7,7,686.00),
(8,5,1,'5mg once daily',14,14,175.00),
(9,6,6,'20mg twice daily',28,56,532.00),
(10,6,5,'500mg twice daily',14,28,190.40),
(11,7,10,'10mg once daily',30,30,960.00),
(12,7,8,'1 spray per nostril daily',30,2,90.00),
(13,8,5,'500mg three times daily',7,21,142.80),
(14,3,6,'20mg once daily',30,30,285.00);
INSERT INTO lab_tests VALUES
(1,2,'Fasting Blood Glucose','2024-01-06','6.8',1),
(2,2,'Total Cholesterol','2024-01-06','5.9',1),
(3,1,'Holter ECG Report','2024-02-18','AF detected',1),
(4,4,'HbA1c','2024-03-20','8.4',1),
(5,3,'Complete Blood Count','2024-05-12','WBC 11.2',1),
(6,3,'Chest X-Ray','2024-05-12','Normal',0),
(7,7,'Brain MRI','2024-07-12','No lesion',0),
(8,10,'Head CT','2025-02-11','Left MCA infarct',1),
(9,11,'H. pylori Breath Test','2025-06-26','Positive',1),
(10,11,'Fasting Blood Glucose','2025-06-26','5.2',0),
(11,13,'Pulmonary Function Test','2026-02-10','FEV1 78%',1),
(12,14,'Thyroid Panel','2025-10-08','TSH 4.9',1);
INSERT INTO admissions VALUES
(1,2,1,1,1,'2024-01-08','2024-01-16',15600.00),
(2,4,5,8,4,'2024-03-21','2024-04-02',12800.00),
(3,7,1,2,2,'2024-07-14','2024-07-22',14300.00),
(4,8,4,6,6,'2024-11-03','2024-11-20',22500.00),
(5,10,2,3,7,'2025-02-17','2025-03-05',31200.00),
(6,12,5,9,4,'2025-05-09','2025-05-18',9800.00),
(7,5,3,5,1,'2025-08-22','2025-08-30',7600.00),
(8,14,1,1,2,'2025-10-10','2025-10-25',18700.00),
(9,6,5,8,6,'2026-04-06','2026-04-14',8900.00),
(10,9,2,4,3,'2026-11-02',NULL,NULL),
(11,1,1,1,7,'2026-11-08',NULL,NULL);
INSERT INTO invoices VALUES
(1,2,'2024-01-08',15600.00,'credit card','inpatient settlement'),
(2,1,'2024-02-16',480.00,'cash','consultation'),
(3,4,'2024-03-21',12800.00,'insurance','inpatient settlement'),
(4,3,'2024-05-12',260.00,'mobile pay','consultation'),
(5,7,'2024-07-12',620.00,'mobile pay','lab'),
(6,8,'2024-11-03',22500.00,'insurance','inpatient settlement'),
(7,10,'2025-03-05',31200.00,'insurance','inpatient settlement'),
(8,11,'2025-06-26',540.00,'mobile pay','pharmacy'),
(9,12,'2025-05-09',380.00,'cash','consultation'),
(10,5,'2024-09-03',210.00,'mobile pay','consultation'),
(11,13,'2026-02-10',330.00,'mobile pay','consultation'),
(12,14,'2025-10-25',18700.00,'insurance','inpatient settlement'),
(13,2,'2024-01-10',1080.00,'credit card','pharmacy'),
(14,15,'2026-09-28',690.00,'credit card','lab');
INSERT INTO vaccinations VALUES
(1,13,'Influenza',1,'2024-10-15','FLU2024-A19'),
(2,13,'DTaP',4,'2022-03-08','DTAP-8842'),
(3,5,'HPV',2,'2023-06-14','HPV-2023-117'),
(4,5,'HPV',3,'2023-10-25','HPV-2023-117'),
(5,11,'Influenza',1,'2025-11-03','FLU2025-B42'),
(6,2,'Pneumococcal',2,'2023-09-19','PCV13-5521'),
(7,3,'Influenza',1,'2026-10-12','FLU2026-C07'),
(8,12,'COVID-19 Booster',3,'2022-12-05','COV-BT-2212');
