-- SQLSparrow schema s0073 · 领域=医院 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,               -- department name, e.g. Cardiology
    floor INTEGER NOT NULL,                -- floor number in the main building
    phone TEXT NOT NULL,
    bed_capacity INTEGER NOT NULL          -- number of inpatient beds
);
CREATE TABLE doctors (
    doctor_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    title TEXT NOT NULL,                   -- Chief Physician / Associate Physician / Resident
    specialty TEXT NOT NULL,
    consultation_fee REAL NOT NULL,        -- registration fee in CNY
    hire_date TEXT NOT NULL                -- YYYY-MM-DD
);
CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    gender TEXT NOT NULL,                  -- M / F
    birth_date TEXT NOT NULL,              -- YYYY-MM-DD
    blood_type TEXT NOT NULL,              -- A+ / O- / ...
    weight_kg REAL NOT NULL,               -- latest recorded weight
    city TEXT NOT NULL
);
CREATE TABLE visits (
    visit_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),
    visit_date TEXT NOT NULL,              -- YYYY-MM-DD, spans 2022~2026
    diagnosis TEXT NOT NULL,
    visit_type TEXT NOT NULL,              -- Outpatient / Follow-up / Emergency / Inpatient
    cost REAL NOT NULL                     -- total charged this visit in CNY
);
CREATE TABLE medications (
    medication_id INTEGER PRIMARY KEY,
    med_name TEXT NOT NULL,
    manufacturer TEXT NOT NULL,
    unit_price REAL NOT NULL,              -- price per package in CNY
    stock INTEGER NOT NULL,                -- packages currently in pharmacy stock
    category TEXT NOT NULL                 -- Cardiovascular / Respiratory / ...
);
CREATE TABLE prescriptions (
    rx_id INTEGER PRIMARY KEY,
    visit_id INTEGER NOT NULL REFERENCES visits(visit_id),
    medication_id INTEGER NOT NULL REFERENCES medications(medication_id),
    quantity INTEGER NOT NULL,             -- packages dispensed
    dosage TEXT NOT NULL,                  -- e.g. '1 tablet daily'
    days INTEGER NOT NULL                  -- treatment duration in days
);
CREATE TABLE lab_tests (
    test_id INTEGER PRIMARY KEY,
    visit_id INTEGER NOT NULL REFERENCES visits(visit_id),
    test_name TEXT NOT NULL,
    test_date TEXT NOT NULL,               -- YYYY-MM-DD
    price REAL NOT NULL,                   -- charge for this test in CNY
    result_summary TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, 'Cardiology', 3, '0571-88021001', 60), (2, 'Neurology', 4, '0571-88021002', 45), (3, 'Pediatrics', 2, '0571-88021003', 80), (4, 'Orthopedics', 5, '0571-88021004', 55), (5, 'Dermatology', 2, '0571-88021005', 20), (6, 'Gastroenterology', 4, '0571-88021006', 50);
INSERT INTO doctors VALUES (1, 'Ethan Walker', 1, 'Chief Physician', 'Interventional cardiology', 300.0, '2015-04-13'), (2, 'Grace Chen', 1, 'Associate Physician', 'Echocardiography', 180.0, '2018-09-03'), (3, 'Marcus Lee', 2, 'Chief Physician', 'Stroke care', 280.0, '2013-11-20'), (4, 'Sofia Ramirez', 2, 'Resident', 'Epilepsy monitoring', 120.0, '2021-07-15'), (5, 'Daniel Kim', 3, 'Associate Physician', 'Pediatric asthma', 160.0, '2017-03-28'), (6, 'Ava Thompson', 3, 'Chief Physician', 'Neonatal care', 260.0, '2012-06-05'), (7, 'Liam OConnor', 4, 'Associate Physician', 'Sports injuries', 190.0, '2019-05-11'), (8, 'Maya Patel', 4, 'Chief Physician', 'Joint replacement', 310.0, '2011-10-09'), (9, 'Noah Fischer', 5, 'Resident', 'Acne therapy', 100.0, '2022-02-21'), (10, 'Isabella Rossi', 5, 'Associate Physician', 'Psoriasis', 170.0, '2016-08-30'), (11, 'Lucas Meyer', 6, 'Associate Physician', 'IBD care', 175.0, '2018-12-17'), (12, 'Emma Zhang', 6, 'Chief Physician', 'Liver disease', 290.0, '2014-01-26');
INSERT INTO patients VALUES (1, 'Oliver Bennett', 'M', '1985-03-12', 'A+', 78.5, 'Hangzhou'), (2, 'Chloe Davis', 'F', '1992-07-25', 'O+', 55.0, 'Hangzhou'), (3, 'Jack Wilson', 'M', '1978-11-02', 'B+', 85.2, 'Ningbo'), (4, 'Mia Anderson', 'F', '2016-04-18', 'A-', 32.0, 'Hangzhou'), (5, 'Ryan Martinez', 'M', '1999-01-30', 'AB+', 70.3, 'Wenzhou'), (6, 'Lily Turner', 'F', '1988-09-14', 'O-', 61.8, 'Suzhou'), (7, 'Henry Clark', 'M', '1965-06-21', 'A+', 74.0, 'Hangzhou'), (8, 'Zoe Lewis', 'F', '2001-12-08', 'B-', 52.6, 'Jiaxing'), (9, 'Owen Hall', 'M', '1973-02-17', 'O+', 90.4, 'Shanghai'), (10, 'Ruby Young', 'F', '1995-05-09', 'AB-', 48.9, 'Hangzhou'), (11, 'Leo King', 'M', '2010-08-23', 'A+', 45.0, 'Ningbo'), (12, 'Ella Scott', 'F', '1982-10-05', 'O+', 66.2, 'Hangzhou'), (13, 'Max Green', 'M', '1958-12-27', 'B+', 69.5, 'Huzhou'), (14, 'Ivy Baker', 'F', '2005-03-16', 'A+', 57.4, 'Hangzhou'), (15, 'Sam Carter', 'M', '1990-07-07', 'O+', 82.0, 'Shaoxing');
INSERT INTO visits VALUES (1, 1, 1, '2022-05-16', 'Coronary artery disease', 'Outpatient', 350.0), (2, 2, 2, '2022-08-03', 'Palpitation', 'Outpatient', 220.0), (3, 7, 1, '2022-10-27', 'Hypertension grade 2', 'Follow-up', 180.0), (4, 4, 5, '2023-01-12', 'Bronchial asthma', 'Outpatient', 240.0), (5, 9, 3, '2023-04-06', 'Ischemic stroke', 'Emergency', 1250.0), (6, 3, 12, '2023-07-19', 'Chronic gastritis', 'Outpatient', 210.0), (7, 10, 10, '2023-09-08', 'Psoriasis', 'Outpatient', 260.0), (8, 5, 4, '2023-12-15', 'Epilepsy review', 'Follow-up', 150.0), (9, 1, 1, '2024-03-22', 'Post-stent follow-up', 'Follow-up', 160.0), (10, 11, 7, '2024-06-10', 'Ankle sprain', 'Emergency', 380.0), (11, 6, 9, '2024-08-25', 'Acne vulgaris', 'Outpatient', 140.0), (12, 13, 12, '2024-11-13', 'Fatty liver disease', 'Outpatient', 230.0), (13, 8, 3, '2025-02-09', 'Migraine', 'Outpatient', 250.0), (14, 15, 11, '2025-05-04', 'Ulcerative colitis', 'Inpatient', 4800.0), (15, 4, 6, '2025-07-30', 'Well-child check', 'Outpatient', 200.0), (16, 2, 1, '2025-10-18', 'Arrhythmia', 'Emergency', 950.0), (17, 12, 8, '2026-01-24', 'Knee osteoarthritis', 'Outpatient', 300.0), (18, 14, 2, '2026-04-11', 'Mitral valve prolapse', 'Outpatient', 280.0), (19, 3, 11, '2026-07-06', 'GERD', 'Follow-up', 170.0), (20, 7, 8, '2026-09-29', 'Shoulder impingement', 'Outpatient', 320.0);
INSERT INTO medications VALUES (1, 'Atorvastatin 20mg', 'Pfizer', 45.8, 520, 'Cardiovascular'), (2, 'Aspirin 100mg', 'Bayer', 12.5, 900, 'Cardiovascular'), (3, 'Metoprolol 47.5mg', 'AstraZeneca', 38.0, 350, 'Cardiovascular'), (4, 'Salbutamol inhaler', 'GSK', 86.0, 140, 'Respiratory'), (5, 'Montelukast 10mg', 'Merck', 52.3, 210, 'Respiratory'), (6, 'Omeprazole 20mg', 'Takeda', 18.6, 680, 'Digestive'), (7, 'Mesalazine 500mg', 'AbbVie', 96.5, 180, 'Digestive'), (8, 'Topiramate 25mg', 'Janssen', 42.0, 160, 'Neurology'), (9, 'Calcipotriol ointment', 'Leo Pharma', 78.9, 95, 'Dermatology'), (10, 'Isotretinoin 10mg', 'Roche', 65.4, 88, 'Dermatology'), (11, 'Glucosamine 750mg', 'Yangtze Pharma', 58.2, 300, 'Orthopedics'), (12, 'Celecoxib 200mg', 'Pfizer', 36.7, 420, 'Orthopedics');
INSERT INTO prescriptions VALUES (1, 1, 1, 1, '1 tablet daily', 30), (2, 1, 2, 2, '1 tablet daily', 30), (3, 2, 3, 1, '1 tablet daily', 28), (4, 3, 3, 1, '1 tablet daily', 60), (5, 4, 4, 1, '2 puffs as needed', 30), (6, 4, 5, 1, '1 tablet nightly', 30), (7, 6, 6, 2, '1 capsule before meals', 28), (8, 7, 9, 1, 'apply nightly', 30), (9, 8, 8, 1, '1 capsule twice daily', 60), (10, 9, 1, 1, '1 tablet daily', 90), (11, 12, 6, 3, '1 capsule before meals', 60), (12, 13, 8, 1, '1 capsule nightly', 30), (13, 14, 7, 4, '2 tablets three times daily', 90), (14, 17, 11, 2, '1 capsule twice daily', 60), (15, 19, 6, 1, '1 capsule before meals', 28), (16, 20, 12, 2, '1 tablet twice daily', 14);
INSERT INTO lab_tests VALUES (1, 1, 'Lipid panel', '2022-05-16', 180.0, 'LDL elevated'), (2, 1, 'ECG', '2022-05-16', 120.0, 'Normal sinus rhythm'), (3, 5, 'Head CT', '2023-04-06', 680.0, 'Acute infarct zone'), (4, 5, 'MRI brain', '2023-04-07', 1280.0, 'MCA territory infarct'), (5, 6, 'Gastroscopy', '2023-07-19', 860.0, 'Superficial gastritis'), (6, 7, 'Skin biopsy', '2023-09-08', 520.0, 'Psoriatic changes'), (7, 2, 'Holter monitor', '2022-08-04', 350.0, 'Occasional PVCs'), (8, 13, 'MRI brain', '2025-02-10', 1280.0, 'No structural lesion'), (9, 14, 'Colonoscopy', '2025-05-05', 1100.0, 'Continuous inflammation'), (10, 14, 'CRP blood test', '2025-05-05', 65.0, 'CRP 42 mg/L high'), (11, 16, 'ECG', '2025-10-18', 120.0, 'Atrial fibrillation'), (12, 17, 'Knee X-ray', '2026-01-24', 220.0, 'Joint space narrowing'), (13, 18, 'Echocardiography', '2026-04-11', 460.0, 'Mild regurgitation'), (14, 20, 'Shoulder MRI', '2026-09-30', 1180.0, 'Tendon inflammation');
