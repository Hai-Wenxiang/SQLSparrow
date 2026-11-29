-- SQLSparrow schema s0578 · 领域=政务 · naming=en · comments=no
-- 子域=公证处业务办理（预约取号/材料核验/公证文书出证/收费开票/不予办理与终止）
-- >>> DDL
CREATE TABLE clients (
    client_id INTEGER PRIMARY KEY,
    client_name TEXT NOT NULL,
    client_type TEXT NOT NULL,
    phone TEXT NOT NULL,
    district TEXT NOT NULL,
    register_date TEXT NOT NULL
);
CREATE TABLE notaries (
    notary_id INTEGER PRIMARY KEY,
    notary_name TEXT NOT NULL,
    license_no TEXT NOT NULL,
    title TEXT NOT NULL,
    specialty TEXT NOT NULL,
    years_of_practice INTEGER NOT NULL
);
CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id),
    notary_id INTEGER NOT NULL REFERENCES notaries(notary_id),
    appointment_date TEXT NOT NULL,
    service_type TEXT NOT NULL,
    queue_no TEXT NOT NULL,
    appt_status TEXT NOT NULL
);
CREATE TABLE cases (
    case_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),
    case_no TEXT NOT NULL,
    accepted_date TEXT NOT NULL,
    material_status TEXT NOT NULL,
    urgent TEXT NOT NULL,
    case_status TEXT NOT NULL
);
CREATE TABLE documents (
    document_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES cases(case_id),
    document_name TEXT NOT NULL,
    issued_date TEXT NOT NULL,
    copies INTEGER NOT NULL,
    use_purpose TEXT NOT NULL,
    validity_years INTEGER
);
CREATE TABLE material_checks (
    check_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES cases(case_id),
    check_date TEXT NOT NULL,
    item_name TEXT NOT NULL,
    check_result TEXT NOT NULL,
    checker TEXT NOT NULL
);
CREATE TABLE fee_records (
    fee_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES cases(case_id),
    fee_item TEXT NOT NULL,
    amount REAL NOT NULL,
    paid_date TEXT NOT NULL,
    pay_method TEXT NOT NULL,
    invoice_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO clients VALUES (1, 'Xu Wenbin', 'Individual', '13910284756', 'Jiangbei District', '2022-06-18'), (2, 'Chen Shuying', 'Individual', '13785469023', 'Chengnan District', '2023-05-21'), (3, 'Hengda Trading Co., Ltd.', 'Enterprise', '025-84561230', 'High-tech Zone', '2023-08-09'), (4, 'Lu Jiamin', 'Individual', '13640985712', 'Jiangbei District', '2024-01-17'), (5, 'Qiming Education Group', 'Enterprise', '025-87654321', 'Chengnan District', '2024-04-25'), (6, 'Zhao Yuxuan', 'Individual', '13875620934', 'Hexi District', '2024-09-03'), (7, 'Municipal Library', 'Public Institution', '025-83214567', 'City Center', '2024-11-11'), (8, 'Han Meijuan', 'Individual', '13986530271', 'Chengnan District', '2025-03-28'), (9, 'Jiangnan Construction Group', 'Enterprise', '025-89012345', 'Jiangbei District', '2025-07-15'), (10, 'Bai Ruoxi', 'Individual', '13520914678', 'Hexi District', '2026-01-06');
INSERT INTO notaries VALUES (1, 'Gao Yuanhang', 'NZ-2015-0312', 'Chief Notary', 'Inheritance', 18), (2, 'Sima Qianyun', 'NZ-2018-0745', 'Notary', 'Contract', 11), (3, 'Ouyang Nan', 'NZ-2020-1108', 'Notary', 'Foreign-related', 8), (4, 'Xiahou Qingzhi', 'NZ-2022-0526', 'Notary', 'Academic Credential', 5), (5, 'Ling Hucheng', 'NZ-2024-0903', 'Assistant Notary', 'Will', 3);
INSERT INTO appointments VALUES (1, 1, 1, '2023-03-06', 'Inheritance', 'A021', 'Completed'), (2, 2, 4, '2023-05-30', 'Academic', 'A015', 'Completed'), (3, 3, 2, '2023-08-21', 'Contract', 'A008', 'Completed'), (4, 4, 1, '2024-02-12', 'Inheritance', 'A032', 'Completed'), (5, 5, 2, '2024-05-08', 'Contract', 'A011', 'Completed'), (6, 6, 4, '2024-09-15', 'Academic', 'A019', 'Completed'), (7, 7, 3, '2024-11-25', 'Foreign-related', 'A006', 'Completed'), (8, 8, 5, '2025-04-02', 'Will', 'A017', 'Completed'), (9, 9, 2, '2025-07-28', 'Contract', 'A009', 'No-show'), (10, 2, 4, '2025-10-14', 'Academic', 'A022', 'Completed'), (11, 10, 3, '2026-02-09', 'Foreign-related', 'A013', 'Pending'), (12, 1, 5, '2026-06-18', 'Will', 'A025', 'Cancelled');
INSERT INTO cases VALUES (1, 1, 'GC-2023-0187', '2023-03-06', 'Complete', 'No', 'Certificate Issued'), (2, 2, 'GC-2023-0453', '2023-05-30', 'Complete', 'Yes', 'Certificate Issued'), (3, 3, 'GC-2023-0791', '2023-08-21', 'Complete', 'No', 'Certificate Issued'), (4, 4, 'GC-2024-0163', '2024-02-12', 'Returned', 'No', 'Terminated'), (5, 5, 'GC-2024-0682', '2024-05-08', 'Complete', 'No', 'Certificate Issued'), (6, 6, 'GC-2024-1105', '2024-09-15', 'Complete', 'Yes', 'Certificate Issued'), (7, 7, 'GC-2024-1566', '2024-11-25', 'Complete', 'No', 'Certificate Issued'), (8, 8, 'GC-2025-0394', '2025-04-02', 'Complete', 'No', 'Certificate Issued'), (9, 10, 'GC-2025-0871', '2025-10-14', 'To Be Supplemented', 'Yes', 'Certificate Issued'), (10, 11, 'GC-2026-0102', '2026-02-09', 'To Be Supplemented', 'No', 'Under Review');
INSERT INTO documents VALUES (1, 1, 'Inheritance Notarization Certificate', '2023-03-20', 3, 'Inheritance', NULL), (2, 2, 'Academic Notarization Certificate', '2023-06-05', 2, 'Study Abroad', 10), (3, 3, 'Contract Notarization Certificate', '2023-09-01', 4, 'Litigation', NULL), (4, 5, 'Contract Notarization Certificate', '2024-05-22', 3, 'Property Transaction', NULL), (5, 6, 'Academic Notarization Certificate', '2024-09-28', 2, 'Study Abroad', 10), (6, 7, 'Foreign-related Document Notarization Certificate', '2024-12-06', 5, 'Immigration', 6), (7, 8, 'Will Notarization Certificate', '2025-04-18', 2, 'Inheritance', NULL), (8, 9, 'Academic Notarization Certificate', '2025-10-30', 3, 'Study Abroad', 10);
INSERT INTO material_checks VALUES (1, 1, '2023-03-06', 'Death Certificate of Deceased', 'Passed', 'Wu Qiaoyun'), (2, 1, '2023-03-06', 'Kinship Certificate', 'Passed', 'Wu Qiaoyun'), (3, 1, '2023-03-08', 'Property Certificate', 'Passed', 'Tang Jiamo'), (4, 2, '2023-05-30', 'Diploma Original', 'Passed', 'Wu Qiaoyun'), (5, 2, '2023-05-30', 'Transcript', 'Passed', 'Wu Qiaoyun'), (6, 3, '2023-08-21', 'Business License', 'Passed', 'Tang Jiamo'), (7, 4, '2024-02-12', 'Property Certificate', 'Failed', 'Tang Jiamo'), (8, 4, '2024-02-20', 'Property Certificate', 'Pending Supplement', 'Tang Jiamo'), (9, 5, '2024-05-08', 'Articles of Association', 'Passed', 'Wu Qiaoyun'), (10, 6, '2024-09-15', 'Diploma Original', 'Passed', 'Wu Qiaoyun'), (11, 7, '2024-11-25', 'Marriage Certificate', 'Passed', 'Wu Qiaoyun'), (12, 8, '2025-04-02', 'Medical Capacity Report', 'Passed', 'Tang Jiamo'), (13, 9, '2025-10-14', 'Diploma Original', 'Passed', 'Wu Qiaoyun'), (14, 10, '2026-02-09', 'Property Certificate', 'Pending Supplement', 'Tang Jiamo');
INSERT INTO fee_records VALUES (1, 1, 'Notary Fee', 3200.0, '2023-03-07', 'Window Card', 'Invoiced'), (2, 2, 'Notary Fee', 800.0, '2023-05-31', 'Online Payment', 'Invoiced'), (3, 2, 'Rush Fee', 200.0, '2023-05-31', 'Online Payment', 'Invoiced'), (4, 3, 'Notary Fee', 5000.0, '2023-08-22', 'Corporate Transfer', 'Invoiced'), (5, 3, 'Translation Fee', 1200.0, '2023-08-22', 'Corporate Transfer', 'Not Invoiced'), (6, 5, 'Notary Fee', 4500.0, '2024-05-09', 'Corporate Transfer', 'Invoiced'), (7, 6, 'Notary Fee', 900.0, '2024-09-16', 'Online Payment', 'Invoiced'), (8, 6, 'Translation Fee', 2400.0, '2024-09-16', 'Online Payment', 'Pending Mailing'), (9, 7, 'Notary Fee', 1500.0, '2024-11-26', 'Window Card', 'Invoiced'), (10, 9, 'Notary Fee', 800.0, '2025-10-15', 'Online Payment', 'Invoiced');
