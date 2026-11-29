-- SQLSparrow schema s0362 · 领域=教培 · naming=en · comments=no
-- >>> DDL
CREATE TABLE studios (
    studio_id INTEGER PRIMARY KEY,
    studio_name TEXT NOT NULL,
    art_category TEXT NOT NULL,
    address TEXT NOT NULL,
    room_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE instructors (
    instructor_id INTEGER PRIMARY KEY,
    instructor_name TEXT NOT NULL,
    studio_id INTEGER NOT NULL REFERENCES studios(studio_id),
    instrument TEXT NOT NULL,
    grade_coaching_fee REAL NOT NULL,
    join_date TEXT NOT NULL
);
CREATE TABLE learners (
    learner_id INTEGER PRIMARY KEY,
    learner_name TEXT NOT NULL,
    age INTEGER NOT NULL,
    studio_id INTEGER NOT NULL REFERENCES studios(studio_id),
    level TEXT NOT NULL,
    monthly_fee REAL NOT NULL,
    start_date TEXT NOT NULL
);
CREATE TABLE exam_records (
    exam_id INTEGER PRIMARY KEY,
    learner_id INTEGER NOT NULL REFERENCES learners(learner_id),
    instructor_id INTEGER NOT NULL REFERENCES instructors(instructor_id),
    exam_level TEXT NOT NULL,
    exam_date TEXT NOT NULL,
    score REAL NOT NULL,
    result TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO studios VALUES (1, '白鹭钢琴艺术中心', '钢琴', '杭州拱墅区莫干山路116号', 6), (2, '青藤美术画室', '美术', '杭州西湖区学院路58号', 4), (3, '云裳舞蹈工作室', '舞蹈', '宁波鄞州区首南中路368号', 3), (4, '筝语国乐馆', '古筝', '苏州姑苏区人民路752号', 3), (5, '声动声乐教室', '声乐', '南京建邺区江东中路313号', 4);
INSERT INTO instructors VALUES (1, '郎静之', 1, '钢琴', 400.00, '2022-02-20'), (2, '文一格', 1, '钢琴', 360.00, '2022-09-10'), (3, '施维', 2, '素描', 260.00, '2023-03-15'), (4, '鲁青瑶', 2, '水彩', 240.00, '2023-09-01'), (5, '武奕辰', 3, '中国舞', 300.00, '2024-04-12'), (6, '岑雨桐', 4, '古筝', 320.00, '2024-08-25'), (7, '米良', 4, '古筝', 300.00, '2025-05-06'), (8, '晏清', 5, '声乐', 340.00, '2025-10-18');
INSERT INTO learners VALUES (1, '齐乐瑶', 8, 1, '初级', 2800.00, '2022-03-05'), (2, '皮浩宇', 10, 1, '中级', 3200.00, '2022-11-20'), (3, '白芷晴', 9, 2, '初级', 2200.00, '2023-04-08'), (4, '浦安琪', 12, 2, '高级', 2600.00, '2023-10-15'), (5, '芮晚晴', 7, 3, '启蒙', 2400.00, '2024-05-18'), (6, '纪星野', 11, 3, '中级', 3000.00, '2024-12-06'), (7, '汲语桐', 9, 4, '初级', 2600.00, '2025-03-22'), (8, '边静好', 13, 4, '高级', 3400.00, '2025-08-30'), (9, '桂秋实', 10, 5, '中级', 2800.00, '2026-02-14'), (10, '简乐怡', 8, 5, '初级', 2400.00, '2026-04-19'), (11, '柏清越', 6, 1, '启蒙', 2400.00, '2026-06-25'), (12, '岳千帆', 12, 2, '中级', 3200.00, '2026-09-13');
INSERT INTO exam_records VALUES (1, 1, 1, '钢琴三级', '2023-01-15', 82.0, '通过'), (2, 1, 1, '钢琴四级', '2023-08-20', 78.5, '通过'), (3, 1, 1, '钢琴五级', '2024-08-18', 74.0, '通过'), (4, 1, 1, '钢琴六级', '2025-08-17', 69.5, '未通过'), (5, 1, 1, '钢琴六级', '2026-08-16', 80.0, '通过'), (6, 3, 3, '素描三级', '2024-02-25', 88.0, '优秀'), (7, 3, 4, '水彩四级', '2025-02-23', 84.0, '通过'), (8, 3, 3, '素描五级', '2026-02-22', 79.5, '通过'), (9, 6, 5, '中国舞四级', '2025-06-14', 90.0, '优秀'), (10, 6, 5, '中国舞五级', '2026-06-13', 86.5, '通过'), (11, 7, 6, '古筝二级', '2025-12-20', 76.0, '通过'), (12, 8, 7, '古筝六级', '2025-12-21', 71.0, '通过'), (13, 8, 6, '古筝七级', '2026-08-15', 68.0, '未通过'), (14, 9, 8, '声乐四级', '2026-09-20', 82.0, '通过');
