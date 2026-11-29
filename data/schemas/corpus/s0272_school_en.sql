-- SQLSparrow schema s0272 · 领域=教务 · naming=en · comments=no
-- 业务子域：学业预警与补考重修管理（学业预警认定/期末考试编排/补考报名/监考排班/重修缴费）
-- >>> DDL
CREATE TABLE colleges (
    college_id INTEGER PRIMARY KEY,
    college_name TEXT NOT NULL,
    building TEXT NOT NULL,
    phone TEXT NOT NULL,
    grad_quota INTEGER NOT NULL
);
CREATE TABLE majors (
    major_id INTEGER PRIMARY KEY,
    college_id INTEGER NOT NULL REFERENCES colleges(college_id),
    major_name TEXT NOT NULL,
    duration_years INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    major_id INTEGER NOT NULL REFERENCES majors(major_id),
    enroll_year INTEGER NOT NULL,
    gpa REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit INTEGER NOT NULL,
    course_type TEXT NOT NULL,
    college_id INTEGER NOT NULL REFERENCES colleges(college_id)
);
CREATE TABLE course_classes (
    class_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    teacher_name TEXT NOT NULL,
    semester TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    enrolled INTEGER NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    class_id INTEGER NOT NULL REFERENCES course_classes(class_id),
    score INTEGER NOT NULL,
    grade_level TEXT NOT NULL
);
CREATE TABLE exam_rounds (
    round_id INTEGER PRIMARY KEY,
    round_name TEXT NOT NULL,
    exam_type TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    fee_per_credit REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE exam_rooms (
    room_id INTEGER PRIMARY KEY,
    room_name TEXT NOT NULL,
    building TEXT NOT NULL,
    seat_count INTEGER NOT NULL,
    has_camera TEXT NOT NULL
);
CREATE TABLE exam_arrangements (
    arrange_id INTEGER PRIMARY KEY,
    round_id INTEGER NOT NULL REFERENCES exam_rounds(round_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    room_id INTEGER NOT NULL REFERENCES exam_rooms(room_id),
    exam_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    invigilator_count INTEGER NOT NULL
);
CREATE TABLE makeup_applications (
    apply_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    round_id INTEGER NOT NULL REFERENCES exam_rounds(round_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    apply_date TEXT NOT NULL,
    fee_paid REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE academic_warnings (
    warning_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    warning_level TEXT NOT NULL,
    reason TEXT NOT NULL,
    semester TEXT NOT NULL,
    notice_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO colleges VALUES (1, '计算机学院', '逸夫楼A座', '0571-88206611', 120), (2, '机械工程学院', '工程馆3栋', '0571-88206622', 90), (3, '经济管理学院', '明德楼', '0571-88206633', 110), (4, '外国语学院', '文科楼B座', '0571-88206644', 60), (5, '数学科学学院', '理科楼', '0571-88206655', 75);
INSERT INTO majors VALUES (1, 1, '计算机科学与技术', 4), (2, 1, '软件工程', 4), (3, 1, '人工智能', 4), (4, 2, '机械设计制造及其自动化', 4), (5, 3, '会计学', 4), (6, 3, '金融学', 4), (7, 4, '英语', 4), (8, 5, '应用统计学', 4);
INSERT INTO students VALUES (1, '陈嘉树', '男', 1, 2022, 3.62, '在读'), (2, '林晚星', '女', 1, 2022, 3.85, '在读'), (3, '赵子墨', '男', 2, 2022, 2.41, '预警观察'), (4, '王一诺', '女', 3, 2023, 3.24, '在读'), (5, '李慕白', '男', 4, 2023, 2.18, '预警观察'), (6, '周予安', '女', 5, 2022, 3.51, '在读'), (7, '吴所谓', '男', 6, 2023, 2.87, '在读'), (8, '郑梧桐', '女', 7, 2023, 3.08, '在读'), (9, '冯北辰', '男', 8, 2024, 1.95, '预警观察'), (10, '褚明月', '女', 8, 2024, 3.33, '在读'), (11, '卫东升', '男', 2, 2024, 2.66, '在读'), (12, '蒋南风', '女', 5, 2024, 3.71, '在读'), (13, '沈知秋', '男', 3, 2024, 2.92, '在读'), (14, '韩雪松', '男', 1, 2024, 3.05, '在读'), (15, '秦立冬', '女', 6, 2025, 2.35, '休学'), (16, '许朝阳', '男', 4, 2021, 2.74, '在读');
INSERT INTO courses VALUES (1, '数据结构', 4, '必修', 1), (2, '操作系统', 4, '必修', 1), (3, '机器学习导论', 3, '选修', 1), (4, '高等数学A(上)', 5, '必修', 5), (5, '机械制图', 3, '必修', 2), (6, '中级财务会计', 4, '必修', 3), (7, '计量经济学', 3, '选修', 3), (8, '高级英语视听说', 2, '必修', 4), (9, '概率论与数理统计', 3, '必修', 5), (10, '线性代数', 3, '必修', 5);
INSERT INTO course_classes VALUES (1, 1, '黄志远', '2024-2025-1', 90, 86), (2, 2, '宋佳明', '2024-2025-1', 80, 75), (3, 4, '钱进', '2024-2025-1', 120, 118), (4, 5, '马立群', '2024-2025-1', 60, 58), (5, 6, '何秀丽', '2024-2025-1', 70, 65), (6, 9, '罗永康', '2024-2025-2', 100, 94), (7, 10, '高文博', '2024-2025-2', 100, 97), (8, 3, '唐睿', '2024-2025-2', 50, 42), (9, 8, '邓丽华', '2024-2025-2', 45, 40), (10, 7, '任建军', '2024-2025-2', 55, 48), (11, 3, '唐睿', '2025-2026-1', 50, 44), (12, 1, '黄志远', '2023-2024-2', 90, 85), (13, 5, '马立群', '2021-2022-1', 60, 57), (14, 5, '马立群', '2021-2022-2', 60, 58);
INSERT INTO enrollments VALUES (1, 1, 1, 91, '优秀'), (2, 2, 1, 88, '良好'), (3, 3, 1, 47, '不及格'), (4, 14, 1, 79, '中等'), (5, 1, 3, 72, '中等'), (6, 3, 3, 38, '不及格'), (7, 4, 3, 84, '良好'), (8, 13, 3, 65, '及格'), (9, 5, 4, 41, '不及格'), (10, 16, 13, 47, '不及格'), (11, 6, 5, 90, '优秀'), (12, 12, 5, 87, '良好'), (13, 7, 10, 55, '不及格'), (14, 15, 10, 52, '不及格'), (15, 9, 6, 44, '不及格'), (16, 10, 6, 81, '良好'), (17, 9, 7, 49, '不及格'), (18, 8, 9, 77, '中等'), (19, 13, 11, 45, '不及格'), (20, 16, 14, 71, '中等');
INSERT INTO exam_rounds VALUES (1, '2024-2025学年第一学期期末', '期末', '2025-01-06', '2025-01-17', 0.00, '已结束'), (2, '2024-2025学年第二学期期末', '期末', '2025-06-23', '2025-07-04', 0.00, '已结束'), (3, '2025年秋季补考', '补考', '2025-08-25', '2025-08-27', 30.00, '已结束'), (4, '2026年春季补考', '补考', '2026-02-28', '2026-03-02', 30.00, '已结束'), (5, '2025-2026学年第一学期期末', '期末', '2026-01-12', '2026-01-23', 0.00, '已结束'), (6, '2026年秋季补考', '补考', '2026-08-24', '2026-08-26', 30.00, '未开始'), (7, '2022年春季补考', '补考', '2022-02-28', '2022-03-02', 30.00, '已结束'), (8, '2024年秋季补考', '补考', '2024-08-26', '2024-08-28', 30.00, '已结束');
INSERT INTO exam_rooms VALUES (1, '逸夫楼A101', '逸夫楼A座', 40, '是'), (2, '逸夫楼A102', '逸夫楼A座', 40, '是'), (3, '工程馆301', '工程馆3栋', 35, '否'), (4, '明德楼201', '明德楼', 45, '是'), (5, '文科楼B305', '文科楼B座', 30, '否'), (6, '理科楼508', '理科楼', 50, '是');
INSERT INTO exam_arrangements VALUES (1, 1, 1, 1, '2025-01-08', '09:00', 120, 2), (2, 1, 2, 2, '2025-01-10', '14:00', 120, 2), (3, 1, 4, 6, '2025-01-09', '09:00', 150, 3), (4, 1, 5, 3, '2025-01-11', '09:00', 120, 2), (5, 2, 9, 6, '2025-06-25', '09:00', 120, 2), (6, 2, 10, 6, '2025-06-27', '09:00', 120, 2), (7, 3, 1, 1, '2025-08-25', '09:00', 120, 2), (8, 3, 4, 4, '2025-08-25', '14:00', 150, 3), (9, 3, 9, 6, '2025-08-26', '09:00', 120, 2), (10, 4, 10, 6, '2026-02-28', '09:00', 120, 2), (11, 5, 6, 4, '2026-01-14', '09:00', 120, 2), (12, 6, 3, 5, '2026-08-24', '09:00', 100, 2), (13, 7, 5, 3, '2022-02-28', '09:00', 120, 2);
INSERT INTO makeup_applications VALUES (1, 3, 3, 1, '2025-07-02', 120.00, '已缴费'), (2, 3, 3, 4, '2025-07-02', 150.00, '已缴费'), (3, 5, 3, 4, '2025-07-03', 150.00, '已缴费'), (4, 9, 4, 9, '2026-01-10', 90.00, '已缴费'), (5, 9, 4, 7, '2026-01-10', 90.00, '已取消'), (6, 7, 4, 10, '2026-01-11', 90.00, '已缴费'), (7, 15, 4, 10, '2026-01-11', 0.00, '待审核'), (8, 13, 6, 3, '2026-07-20', 0.00, '待审核'), (9, 16, 7, 5, '2022-01-20', 90.00, '已缴费');
INSERT INTO academic_warnings VALUES (1, 3, '橙色预警', '累计不及格学分达12', '2024-2025-1', '2025-01-20', '未解除'), (2, 5, '红色预警', '累计不及格学分达18', '2024-2025-1', '2025-01-20', '未解除'), (3, 9, '橙色预警', '单学期不及格学分达6', '2024-2025-2', '2025-07-05', '未解除'), (4, 7, '黄色预警', '多门课程不及格', '2024-2025-2', '2025-07-05', '已解除'), (5, 15, '黄色预警', 'GPA低于2.5', '2024-2025-2', '2025-07-05', '未解除'), (6, 16, '黄色预警', '多门课程不及格', '2021-2022-1', '2022-03-10', '已解除');
