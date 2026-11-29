-- SQLSparrow schema s0005 · 领域=财务 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,                   -- 部门名称
    manager TEXT,                              -- 部门负责人
    annual_budget REAL NOT NULL DEFAULT 0      -- 年度预算（美元）
);
CREATE TABLE employees (
    emp_id INTEGER PRIMARY KEY,
    emp_name TEXT NOT NULL,                    -- 员工姓名
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    position TEXT NOT NULL,                    -- 职位
    hire_date TEXT NOT NULL,                   -- 入职日期 YYYY-MM-DD
    monthly_salary REAL NOT NULL               -- 月薪（美元）
);
CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,
    account_code TEXT NOT NULL,                -- 科目编码
    account_name TEXT NOT NULL,                -- 科目名称
    account_type TEXT NOT NULL,                -- Asset/Liability/Equity/Revenue/Expense
    parent_id INTEGER REFERENCES accounts(account_id), -- 上级科目ID
    balance REAL NOT NULL DEFAULT 0            -- 科目余额
);
CREATE TABLE vendors (
    vendor_id INTEGER PRIMARY KEY,
    vendor_name TEXT NOT NULL,                 -- 供应商名称
    tax_no TEXT,                               -- 税号
    city TEXT,
    contact_phone TEXT,
    rating REAL NOT NULL DEFAULT 0             -- 合作评级 0~5
);
CREATE TABLE invoices (
    invoice_id INTEGER PRIMARY KEY,
    invoice_no TEXT NOT NULL,                  -- 发票号
    vendor_id INTEGER NOT NULL REFERENCES vendors(vendor_id),
    invoice_date TEXT NOT NULL,                -- 开票日期 YYYY-MM-DD，跨 2022~2026
    amount REAL NOT NULL,                      -- 价税合计金额
    tax_amount REAL NOT NULL,                  -- 税额
    status TEXT NOT NULL                       -- paid/approved/pending
);
CREATE TABLE vouchers (
    voucher_id INTEGER PRIMARY KEY,
    voucher_no TEXT NOT NULL,                  -- 凭证号
    voucher_date TEXT NOT NULL,                -- 记账日期
    total_debit REAL NOT NULL,                 -- 借方合计
    total_credit REAL NOT NULL,                -- 贷方合计
    preparer_id INTEGER NOT NULL REFERENCES employees(emp_id),
    status TEXT NOT NULL                       -- posted/draft
);
CREATE TABLE voucher_entries (
    entry_id INTEGER PRIMARY KEY,
    voucher_id INTEGER NOT NULL REFERENCES vouchers(voucher_id),
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),
    debit_amount REAL NOT NULL DEFAULT 0,      -- 借方金额
    credit_amount REAL NOT NULL DEFAULT 0,     -- 贷方金额
    summary TEXT                               -- 摘要
);
CREATE TABLE expense_claims (
    claim_id INTEGER PRIMARY KEY,
    emp_id INTEGER NOT NULL REFERENCES employees(emp_id),
    claim_date TEXT NOT NULL,                  -- 报销申请日期
    expense_type TEXT NOT NULL,                -- 费用类型 travel/meal/training 等
    amount REAL NOT NULL,                      -- 报销金额
    status TEXT NOT NULL,                      -- approved/pending/rejected
    approved_by TEXT                           -- 审批人姓名
);
CREATE TABLE budgets (
    budget_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    fiscal_year INTEGER NOT NULL,              -- 预算年度
    budget_amount REAL NOT NULL,               -- 预算总额
    used_amount REAL NOT NULL DEFAULT 0        -- 已使用金额
);
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoices(invoice_id),
    payment_date TEXT NOT NULL,                -- 付款日期
    payment_amount REAL NOT NULL,              -- 付款金额
    payment_method TEXT NOT NULL,              -- bank_transfer/check
    status TEXT NOT NULL                       -- completed/failed
);
CREATE TABLE fixed_assets (
    asset_id INTEGER PRIMARY KEY,
    asset_no TEXT NOT NULL,                    -- 资产编号
    asset_name TEXT NOT NULL,                  -- 资产名称
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    purchase_date TEXT NOT NULL,               -- 购置日期
    original_value REAL NOT NULL,              -- 原值
    useful_life_years INTEGER NOT NULL,        -- 折旧年限
    status TEXT NOT NULL                       -- in_use/retired
);
CREATE TABLE bank_accounts (
    bank_account_id INTEGER PRIMARY KEY,
    bank_name TEXT NOT NULL,                   -- 开户行
    account_no TEXT NOT NULL,                  -- 银行账号
    account_type TEXT NOT NULL,                -- operating/payroll/tax_reserve/petty_cash
    currency TEXT NOT NULL DEFAULT 'USD',
    balance REAL NOT NULL DEFAULT 0            -- 账户余额
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, 'Finance', 'Sarah Connor', 850000), (2, 'Engineering', 'David Kim', 2400000), (3, 'Sales', 'Maria Garcia', 1200000), (4, 'Human Resources', 'James Lee', 420000), (5, 'Operations', 'Ahmed Khan', 980000), (6, 'Marketing', 'Emily Chen', 760000);
INSERT INTO employees VALUES (1, 'Sarah Connor', 1, 'CFO', '2018-01-15', 18500), (2, 'Michael Brown', 1, 'Senior Accountant', '2019-03-04', 7800), (3, 'Jessica Wang', 1, 'Accountant', '2021-06-21', 5600), (4, 'David Kim', 2, 'CTO', '2017-11-01', 21000), (5, 'Kevin Zhang', 2, 'Software Architect', '2019-08-19', 12800), (6, 'Linda Park', 2, 'Senior Developer', '2020-02-10', 10200), (7, 'Tom Wilson', 2, 'Developer', '2022-04-18', 7400), (8, 'Amy Li', 2, 'QA Engineer', '2023-01-09', 6200), (9, 'Maria Garcia', 3, 'VP of Sales', '2018-05-28', 16400), (10, 'Robert Chen', 3, 'Account Executive', '2020-09-14', 8600), (11, 'Sophie Martin', 3, 'Sales Rep', '2023-07-03', 5900), (12, 'James Lee', 4, 'HR Director', '2019-10-22', 11800), (13, 'Grace Liu', 4, 'HR Specialist', '2022-08-15', 5100), (14, 'Ahmed Khan', 5, 'Ops Director', '2017-06-06', 15200), (15, 'Peter Novak', 5, 'Logistics Supervisor', '2021-03-29', 6900);
INSERT INTO accounts VALUES (1, '1001', 'Cash on Hand', 'Asset', NULL, 152000.00), (2, '1002', 'Bank Deposit - Citi', 'Asset', NULL, 1850000.00), (3, '1101', 'Accounts Receivable', 'Asset', NULL, 640000.00), (4, '1501', 'Fixed Assets', 'Asset', NULL, 3200000.00), (5, '2001', 'Accounts Payable', 'Liability', NULL, 512000.00), (6, '2101', 'Short-term Loans', 'Liability', NULL, 900000.00), (7, '3001', 'Paid-in Capital', 'Equity', NULL, 5000000.00), (8, '4001', 'Operating Revenue', 'Revenue', NULL, 8650000.00), (9, '5000', 'Operating Expenses', 'Expense', NULL, 4071000.00), (10, '5001', 'Salaries Expense', 'Expense', 9, 2400000.00), (11, '5002', 'IT Services Expense', 'Expense', 9, 880000.00), (12, '5003', 'Office Supplies Expense', 'Expense', 9, 205200.00), (13, '5004', 'Logistics Expense', 'Expense', 9, 320000.00), (14, '5005', 'Facility Maintenance Expense', 'Expense', 9, 14250.00), (15, '5006', 'Marketing Expense', 'Expense', 9, 230000.00);
INSERT INTO vendors VALUES (1, 'CloudServe Inc', 'US-874512396', 'Seattle', '+1-206-555-0148', 4.5), (2, 'OfficePro Supplies', 'US-963215874', 'Chicago', '+1-312-555-0192', 4.0), (3, 'BrightLogistics', 'US-555789123', 'Newark', '+1-973-555-0117', 3.8), (4, 'TechParts Global', 'US-222456987', 'Austin', '+1-512-555-0136', 4.6), (5, 'GreenEnergy Co', 'US-777123456', 'Denver', '+1-303-555-0125', 4.2), (6, 'MediaBoost Agency', 'US-333987654', 'Los Angeles', '+1-213-555-0183', 3.5), (7, 'SafeGuard Insurance', 'US-444654321', 'Hartford', '+1-860-555-0154', 4.8), (8, 'CleanFacility Svc', 'US-888321654', 'Houston', '+1-713-555-0169', 3.9);
INSERT INTO invoices VALUES (1, 'INV-2022-0311', 2, '2022-03-11', 12500.00, 1250.00, 'paid'), (2, 'INV-2022-0825', 1, '2022-08-25', 48000.00, 4800.00, 'paid'), (3, 'INV-2022-1108', 8, '2022-11-08', 6800.00, 680.00, 'paid'), (4, 'INV-2023-0214', 3, '2023-02-14', 23000.00, 2300.00, 'paid'), (5, 'INV-2023-0602', 5, '2023-06-02', 15700.00, 1570.00, 'paid'), (6, 'INV-2023-0928', 6, '2023-09-28', 9200.00, 920.00, 'paid'), (7, 'INV-2024-0117', 4, '2024-01-17', 65400.00, 6540.00, 'paid'), (8, 'INV-2024-0505', 2, '2024-05-05', 8900.00, 890.00, 'paid'), (9, 'INV-2024-0821', 7, '2024-08-21', 31000.00, 3100.00, 'paid'), (10, 'INV-2025-0303', 1, '2025-03-03', 52000.00, 5200.00, 'paid'), (11, 'INV-2025-0618', 8, '2025-06-18', 7450.00, 745.00, 'paid'), (12, 'INV-2025-1024', 6, '2025-10-24', 11500.00, 1150.00, 'approved'), (13, 'INV-2026-0120', 1, '2026-01-20', 18600.00, 1860.00, 'paid'), (14, 'INV-2026-0415', 2, '2026-04-15', 39800.00, 3980.00, 'approved'), (15, 'INV-2026-0908', 3, '2026-09-08', 21600.00, 2160.00, 'pending');
INSERT INTO vouchers VALUES (1, 'V-2022-0031', '2022-03-13', 12500.00, 12500.00, 3, 'posted'), (2, 'V-2022-0089', '2022-08-27', 48000.00, 48000.00, 2, 'posted'), (3, 'V-2022-0111', '2022-11-10', 6800.00, 6800.00, 3, 'posted'), (4, 'V-2023-0045', '2023-02-16', 23000.00, 23000.00, 2, 'posted'), (5, 'V-2024-0022', '2024-01-19', 65400.00, 65400.00, 3, 'posted'), (6, 'V-2024-0078', '2024-05-07', 8900.00, 8900.00, 2, 'posted'), (7, 'V-2025-0034', '2025-03-05', 52000.00, 52000.00, 3, 'posted'), (8, 'V-2025-0102', '2025-06-20', 7450.00, 7450.00, 2, 'posted'), (9, 'V-2026-0008', '2026-01-22', 18600.00, 18600.00, 3, 'posted'), (10, 'V-2026-0051', '2026-04-17', 39800.00, 39800.00, 2, 'posted');
INSERT INTO voucher_entries VALUES (1, 1, 12, 12500.00, 0, 'office supplies from OfficePro'), (2, 1, 5, 0, 12500.00, 'accounts payable'), (3, 2, 11, 48000.00, 0, 'cloud service fee'), (4, 2, 5, 0, 48000.00, 'accounts payable'), (5, 3, 14, 6800.00, 0, 'facility cleaning service'), (6, 3, 5, 0, 6800.00, 'accounts payable'), (7, 4, 13, 23000.00, 0, 'freight charge'), (8, 4, 5, 0, 23000.00, 'accounts payable'), (9, 5, 11, 65400.00, 0, 'server hardware parts'), (10, 5, 5, 0, 65400.00, 'accounts payable'), (11, 6, 12, 8900.00, 0, 'office supplies restock'), (12, 6, 5, 0, 8900.00, 'accounts payable'), (13, 7, 11, 52000.00, 0, 'annual cloud subscription'), (14, 7, 5, 0, 52000.00, 'accounts payable'), (15, 8, 14, 7450.00, 0, 'building maintenance'), (16, 8, 5, 0, 7450.00, 'accounts payable'), (17, 9, 11, 18600.00, 0, 'cloud service fee'), (18, 9, 5, 0, 18600.00, 'accounts payable'), (19, 10, 12, 39800.00, 0, 'office equipment purchase'), (20, 10, 5, 0, 39800.00, 'accounts payable');
INSERT INTO expense_claims VALUES (1, 7, '2022-05-20', 'travel', 1240.50, 'approved', 'David Kim'), (2, 11, '2022-07-14', 'client dinner', 386.00, 'approved', 'Maria Garcia'), (3, 13, '2022-10-08', 'training', 950.00, 'approved', 'James Lee'), (4, 6, '2023-03-17', 'conference', 2100.00, 'approved', 'David Kim'), (5, 15, '2023-07-25', 'travel', 768.40, 'approved', 'Ahmed Khan'), (6, 10, '2023-12-12', 'client dinner', 512.75, 'approved', 'Maria Garcia'), (7, 8, '2024-04-03', 'software license', 299.00, 'approved', 'David Kim'), (8, 11, '2024-09-18', 'travel', 1450.25, 'approved', 'Maria Garcia'), (9, 7, '2025-02-27', 'hotel', 680.00, 'approved', 'David Kim'), (10, 14, '2025-08-15', 'equipment', 3200.00, 'pending', NULL), (11, 3, '2026-01-09', 'training', 1100.00, 'approved', 'Sarah Connor'), (12, 10, '2026-06-24', 'client dinner', 445.60, 'rejected', 'Maria Garcia');
INSERT INTO budgets VALUES (1, 1, 2023, 850000, 623500), (2, 2, 2023, 2400000, 2150000), (3, 3, 2023, 1200000, 1187000), (4, 1, 2024, 880000, 845200), (5, 2, 2024, 2600000, 1985000), (6, 4, 2024, 460000, 389000), (7, 2, 2025, 2800000, 1520000), (8, 5, 2025, 1000000, 876400);
INSERT INTO payments VALUES (1, 1, '2022-04-10', 12500.00, 'bank_transfer', 'completed'), (2, 2, '2022-09-15', 48000.00, 'bank_transfer', 'completed'), (3, 3, '2022-12-08', 6800.00, 'check', 'completed'), (4, 4, '2023-03-10', 23000.00, 'bank_transfer', 'completed'), (5, 5, '2023-07-08', 15700.00, 'bank_transfer', 'completed'), (6, 6, '2023-10-18', 9200.00, 'check', 'completed'), (7, 7, '2024-02-15', 65400.00, 'bank_transfer', 'completed'), (8, 8, '2024-06-01', 8900.00, 'check', 'completed'), (9, 9, '2024-09-20', 31000.00, 'bank_transfer', 'completed'), (10, 10, '2025-04-04', 52000.00, 'bank_transfer', 'completed'), (11, 11, '2025-07-10', 7450.00, 'check', 'completed'), (12, 13, '2026-02-14', 18600.00, 'bank_transfer', 'completed');
INSERT INTO fixed_assets VALUES (1, 'FA-2022-001', 'Dell PowerEdge R740 Server', 2, '2022-05-18', 24000.00, 5, 'in_use'), (2, 'FA-2022-002', 'Office Building B3 Renovation', 5, '2022-08-02', 180000.00, 10, 'in_use'), (3, 'FA-2022-003', 'Cisco Network Switch Stack', 2, '2022-03-12', 36000.00, 6, 'in_use'), (4, 'FA-2023-001', 'Ford Transit Delivery Van', 5, '2023-09-25', 32000.00, 8, 'in_use'), (5, 'FA-2023-002', 'HP LaserJet Printer Fleet', 1, '2023-06-15', 9800.00, 5, 'in_use'), (6, 'FA-2024-001', 'Conference Room AV System', 6, '2024-11-08', 15600.00, 5, 'in_use'), (7, 'FA-2024-002', 'Lenovo ThinkPad Batch 20 Units', 2, '2024-04-20', 28000.00, 4, 'in_use'), (8, 'FA-2025-001', 'Warehouse Forklift', 5, '2025-10-11', 45000.00, 10, 'in_use'), (9, 'FA-2026-001', 'Standing Desk Set', 4, '2026-07-30', 7200.00, 8, 'in_use'), (10, 'FA-2022-004', 'Retired Projector', 6, '2022-04-15', 5400.00, 4, 'retired');
INSERT INTO bank_accounts VALUES (1, 'Citibank', '40021234567890', 'operating', 'USD', 1850000.00), (2, 'Wells Fargo', '88009876543210', 'payroll', 'USD', 420000.00), (3, 'HSBC', '65331209845711', 'operating', 'USD', 960000.00), (4, 'Chase', '77885566443322', 'tax_reserve', 'USD', 310000.00), (5, 'Citibank', '40029988776655', 'petty_cash', 'USD', 45000.00);
