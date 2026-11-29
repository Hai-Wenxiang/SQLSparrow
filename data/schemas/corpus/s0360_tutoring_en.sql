-- SQLSparrow schema s0360 · 领域=教培 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE training_centers (
    center_id INTEGER PRIMARY KEY,               -- 中心编号
    center_name TEXT NOT NULL,                   -- 中心名称
    city TEXT NOT NULL,                          -- 所在城市
    monthly_rent REAL NOT NULL,                  -- 月租金（元）
    opened_date TEXT NOT NULL                    -- 开业日期 YYYY-MM-DD
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,              -- 教师编号
    teacher_name TEXT NOT NULL,                  -- 教师姓名
    center_id INTEGER NOT NULL REFERENCES training_centers(center_id),
    subject TEXT NOT NULL,                       -- 主授科目
    teacher_level TEXT NOT NULL,                 -- 教师等级：初级/中级/高级/首席
    base_salary REAL NOT NULL,                   -- 基本月薪（元）
    hire_date TEXT NOT NULL                      -- 入职日期
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,                -- 班课编号
    class_name TEXT NOT NULL,                    -- 班课名称
    subject TEXT NOT NULL,                       -- 科目
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    center_id INTEGER NOT NULL REFERENCES training_centers(center_id),
    student_count INTEGER NOT NULL,              -- 在读学员数
    session_fee REAL NOT NULL                    -- 单次课费（元/人次）
);
CREATE TABLE sessions (
    session_id INTEGER PRIMARY KEY,              -- 授课记录编号
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    session_date TEXT NOT NULL,                  -- 上课日期
    hours REAL NOT NULL,                         -- 授课时长（小时）
    session_type TEXT NOT NULL                   -- 课型：正课/补课/试听/代课
);
CREATE TABLE rate_history (
    rate_id INTEGER PRIMARY KEY,                 -- 调薪记录编号
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    effective_date TEXT NOT NULL,                -- 生效日期
    hourly_rate REAL NOT NULL                    -- 课时单价（元/小时）
);
CREATE TABLE payroll (
    payroll_id INTEGER PRIMARY KEY,              -- 工资条编号
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    pay_month TEXT NOT NULL,                     -- 结算月份 YYYY-MM
    teaching_hours REAL NOT NULL,                -- 当月授课课时
    hour_pay REAL NOT NULL,                      -- 课时工资（元）
    bonus REAL NOT NULL DEFAULT 0,               -- 奖金（元）
    deduction REAL NOT NULL DEFAULT 0,           -- 扣款（元）
    net_pay REAL NOT NULL                        -- 实发工资（元）
);
CREATE TABLE leave_records (
    leave_id INTEGER PRIMARY KEY,                -- 请假记录编号
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    leave_date TEXT NOT NULL,                    -- 请假日期
    leave_type TEXT NOT NULL,                    -- 类型：事假/病假/调休
    covered_by TEXT,                             -- 代课教师姓名
    deducted_amount REAL NOT NULL DEFAULT 0      -- 扣款金额（元）
);
CREATE TABLE class_evaluations (
    eval_id INTEGER PRIMARY KEY,                 -- 评教记录编号
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    eval_date TEXT NOT NULL,                     -- 评教日期
    satisfaction_score REAL NOT NULL             -- 满意度评分（1~5 分）
);
CREATE TABLE pay_adjustments (
    adj_id INTEGER PRIMARY KEY,                  -- 调整项编号
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    adj_month TEXT NOT NULL,                     -- 归属月份 YYYY-MM
    adj_type TEXT NOT NULL,                      -- 类型：全勤奖/超课时津贴/续费奖励/绩效扣款/节日福利/代课补贴
    amount REAL NOT NULL                         -- 金额（元）
);
-- >>> SEEDS
INSERT INTO training_centers VALUES (1, '优学一对一·武林中心', '杭州', 58000.00, '2022-02-18'), (2, '优学一对一·黄龙中心', '杭州', 46000.00, '2022-11-09'), (3, '优学一对一·人民广场中心', '上海', 72000.00, '2023-05-20'), (4, '优学一对一·新街口中心', '南京', 39000.00, '2024-08-16'), (5, '优学一对一·鄞州中心', '宁波', 32000.00, '2026-01-10');
INSERT INTO teachers VALUES (1, '程国栋', 1, '高中数学', '首席教师', 14000.00, '2022-03-01'), (2, '厉文静', 1, '初中英语', '高级教师', 11000.00, '2022-05-16'), (3, '翟鸿飞', 2, '高中物理', '高级教师', 11500.00, '2022-12-01'), (4, '缪斯羽', 2, '初中语文', '中级教师', 9000.00, '2023-04-10'), (5, '桂向阳', 3, '高中化学', '首席教师', 13800.00, '2023-07-25'), (6, '闻静', 3, '初中数学', '中级教师', 8800.00, '2024-02-19'), (7, '曾繁星', 4, '高中英语', '高级教师', 10800.00, '2024-09-05'), (8, '莫晓岚', 4, '初中科学', '中级教师', 8600.00, '2025-03-22'), (9, '全志刚', 5, '高中数学', '高级教师', 11200.00, '2026-02-02'), (10, '郁雨薇', 5, '初中英语', '初级教师', 7800.00, '2026-06-15');
INSERT INTO classes VALUES (1, '高三数学一对一提分课', '数学', 1, 1, 12, 480.00), (2, '初三英语专项突破班', '英语', 2, 1, 9, 380.00), (3, '高二物理竞赛辅导课', '物理', 3, 2, 6, 520.00), (4, '初一语文阅读写作课', '语文', 4, 2, 10, 350.00), (5, '高三化学冲刺课', '化学', 5, 3, 11, 500.00), (6, '初二数学培优课', '数学', 6, 3, 13, 360.00), (7, '高三英语托福衔接课', '英语', 7, 4, 8, 420.00), (8, '科学实验探究课', '科学', 8, 4, 7, 340.00);
INSERT INTO sessions VALUES (1, 1, 1, '2025-03-08', 2.0, '正课'), (2, 1, 1, '2025-03-15', 2.0, '正课'), (3, 2, 2, '2025-04-12', 1.5, '正课'), (4, 3, 3, '2025-05-10', 2.5, '正课'), (5, 4, 4, '2025-06-07', 2.0, '正课'), (6, 5, 5, '2025-07-05', 2.0, '正课'), (7, 6, 6, '2025-08-16', 2.0, '补课'), (8, 7, 7, '2025-09-13', 2.0, '试听'), (9, 8, 8, '2025-10-18', 2.0, '正课'), (10, 1, 1, '2025-11-08', 2.0, '正课'), (11, 2, 1, '2025-12-06', 1.5, '代课'), (12, 5, 5, '2026-01-10', 2.0, '正课'), (13, 6, 6, '2026-02-14', 2.0, '正课'), (14, 3, 3, '2026-03-14', 2.5, '正课'), (15, 4, 4, '2026-04-11', 2.0, '补课'), (16, 7, 7, '2026-05-09', 2.0, '正课'), (17, 5, 5, '2026-06-13', 2.0, '正课'), (18, 8, 8, '2026-06-20', 2.0, '正课');
INSERT INTO rate_history VALUES (1, 1, '2022-03-01', 260.00), (2, 1, '2024-04-01', 300.00), (3, 1, '2026-03-01', 340.00), (4, 2, '2022-05-16', 210.00), (5, 2, '2025-06-01', 240.00), (6, 5, '2023-07-25', 290.00);
INSERT INTO payroll VALUES (1, 1, '2025-09', 46.0, 13800.00, 2000.00, 0.00, 15800.00), (2, 2, '2025-09', 38.0, 9120.00, 1200.00, 300.00, 10020.00), (3, 3, '2025-10', 42.0, 12180.00, 1500.00, 0.00, 13680.00), (4, 4, '2025-10', 30.0, 6900.00, 800.00, 200.00, 7500.00), (5, 5, '2025-11', 44.0, 12760.00, 1800.00, 0.00, 14560.00), (6, 6, '2025-11', 26.0, 5980.00, 600.00, 0.00, 6580.00), (7, 1, '2025-12', 40.0, 12000.00, 1500.00, 500.00, 13000.00), (8, 7, '2026-01', 36.0, 9000.00, 1000.00, 0.00, 10000.00), (9, 8, '2026-01', 22.0, 4840.00, 500.00, 100.00, 5240.00), (10, 9, '2026-02', 30.0, 7800.00, 900.00, 0.00, 8700.00), (11, 10, '2026-03', 18.0, 3960.00, 400.00, 150.00, 4210.00), (12, 5, '2026-04', 38.0, 11020.00, 1400.00, 0.00, 12420.00), (13, 1, '2026-05', 44.0, 14960.00, 1000.00, 0.00, 15960.00);
INSERT INTO leave_records VALUES (1, 2, '2025-10-18', '病假', '翟鸿飞', 380.00), (2, 4, '2025-11-22', '事假', '闻静', 450.00), (3, 6, '2026-01-17', '病假', '程国栋', 380.00), (4, 8, '2026-03-21', '调休', '曾繁星', 0.00), (5, 9, '2026-04-18', '病假', '郁雨薇', 520.00), (6, 3, '2026-05-16', '事假', '桂向阳', 600.00);
INSERT INTO class_evaluations VALUES (1, 1, 1, '2025-04-05', 4.8), (2, 2, 2, '2025-05-10', 4.5), (3, 3, 3, '2025-06-15', 4.2), (4, 4, 4, '2025-07-20', 3.9), (5, 5, 5, '2025-08-24', 4.7), (6, 6, 6, '2025-12-20', 4.0), (7, 7, 7, '2026-02-28', 4.6), (8, 3, 3, '2026-04-18', 4.4);
INSERT INTO pay_adjustments VALUES (1, 1, '2025-09', '全勤奖', 500.00), (2, 3, '2025-10', '超课时津贴', 900.00), (3, 5, '2025-11', '续费奖励', 3000.00), (4, 6, '2025-11', '绩效扣款', 300.00), (5, 7, '2026-01', '节日福利', 600.00), (6, 9, '2026-02', '代课补贴', 800.00);
