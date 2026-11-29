-- SQLSparrow schema s0582 · 领域=教务 · naming=en · comments=no
-- 子域：新高考走班选课管理
-- >>> DDL
CREATE TABLE subjects (
    subject_id INTEGER PRIMARY KEY,
    subject_name TEXT NOT NULL,
    subject_type TEXT NOT NULL,
    weekly_hours REAL NOT NULL,
    need_lab INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    title TEXT NOT NULL,
    subject_id INTEGER NOT NULL REFERENCES subjects(subject_id),
    hire_year INTEGER NOT NULL
);
CREATE TABLE classrooms (
    classroom_id INTEGER PRIMARY KEY,
    room_no TEXT NOT NULL,
    building TEXT NOT NULL,
    floor INTEGER NOT NULL,
    capacity INTEGER NOT NULL,
    room_type TEXT NOT NULL
);
CREATE TABLE admin_classes (
    admin_class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    grade TEXT NOT NULL,
    homeroom_teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    student_count INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    admin_class_id INTEGER NOT NULL REFERENCES admin_classes(admin_class_id),
    enrollment_year INTEGER NOT NULL
);
CREATE TABLE teaching_classes (
    teaching_class_id INTEGER PRIMARY KEY,
    subject_id INTEGER NOT NULL REFERENCES subjects(subject_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    classroom_id INTEGER NOT NULL REFERENCES classrooms(classroom_id),
    class_label TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    term TEXT NOT NULL
);
CREATE TABLE elective_selections (
    selection_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    subject_id INTEGER NOT NULL REFERENCES subjects(subject_id),
    term TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    selection_status TEXT NOT NULL
);
CREATE TABLE class_enrollments (
    enrollment_id INTEGER PRIMARY KEY,
    teaching_class_id INTEGER NOT NULL REFERENCES teaching_classes(teaching_class_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    seat_no INTEGER NOT NULL,
    enroll_date TEXT NOT NULL
);
CREATE TABLE timetable_slots (
    slot_id INTEGER PRIMARY KEY,
    teaching_class_id INTEGER NOT NULL REFERENCES teaching_classes(teaching_class_id),
    weekday INTEGER NOT NULL,
    period INTEGER NOT NULL
);
CREATE TABLE exams (
    exam_id INTEGER PRIMARY KEY,
    exam_name TEXT NOT NULL,
    term TEXT NOT NULL,
    exam_date TEXT NOT NULL
);
CREATE TABLE exam_scores (
    score_id INTEGER PRIMARY KEY,
    exam_id INTEGER NOT NULL REFERENCES exams(exam_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    subject_id INTEGER NOT NULL REFERENCES subjects(subject_id),
    score REAL NOT NULL
);
CREATE TABLE course_evaluations (
    evaluation_id INTEGER PRIMARY KEY,
    teaching_class_id INTEGER NOT NULL REFERENCES teaching_classes(teaching_class_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    rating REAL NOT NULL,
    eval_date TEXT NOT NULL
);
CREATE TABLE classroom_bookings (
    booking_id INTEGER PRIMARY KEY,
    classroom_id INTEGER NOT NULL REFERENCES classrooms(classroom_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    purpose TEXT NOT NULL,
    booking_date TEXT NOT NULL,
    booking_status TEXT NOT NULL
);
CREATE TABLE level_transfers (
    transfer_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    from_class_id INTEGER NOT NULL REFERENCES teaching_classes(teaching_class_id),
    to_class_id INTEGER NOT NULL REFERENCES teaching_classes(teaching_class_id),
    apply_date TEXT NOT NULL,
    transfer_reason TEXT NOT NULL,
    transfer_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO subjects VALUES (1, '语文', '必修', 5.0, 0), (2, '数学', '必修', 5.0, 0), (3, '英语', '必修', 5.0, 0), (4, '物理', '选考', 4.0, 1), (5, '化学', '选考', 4.0, 1), (6, '生物', '选考', 4.0, 1), (7, '政治', '选考', 3.0, 0), (8, '历史', '选考', 3.0, 0), (9, '地理', '选考', 3.0, 0);
INSERT INTO teachers VALUES (1, '陈志远', '男', '特级教师', 2, 2008), (2, '林蔚然', '女', '高级教师', 1, 2012), (3, '苏明哲', '男', '高级教师', 3, 2010), (4, '韩雪梅', '女', '一级教师', 4, 2015), (5, '顾长风', '男', '高级教师', 5, 2009), (6, '白若冰', '女', '一级教师', 6, 2017), (7, '侯振宇', '男', '二级教师', 6, 2020), (8, '汪静姝', '女', '高级教师', 7, 2011), (9, '程砚秋', '男', '一级教师', 8, 2014), (10, '于清澜', '女', '高级教师', 9, 2013), (11, '邓海生', '男', '一级教师', 4, 2018), (12, '方语桐', '女', '二级教师', 3, 2021);
INSERT INTO classrooms VALUES (1, '明德楼301', '明德楼', 3, 48, '常规教室'), (2, '明德楼302', '明德楼', 3, 48, '常规教室'), (3, '格物楼101', '格物楼', 1, 40, '实验室'), (4, '格物楼102', '格物楼', 1, 40, '实验室'), (5, '致知楼201', '致知楼', 2, 40, '实验室'), (6, '致知楼202', '致知楼', 2, 40, '实验室'), (7, '生生楼105', '生生楼', 1, 40, '实验室'), (8, '明德楼105', '明德楼', 1, 60, '多功能厅'), (9, '明德楼201', '明德楼', 2, 44, '常规教室'), (10, '明德楼202', '明德楼', 2, 44, '常规教室');
INSERT INTO admin_classes VALUES (1, '高一(1)班', '高一', 4, 46), (2, '高一(2)班', '高一', 12, 45), (3, '高二(1)班', '高二', 1, 44), (4, '高二(2)班', '高二', 6, 43), (5, '高三(1)班', '高三', 2, 42), (6, '高三(2)班', '高三', 3, 43);
INSERT INTO students VALUES (1, '何嘉树', '男', 1, 2025), (2, '沈知宜', '女', 1, 2025), (3, '段景行', '男', 1, 2025), (4, '柳映雪', '女', 1, 2025), (5, '唐亦风', '男', 2, 2025), (6, '温晚晴', '女', 2, 2025), (7, '岳子豪', '男', 2, 2025), (8, '简安然', '女', 2, 2025), (9, '桂思远', '男', 3, 2024), (10, '阮清越', '女', 3, 2024), (11, '邵沐阳', '男', 3, 2024), (12, '蒋一诺', '女', 3, 2024), (13, '骆天佑', '男', 4, 2024), (14, '米雪晴', '女', 4, 2024), (15, '池骋', '男', 5, 2023), (16, '屠灵犀', '女', 5, 2023), (17, '都若飞', '男', 6, 2023), (18, '甄南絮', '女', 6, 2023);
INSERT INTO teaching_classes VALUES (1, 4, 4, 3, '物理A层班', 40, '2025-2026-2'), (2, 4, 4, 4, '物理B层班', 40, '2025-2026-2'), (3, 5, 5, 5, '化学A层班', 40, '2025-2026-2'), (4, 6, 6, 7, '生物A层班', 40, '2025-2026-2'), (5, 8, 9, 9, '历史A层班', 44, '2025-2026-2'), (6, 9, 10, 10, '地理A层班', 44, '2025-2026-2'), (7, 7, 8, 8, '政治A层班', 60, '2025-2026-2'), (8, 2, 1, 1, '数学竞赛拓展班', 48, '2025-2026-2'), (9, 4, 11, 3, '物理A层班', 40, '2024-2025-2'), (10, 5, 5, 6, '化学A层班', 40, '2024-2025-2'), (11, 3, 12, 2, '英语语法专题班', 48, '2024-2025-2'), (12, 6, 7, 7, '生物B层班', 40, '2024-2025-2');
INSERT INTO elective_selections VALUES (1, 1, 4, '2025-2026-2', '2026-02-23', '已确认'), (2, 1, 5, '2025-2026-2', '2026-02-23', '已确认'), (3, 2, 4, '2025-2026-2', '2026-02-23', '已确认'), (4, 2, 5, '2025-2026-2', '2026-02-24', '已确认'), (5, 3, 4, '2025-2026-2', '2026-02-24', '已确认'), (6, 3, 9, '2025-2026-2', '2026-02-24', '已确认'), (7, 4, 4, '2025-2026-2', '2026-02-25', '已调整'), (8, 4, 5, '2025-2026-2', '2026-02-25', '已确认'), (9, 5, 4, '2025-2026-2', '2026-02-25', '已确认'), (10, 5, 6, '2025-2026-2', '2026-02-26', '已确认'), (11, 6, 5, '2025-2026-2', '2026-02-26', '已放弃'), (12, 6, 6, '2025-2026-2', '2026-02-26', '已确认'), (13, 7, 4, '2025-2026-2', '2026-02-26', '已确认'), (14, 8, 8, '2025-2026-2', '2026-02-27', '已确认'), (15, 9, 5, '2025-2026-2', '2026-02-27', '已确认'), (16, 10, 7, '2025-2026-2', '2026-02-27', '已确认'), (17, 12, 6, '2025-2026-2', '2026-02-28', '已确认'), (18, 13, 4, '2025-2026-2', '2026-02-28', '已确认');
INSERT INTO class_enrollments VALUES (1, 1, 1, 1, '2026-03-01'), (2, 1, 5, 2, '2026-03-01'), (3, 1, 7, 3, '2026-03-01'), (4, 1, 13, 4, '2026-03-02'), (5, 2, 2, 1, '2026-03-01'), (6, 2, 3, 2, '2026-03-01'), (7, 2, 4, 3, '2026-03-02'), (8, 3, 1, 1, '2026-03-01'), (9, 3, 2, 2, '2026-03-01'), (10, 3, 4, 3, '2026-03-01'), (11, 3, 9, 4, '2026-03-02'), (12, 4, 5, 1, '2026-03-02'), (13, 4, 6, 2, '2026-03-02'), (14, 4, 12, 3, '2026-03-05'), (15, 5, 8, 1, '2026-03-03'), (16, 6, 3, 1, '2026-03-03'), (17, 7, 10, 1, '2026-03-03'), (18, 8, 9, 1, '2026-02-20'), (19, 8, 15, 2, '2026-02-20'), (20, 8, 16, 3, '2026-02-21');
INSERT INTO timetable_slots VALUES (1, 1, 2, 3), (2, 1, 4, 1), (3, 2, 2, 4), (4, 2, 4, 2), (5, 3, 1, 5), (6, 3, 3, 6), (7, 4, 3, 2), (8, 4, 5, 4), (9, 5, 5, 1), (10, 6, 5, 2), (11, 7, 1, 7), (12, 8, 5, 3), (13, 9, 2, 3), (14, 10, 3, 5), (15, 11, 4, 8), (16, 12, 2, 6);
INSERT INTO exams VALUES (1, '2025级高一9月摸底考', '2025-2026-1', '2025-09-25'), (2, '高一月考（二）', '2025-2026-1', '2025-11-06'), (3, '高二期中考试（上学期）', '2025-2026-1', '2025-11-12'), (4, '高三第一次质量检测', '2025-2026-1', '2025-12-04'), (5, '高一期末考试', '2025-2026-1', '2026-01-15'), (6, '高二期中考试（下学期）', '2025-2026-2', '2026-04-16'), (7, '高三3月高考模拟', '2025-2026-2', '2026-03-26'), (8, '高一物理学科素养测评', '2025-2026-2', '2026-05-14');
INSERT INTO exam_scores VALUES (1, 6, 9, 2, 88.0), (2, 6, 11, 2, 79.5), (3, 6, 12, 6, 84.0), (4, 6, 14, 2, 82.0), (5, 6, 9, 5, 91.5), (6, 6, 10, 7, 86.0), (7, 4, 16, 4, 90.5), (8, 7, 15, 2, 95.0), (9, 7, 16, 2, 82.5), (10, 7, 17, 4, 88.0), (11, 7, 18, 5, 90.5), (12, 8, 1, 4, 76.0), (13, 8, 5, 4, 88.5), (14, 8, 7, 4, 69.5), (15, 8, 13, 4, 93.0), (16, 5, 1, 2, 90.0), (17, 5, 2, 2, 84.5), (18, 5, 3, 4, 88.0), (19, 5, 4, 5, 76.5), (20, 5, 6, 6, 91.0);
INSERT INTO course_evaluations VALUES (1, 1, 1, 4.8, '2026-04-10'), (2, 1, 5, 4.5, '2026-04-10'), (3, 2, 2, 4.2, '2026-04-11'), (4, 3, 1, 4.6, '2026-04-11'), (5, 3, 6, 3.9, '2026-04-12'), (6, 4, 5, 4.7, '2026-04-12'), (7, 5, 8, 4.9, '2026-04-13'), (8, 6, 3, 4.1, '2026-04-13'), (9, 7, 10, 4.4, '2026-04-14'), (10, 8, 9, 4.0, '2026-04-14'), (11, 8, 15, 3.8, '2026-04-15'), (12, 2, 4, 3.5, '2026-04-15');
INSERT INTO classroom_bookings VALUES (1, 3, 4, '培优辅导', '2022-03-15', '已批准'), (2, 8, 1, '年级会议', '2022-06-20', '已批准'), (3, 5, 5, '社团活动', '2023-04-11', '已批准'), (4, 9, 2, '家长会', '2023-11-24', '已批准'), (5, 7, 6, '培优辅导', '2024-03-19', '已取消'), (6, 1, 11, '社团活动', '2024-10-08', '已批准'), (7, 10, 8, '年级会议', '2025-03-07', '已驳回'), (8, 4, 4, '培优辅导', '2025-12-18', '已批准'), (9, 8, 2, '家长会', '2026-04-17', '待审批'), (10, 3, 5, '社团活动', '2026-05-09', '待审批');
INSERT INTO level_transfers VALUES (1, 4, 2, 1, '2026-03-22', '层级不符', '待审核'), (2, 2, 2, 1, '2026-03-23', '层级不符', '已驳回'), (3, 3, 2, 1, '2026-03-24', '层级不符', '待审核'), (4, 5, 1, 2, '2026-04-01', '课时冲突', '待审核'), (5, 12, 12, 4, '2025-09-05', '层级不符', '已生效'), (6, 1, 1, 2, '2026-04-08', '身体原因', '已驳回'), (7, 7, 1, 2, '2026-04-09', '课时冲突', '待审核'), (8, 13, 1, 2, '2026-04-12', '层级不符', '待审核');
