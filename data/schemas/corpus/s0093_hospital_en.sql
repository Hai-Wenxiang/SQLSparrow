-- SQLSparrow schema s0093 · 领域=医院 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY,      -- 患者主键
    patient_name TEXT NOT NULL,          -- 患者姓名
    gender TEXT NOT NULL,                -- 性别 M/F
    birth_date TEXT NOT NULL,            -- 出生日期，格式 YYYY-MM-DD
    phone TEXT NOT NULL,                 -- 联系电话
    city TEXT NOT NULL,                  -- 居住城市
    weight_kg REAL NOT NULL              -- 体重，单位：公斤
);
CREATE TABLE doctors (
    doctor_id INTEGER PRIMARY KEY,       -- 医生主键
    doctor_name TEXT NOT NULL,           -- 医生姓名
    department TEXT NOT NULL,            -- 所属科室
    title TEXT NOT NULL,                 -- 职称
    hire_date TEXT NOT NULL,             -- 入职日期，格式 YYYY-MM-DD
    consultation_fee REAL NOT NULL       -- 诊察费，单位：美元
);
CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,  -- 门诊记录主键
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),  -- 就诊患者
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),     -- 接诊医生
    visit_date TEXT NOT NULL,            -- 就诊日期，格式 YYYY-MM-DD，跨 2022~2026
    diagnosis TEXT NOT NULL,             -- 诊断结果
    fee REAL NOT NULL                    -- 本次诊察费，单位：美元
);
CREATE TABLE prescriptions (
    prescription_id INTEGER PRIMARY KEY, -- 处方主键
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),  -- 对应门诊记录
    drug_name TEXT NOT NULL,             -- 药品名称
    dosage TEXT NOT NULL,                -- 用法用量
    days INTEGER NOT NULL,               -- 用药天数
    cost REAL NOT NULL                   -- 药费，单位：美元
);
-- >>> SEEDS
INSERT INTO patients VALUES
(1,'Emily Carter','F','1985-04-12','555-0102','Boston',62.5),
(2,'James Miller','M','1978-11-30','555-0173','Chicago',84.2),
(3,'Sophia Nguyen','F','1992-07-08','555-0234','Austin',54.8),
(4,'Ethan Brooks','M','1969-01-25','555-0311','Seattle',79.6),
(5,'Olivia Bennett','F','2001-09-17','555-0288','Denver',57.3),
(6,'Lucas Reyes','M','1995-03-02','555-0147','Miami',71.4),
(7,'Ava Thompson','F','1988-12-05','555-0195','Portland',66.1),
(8,'Noah Sullivan','M','1982-06-21','555-0366','Atlanta',88.9),
(9,'Mia Rodriguez','F','1998-10-14','555-0421','Houston',61.7),
(10,'William Hayes','M','1974-08-09','555-0512','Phoenix',82.3),
(11,'Charlotte Evans','F','2005-02-28','555-0609','Nashville',49.5),
(12,'Daniel Kim','M','1990-05-16','555-0554','San Diego',75.8);
INSERT INTO doctors VALUES
(1,'Sarah Whitman','Cardiology','Chief Physician','2011-03-14',180),
(2,'David Chen','Cardiology','Attending Physician','2016-08-22',120),
(3,'Rachel Goldstein','Neurology','Chief Physician','2009-05-30',200),
(4,'Marcus Bell','Neurology','Resident','2022-07-11',60),
(5,'Priya Sharma','Endocrinology','Attending Physician','2015-04-18',110),
(6,'Thomas Reed','Orthopedics','Chief Physician','2012-10-06',170),
(7,'Hannah Lee','Pediatrics','Attending Physician','2019-01-25',95),
(8,'Oliver Grant','Dermatology','Attending Physician','2021-09-13',100);
INSERT INTO appointments VALUES
(1,1,1,'2022-02-10','Hypertension',180),
(2,2,1,'2022-06-18','Coronary Artery Disease',180),
(3,3,5,'2022-09-05','Diabetes Type 2',110),
(4,4,6,'2023-01-22','Knee Osteoarthritis',170),
(5,5,7,'2023-04-15','Influenza',95),
(6,2,2,'2023-08-30','Hypertension Follow-up',120),
(7,6,8,'2023-11-12','Eczema',100),
(8,7,3,'2024-02-08','Migraine',200),
(9,1,2,'2024-05-27','Hypertension Follow-up',120),
(10,8,3,'2024-09-14','Vertigo',200),
(11,9,5,'2025-01-09','Thyroid Nodule',110),
(12,10,6,'2025-04-03','Lumbar Disc Herniation',170),
(13,11,7,'2025-07-21','Asthma',95),
(14,12,1,'2025-10-16','Arrhythmia',180),
(15,3,2,'2026-01-15','Diabetes Follow-up',120),
(16,5,8,'2026-03-24','Acne',100),
(17,7,4,'2026-06-02','Sleep Disorder',60),
(18,9,5,'2026-08-19','Diabetes Follow-up',110),
(19,12,1,'2026-10-07','Arrhythmia Follow-up',180),
(20,11,7,'2026-11-03','Allergic Rhinitis',95);
INSERT INTO prescriptions VALUES
(1,1,'Amlodipine','5mg once daily',30,42.50),
(2,2,'Atorvastatin','20mg once daily',30,68.00),
(3,3,'Metformin','500mg twice daily',90,87.30),
(4,4,'Ibuprofen','400mg as needed',14,18.60),
(5,5,'Oseltamivir','75mg twice daily',5,54.20),
(6,6,'Amlodipine','5mg once daily',90,118.80),
(7,7,'Hydrocortisone Cream','apply twice daily',14,22.40),
(8,8,'Propranolol','40mg twice daily',30,36.75),
(9,9,'Valsartan','80mg once daily',30,59.90),
(10,10,'Betahistine','12mg three times daily',30,44.10),
(11,11,'Levothyroxine','50mcg once daily',60,75.60),
(12,12,'Gabapentin','300mg three times daily',30,92.40),
(13,13,'Budesonide Inhaler','two puffs daily',30,128.00),
(14,14,'Metoprolol','25mg twice daily',30,48.30),
(15,15,'Metformin','500mg twice daily',90,87.30),
(16,16,'Adapalene Gel','apply nightly',30,31.20),
(17,17,'Zolpidem','10mg at bedtime',14,26.80),
(18,18,'Metformin','1000mg twice daily',90,96.50),
(19,19,'Flecainide','50mg twice daily',30,105.60),
(20,20,'Loratadine','10mg once daily',30,19.90);
