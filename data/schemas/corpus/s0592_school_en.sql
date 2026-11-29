-- SQLSparrow schema s0592 · 领域=教务 · naming=en · comments=no
-- 子域=中小学研学旅行管理（研学基地与课程/批次报备/学生报名缴费/分组带队/安全事件/成果评比）
-- >>> DDL
CREATE TABLE schools (
    school_id INTEGER PRIMARY KEY,
    school_name TEXT NOT NULL,
    district TEXT NOT NULL,
    school_type TEXT NOT NULL,
    student_count INTEGER NOT NULL,
    contact_phone TEXT NOT NULL
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    school_id INTEGER NOT NULL REFERENCES schools(school_id),
    teacher_name TEXT NOT NULL,
    subject TEXT NOT NULL,
    outdoor_cert TEXT NOT NULL,
    phone TEXT NOT NULL
);
CREATE TABLE bases (
    base_id INTEGER PRIMARY KEY,
    base_name TEXT NOT NULL,
    base_type TEXT NOT NULL,
    city TEXT NOT NULL,
    daily_capacity INTEGER NOT NULL,
    ticket_price REAL NOT NULL,
    risk_level TEXT NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    base_id INTEGER NOT NULL REFERENCES bases(base_id),
    course_name TEXT NOT NULL,
    duration_hours REAL NOT NULL,
    target_grade TEXT NOT NULL,
    course_price REAL NOT NULL
);
CREATE TABLE trips (
    trip_id INTEGER PRIMARY KEY,
    school_id INTEGER NOT NULL REFERENCES schools(school_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    trip_date TEXT NOT NULL,
    student_quota INTEGER NOT NULL,
    bus_count INTEGER NOT NULL,
    trip_status TEXT NOT NULL
);
CREATE TABLE enrollments (
    enrollment_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL REFERENCES trips(trip_id),
    student_name TEXT NOT NULL,
    grade_class TEXT NOT NULL,
    guardian_phone TEXT NOT NULL,
    paid INTEGER NOT NULL,
    consent_form TEXT NOT NULL
);
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    enrollment_id INTEGER NOT NULL REFERENCES enrollments(enrollment_id),
    amount REAL NOT NULL,
    pay_date TEXT,
    pay_channel TEXT NOT NULL,
    refund_amount REAL NOT NULL
);
CREATE TABLE trip_groups (
    group_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL REFERENCES trips(trip_id),
    group_name TEXT NOT NULL,
    leader_teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    member_count INTEGER NOT NULL
);
CREATE TABLE group_members (
    gm_id INTEGER PRIMARY KEY,
    group_id INTEGER NOT NULL REFERENCES trip_groups(group_id),
    enrollment_id INTEGER NOT NULL REFERENCES enrollments(enrollment_id)
);
CREATE TABLE staff_assignments (
    assign_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL REFERENCES trips(trip_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    role TEXT NOT NULL,
    duty_note TEXT NOT NULL
);
CREATE TABLE incidents (
    incident_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL REFERENCES trips(trip_id),
    incident_type TEXT NOT NULL,
    severity TEXT NOT NULL,
    handle_result TEXT NOT NULL,
    report_date TEXT NOT NULL
);
CREATE TABLE works (
    work_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL REFERENCES trips(trip_id),
    enrollment_id INTEGER NOT NULL REFERENCES enrollments(enrollment_id),
    work_type TEXT NOT NULL,
    score REAL NOT NULL,
    award TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO schools VALUES (1, '青川市第一实验小学', '青川市', '小学', 1860, '0571-88203451'), (2, '青川市文澜中学', '青川市', '初中', 2140, '0571-88351762'), (3, '望江县新城小学', '望江县', '小学', 980, '0575-66208437'), (4, '望江县实验中学', '望江县', '初中', 1530, '0575-66312950'), (5, '临湖外国语学校', '临湖市', '九年一贯制', 2360, '0572-77182904'), (6, '临湖市育才小学', '临湖市', '小学', 1250, '0572-77206538');
INSERT INTO teachers VALUES (1, 1, '周慧兰', '语文', '有', '13802194567'), (2, 1, '陈建波', '体育', '无', '13802213574'), (3, 1, '郑雅琴', '科学', '有', '13802356218'), (4, 2, '刘俊峰', '地理', '有', '13802471096'), (5, 2, '吴淑芬', '历史', '无', '13802568243'), (6, 2, '徐国栋', '体育', '有', '13802694371'), (7, 3, '孙美玲', '数学', '无', '13802714526'), (8, 3, '马晓东', '科学', '有', '13802893647'), (9, 4, '朱丽华', '生物', '有', '13802961058'), (10, 4, '胡建军', '体育', '无', '13803185472'), (11, 5, '林晓芸', '英语', '有', '13803292463'), (12, 6, '高志强', '道德与法治', '无', '13803361059');
INSERT INTO bases VALUES (1, '稻香农耕文化研学基地', '农业实践', '青川市', 500, 45.0, '低'), (2, '红船精神教育营地', '红色教育', '望江县', 800, 30.0, '低'), (3, '星火重工智能制造工厂', '工业研学', '临湖市', 200, 60.0, '中'), (4, '白鹭洲湿地自然科考站', '自然科考', '望江县', 300, 55.0, '中'), (5, '青瓷非遗传承工坊', '非遗体验', '青川市', 150, 80.0, '低'), (6, '云溪茶山劳动实践基地', '农业实践', '临湖市', 400, 40.0, '低'), (7, '深蓝海事科普馆', '科普教育', '临湖市', 350, 65.0, '低'), (8, '磐石地质勘探体验营', '自然科考', '青川市', 250, 75.0, '高');
INSERT INTO courses VALUES (1, 1, '二十四节气农事课', 4.0, '3-4年级', 45.0), (2, 1, '小小农匠收割体验', 6.0, '5-6年级', 60.0), (3, 2, '红色寻访定向徒步', 5.0, '6-7年级', 35.0), (4, 3, '智能制造生产线探秘', 6.0, '7-9年级', 80.0), (5, 3, '机器人焊接工位见习', 4.0, '8-9年级', 90.0), (6, 4, '湿地候鸟观测笔记', 5.0, '4-6年级', 70.0), (7, 4, '水质采样实验课', 6.0, '7-8年级', 85.0), (8, 5, '拉坯烧青瓷体验', 6.0, '3-6年级', 100.0), (9, 6, '茶山采茶与炒制', 7.0, '5-7年级', 55.0), (10, 7, '船舶驾驶模拟课', 4.0, '6-9年级', 90.0), (11, 8, '岩层标本采集入门', 6.0, '7-9年级', 95.0), (12, 2, '红色剧本情景课', 4.0, '4-6年级', 40.0);
INSERT INTO trips VALUES (1, 1, 1, '2023-04-14', 120, 3, '已完成'), (2, 1, 8, '2023-10-20', 90, 2, '已完成'), (3, 2, 4, '2024-03-29', 150, 4, '已完成'), (4, 3, 6, '2024-04-26', 80, 2, '已完成'), (5, 2, 11, '2024-11-08', 60, 2, '已取消'), (6, 4, 3, '2022-11-11', 200, 5, '已完成'), (7, 5, 9, '2023-05-18', 100, 3, '已完成'), (8, 5, 10, '2024-09-27', 120, 3, '已完成'), (9, 6, 2, '2024-10-18', 90, 2, '已完成'), (10, 3, 7, '2025-04-18', 60, 2, '已完成'), (11, 1, 2, '2025-05-16', 110, 3, '已完成'), (12, 4, 12, '2025-09-26', 130, 4, '已完成'), (13, 5, 5, '2026-03-27', 80, 2, '已报备'), (14, 6, 9, '2026-04-17', 100, 3, '筹划中'), (15, 2, 6, '2026-05-15', 150, 4, '筹划中');
INSERT INTO enrollments VALUES (1, 1, '董思远', '三年2班', '13805192037', 1, '已签'), (2, 1, '阮清越', '三年2班', '13805213846', 1, '已签'), (3, 1, '翁子墨', '三年5班', '13805394615', 1, '已签'), (4, 1, '糜芷若', '四年1班', '13805415273', 1, '已签'), (5, 2, '蔺嘉树', '五年3班', '13805526381', 1, '已签'), (6, 2, '桂疏影', '五年3班', '13805631094', 1, '已签'), (7, 3, '薄云开', '初一4班', '13805742852', 1, '已签'), (8, 3, '通梦琪', '初一4班', '13805853716', 1, '已签'), (9, 3, '蓬天佑', '初二2班', '13805961483', 1, '已签'), (10, 4, '甲文瑶', '五年1班', '13806072951', 1, '已签'), (11, 6, '乙泽楷', '初一6班', '13806183072', 1, '已签'), (12, 6, '丙慕晴', '初一6班', '13806294610', 1, '已签'), (13, 7, '丁霄汉', '六年2班', '13806305284', 1, '已签'), (14, 8, '戊星河', '初二5班', '13806416835', 1, '已签'), (15, 9, '己朝暮', '四年3班', '13806527401', 1, '已签'), (16, 10, '庚砚秋', '初一1班', '13806638572', 0, '未签'), (17, 11, '辛晚亭', '五年6班', '13806749263', 1, '已签'), (18, 12, '壬清和', '初一3班', '13806850714', 1, '已签'), (19, 12, '癸若曦', '初一3班', '13806961385', 1, '已签'), (20, 13, '子望舒', '初二7班', '13807072056', 1, '已签');
INSERT INTO payments VALUES (1, 1, 45.0, '2023-04-10', '微信', 0.0), (2, 2, 45.0, '2023-04-10', '支付宝', 0.0), (3, 3, 45.0, '2023-04-11', '微信', 0.0), (4, 4, 45.0, '2023-04-11', '对公转账', 0.0), (5, 5, 100.0, '2023-10-16', '微信', 0.0), (6, 6, 100.0, '2023-10-16', '支付宝', 0.0), (7, 7, 35.0, '2024-03-25', '微信', 0.0), (8, 8, 35.0, '2024-03-25', '微信', 0.0), (9, 9, 35.0, '2024-03-26', '支付宝', 0.0), (10, 10, 70.0, '2024-04-22', '微信', 0.0), (11, 11, 35.0, '2022-11-06', '对公转账', 0.0), (12, 12, 35.0, '2022-11-06', '微信', 0.0), (13, 13, 90.0, '2023-05-14', '微信', 0.0), (14, 14, 90.0, '2024-09-23', '支付宝', 0.0), (15, 15, 55.0, '2024-10-14', '微信', 0.0), (16, 16, 95.0, '2025-05-12', '微信', 95.0), (17, 17, 60.0, '2025-05-12', '支付宝', 0.0), (18, 18, 40.0, '2025-09-22', '微信', 0.0), (19, 19, 40.0, '2025-09-22', '微信', 0.0), (20, 20, 90.0, '2026-03-23', '支付宝', 0.0);
INSERT INTO trip_groups VALUES (1, 1, '青川一小·向阳小队', 1, 10), (2, 1, '青川一小·禾苗小队', 3, 10), (3, 2, '青川一小·陶艺小队', 3, 9), (4, 3, '文澜中学·星辰小队', 4, 15), (5, 4, '新城小学·白鹭小队', 8, 10), (6, 6, '实验中学·红船小队', 9, 12), (7, 7, '临湖外国语·茶芽小队', 11, 10), (8, 8, '临湖外国语·领航小队', 11, 12), (9, 9, '育才小学·金穗小队', 12, 9), (10, 10, '实验中学·碧水小队', 7, 10), (11, 11, '青川一小·稻穗小队', 2, 11), (12, 12, '实验中学·青瓷小队', 10, 13);
INSERT INTO group_members VALUES (1, 1, 1), (2, 1, 2), (3, 1, 3), (4, 2, 4), (5, 3, 5), (6, 3, 6), (7, 4, 7), (8, 4, 8), (9, 4, 9), (10, 5, 10), (11, 6, 11), (12, 6, 12), (13, 7, 13), (14, 8, 14), (15, 9, 15), (16, 10, 16), (17, 11, 17), (18, 12, 18), (19, 12, 19);
INSERT INTO staff_assignments VALUES (1, 1, 1, '领队', '全程总协调'), (2, 1, 2, '安全员', '队伍尾翼护队'), (3, 1, 3, '摄影', '活动影像记录'), (4, 2, 3, '领队', '工坊内安全督导'), (5, 3, 4, '领队', '批次总协调'), (6, 3, 5, '医护', '随队急救包'), (7, 4, 8, '领队', '湿地路线引导'), (8, 6, 9, '领队', '红色路线讲解对接'), (9, 6, 10, '安全员', '渡口点名清点'), (10, 7, 11, '领队', '茶山安全巡查'), (11, 8, 11, '领队', '海事馆分组带队'), (12, 8, 12, '医护', '晕船应急处理'), (13, 9, 12, '领队', '收割区工具管理'), (14, 10, 9, '领队', '采样实验监护'), (15, 11, 2, '领队', '收割体验总协调'), (16, 11, 3, '安全员', '农具使用看护'), (17, 12, 10, '领队', '窑炉区域管控'), (18, 12, 6, '摄影', '成果素材采集');
INSERT INTO incidents VALUES (1, 1, '擦伤', '轻微', '校医现场消毒包扎', '2023-04-14'), (2, 3, '中暑', '一般', '阴凉处休息补液后随队观察', '2024-03-29'), (3, 4, '蚊虫叮咬过敏', '轻微', '外涂抗过敏药膏', '2024-04-26'), (4, 6, '走散', '一般', '15分钟内于集合点寻回', '2022-11-11'), (5, 7, '扭伤', '一般', '冰敷制动后由家长接回', '2023-05-18'), (6, 9, '农具划伤', '一般', '校医清创包扎并报备', '2024-10-18'), (7, 12, '窑边烫伤', '严重', '送望江县医院处置并上报教育局', '2025-09-26'), (8, 11, '蜂蜓惊扰', '轻微', '现场冷敷处理', '2025-05-16');
INSERT INTO works VALUES (1, 1, 1, '观察日记', 92.0, '一等奖'), (2, 1, 3, '手抄报', 85.0, '二等奖'), (3, 2, 5, '摄影作品', 88.0, '二等奖'), (4, 3, 7, '工业研学报告', 95.0, '一等奖'), (5, 3, 9, '摄影作品', 78.0, '优秀奖'), (6, 4, 10, '候鸟观测笔记', 90.0, '一等奖'), (7, 6, 11, '红色寻访Vlog', 86.0, '二等奖'), (8, 7, 13, '炒制流程图解', 82.0, '三等奖'), (9, 8, 14, '船舶模型', 91.0, '一等奖'), (10, 9, 15, '收割体验作文', 80.0, '三等奖'), (11, 10, 16, '水质实验报告', 87.0, '二等奖'), (12, 11, 17, '手抄报', 84.0, '三等奖'), (13, 12, 18, '青瓷拉坯作品', 93.0, '一等奖'), (14, 12, 19, '思维导图', 76.0, '未获奖'), (15, 1, 2, '手抄报', 72.0, '未获奖'), (16, 3, 8, '研学报告', 89.0, '二等奖');
