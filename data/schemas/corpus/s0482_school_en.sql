-- SQLSparrow schema s0482 · 领域=教务 · naming=en · comments=no
-- 子域=学生体质健康测试管理
-- >>> DDL
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    grade TEXT NOT NULL,
    class_name TEXT NOT NULL,
    head_teacher TEXT NOT NULL,
    student_count INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    height_cm REAL NOT NULL,
    weight_kg REAL NOT NULL
);
CREATE TABLE test_items (
    item_id INTEGER PRIMARY KEY,
    item_name TEXT NOT NULL,
    unit TEXT NOT NULL,
    full_score INTEGER NOT NULL,
    pass_line INTEGER NOT NULL
);
CREATE TABLE test_batches (
    batch_id INTEGER PRIMARY KEY,
    batch_name TEXT NOT NULL,
    test_year INTEGER NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    planned_count INTEGER NOT NULL,
    batch_status TEXT NOT NULL
);
CREATE TABLE test_scores (
    score_id INTEGER PRIMARY KEY,
    batch_id INTEGER NOT NULL REFERENCES test_batches(batch_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    item_id INTEGER NOT NULL REFERENCES test_items(item_id),
    score_value REAL NOT NULL,
    score_level TEXT NOT NULL,
    test_date TEXT NOT NULL
);
CREATE TABLE retest_records (
    retest_id INTEGER PRIMARY KEY,
    score_id INTEGER NOT NULL REFERENCES test_scores(score_id),
    apply_date TEXT NOT NULL,
    retest_date TEXT,
    retest_score REAL,
    retest_status TEXT NOT NULL,
    apply_reason TEXT NOT NULL
);
CREATE TABLE exemption_records (
    exemption_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    batch_id INTEGER NOT NULL REFERENCES test_batches(batch_id),
    exemption_reason TEXT NOT NULL,
    apply_date TEXT NOT NULL,
    review_status TEXT NOT NULL
);
CREATE TABLE score_alerts (
    alert_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    batch_id INTEGER NOT NULL REFERENCES test_batches(batch_id),
    alert_type TEXT NOT NULL,
    alert_score REAL NOT NULL,
    issue_date TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO classes VALUES (1, '初一', '初一(1)班', '韩雪梅', 46), (2, '初一', '初一(2)班', '范立群', 45), (3, '初二', '初二(3)班', '聂海峰', 47), (4, '初二', '初二(4)班', '穆彤', 44), (5, '初三', '初三(2)班', '翟鸿飞', 45), (6, '初三', '初三(5)班', '康雅芝', 43);
INSERT INTO students VALUES (1, 1, '陈至远', '男', '2011-04-18', 168.5, 58.2), (2, 1, '刘一诺', '女', '2011-09-02', 158.0, 46.5), (3, 1, '张梓萱', '女', '2011-12-11', 156.5, 44.8), (4, 2, '杨浩宇', '男', '2011-06-25', 170.0, 63.4), (5, 2, '黄诗涵', '女', '2011-11-19', 159.0, 48.9), (6, 2, '吴子墨', '男', '2010-07-30', 172.5, 70.6), (7, 3, '赵启铭', '男', '2010-03-22', 175.0, 66.1), (8, 3, '周依娜', '女', '2010-08-17', 162.0, 52.3), (9, 3, '徐晨曦', '女', '2010-10-05', 160.5, 50.2), (10, 4, '孙浩然', '男', '2010-05-09', 176.0, 74.8), (11, 4, '马嘉禾', '女', '2010-01-27', 163.0, 55.6), (12, 4, '朱雨桐', '女', '2010-12-14', 161.0, 49.7), (13, 5, '胡俊熙', '男', '2009-09-21', 178.5, 72.3), (14, 5, '郭沁瑶', '女', '2009-11-08', 164.5, 54.1), (15, 5, '林正阳', '男', '2009-04-16', 174.0, 68.9), (16, 6, '何欣怡', '女', '2009-06-28', 165.0, 51.8), (17, 6, '高天佑', '男', '2009-02-11', 180.0, 85.4), (18, 6, '罗一鸣', '男', '2009-10-03', 177.0, 65.2);
INSERT INTO test_items VALUES (1, '肺活量', '毫升', 100, 60), (2, '50米跑', '秒', 100, 60), (3, '坐位体前屈', '厘米', 100, 60), (4, '一分钟跳绳', '次', 100, 60), (5, '立定跳远', '厘米', 100, 60), (6, '一分钟仰卧起坐', '次', 100, 60), (7, '1000米跑', '秒', 100, 60), (8, '800米跑', '秒', 100, 60);
INSERT INTO test_batches VALUES (1, '2022年秋季体测', 2022, '2022-10-17', '2022-10-28', 270, '已结束'), (2, '2023年秋季体测', 2023, '2023-10-16', '2023-10-27', 268, '已结束'), (3, '2024年秋季体测', 2024, '2024-10-21', '2024-11-01', 272, '已结束'), (4, '2025年秋季体测', 2025, '2025-10-20', '2025-10-31', 271, '已结束'), (5, '2026年秋季体测', 2026, '2026-10-19', '2026-10-30', 273, '进行中');
INSERT INTO test_scores VALUES (1, 3, 1, 1, 86.0, '优秀', '2024-10-22'), (2, 3, 2, 4, 72.0, '及格', '2024-10-22'), (3, 3, 6, 7, 64.0, '及格', '2024-10-23'), (4, 3, 17, 1, 55.0, '不及格', '2024-10-23'), (5, 4, 10, 7, 88.0, '优秀', '2025-10-21'), (6, 4, 11, 3, 78.0, '良好', '2025-10-21'), (7, 4, 17, 2, 58.0, '不及格', '2025-10-22'), (8, 4, 14, 4, 95.0, '优秀', '2025-10-22'), (9, 4, 3, 5, 66.0, '及格', '2025-10-23'), (10, 4, 12, 1, 47.0, '不及格', '2025-10-23'), (11, 4, 13, 6, 82.0, '良好', '2025-10-24'), (12, 5, 1, 1, 90.0, '优秀', '2026-10-20'), (13, 5, 2, 4, 75.0, '良好', '2026-10-20'), (14, 5, 7, 7, 91.0, '优秀', '2026-10-21'), (15, 5, 8, 3, 70.0, '及格', '2026-10-21'), (16, 5, 17, 1, 62.0, '及格', '2026-10-22'), (17, 5, 9, 5, 59.0, '不及格', '2026-10-22'), (18, 5, 15, 2, 84.0, '优秀', '2026-10-23'), (19, 5, 16, 6, 68.0, '及格', '2026-10-23'), (20, 2, 6, 7, 60.0, '及格', '2023-10-19');
INSERT INTO retest_records VALUES (1, 4, '2024-11-04', '2024-11-15', 66.0, '已完成', '成绩异议'), (2, 10, '2025-11-05', '2025-11-18', 58.0, '已完成', '伤病缓测'), (3, 17, '2026-11-02', '2026-11-13', NULL, '已安排', '成绩异议'), (4, 7, '2025-11-05', '2025-11-18', 63.0, '已完成', '成绩异议'), (5, 3, '2024-11-06', NULL, NULL, '已取消', '伤病缓测'), (6, 19, '2026-11-05', NULL, NULL, '待审核', '伤病缓测'), (7, 9, '2026-11-06', NULL, NULL, '待审核', '成绩异议'), (8, 6, '2025-11-07', NULL, NULL, '已取消', '成绩异议');
INSERT INTO exemption_records VALUES (1, 9, 4, '伤病免测', '2025-10-13', '已通过'), (2, 18, 5, '残疾免测', '2026-10-12', '已通过'), (3, 5, 3, '伤病免测', '2024-10-14', '已通过'), (4, 12, 5, '特批缓测', '2026-10-15', '待审批'), (5, 17, 4, '伤病免测', '2025-10-13', '已驳回'), (6, 2, 1, '伤病免测', '2022-10-10', '已通过');
INSERT INTO score_alerts VALUES (1, 17, 3, 'BMI超标', 28.6, '2024-11-01', '已通知家长'), (2, 17, 4, '总分不达标', 58.0, '2025-11-10', '已复核'), (3, 10, 4, '单项不及格', 88.0, '2025-11-10', '已通知家长'), (4, 12, 4, '单项不及格', 47.0, '2025-11-10', '未处理'), (5, 9, 5, '单项不及格', 59.0, '2026-11-02', '未处理'), (6, 2, 3, '总分不达标', 72.0, '2024-11-01', '已复核'), (7, 17, 5, 'BMI超标', 27.9, '2026-11-02', '已通知家长'), (8, 5, 1, '单项不及格', 52.0, '2022-11-05', '已复核');
