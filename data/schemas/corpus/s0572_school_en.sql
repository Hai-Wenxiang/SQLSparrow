-- SQLSparrow schema s0572 · 领域=教务 · naming=en · comments=no
-- 子域=本科毕业设计选题管理（课题申报/师生双选/过程检查/答辩安排）
-- >>> DDL
CREATE TABLE topics (
    topic_id INTEGER PRIMARY KEY,
    topic_name TEXT NOT NULL,
    department TEXT NOT NULL,
    supervisor_name TEXT NOT NULL,
    topic_type TEXT NOT NULL,
    quota INTEGER NOT NULL,
    publish_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    major TEXT NOT NULL,
    grade TEXT NOT NULL,
    gpa REAL NOT NULL,
    email TEXT NOT NULL,
    selection_status TEXT NOT NULL
);
CREATE TABLE selections (
    selection_id INTEGER PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES topics(topic_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    apply_date TEXT NOT NULL,
    priority INTEGER NOT NULL,
    progress_stage TEXT,
    midterm_score REAL,
    final_score REAL,
    selection_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO topics VALUES (1, 'Distributed Crawling System for Campus News', 'Computer Science', 'Shen Liwei', 'Engineering Practice', 2, '2022-11-06', 'Closed'), (2, 'Urban PM2.5 Prediction Based on LSTM', 'Environmental Engineering', 'Han Yucheng', 'Algorithm Application', 1, '2023-11-08', 'Closed'), (3, 'Structural Optimization of Foldable Logistics Boxes', 'Industrial Design', 'Tang Ruoqi', 'Product Design', 2, '2024-11-05', 'Closed'), (4, 'Benchmark Design for English Listening Tests', 'Foreign Studies', 'Qu Manman', 'Theoretical Research', 1, '2024-11-12', 'Closed'), (5, 'Library Seat Scheduling Algorithm', 'Computer Science', 'Shen Liwei', 'Algorithm Application', 2, '2024-11-10', 'Full'), (6, 'Rehabilitation Exoskeleton Control', 'Biomedical Engineering', 'Wei Zhuohang', 'Engineering Practice', 1, '2025-11-07', 'Full'), (7, 'Brand Design of Intangible Heritage Lacquerware', 'Art Design', 'Tang Ruoqi', 'Product Design', 2, '2025-11-14', 'Open'), (8, 'Low-Carbon Campus Energy Audit', 'Environmental Engineering', 'Han Yucheng', 'Theoretical Research', 3, '2025-11-18', 'Open'), (9, 'Voice Interaction for Elderly Care Robots', 'Computer Science', 'Wei Zhuohang', 'Engineering Practice', 2, '2026-03-02', 'Open'), (10, 'Cross-Border E-commerce Pricing Strategy', 'International Trade', 'Qu Manman', 'Theoretical Research', 2, '2026-03-09', 'Open');
INSERT INTO students VALUES (1, 'Lin Chaoyang', 'Computer Science', '2021', 3.42, 'lcy2021@stu.edu.cn', 'Assigned'), (2, 'Su Wanyin', 'Computer Science', '2022', 3.85, 'swy2022@stu.edu.cn', 'Assigned'), (3, 'Gu Beichen', 'Environmental Engineering', '2022', 3.10, 'gbc2022@stu.edu.cn', 'Assigned'), (4, 'Fang Yuwei', 'Industrial Design', '2022', 3.66, 'fyw2022@stu.edu.cn', 'Assigned'), (5, 'He Jingzhou', 'Foreign Studies', '2023', 3.21, 'hjz2023@stu.edu.cn', 'Assigned'), (6, 'Xia Qinglan', 'Biomedical Engineering', '2023', 3.74, 'xql2023@stu.edu.cn', 'Assigned'), (7, 'Wen Shuhang', 'Computer Science', '2023', 2.95, 'wsh2023@stu.edu.cn', 'Assigned'), (8, 'Luo Yuntang', 'Art Design', '2023', 3.58, 'lyt2023@stu.edu.cn', 'Assigned'), (9, 'Bai Shuyao', 'Environmental Engineering', '2024', 3.37, 'bsy2024@stu.edu.cn', 'Assigned'), (10, 'Deng Muge', 'International Trade', '2024', 3.02, 'dmg2024@stu.edu.cn', 'Pending'), (11, 'Fu Lingxi', 'Computer Science', '2024', 3.91, 'flx2024@stu.edu.cn', 'Pending'), (12, 'Jiang Hanwen', 'Industrial Design', '2024', 3.28, 'jhw2024@stu.edu.cn', 'Assigned'), (13, 'Pei Zhining', 'Biomedical Engineering', '2024', 3.49, 'pzn2024@stu.edu.cn', 'Assigned'), (14, 'Yan Chuxiao', 'Foreign Studies', '2024', 3.63, 'ycx2024@stu.edu.cn', 'Assigned'), (15, 'Zhou Qianfan', 'International Trade', '2024', 2.88, 'zqf2024@stu.edu.cn', 'Unclassified');
INSERT INTO selections VALUES (1, 1, 1, '2022-11-20', 1, 'Defense', 88, 91, 'Approved'), (2, 1, 7, '2022-11-21', 2, 'Defense', 82, 84, 'Approved'), (3, 2, 3, '2023-11-22', 1, 'Defense', 90, 93, 'Approved'), (4, 3, 4, '2024-11-25', 1, 'Pre-defense', 79, NULL, 'Approved'), (5, 3, 12, '2024-11-26', 2, 'Postponed', 65, NULL, 'Approved'), (6, 4, 5, '2024-11-27', 1, 'Pre-defense', 85, NULL, 'Approved'), (7, 5, 2, '2024-11-28', 1, 'Midterm', 84, NULL, 'Approved'), (8, 5, 11, '2024-11-29', 2, 'Midterm', NULL, NULL, 'Pending'), (9, 5, 14, '2024-11-30', 3, NULL, NULL, NULL, 'Rejected'), (10, 6, 6, '2025-11-17', 1, 'Proposal', NULL, NULL, 'Approved'), (11, 6, 13, '2025-11-18', 2, 'Proposal', NULL, NULL, 'Approved'), (12, 7, 8, '2025-11-24', 1, 'Proposal', NULL, NULL, 'Approved'), (13, 8, 9, '2025-12-01', 1, 'Proposal', NULL, NULL, 'Approved'), (14, 9, 11, '2026-03-15', 1, NULL, NULL, NULL, 'Pending'), (15, 10, 10, '2026-03-18', 2, NULL, NULL, NULL, 'Pending'), (16, 9, 14, '2026-03-16', 2, 'Proposal', NULL, NULL, 'Approved');
