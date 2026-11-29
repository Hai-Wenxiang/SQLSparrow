-- SQLSparrow schema s0045 · 领域=财务 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,          -- 部门编号
    dept_name TEXT NOT NULL,              -- 部门名称
    manager_name TEXT NOT NULL,           -- 部门经理姓名
    annual_budget REAL NOT NULL,          -- 年度预算(美元)
    cost_center TEXT NOT NULL             -- 成本中心代码
);
CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,       -- 科目ID
    account_code TEXT NOT NULL,           -- 科目代码
    account_name TEXT NOT NULL,           -- 科目名称
    account_type TEXT NOT NULL,           -- 科目类型: Asset/Liability/Expense/Revenue
    currency TEXT NOT NULL,               -- 币种
    current_balance REAL NOT NULL,        -- 当前余额
    opened_date TEXT NOT NULL             -- 建账日期 YYYY-MM-DD
);
CREATE TABLE vendors (
    vendor_id INTEGER PRIMARY KEY,        -- 供应商编号
    vendor_name TEXT NOT NULL,            -- 供应商名称
    country TEXT NOT NULL,                -- 所在国家/地区
    payment_terms TEXT NOT NULL,          -- 付款条件
    credit_limit REAL NOT NULL,           -- 信用额度(美元)
    contact_email TEXT NOT NULL           -- 联系邮箱
);
CREATE TABLE invoices (
    invoice_id INTEGER PRIMARY KEY,       -- 发票ID
    vendor_id INTEGER NOT NULL REFERENCES vendors(vendor_id),      -- 开票供应商
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),   -- 记账科目
    invoice_number TEXT NOT NULL,         -- 发票号码
    invoice_date TEXT NOT NULL,           -- 开票日期 YYYY-MM-DD
    due_date TEXT NOT NULL,               -- 付款到期日 YYYY-MM-DD
    amount REAL NOT NULL,                 -- 发票金额(美元)
    status TEXT NOT NULL                  -- 状态: Paid/Pending/Overdue
);
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,       -- 付款流水ID
    invoice_id INTEGER NOT NULL REFERENCES invoices(invoice_id),   -- 对应发票
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),   -- 付款账户
    payment_date TEXT NOT NULL,           -- 付款日期 YYYY-MM-DD
    amount REAL NOT NULL,                 -- 付款金额(美元)
    method TEXT NOT NULL                  -- 付款方式
);
CREATE TABLE expenses (
    expense_id INTEGER PRIMARY KEY,       -- 报销单ID
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),      -- 申请部门
    employee_name TEXT NOT NULL,          -- 申请人姓名
    expense_date TEXT NOT NULL,           -- 报销日期 YYYY-MM-DD
    category TEXT NOT NULL,               -- 费用类别
    amount REAL NOT NULL,                 -- 报销金额(美元)
    approved_by TEXT NOT NULL             -- 审批人姓名
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, 'Finance', 'Michael Chen', 1850000, 'FIN-100'), (2, 'Sales', 'Sarah Thompson', 2400000, 'SAL-200'), (3, 'Engineering', 'David Kim', 3200000, 'ENG-300'), (4, 'Human Resources', 'Linda Park', 760000, 'HR-400'), (5, 'Marketing', 'James Rodriguez', 1580000, 'MKT-500'), (6, 'Operations', 'Emily Watson', 1950000, 'OPS-600');
INSERT INTO accounts VALUES (1, 1001, 'Cash-Main', 'Asset', 'USD', 158340.25, '2015-01-10'), (2, 1002, 'Operating Account-CNY', 'Asset', 'CNY', 986500.00, '2016-03-22'), (3, 2001, 'Accounts Payable', 'Liability', 'USD', 76230.50, '2015-01-10'), (4, 2002, 'Accrued Expenses', 'Liability', 'CNY', 24500.00, '2017-08-01'), (5, 5001, 'Office Supplies Expense', 'Expense', 'USD', 12400.00, '2015-02-15'), (6, 5002, 'Travel Expense', 'Expense', 'USD', 8600.00, '2015-02-15'), (7, 4001, 'Product Revenue', 'Revenue', 'CNY', 1250000.00, '2015-01-10'), (8, 5003, 'Software Subscription Expense', 'Expense', 'USD', 5200.00, '2019-06-18');
INSERT INTO vendors VALUES (1, 'Apex Office Supplies', 'USA', 'Net 30', 20000.00, 'ap@apexoffice.com'), (2, 'BrightCloud Software', 'USA', 'Net 45', 80000.00, 'billing@brightcloud.io'), (3, 'Hanzhou Trading Co.', 'China', 'Net 60', 150000.00, 'sales@hanzhou.cn'), (4, 'Northstar Logistics', 'USA', 'Net 30', 30000.00, 'ar@northstar-log.com'), (5, 'Sakura Components', 'Japan', 'Net 45', 200000.00, 'export@sakura-comp.jp'), (6, 'Greenfield Catering', 'USA', 'Net 15', 10000.00, 'orders@gfcatering.com'), (7, 'Medisys Equipment', 'Germany', 'Net 60', 100000.00, 'support@medisys.de'), (8, 'BlueOcean Media', 'UK', 'Net 30', 40000.00, 'finance@blueocean.co.uk'), (9, 'TechParts Solutions', 'Taiwan', 'Net 45', 120000.00, 'sales@techparts.tw'), (10, 'Summit Travel Services', 'USA', 'Net 15', 15000.00, 'book@summittravel.com');
INSERT INTO invoices VALUES (1, 1, 5, 'INV-2022-0311', '2022-02-14', '2022-03-16', 1245.50, 'Paid'), (2, 3, 2, 'HT-2022-0908', '2022-05-20', '2022-07-19', 45800.00, 'Paid'), (3, 2, 8, 'BC-2022-1122', '2022-08-01', '2022-09-15', 9600.00, 'Paid'), (4, 4, 6, 'NS-2023-0217', '2023-01-12', '2023-02-11', 3240.00, 'Paid'), (5, 5, 2, 'SK-2023-0455', '2023-04-18', '2023-06-02', 87300.00, 'Paid'), (6, 6, 5, 'GF-2023-0731', '2023-07-05', '2023-07-20', 890.00, 'Paid'), (7, 7, 2, 'MS-2023-1108', '2023-10-22', '2023-12-21', 15600.00, 'Paid'), (8, 8, 5, 'BO-2024-0119', '2024-01-08', '2024-02-07', 4200.00, 'Paid'), (9, 9, 2, 'TP-2024-0527', '2024-05-10', '2024-06-24', 22800.00, 'Paid'), (10, 1, 5, 'INV-2024-0930', '2024-09-15', '2024-10-15', 1680.00, 'Paid'), (11, 10, 6, 'ST-2025-0141', '2025-01-20', '2025-02-04', 2450.00, 'Paid'), (12, 2, 8, 'BC-2025-0488', '2025-04-02', '2025-05-17', 10800.00, 'Paid'), (13, 3, 2, 'HT-2025-0802', '2025-08-15', '2025-10-14', 51200.00, 'Paid'), (14, 7, 2, 'MS-2025-1205', '2025-11-30', '2025-12-30', 17400.00, 'Paid'), (15, 4, 6, 'NS-2026-0121', '2026-01-15', '2026-02-14', 3980.00, 'Paid'), (16, 1, 5, 'INV-2026-0304', '2026-03-04', '2026-04-03', 1875.00, 'Paid'), (17, 5, 2, 'SK-2026-0529', '2026-05-12', '2026-06-26', 91500.00, 'Overdue'), (18, 8, 5, 'BO-2026-0915', '2026-09-15', '2026-10-15', 4860.00, 'Overdue'), (19, 10, 6, 'ST-2026-1010', '2026-10-10', '2026-11-05', 2450.00, 'Overdue'), (20, 9, 2, 'TP-2026-1105', '2026-11-05', '2026-12-20', 27800.00, 'Pending');
INSERT INTO payments VALUES (1, 1, 1, '2022-03-10', 1245.50, 'Bank Transfer'), (2, 2, 2, '2022-07-15', 45800.00, 'Bank Transfer'), (3, 3, 1, '2022-09-10', 9600.00, 'Credit Card'), (4, 4, 1, '2023-02-08', 3240.00, 'Bank Transfer'), (5, 5, 2, '2023-05-28', 87300.00, 'Wire'), (6, 6, 1, '2023-07-18', 890.00, 'Corporate Card'), (7, 7, 2, '2023-12-15', 15600.00, 'Wire'), (8, 8, 1, '2024-02-02', 4200.00, 'Bank Transfer'), (9, 9, 2, '2024-06-20', 22800.00, 'Wire'), (10, 10, 1, '2024-10-12', 1680.00, 'Corporate Card'), (11, 11, 1, '2025-01-30', 2450.00, 'Bank Transfer'), (12, 12, 2, '2025-05-12', 10800.00, 'Wire'), (13, 13, 2, '2025-10-10', 51200.00, 'Wire'), (14, 14, 2, '2025-12-28', 17400.00, 'Bank Transfer'), (15, 15, 1, '2026-02-10', 3980.00, 'Bank Transfer'), (16, 16, 1, '2026-03-28', 1875.00, 'Bank Transfer');
INSERT INTO expenses VALUES (1, 2, 'Amanda Blake', '2022-03-18', 'Travel', 1260.00, 'Sarah Thompson'), (2, 3, 'Kevin Zhao', '2022-07-06', 'Training', 890.00, 'David Kim'), (3, 5, 'Rachel Diaz', '2023-01-24', 'Advertising', 4200.00, 'James Rodriguez'), (4, 3, 'Tom Wilson', '2023-05-15', 'Software', 320.00, 'David Kim'), (5, 6, 'Grace Liu', '2023-09-08', 'Facilities', 2100.00, 'Emily Watson'), (6, 1, 'Omar Farouk', '2024-02-19', 'Audit Fee', 5500.00, 'Michael Chen'), (7, 2, 'Amanda Blake', '2024-06-11', 'Client Meals', 640.00, 'Sarah Thompson'), (8, 4, 'Helen Wu', '2024-10-03', 'Recruiting', 1580.00, 'Linda Park'), (9, 3, 'Irene Cruz', '2025-01-16', 'Hardware', 2340.00, 'David Kim'), (10, 5, 'Paul Stein', '2025-05-27', 'Advertising', 3850.00, 'James Rodriguez'), (11, 6, 'Maria Gomez', '2025-08-14', 'Facilities', 1780.00, 'Emily Watson'), (12, 2, 'Jack Turner', '2025-12-09', 'Travel', 1490.00, 'Sarah Thompson'), (13, 1, 'Nina Patel', '2026-02-26', 'Training', 760.00, 'Michael Chen'), (14, 3, 'Leo Mann', '2026-04-22', 'Software', 410.00, 'David Kim'), (15, 5, 'Emma Ross', '2026-06-30', 'Event', 5600.00, 'James Rodriguez'), (16, 6, 'Yuki Tanaka', '2026-09-17', 'Facilities', 920.00, 'Emily Watson');
