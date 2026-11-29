-- SQLSparrow schema s0065 · 领域=财务 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,
    account_code TEXT NOT NULL,                -- 科目编码
    account_name TEXT NOT NULL,                -- 科目名称
    account_type TEXT NOT NULL,                -- Asset/Liability/Revenue/Expense
    currency TEXT NOT NULL,                    -- 币种
    initial_balance REAL NOT NULL DEFAULT 0,   -- 期初余额
    opened_at TEXT NOT NULL,                   -- 建账日期
    status TEXT NOT NULL                       -- active/closed
);
CREATE TABLE journal_entries (
    entry_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),
    entry_date TEXT NOT NULL,                  -- 记账日期，跨 2022~2026
    debit REAL NOT NULL DEFAULT 0,             -- 借方金额（元）
    credit REAL NOT NULL DEFAULT 0,            -- 贷方金额（元）
    memo TEXT NOT NULL,                        -- 摘要说明
    voucher_no TEXT NOT NULL                   -- 凭证号
);
CREATE TABLE monthly_balances (
    balance_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),
    period TEXT NOT NULL,                      -- 会计期间 YYYY-MM
    opening REAL NOT NULL,                     -- 期初余额
    debit_total REAL NOT NULL,                 -- 当月借方合计
    credit_total REAL NOT NULL,                -- 当月贷方合计
    closing REAL NOT NULL                      -- 期末余额
);
-- >>> SEEDS
INSERT INTO accounts VALUES
(1,'1001','Cash on Hand','Asset','CNY',8000.00,'2021-01-01','active'),
(2,'1002','Bank Deposit - ICBC','Asset','CNY',500000.00,'2021-01-01','active'),
(3,'1122','Accounts Receivable','Asset','CNY',30000.00,'2021-01-01','active'),
(4,'2202','Accounts Payable','Liability','CNY',120000.00,'2021-01-01','active'),
(5,'6001','Sales Revenue','Revenue','CNY',0.00,'2021-01-01','active'),
(6,'6401','Cost of Goods Sold','Expense','CNY',0.00,'2021-01-01','active'),
(7,'6602','Administrative Expense','Expense','CNY',0.00,'2021-01-01','active'),
(8,'2221','Employee Benefits Payable','Liability','CNY',0.00,'2021-01-01','active');
INSERT INTO journal_entries VALUES
(1,5,'2022-03-05',0.00,86000.00,'Product sales to Hengda Trade','V-2022-03-001'),
(2,2,'2022-03-08',86000.00,0.00,'Received from Hengda Trade','V-2022-03-002'),
(3,6,'2022-03-05',52000.00,0.00,'COGS for March batch','V-2022-03-003'),
(4,7,'2022-06-30',18500.00,0.00,'Office rent for H1 2022','V-2022-06-001'),
(5,4,'2022-09-12',0.00,32400.00,'Supplier invoice Mingfa Elec','V-2022-09-001'),
(6,4,'2022-10-15',30000.00,0.00,'Paid Mingfa Elec partial','V-2022-10-001'),
(7,3,'2023-01-18',45000.00,0.00,'Invoice to Lianhe Retail','V-2023-01-001'),
(8,5,'2023-01-18',0.00,45000.00,'Revenue for Lianhe Retail','V-2023-01-002'),
(9,1,'2023-02-02',45000.00,0.00,'Received from Lianhe Retail','V-2023-02-001'),
(10,8,'2023-12-31',0.00,96000.00,'Year-end bonus accrual','V-2023-12-001'),
(11,7,'2023-12-31',96000.00,0.00,'Bonus expense booked','V-2023-12-002'),
(12,5,'2024-05-20',0.00,128000.00,'Channel sales for Q2','V-2024-05-001'),
(13,2,'2024-05-25',120000.00,0.00,'Received Q2 channel payment','V-2024-05-002'),
(14,3,'2024-05-25',8000.00,0.00,'Remaining receivable booked','V-2024-05-003'),
(15,6,'2024-05-20',78000.00,0.00,'COGS for Q2 channel sales','V-2024-05-004'),
(16,4,'2025-04-10',0.00,58600.00,'Equipment purchase payable','V-2025-04-001'),
(17,2,'2025-04-28',58600.00,0.00,'Paid equipment supplier','V-2025-04-002'),
(18,5,'2025-11-11',0.00,156000.00,'Double 11 promotion sales','V-2025-11-001'),
(19,6,'2025-11-11',94000.00,0.00,'COGS for Double 11','V-2025-11-002'),
(20,1,'2026-01-05',24000.00,0.00,'Year-end petty cash top-up','V-2026-01-001');
INSERT INTO monthly_balances VALUES
(1,5,'2022-03',0.00,0.00,86000.00,86000.00),
(2,2,'2022-03',500000.00,86000.00,0.00,586000.00),
(3,6,'2022-03',0.00,52000.00,0.00,52000.00),
(4,7,'2022-06',0.00,18500.00,0.00,18500.00),
(5,4,'2022-09',120000.00,0.00,32400.00,152400.00),
(6,4,'2022-10',152400.00,30000.00,0.00,122400.00),
(7,3,'2023-01',30000.00,45000.00,0.00,75000.00),
(8,5,'2023-01',86000.00,0.00,45000.00,131000.00),
(9,5,'2024-05',131000.00,0.00,128000.00,259000.00),
(10,2,'2025-04',900000.00,58600.00,58600.00,900000.00),
(11,5,'2025-11',259000.00,0.00,156000.00,415000.00),
(12,1,'2026-01',8000.00,24000.00,0.00,32000.00);
