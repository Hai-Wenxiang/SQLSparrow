-- SQLSparrow schema s0364 · 领域=教培 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "课程表" (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    category TEXT NOT NULL,
    duration_weeks INTEGER NOT NULL,
    total_fee REAL NOT NULL,
    class_mode TEXT NOT NULL
);
CREATE TABLE "校区表" (
    campus_id INTEGER PRIMARY KEY,
    campus_name TEXT NOT NULL,
    city TEXT NOT NULL,
    classroom_count INTEGER NOT NULL,
    opened_date TEXT NOT NULL
);
CREATE TABLE "讲师表" (
    lecturer_id INTEGER PRIMARY KEY,
    lecturer_name TEXT NOT NULL,
    category TEXT NOT NULL,
    campus_id INTEGER NOT NULL REFERENCES "校区表"(campus_id),
    title TEXT NOT NULL,
    day_rate REAL NOT NULL
);
CREATE TABLE "学员表" (
    trainee_id INTEGER PRIMARY KEY,
    trainee_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    age INTEGER NOT NULL,
    education TEXT NOT NULL,
    campus_id INTEGER NOT NULL REFERENCES "校区表"(campus_id),
    enroll_date TEXT NOT NULL,
    source_channel TEXT
);
CREATE TABLE "班期表" (
    cohort_id INTEGER PRIMARY KEY,
    cohort_name TEXT NOT NULL,
    course_id INTEGER NOT NULL REFERENCES "课程表"(course_id),
    campus_id INTEGER NOT NULL REFERENCES "校区表"(campus_id),
    lecturer_id INTEGER NOT NULL REFERENCES "讲师表"(lecturer_id),
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    quota INTEGER NOT NULL
);
CREATE TABLE "报名缴费表" (
    payment_id INTEGER PRIMARY KEY,
    trainee_id INTEGER NOT NULL REFERENCES "学员表"(trainee_id),
    course_id INTEGER NOT NULL REFERENCES "课程表"(course_id),
    pay_date TEXT NOT NULL,
    pay_amount REAL NOT NULL,
    pay_stage TEXT NOT NULL,
    pay_method TEXT NOT NULL
);
CREATE TABLE "结业表" (
    grad_id INTEGER PRIMARY KEY,
    trainee_id INTEGER NOT NULL REFERENCES "学员表"(trainee_id),
    cohort_id INTEGER NOT NULL REFERENCES "班期表"(cohort_id),
    finish_date TEXT NOT NULL,
    exam_score REAL NOT NULL,
    certificate_status TEXT NOT NULL
);
CREATE TABLE "就业推荐表" (
    placement_id INTEGER PRIMARY KEY,
    trainee_id INTEGER NOT NULL REFERENCES "学员表"(trainee_id),
    company TEXT NOT NULL,
    position TEXT NOT NULL,
    offer_salary REAL NOT NULL,
    onboard_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "课程表" VALUES (1, 'Python全栈开发就业班', 'IT开发', 20, 22800.00, '脱产'), (2, 'Java大数据就业班', 'IT开发', 22, 25800.00, '脱产'), (3, 'UI设计师周末班', '设计', 12, 12800.00, '周末'), (4, '初级会计职称取证班', '财会', 10, 6800.00, '晚班'), (5, '公务员笔试协议班', '公考', 16, 19800.00, '脱产'), (6, '新媒体运营实战班', '运营', 8, 5800.00, '周末');
INSERT INTO "校区表" VALUES (1, '杭州黄龙校区', '杭州', 6, '2022-02-15'), (2, '上海杨浦校区', '上海', 7, '2022-06-18'), (3, '广州天河校区', '广州', 5, '2023-04-20'), (4, '成都高新校区', '成都', 6, '2024-07-16'), (5, '西安高新校区', '西安', 4, '2025-10-12');
INSERT INTO "讲师表" VALUES (1, '韩磊', 'IT开发', 1, '高级讲师', 2600.00), (2, '窦文静', 'IT开发', 1, '资深讲师', 3000.00), (3, '盛慧敏', '设计', 2, '高级讲师', 2200.00), (4, '符晓琴', '财会', 3, '讲师', 1800.00), (5, '柳成荫', '公考', 3, '资深讲师', 2800.00), (6, '经一鸣', '公考', 4, '高级讲师', 2400.00), (7, '邱爽', '运营', 1, '讲师', 1600.00), (8, '钮慧', '设计', 2, '讲师', 1700.00);
INSERT INTO "学员表" VALUES (1, '白宇轩', '男', 24, '本科', 1, '2022-03-01', '官网'), (2, '柴静怡', '女', 22, '大专', 1, '2022-05-16', '抖音'), (3, '牟思远', '男', 26, '本科', 2, '2022-09-05', '百度'), (4, '扶雅静', '女', 23, '大专', 2, '2023-02-20', '朋友介绍'), (5, '贡子琪', '女', 25, '本科', 3, '2023-06-11', '大众点评'), (6, '武振宇', '男', 28, '硕士', 3, '2023-11-06', '官网'), (7, '祝晓涵', '女', 21, '大专', 4, '2024-03-18', '抖音'), (8, '管欣然', '女', 24, '本科', 4, '2024-08-25', '小红书'), (9, '荆一帆', '男', 27, '本科', 5, '2025-01-13', '转介绍'), (10, '晏书瑶', '女', 22, '大专', 5, '2025-07-08', '知乎'), (11, '井致远', '男', 30, '本科', 1, '2026-02-09', '官网'), (12, '屈佳宁', '女', 23, '本科', 2, '2026-06-15', '抖音');
INSERT INTO "班期表" VALUES (1, 'Python全栈-PY2203期', 1, 1, 1, '2022-03-01', '2022-07-15', 30), (2, 'Python全栈-PY2209期', 1, 1, 2, '2022-09-05', '2023-01-20', 30), (3, 'UI设计-UI2209期', 3, 2, 3, '2022-09-12', '2022-12-02', 24), (4, '初级会计-KJ2303期', 4, 3, 4, '2023-03-06', '2023-05-12', 40), (5, '公考笔试-GK2309期', 5, 3, 5, '2023-09-04', '2023-12-22', 35), (6, 'Java大数据-JV2403期', 2, 4, 2, '2024-03-04', '2024-08-16', 28), (7, '新媒体运营-XM2503期', 6, 1, 7, '2025-03-10', '2025-05-04', 25), (8, 'UI设计-UI2603期', 3, 2, 8, '2026-03-02', '2026-05-22', 24), (9, 'Python全栈-PY2503期', 1, 5, 1, '2025-03-03', '2025-07-18', 30), (10, 'Python全栈-PY2603期', 1, 1, 2, '2026-03-02', '2026-07-17', 30);
INSERT INTO "报名缴费表" VALUES (1, 1, 1, '2022-03-01', 22800.00, '全款', '银行转账'), (2, 2, 1, '2022-05-16', 10000.00, '定金', '支付宝'), (3, 2, 1, '2022-08-30', 12800.00, '尾期', '支付宝'), (4, 3, 3, '2022-09-05', 12800.00, '全款', '银行转账'), (5, 4, 6, '2023-02-20', 5800.00, '全款', '微信'), (6, 5, 5, '2023-08-20', 19800.00, '全款', '银行转账'), (7, 6, 4, '2023-11-06', 6800.00, '全款', '微信'), (8, 7, 2, '2024-03-18', 25800.00, '全款', '银行转账'), (9, 8, 6, '2024-08-25', 5800.00, '全款', '支付宝'), (10, 9, 1, '2025-02-20', 11400.00, '首期', '支付宝'), (11, 9, 1, '2025-04-20', 11400.00, '尾期', '支付宝'), (12, 10, 6, '2025-07-08', 5800.00, '全款', '微信'), (13, 11, 1, '2026-02-09', 22800.00, '全款', '银行转账'), (14, 12, 4, '2026-06-15', 6800.00, '全款', '微信'), (15, 1, 6, '2022-11-06', 5800.00, '全款', '微信'), (16, 6, 6, '2024-03-18', 5800.00, '全款', '微信'), (17, 8, 4, '2025-03-10', 6800.00, '全款', '微信');
INSERT INTO "结业表" VALUES (1, 1, 1, '2022-07-18', 86.5, '已发证'), (2, 2, 2, '2023-01-25', 74.0, '已发证'), (3, 3, 3, '2022-12-05', 81.0, '已发证'), (4, 5, 5, '2023-12-26', 88.0, '已发证'), (5, 7, 6, '2024-08-20', 77.0, '已发证'), (6, 9, 9, '2025-07-21', 83.5, '已发证'), (7, 11, 10, '2026-07-20', 79.0, '已发证');
INSERT INTO "就业推荐表" VALUES (1, 1, '杭州趣链科技有限公司', 'Python开发工程师', 11000.00, '2022-08-01', '已入职'), (2, 2, '恒生电子股份有限公司', '测试开发工程师', 9500.00, '2023-02-20', '已入职'), (3, 3, '上海汉得信息技术股份有限公司', 'UI设计师', 10000.00, '2023-01-06', '已离职'), (4, 5, '广州视源电子科技股份有限公司', '会计专员', 7500.00, '2024-01-08', '已入职'), (5, 7, '成都极米科技股份有限公司', 'Java开发工程师', 12000.00, '2024-09-10', '已入职'), (6, 9, '西安中软国际信息技术有限公司', 'Python开发工程师', 9000.00, '2025-08-18', '已入职'), (7, 11, '杭州海康威视数字技术股份有限公司', 'Python开发工程师', 13500.00, '2026-08-10', '面试中'), (8, 3, '上海莉莉丝科技股份有限公司', '高级UI设计师', 15000.00, '2024-05-20', '已入职'), (9, 5, '广州金蝶软件科技有限公司', '财务分析师', 9000.00, '2025-03-16', '面试中'), (10, 9, '深圳腾讯云计算（西安）有限责任公司', '后端开发工程师', 15000.00, '2026-03-02', '已入职');
