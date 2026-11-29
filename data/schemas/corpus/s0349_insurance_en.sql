-- SQLSparrow schema s0349 · 领域=保险 · naming=en · comments=no
-- >>> DDL
CREATE TABLE adjusters (
    adjuster_id INTEGER PRIMARY KEY,
    adjuster_name TEXT NOT NULL,
    team TEXT NOT NULL,
    region TEXT NOT NULL,
    grade TEXT NOT NULL,
    monthly_case_limit INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE claim_cases (
    case_id INTEGER PRIMARY KEY,
    policy_no TEXT NOT NULL,
    claimant_name TEXT NOT NULL,
    claim_type TEXT NOT NULL,
    accident_date TEXT NOT NULL,
    reported_date TEXT NOT NULL,
    claimed_amount REAL NOT NULL,
    case_status TEXT NOT NULL
);
CREATE TABLE case_assignments (
    assignment_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES claim_cases(case_id),
    adjuster_id INTEGER NOT NULL REFERENCES adjusters(adjuster_id),
    assigned_date TEXT NOT NULL,
    role TEXT NOT NULL,
    hours_spent REAL NOT NULL DEFAULT 0
);
CREATE TABLE case_reviews (
    review_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES claim_cases(case_id),
    review_date TEXT NOT NULL,
    review_level TEXT NOT NULL,
    approved_amount REAL NOT NULL DEFAULT 0,
    reviewer_name TEXT NOT NULL,
    opinion TEXT
);
CREATE TABLE claim_payments (
    payment_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES claim_cases(case_id),
    payment_date TEXT NOT NULL,
    payment_amount REAL NOT NULL,
    payment_method TEXT NOT NULL,
    payee_name TEXT NOT NULL
);
CREATE TABLE fraud_flags (
    flag_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES claim_cases(case_id),
    flag_reason TEXT NOT NULL,
    risk_score REAL NOT NULL,
    flagged_date TEXT NOT NULL,
    resolved INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE litigations (
    litigation_id INTEGER PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES claim_cases(case_id),
    court_name TEXT NOT NULL,
    filing_date TEXT NOT NULL,
    disputed_amount REAL NOT NULL,
    verdict TEXT,
    closed_date TEXT
);
-- >>> SEEDS
INSERT INTO adjusters VALUES (1, 'Frank Xu', 'Motor Claims', 'East China', 'senior', 40), (2, 'Grace Zhou', 'Health Claims', 'East China', 'mid', 28), (3, 'Henry Wang', 'Motor Claims', 'South China', 'junior', 18), (4, 'Ivy Chen', 'Property Claims', 'North China', 'senior', 25), (5, 'Jack Liu', 'Health Claims', 'South China', 'mid', 30), (6, 'Karen Zhao', 'Property Claims', 'East China', 'junior', 15), (7, 'Leo Sun', 'Motor Claims', 'North China', 'mid', 32);
INSERT INTO claim_cases VALUES (1, 'AC-2024-0318', 'Deng Xiaoming', 'vehicle_damage', '2024-03-18', '2024-03-19', 38600.00, 'closed'), (2, 'HL-2024-1102', 'Ye Shuqing', 'medical', '2024-11-02', '2024-11-05', 28400.00, 'closed'), (3, 'PR-2025-0210', 'Tan Liwen', 'property_fire', '2025-02-10', '2025-02-12', 168000.00, 'closed'), (4, 'AC-2025-0526', 'Deng Xiaoming', 'vehicle_damage', '2025-05-26', '2025-05-27', 12300.00, 'closed'), (5, 'HL-2025-0708', 'Cai Rui', 'medical', '2025-07-08', '2025-07-10', 9600.00, 'closed'), (6, 'AC-2025-1121', 'Bai Haoran', 'vehicle_damage', '2025-11-21', '2025-11-23', 57800.00, 'closed'), (7, 'PR-2026-0105', 'Tan Liwen', 'property_water', '2026-01-05', '2026-01-07', 45200.00, 'closed'), (8, 'HL-2026-0314', 'Cai Rui', 'medical', '2026-03-14', '2026-03-16', 15200.00, 'settled'), (9, 'AC-2026-0422', 'Qiu Mengting', 'vehicle_damage', '2026-04-22', '2026-04-24', 8300.00, 'investigating'), (10, 'PR-2026-0608', 'Fu Zhengyang', 'property_fire', '2026-06-08', '2026-06-11', 230000.00, 'investigating'), (11, 'HL-2026-0801', 'Ye Shuqing', 'medical', '2026-08-01', '2026-08-03', 6700.00, 'closed'), (12, 'AC-2026-0917', 'Bai Haoran', 'vehicle_theft', '2026-09-17', '2026-09-18', 91500.00, 'investigating');
INSERT INTO case_assignments VALUES (1, 1, 1, '2024-03-19', 'survey', 5.5), (2, 1, 3, '2024-03-21', 'assessment', 8.0), (3, 1, 1, '2024-03-28', 'settlement', 3.0), (4, 2, 2, '2024-11-06', 'assessment', 6.0), (5, 2, 5, '2024-11-12', 'settlement', 2.5), (6, 3, 4, '2025-02-12', 'survey', 9.5), (7, 3, 6, '2025-02-20', 'review', 4.0), (8, 3, 4, '2025-03-01', 'settlement', 5.0), (9, 4, 3, '2025-05-27', 'survey', 4.5), (10, 4, 7, '2025-06-02', 'settlement', 2.0), (11, 5, 5, '2025-07-11', 'assessment', 3.5), (12, 6, 7, '2025-11-23', 'survey', 7.0), (13, 6, 1, '2025-12-01', 'review', 3.5), (14, 7, 4, '2026-01-08', 'survey', 6.0), (15, 7, 4, '2026-01-16', 'settlement', 3.0), (16, 8, 2, '2026-03-17', 'assessment', 5.0), (17, 9, 3, '2026-04-25', 'survey', 6.5), (18, 10, 4, '2026-06-12', 'survey', 10.0), (19, 12, 7, '2026-09-19', 'survey', 8.0);
INSERT INTO case_reviews VALUES (1, 1, '2024-03-27', 'first_review', 36500.00, 'Frank Xu', 'loss documented, deduct 2100 depreciation'), (2, 3, '2025-02-25', 'first_review', 155000.00, 'Frank Xu', 'inventory valuation confirmed'), (3, 3, '2025-03-03', 'final_review', 152000.00, 'Ivy Chen', 'salvage value deducted'), (4, 6, '2025-12-05', 'first_review', 52100.00, 'Grace Zhou', 'parts price verified'), (5, 6, '2025-12-12', 'final_review', 52100.00, 'Ivy Chen', 'no fraud indication'), (6, 7, '2026-01-14', 'first_review', 43600.00, 'Karen Zhao', 'plumbing failure covered'), (7, 8, '2026-03-25', 'first_review', 13800.00, 'Grace Zhou', 'surgery pre-approved'), (8, 12, '2026-09-28', 'first_review', 0.00, 'Leo Sun', 'GPS track inconsistent, pending investigation'), (9, 5, '2025-07-20', 'first_review', 8900.00, 'Jack Liu', 'admission days verified'), (10, 2, '2024-11-14', 'first_review', 27200.00, 'Grace Zhou', 'receipts verified');
INSERT INTO claim_payments VALUES (1, 1, '2024-04-02', 36500.00, 'bank_transfer', 'Deng Xiaoming'), (2, 1, '2024-04-02', 2100.00, 'bank_transfer', 'Golden Star Repair'), (3, 2, '2024-11-18', 27200.00, 'bank_transfer', 'Ye Shuqing'), (4, 3, '2025-03-06', 152000.00, 'bank_transfer', 'Tan Liwen'), (5, 4, '2025-06-05', 11400.00, 'bank_transfer', 'Deng Xiaoming'), (6, 5, '2025-07-25', 8900.00, 'bank_transfer', 'Cai Rui'), (7, 6, '2025-12-18', 52100.00, 'bank_transfer', 'Bai Haoran'), (8, 7, '2026-01-19', 43600.00, 'bank_transfer', 'Tan Liwen'), (9, 8, '2026-03-30', 13800.00, 'bank_transfer', 'Cai Rui'), (10, 11, '2026-08-12', 6100.00, 'bank_transfer', 'Ye Shuqing'), (11, 6, '2025-12-18', 1200.00, 'bank_transfer', 'Roadside Assist Co');
INSERT INTO fraud_flags VALUES (1, 1, 'repeat_claims_same_insured', 0.45, '2024-03-22', 1), (2, 3, 'inflated_inventory', 0.62, '2025-02-18', 1), (3, 6, 'late_night_accident_no_witness', 0.38, '2025-11-26', 1), (4, 9, 'new_policy_recent', 0.71, '2026-04-26', 0), (5, 10, 'over_insured_value', 0.55, '2026-06-14', 0), (6, 12, 'staged_theft_pattern', 0.88, '2026-09-21', 0), (7, 5, 'frequent_clinic_switching', 0.29, '2025-07-13', 1), (8, 2, 'receipt_mismatch', 0.33, '2024-11-08', 1);
INSERT INTO litigations VALUES (1, 3, 'Nanshan District Court', '2025-04-10', 168000.00, 'partial_support', '2025-11-20'), (2, 6, 'Chaoyang District Court', '2026-02-15', 57800.00, 'plaintiff_favor', '2026-08-30'), (3, 10, 'Wuhou District Court', '2026-07-03', 230000.00, NULL, NULL), (4, 12, 'Haidian District Court', '2026-10-15', 91500.00, NULL, NULL), (5, 1, 'Xuhui District Court', '2024-05-20', 38600.00, 'dismissed', '2024-09-12');
