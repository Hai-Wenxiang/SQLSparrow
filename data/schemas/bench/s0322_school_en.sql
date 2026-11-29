-- SQLSparrow BENCH schema s0322 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    major TEXT NOT NULL,
    grade INTEGER NOT NULL,
    class_name TEXT NOT NULL,
    dorm_building TEXT NOT NULL
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    teacher_name TEXT NOT NULL,
    department TEXT NOT NULL,
    title TEXT NOT NULL,
    years_teaching INTEGER NOT NULL
);
CREATE TABLE semesters (
    semester_id INTEGER PRIMARY KEY,
    semester_name TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    total_weeks INTEGER NOT NULL
);
CREATE TABLE clubs (
    club_id INTEGER PRIMARY KEY,
    club_name TEXT NOT NULL,
    category TEXT NOT NULL,
    founded_year INTEGER NOT NULL,
    advisor_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    member_count INTEGER NOT NULL
);
CREATE TABLE club_memberships (
    membership_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES clubs(club_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    join_date TEXT NOT NULL,
    role TEXT NOT NULL,
    contribution_points INTEGER NOT NULL
);
CREATE TABLE activities (
    activity_id INTEGER PRIMARY KEY,
    club_id INTEGER REFERENCES clubs(club_id),
    org_level TEXT NOT NULL,
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    location TEXT NOT NULL,
    activity_date TEXT NOT NULL,
    credit_hours REAL NOT NULL,
    quota INTEGER NOT NULL
);
CREATE TABLE registrations (
    reg_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES activities(activity_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    reg_date TEXT NOT NULL,
    status TEXT NOT NULL,
    audition_score REAL
);
CREATE TABLE attendances (
    attend_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES activities(activity_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    checkin_time TEXT NOT NULL,
    duration_hours REAL NOT NULL
);
CREATE TABLE credit_rules (
    rule_id INTEGER PRIMARY KEY,
    category TEXT NOT NULL,
    hours_per_credit REAL NOT NULL,
    min_hours REAL NOT NULL,
    max_credits_per_semester REAL NOT NULL,
    effective_year INTEGER NOT NULL
);
CREATE TABLE credit_records (
    record_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    activity_id INTEGER NOT NULL REFERENCES activities(activity_id),
    rule_id INTEGER NOT NULL REFERENCES credit_rules(rule_id),
    earned_credits REAL NOT NULL,
    awarded_date TEXT,
    status TEXT NOT NULL
);
CREATE TABLE awards (
    award_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    activity_id INTEGER REFERENCES activities(activity_id),
    award_name TEXT NOT NULL,
    award_level TEXT NOT NULL,
    award_date TEXT NOT NULL,
    bonus REAL NOT NULL
);
CREATE TABLE activity_reviews (
    review_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES activities(activity_id),
    reviewer_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    submit_date TEXT NOT NULL,
    score REAL NOT NULL,
    review_status TEXT NOT NULL
);
CREATE TABLE semester_rankings (
    rank_id INTEGER PRIMARY KEY,
    semester_id INTEGER NOT NULL REFERENCES semesters(semester_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    total_credits REAL NOT NULL,
    rank_no INTEGER NOT NULL
);
CREATE TABLE certificates (
    cert_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    record_id INTEGER NOT NULL REFERENCES credit_records(record_id),
    cert_no TEXT NOT NULL,
    cert_name TEXT NOT NULL,
    credit_value REAL NOT NULL,
    issue_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO students VALUES (1, '陈嘉树', '男', '计算机科学与技术', 2022, '计算机2201班', '紫荆4号楼'), (2, '林知夏', '女', '软件工程', 2022, '软工2202班', '紫荆6号楼'), (3, '周子墨', '男', '数据科学', 2022, '数据2201班', '紫荆4号楼'), (4, '沈亦然', '女', '汉语言文学', 2022, '中文2201班', '牡丹3号楼'), (5, '顾清野', '男', '机械工程', 2023, '机械2301班', '丁香5号楼'), (6, '苏晚晴', '女', '会计学', 2023, '会计2302班', '牡丹2号楼'), (7, '陆之行', '男', '电子信息工程', 2023, '电信2301班', '丁香3号楼'), (8, '江月白', '女', '英语', 2023, '英语2303班', '牡丹5号楼'), (9, '唐未央', '女', '临床医学', 2024, '临床2401班', '玉兰1号楼'), (10, '韩景行', '男', '建筑学', 2024, '建筑2401班', '丁香2号楼'), (11, '方栖鹭', '女', '市场营销', 2025, '市营2501班', '玉兰6号楼'), (12, '郑星阑', '男', '人工智能', 2025, '智能2501班', '紫荆9号楼');
INSERT INTO teachers VALUES (1, '王砚秋', '校团委', '讲师', 6), (2, '李慎行', '学生处', '副教授', 15), (3, '赵清越', '机械学院', '讲师', 4), (4, '钱望舒', '外国语学院', '副教授', 12), (5, '孙鸿飞', '体育部', '教授', 21), (6, '吴静姝', '艺术学院', '讲师', 7), (7, '郑北辰', '计算机学院', '副教授', 14), (8, '冯砚青', '文学院', '讲师', 5);
INSERT INTO semesters VALUES (1, '2022-2023学年第一学期', '2022-09-05', '2023-01-08', 18), (2, '2022-2023学年第二学期', '2023-02-20', '2023-06-25', 18), (3, '2023-2024学年第一学期', '2023-09-04', '2024-01-14', 19), (4, '2023-2024学年第二学期', '2024-02-26', '2024-06-30', 18), (5, '2024-2025学年第一学期', '2024-09-02', '2025-01-12', 19), (6, '2024-2025学年第二学期', '2025-02-24', '2025-06-29', 18), (7, '2025-2026学年第一学期', '2025-09-01', '2026-01-11', 19), (8, '2025-2026学年第二学期', '2026-03-02', '2026-06-28', 18);
INSERT INTO clubs VALUES (1, '星尘天文社', '科技创新', 2015, 7, 86), (2, '未名话剧社', '文化艺术', 2012, 8, 64), (3, '绿荫足球社', '体育运动', 2009, 5, 120), (4, '拾光摄影社', '文化艺术', 2016, 6, 95), (5, '代码开源社区', '科技创新', 2018, 7, 142), (6, '心晴心理社', '学术人文', 2019, 2, 58), (7, '青苗志愿服务队', '志愿公益', 2011, 2, 210), (8, '弦乐室内乐团', '文化艺术', 2014, 6, 42), (9, '辩论协会', '学术人文', 2010, 4, 75), (10, '轮滑极限社', '体育运动', 2017, 5, 68);
INSERT INTO club_memberships VALUES (1, 5, 1, '2022-10-09', '社长', 120), (2, 1, 2, '2022-09-21', '普通成员', 35), (3, 2, 3, '2022-10-15', '部长', 80), (4, 3, 4, '2022-11-02', '普通成员', 30), (5, 5, 5, '2023-03-12', '骨干成员', 70), (6, 7, 6, '2023-04-18', '普通成员', 95), (7, 7, 2, '2023-10-11', '副社长', 150), (8, 9, 8, '2023-11-20', '普通成员', 40), (9, 8, 2, '2024-03-06', '骨干成员', 65), (10, 3, 9, '2024-09-14', '社长', 160), (11, 10, 10, '2024-10-08', '普通成员', 25), (12, 6, 11, '2025-04-16', '普通成员', 20), (13, 5, 12, '2025-09-19', '社长', 130), (14, 8, 12, '2025-10-22', '普通成员', 30), (15, 4, 4, '2023-03-08', '副社长', 110), (16, 9, 3, '2024-03-25', '骨干成员', 75);
INSERT INTO activities VALUES (1, NULL, '校级', '2022迎新晚会', '文艺', '大学生活动中心', '2022-09-28', 3.0, 300), (2, 3, '社团', '绿茵杯秋季联赛', '体育', '东区足球场', '2022-10-22', 6.0, 64), (3, NULL, '院级', '计算机学院代码马拉松', '科创', '工科楼机房', '2022-11-19', 12.0, 40), (4, 7, '社团', '社区敬老院慰问', '志愿', '夕阳红敬老院', '2022-12-04', 8.0, 30), (5, NULL, '校级', '春季校园马拉松', '体育', '校园环道', '2023-04-09', 6.0, 500), (6, 4, '社团', '城市建筑摄影外拍', '文艺', '老城区历史街区', '2023-05-14', 5.0, 25), (7, NULL, '院级', '外语角英语戏剧之夜', '文艺', '外国语学院报告厅', '2023-11-11', 4.0, 80), (8, 9, '社团', '新生辩论邀请赛', '人文', '图书馆报告厅', '2023-12-09', 6.0, 24), (9, 5, '社团', '开源之夏技术分享会', '科创', '工科楼报告厅', '2024-04-20', 4.0, 120), (10, NULL, '校级', '百团大战社团招新', '文艺', '中心广场', '2024-09-07', 2.0, 400), (11, 7, '社团', '义务献血宣传周', '志愿', '校医院广场', '2024-10-13', 10.0, 50), (12, NULL, '院级', '人工智能前沿讲座', '科创', '信息楼学术厅', '2024-11-16', 3.0, 150), (13, 2, '社团', '毕业季话剧公演', '文艺', '大学生剧场', '2025-05-24', 14.0, 35), (14, 7, '社团', '春季义务植树', '志愿', '西郊生态林', '2026-03-12', 6.0, 200), (15, 5, '社团', '黑客松48小时挑战赛', '科创', '工科楼机房', '2026-04-18', 24.0, 48), (16, NULL, '校级', '2026毕业歌会', '文艺', '大学生活动中心', '2026-06-14', 4.0, 350);
INSERT INTO registrations VALUES (1, 2, 3, '2022-10-01', '已通过', 88.0), (2, 1, 1, '2022-09-10', '已通过', NULL), (3, 1, 2, '2022-09-11', '已通过', NULL), (4, 4, 6, '2022-11-20', '已通过', NULL), (5, 5, 3, '2023-03-15', '已通过', NULL), (6, 5, 4, '2023-03-16', '已取消', NULL), (7, 6, 4, '2023-04-28', '已通过', NULL), (8, 8, 8, '2023-11-18', '已通过', 91.0), (9, 8, 1, '2023-11-19', '候补', 84.5), (10, 9, 5, '2024-03-30', '已通过', NULL), (11, 11, 5, '2024-09-28', '已通过', NULL), (12, 11, 7, '2024-09-29', '已取消', NULL), (13, 12, 12, '2024-11-01', '已通过', NULL), (14, 13, 2, '2025-04-06', '已通过', 93.0), (15, 13, 8, '2025-04-07', '已通过', 89.5), (16, 14, 11, '2026-03-01', '已通过', NULL), (17, 14, 9, '2026-03-02', '已通过', NULL), (18, 15, 12, '2026-03-20', '已通过', 95.0), (19, 15, 1, '2026-03-21', '候补', 82.0), (20, 16, 6, '2026-05-20', '已通过', NULL);
INSERT INTO attendances VALUES (1, 1, 1, '2022-09-28 18:42', 3.0), (2, 1, 2, '2022-09-28 18:55', 3.0), (3, 2, 3, '2022-10-22 08:30', 6.5), (4, 4, 6, '2022-12-04 08:12', 8.5), (5, 5, 3, '2023-04-09 07:05', 6.0), (6, 6, 4, '2023-05-14 13:47', 5.5), (7, 8, 8, '2023-12-09 13:20', 6.0), (8, 9, 5, '2024-04-20 14:05', 4.5), (9, 11, 5, '2024-10-13 09:02', 10.5), (10, 12, 12, '2024-11-16 18:31', 3.0), (11, 13, 2, '2025-05-24 18:00', 14.0), (12, 13, 8, '2025-05-24 18:10', 14.0), (13, 14, 11, '2026-03-12 08:44', 6.5), (14, 14, 9, '2026-03-12 08:51', 6.0), (15, 15, 12, '2026-04-18 09:00', 24.0);
INSERT INTO credit_rules VALUES (1, '文艺', 12.0, 6.0, 2.0, 2022), (2, '体育', 16.0, 8.0, 2.0, 2022), (3, '科创', 10.0, 4.0, 3.0, 2022), (4, '志愿', 20.0, 10.0, 2.0, 2022), (5, '人文', 12.0, 6.0, 1.5, 2022), (6, '科创', 8.0, 4.0, 4.0, 2025), (7, '志愿', 18.0, 9.0, 3.0, 2025), (8, '文艺', 10.0, 5.0, 2.5, 2025);
INSERT INTO credit_records VALUES (1, 1, 1, 1, 0.25, '2022-10-09', '已认定'), (2, 2, 1, 1, 0.25, '2022-10-09', '已认定'), (3, 3, 2, 2, 0.41, '2022-11-08', '已认定'), (4, 6, 4, 4, 0.43, '2022-12-20', '已认定'), (5, 3, 5, 2, 0.38, '2023-04-25', '已认定'), (6, 4, 6, 1, 0.00, '2023-06-10', '已驳回'), (7, 8, 8, 5, 0.50, '2023-12-25', '已认定'), (8, 5, 9, 3, 0.45, '2024-05-06', '已认定'), (9, 5, 11, 4, 0.53, '2024-11-08', '已认定'), (10, 12, 12, 3, 0.00, '2024-12-02', '已驳回'), (11, 2, 13, 8, 1.40, '2025-06-16', '已认定'), (12, 8, 13, 8, 1.40, '2025-06-16', '已认定'), (13, 11, 14, 7, 0.36, '2026-03-27', '已认定'), (14, 9, 14, 7, 0.33, '2026-03-27', '已认定'), (15, 12, 15, 6, 3.00, NULL, '待审核'), (16, 6, 16, 8, 0.40, NULL, '待审核');
INSERT INTO awards VALUES (1, 3, 3, '代码马拉松一等奖', '校级', '2022-11-26', 500.00), (2, 4, 6, '摄影外拍优秀作品奖', '院级', '2023-05-30', 200.00), (3, 8, 8, '省高校辩论邀请赛最佳辩手', '省级', '2024-01-06', 800.00), (4, 5, 9, '技术分享优秀志愿者', '院级', '2024-04-28', 150.00), (5, 5, 11, '献血宣传周优秀组织者', '校级', '2024-10-26', 300.00), (6, 2, 13, '毕业季话剧最佳女主角', '校级', '2025-06-08', 600.00), (7, 8, 13, '毕业季话剧最佳男配角', '校级', '2025-06-08', 400.00), (8, 3, 15, '黑客松冠军队队长', '校级', '2026-04-26', 1000.00), (9, 6, 16, '毕业歌会优秀演员', '院级', '2026-06-20', 200.00), (10, 12, 15, '黑客松最佳工程奖', '校级', '2026-04-26', 600.00), (11, 1, NULL, '全国大学生程序设计竞赛亚洲区银奖', '国家级', '2024-06-10', 2000.00), (12, 12, NULL, '全国大学生数学建模竞赛省一等奖', '省级', '2025-11-20', 1000.00);
INSERT INTO activity_reviews VALUES (1, 1, 1, '2022-10-15', 92.0, '合格'), (2, 2, 5, '2022-11-05', 88.0, '合格'), (3, 4, 2, '2022-12-18', 76.0, '合格'), (4, 5, 5, '2023-04-20', 95.0, '合格'), (5, 6, 6, '2023-06-01', 64.0, '不合格'), (6, 8, 4, '2023-12-20', 90.0, '合格'), (7, 9, 7, '2024-05-08', 82.0, '合格'), (8, 11, 2, '2024-10-26', 87.0, '合格'), (9, 14, 2, '2026-03-24', 91.0, '合格'), (10, 15, 5, '2026-05-06', 78.0, '待复评');
INSERT INTO semester_rankings VALUES (1, 1, 1, 0.25, 3), (2, 1, 2, 0.25, 3), (3, 1, 3, 0.40, 2), (4, 1, 4, 0.43, 1), (5, 6, 2, 1.40, 1), (6, 6, 8, 1.40, 1), (7, 8, 11, 0.36, 1), (8, 8, 9, 0.33, 2);
INSERT INTO certificates VALUES (1, 1, 1, 'EC2022-0001', '第二课堂学分认定证明', 0.25, '2022-12-05'), (2, 2, 2, 'EC2022-0002', '第二课堂学分认定证明', 0.25, '2022-12-05'), (3, 3, 3, 'EC2022-0003', '第二课堂学分认定证明', 0.41, '2022-12-05'), (4, 6, 4, 'EC2023-0004', '第二课堂志愿服务证明', 0.43, '2023-01-10'), (5, 3, 5, 'EC2023-0005', '第二课堂学分认定证明', 0.38, '2023-05-12'), (6, 8, 7, 'EC2024-0007', '第二课堂学分认定证明', 0.50, '2024-01-08'), (7, 5, 8, 'EC2024-0008', '第二课堂学分认定证明', 0.45, '2024-05-15'), (8, 5, 9, 'EC2024-0009', '第二课堂志愿服务证明', 0.53, '2024-11-15'), (9, 2, 11, 'EC2025-0010', '第二课堂学分认定证明', 1.40, '2025-06-20'), (10, 8, 12, 'EC2025-0011', '第二课堂学分认定证明', 1.40, '2025-06-20'), (11, 11, 13, 'EC2026-0012', '第二课堂志愿服务证明', 0.36, '2026-04-02'), (12, 9, 14, 'EC2026-0013', '第二课堂志愿服务证明', 0.33, '2026-04-02');
