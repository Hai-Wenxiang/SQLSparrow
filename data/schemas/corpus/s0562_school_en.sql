-- SQLSparrow schema s0562 · 领域=教务 · naming=en · comments=no
-- 子域=研究生学位论文与答辩管理（导师指导/开题送审/盲审评分/答辩委员会/学位归档）
-- >>> DDL
CREATE TABLE advisors (
    advisor_id INTEGER PRIMARY KEY,
    advisor_name TEXT NOT NULL,
    title TEXT NOT NULL,
    department TEXT NOT NULL,
    mentored_quota INTEGER NOT NULL,
    recent_papers INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    program TEXT NOT NULL,
    department TEXT NOT NULL,
    enroll_year INTEGER NOT NULL,
    advisor_id INTEGER NOT NULL REFERENCES advisors(advisor_id),
    student_status TEXT NOT NULL
);
CREATE TABLE theses (
    thesis_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    thesis_title TEXT NOT NULL,
    thesis_type TEXT NOT NULL,
    proposal_date TEXT NOT NULL,
    submit_date TEXT,
    page_count INTEGER NOT NULL,
    thesis_status TEXT NOT NULL
);
CREATE TABLE reviewers (
    review_id INTEGER PRIMARY KEY,
    thesis_id INTEGER NOT NULL REFERENCES theses(thesis_id),
    reviewer_name TEXT NOT NULL,
    institution TEXT NOT NULL,
    review_score REAL NOT NULL,
    review_result TEXT NOT NULL,
    review_date TEXT NOT NULL
);
CREATE TABLE defenses (
    defense_id INTEGER PRIMARY KEY,
    thesis_id INTEGER NOT NULL REFERENCES theses(thesis_id),
    defense_date TEXT NOT NULL,
    venue TEXT NOT NULL,
    committee_size INTEGER NOT NULL,
    defense_minutes INTEGER NOT NULL,
    defense_result TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO advisors VALUES (1, '陈砚秋', '教授', '计算机学院', 8, 12), (2, '周慕云', '副教授', '计算机学院', 6, 7), (3, '沈疏桐', '教授', '机械学院', 5, 9), (4, '韩青芦', '副教授', '机械学院', 5, 4), (5, '温叙白', '教授', '经济学院', 7, 10), (6, '顾聆西', '助理教授', '经济学院', 4, 3);
INSERT INTO students VALUES (1, '霍青栀', '女', '学术硕士', '计算机学院', 2022, 1, '已毕业'), (2, '庹书羽', '男', '专业硕士', '计算机学院', 2022, 2, '已毕业'), (3, '简知行', '男', '博士', '计算机学院', 2021, 1, '延毕'), (4, '应梨落', '女', '学术硕士', '机械学院', 2023, 3, '在读'), (5, '尉迟拓', '男', '专业硕士', '机械学院', 2022, 4, '已毕业'), (6, '乐正绥', '女', '学术硕士', '经济学院', 2022, 5, '已毕业'), (7, '官沛岚', '男', '专业硕士', '经济学院', 2023, 6, '在读'), (8, '宓听澜', '女', '学术硕士', '计算机学院', 2023, 2, '在读'), (9, '越青岑', '男', '专业硕士', '机械学院', 2023, 3, '退学'), (10, '靳望舒', '女', '学术硕士', '经济学院', 2024, 5, '在读');
INSERT INTO theses VALUES (1, 1, '基于图神经网络的代码缺陷检测', '硕士学位论文', '2022-11-08', '2025-03-10', 86, '归档'), (2, 2, '车联网边缘计算任务调度优化', '专业硕士报告', '2022-12-15', '2025-04-02', 74, '归档'), (3, 3, '大模型推理显存压缩关键技术研究', '博士学位论文', '2022-10-20', '2026-03-18', 152, '盲审中'), (4, 4, '柔性机构动力学仿真与拓扑优化', '硕士学位论文', '2023-11-30', NULL, 40, '撰写中'), (5, 5, '数控机床主轴热误差补偿方法', '专业硕士报告', '2022-12-06', '2024-12-20', 81, '归档'), (6, 6, '供应链金融信用风险评估模型', '硕士学位论文', '2022-11-12', '2024-11-28', 78, '归档'), (7, 7, '直播电商动态定价策略研究', '专业硕士报告', '2023-12-01', '2026-04-15', 69, '盲审中'), (8, 8, '多模态社交媒体谣言检测', '硕士学位论文', '2023-11-25', '2026-03-30', 88, '修改中'), (9, 10, '数字普惠金融县域测度研究', '硕士学位论文', '2025-12-10', NULL, 32, '撰写中');
INSERT INTO reviewers VALUES (1, 1, '秦望津', '东南大学', 88.0, '同意答辩', '2025-04-05'), (2, 1, '康雪崖', '南京航空航天大学', 91.0, '同意答辩', '2025-04-09'), (3, 2, '桂行舟', '合肥工业大学', 85.0, '同意答辩', '2025-04-18'), (4, 2, '宋知遥', '浙江工业大学', 79.0, '修改后答辩', '2025-04-22'), (5, 3, '闻嘉树', '浙江大学', 87.0, '同意答辩', '2026-04-02'), (6, 3, '糜砚冰', '华中科技大学', 90.0, '同意答辩', '2026-04-06'), (7, 3, '童松龄', '国防科技大学', 78.0, '修改后答辩', '2026-04-11'), (8, 5, '柴泊宁', '上海大学', 82.0, '同意答辩', '2025-01-06'), (9, 5, '富青山', '江苏大学', 76.0, '修改后答辩', '2025-01-10'), (10, 6, '祁鹿鸣', '上海财经大学', 89.0, '同意答辩', '2024-12-05'), (11, 6, '臧雨时', '中南财经政法大学', 92.0, '同意答辩', '2024-12-08'), (12, 7, '权君毅', '江西财经大学', 71.0, '修改后答辩', '2026-05-03'), (13, 7, '池向北', '南京财经大学', 83.0, '同意答辩', '2026-05-07'), (14, 8, '蒲乐川', '复旦大学', 68.0, '不同意答辩', '2026-04-10'), (15, 8, '栾晓雾', '苏州大学', 74.0, '修改后答辩', '2026-04-14');
INSERT INTO defenses VALUES (1, 1, '2025-05-16', '逸夫楼A302', 5, 40, '通过'), (2, 2, '2025-05-23', '逸夫楼A302', 5, 45, '通过'), (3, 5, '2025-03-14', '机械馆201', 5, 50, '未通过'), (4, 5, '2025-04-11', '机械馆201', 5, 45, '修改后通过'), (5, 6, '2024-12-19', '明德楼报告厅', 7, 45, '通过');
