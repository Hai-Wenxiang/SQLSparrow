-- SQLSparrow schema s0512 · 领域=教务 · naming=en · comments=no
-- 子域=高校实习实训管理（实习基地/岗位招聘/三方协议/周报评阅/学分认定/安全培训）
-- >>> DDL
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    major TEXT NOT NULL,
    grade INTEGER NOT NULL,
    class_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    enroll_year INTEGER NOT NULL
);
CREATE TABLE advisors (
    advisor_id INTEGER PRIMARY KEY,
    advisor_name TEXT NOT NULL,
    title TEXT NOT NULL,
    department TEXT NOT NULL,
    mentored_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE companies (
    company_id INTEGER PRIMARY KEY,
    company_name TEXT NOT NULL,
    industry TEXT NOT NULL,
    city TEXT NOT NULL,
    scale TEXT NOT NULL,
    contact_person TEXT NOT NULL,
    contact_phone TEXT NOT NULL,
    founded_year INTEGER NOT NULL
);
CREATE TABLE positions (
    position_id INTEGER PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES companies(company_id),
    title TEXT NOT NULL,
    major_required TEXT NOT NULL,
    headcount INTEGER NOT NULL,
    salary_per_month REAL NOT NULL,
    city TEXT NOT NULL,
    position_status TEXT NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    position_id INTEGER NOT NULL REFERENCES positions(position_id),
    apply_date TEXT NOT NULL,
    status TEXT NOT NULL,
    resume_score INTEGER NOT NULL
);
CREATE TABLE agreements (
    agreement_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    agreement_status TEXT NOT NULL,
    insurance_amount REAL NOT NULL DEFAULT 0
);
CREATE TABLE internships (
    internship_id INTEGER PRIMARY KEY,
    agreement_id INTEGER NOT NULL REFERENCES agreements(agreement_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    advisor_id INTEGER NOT NULL REFERENCES advisors(advisor_id),
    company_id INTEGER NOT NULL REFERENCES companies(company_id),
    mentor_name TEXT NOT NULL,
    weekly_hours INTEGER NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    internship_status TEXT NOT NULL
);
CREATE TABLE terms (
    term_id INTEGER PRIMARY KEY,
    term_name TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    week_count INTEGER NOT NULL
);
CREATE TABLE weekly_reports (
    report_id INTEGER PRIMARY KEY,
    internship_id INTEGER NOT NULL REFERENCES internships(internship_id),
    week_no INTEGER NOT NULL,
    submit_date TEXT NOT NULL,
    content_score INTEGER,
    review_status TEXT NOT NULL,
    mentor_comment TEXT
);
CREATE TABLE evaluations (
    eval_id INTEGER PRIMARY KEY,
    internship_id INTEGER NOT NULL REFERENCES internships(internship_id),
    evaluator_type TEXT NOT NULL,
    attendance_score INTEGER NOT NULL,
    skill_score INTEGER NOT NULL,
    total_score INTEGER NOT NULL,
    eval_date TEXT NOT NULL
);
CREATE TABLE credits (
    credit_id INTEGER PRIMARY KEY,
    internship_id INTEGER NOT NULL REFERENCES internships(internship_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    earned_credits REAL NOT NULL DEFAULT 0,
    certify_status TEXT NOT NULL,
    certify_date TEXT
);
CREATE TABLE safety_trainings (
    training_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    training_date TEXT NOT NULL,
    training_type TEXT NOT NULL,
    score INTEGER NOT NULL,
    result TEXT NOT NULL
);
CREATE TABLE subsidies (
    subsidy_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    internship_id INTEGER NOT NULL REFERENCES internships(internship_id),
    subsidy_type TEXT NOT NULL,
    amount REAL NOT NULL,
    grant_status TEXT NOT NULL,
    grant_date TEXT
);
CREATE TABLE visits (
    visit_id INTEGER PRIMARY KEY,
    advisor_id INTEGER NOT NULL REFERENCES advisors(advisor_id),
    internship_id INTEGER NOT NULL REFERENCES internships(internship_id),
    visit_date TEXT NOT NULL,
    visit_type TEXT NOT NULL,
    issue_count INTEGER NOT NULL DEFAULT 0,
    summary TEXT NOT NULL
);
CREATE TABLE disputes (
    dispute_id INTEGER PRIMARY KEY,
    internship_id INTEGER NOT NULL REFERENCES internships(internship_id),
    dispute_type TEXT NOT NULL,
    report_date TEXT NOT NULL,
    status TEXT NOT NULL,
    involved_amount REAL NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO students VALUES (1, '陈知行', '男', '机械工程', 3, '机械2201', '13750219846', 2022), (2, '林晚照', '女', '计算机科学', 4, '计算机2102', '13966125783', 2021), (3, '苏念安', '女', '会计学', 3, '会计2201', '13820217495', 2022), (4, '江宇恒', '男', '土木工程', 4, '土木2101', '13709153862', 2021), (5, '顾芷晴', '女', '英语', 2, '英语2301', '13655092718', 2023), (6, '何书白', '男', '市场营销', 3, '营销2202', '13875601492', 2022), (7, '郑星野', '男', '电子信息', 4, '电子2101', '13567402938', 2021), (8, '沈灵溪', '女', '护理学', 2, '护理2302', '13938470256', 2023), (9, '韩亦朗', '男', '计算机科学', 2, '计算机2301', '13867012945', 2023), (10, '唐诗涵', '女', '汉语言文学', 4, '中文2101', '13729408371', 2021), (11, '冯牧遥', '男', '食品科学', 3, '食科2201', '13620475893', 2022), (12, '曾雨眠', '女', '机械工程', 2, '机械2301', '13914726508', 2023), (13, '褚向阳', '男', '会计学', 4, '会计2101', '13839576204', 2021), (14, '卫清越', '女', '市场营销', 2, '营销2301', '13780293645', 2023), (15, '蒋怀瑾', '男', '电子信息', 3, '电子2201', '13659482710', 2022), (16, '蒙悦宁', '女', '护理学', 3, '护理2201', '13826573094', 2022);
INSERT INTO advisors VALUES (1, '楼建白', '教授', '机械工程学院', 46), (2, '桑晚棠', '副教授', '计算机学院', 38), (3, '闻人清', '讲师', '经济管理学院', 52), (4, '竺慕山', '副教授', '土木工程学院', 41), (5, '蔚蓝', '讲师', '外国语学院', 29), (6, '公孙霁', '教授', '电子信息学院', 35), (7, '卓云笙', '讲师', '医学院', 27), (8, '佟安歌', '副教授', '食品学院', 31);
INSERT INTO companies VALUES (1, '杭州东风精密机械有限公司', '装备制造', '杭州', '1000-5000人', '周正涛', '0571-88362015', 1998), (2, '苏州云端软件股份有限公司', '软件信息', '苏州', '500-1000人', '秦朗', '0512-66520398', 2011), (3, '中恒联合会计师事务所', '会计审计', '杭州', '500-1000人', '何静怡', '0571-85097246', 2005), (4, '广州建工第三工程局', '土木建筑', '广州', '1000-5000人', '马国栋', '020-83625109', 1953), (5, '上海良医医疗器械有限公司', '医疗器械', '上海', '100-500人', '华清', '021-56034872', 2008), (6, '宁波博睿教育集团', '教育培训', '宁波', '100-500人', '罗文婧', '0574-87021536', 2012), (7, '成都蜀味食品集团', '食品制造', '成都', '500-1000人', '杨小满', '028-85602317', 1996), (8, '深圳智联电商科技有限公司', '电商服务', '深圳', '500-1000人', '陈曦', '0755-26580394', 2014), (9, '武汉长桥工程检测有限公司', '工程检测', '武汉', '100-500人', '万志远', '027-59203648', 2003);
INSERT INTO positions VALUES (1, 1, '机械装配工艺实习生', '机械工程', 4, 3800.00, '杭州', '招聘中'), (2, 1, '数控设备运维实习生', '机械工程', 2, 3600.00, '杭州', '已满员'), (3, 2, 'Java后端开发实习生', '计算机科学', 5, 4500.00, '苏州', '招聘中'), (4, 2, '测试开发实习生', '计算机科学', 3, 4200.00, '苏州', '已关闭'), (5, 3, '审计助理实习生', '会计学', 4, 3500.00, '杭州', '招聘中'), (6, 4, '施工员实习生', '土木工程', 6, 4000.00, '广州', '已满员'), (7, 4, '检测员实习生', '土木工程', 2, 3800.00, '广州', '招聘中'), (8, 5, '医疗器械注册实习生', '生物医学工程', 1, 4200.00, '上海', '筹备中'), (9, 6, '少儿英语助教实习生', '英语', 4, 3200.00, '宁波', '已满员'), (10, 7, '品控化验实习生', '食品科学', 3, 3400.00, '成都', '招聘中'), (11, 8, '电商运营实习生', '市场营销', 5, 4000.00, '深圳', '招聘中'), (12, 8, '直播场控实习生', '市场营销', 2, 3800.00, '深圳', '已关闭'), (13, 9, '桥梁检测员实习生', '土木工程', 3, 4200.00, '武汉', '招聘中'), (14, 2, '前端开发实习生', '计算机科学', 4, 4300.00, '苏州', '招聘中');
INSERT INTO applications VALUES (1, 1, 1, '2025-03-06', '已录用', 86), (2, 2, 3, '2025-03-08', '已录用', 92), (3, 3, 5, '2023-03-11', '已录用', 84), (4, 12, 1, '2026-03-09', '待笔试', 84), (5, 4, 6, '2025-03-04', '已录用', 88), (6, 5, 9, '2024-09-12', '已录用', 83), (7, 6, 11, '2025-03-15', '已录用', 79), (8, 6, 12, '2024-03-02', '已录用', 72), (9, 7, 13, '2025-03-09', '已录用', 90), (10, 8, 9, '2024-09-14', '已录用', 79), (11, 9, 3, '2026-03-05', '投递中', 85), (12, 9, 14, '2026-03-07', '投递中', 82), (13, 10, 11, '2025-03-13', '已拒绝', 70), (14, 11, 10, '2025-03-18', '已录用', 87), (15, 12, 4, '2026-03-12', '待笔试', 76), (16, 13, 5, '2025-03-10', '已录用', 89), (17, 14, 11, '2025-03-16', '已录用', 76), (18, 15, 13, '2026-03-12', '已录用', 80);
INSERT INTO agreements VALUES (1, 1, '2025-04-02', '2025-09-30', '已归档', 800.00), (2, 2, '2025-04-07', '2025-10-31', '已归档', 1000.00), (3, 3, '2023-04-10', '2023-09-29', '已归档', 600.00), (4, 5, '2025-04-14', '2025-10-30', '已签署', 900.00), (5, 6, '2024-10-08', '2025-01-17', '已归档', 500.00), (6, 7, '2025-04-21', '2025-11-30', '已签署', 900.00), (7, 8, '2024-04-08', '2024-09-27', '已终止', 800.00), (8, 9, '2025-04-15', '2025-10-24', '已归档', 800.00), (9, 10, '2024-10-14', '2025-01-24', '已归档', 500.00), (10, 14, '2025-04-22', '2025-10-31', '已签署', 700.00), (11, 16, '2025-04-09', '2025-09-26', '已归档', 600.00), (12, 17, '2025-04-23', '2025-11-28', '已终止', 900.00), (13, 18, '2026-04-06', '2026-10-16', '已签署', 800.00);
INSERT INTO internships VALUES (1, 1, 1, 1, 1, '郑海峰', 40, '2025-04-02', '2025-09-30', '已完成'), (2, 2, 2, 2, 2, '宋亦楠', 40, '2025-04-07', '2025-10-31', '已完成'), (3, 3, 3, 3, 3, '何静怡', 32, '2023-04-10', '2023-09-29', '已完成'), (4, 4, 4, 4, 4, '马国栋', 44, '2025-04-14', '2025-10-30', '进行中'), (5, 5, 5, 5, 6, '罗文婧', 24, '2024-10-08', '2025-01-17', '已完成'), (6, 6, 6, 3, 8, '陈曦', 40, '2025-04-21', '2025-11-30', '进行中'), (7, 7, 6, 3, 8, '高翔', 48, '2024-04-08', '2024-06-30', '中断'), (8, 8, 7, 6, 9, '万志远', 36, '2025-04-15', '2025-10-24', '已完成'), (9, 9, 8, 7, 6, '沈梦洁', 24, '2024-10-14', '2025-01-24', '已完成'), (10, 10, 11, 8, 7, '杨小满', 40, '2025-04-22', '2025-10-31', '进行中'), (11, 11, 13, 3, 3, '何静怡', 40, '2025-04-09', '2025-09-26', '已完成'), (12, 13, 15, 6, 9, '万志远', 40, '2026-04-06', '2026-10-16', '待开始');
INSERT INTO terms VALUES (1, '2024-2025学年第一学期', '2024-09-02', '2025-01-10', 19), (2, '2024-2025学年第二学期', '2025-02-24', '2025-06-27', 18), (3, '2025-2026学年第一学期', '2025-09-01', '2026-01-09', 19), (4, '2025-2026学年第二学期', '2026-03-02', '2026-07-03', 18), (5, '2026-2027学年第一学期', '2026-08-31', '2027-01-08', 19);
INSERT INTO weekly_reports VALUES (1, 1, 1, '2025-04-11', 82, '已评阅', '工艺流程记录完整'), (2, 1, 5, '2025-05-09', 88, '已评阅', '图纸标注规范'), (3, 1, 12, '2025-06-27', 91, '已评阅', '独立完成夹具改进'), (4, 2, 1, '2025-04-11', 75, '已评阅', '接口文档不熟悉'), (5, 2, 6, '2025-05-16', 86, '已评阅', '订单模块联调通过'), (6, 2, 10, '2025-06-13', 90, '已评阅', '性能优化有亮点'), (7, 3, 2, '2023-04-21', 80, '已评阅', '凭证抽查细致'), (8, 3, 8, '2023-06-02', 84, '已评阅', '底稿编制合格'), (9, 4, 3, '2025-05-02', 77, '已评阅', '旁站记录待加强'), (10, 4, 7, '2025-05-30', 85, '退回修改', '安全日志缺签字'), (11, 5, 4, '2024-11-01', 88, '已评阅', '课堂互动设计活泼'), (12, 6, 2, '2025-05-05', 81, '已评阅', '投放数据整理清晰'), (13, 6, 9, '2025-06-23', 89, '已评阅', '转化率分析到位'), (14, 8, 5, '2025-05-16', 83, '已评阅', '回弹测区布置合理'), (15, 8, 11, '2025-06-27', 87, '已评阅', '报告编号无误'), (16, 9, 3, '2024-11-04', 76, '已评阅', '教案语速偏快'), (17, 10, 4, '2025-05-19', 84, '待评阅', NULL), (18, 11, 6, '2025-05-16', 92, '已评阅', '函证跟踪细致');
INSERT INTO evaluations VALUES (1, 1, '企业导师', 92, 88, 180, '2025-10-08'), (2, 1, '校内导师', 90, 85, 175, '2025-10-11'), (3, 2, '企业导师', 95, 92, 187, '2025-11-05'), (4, 2, '自评', 88, 84, 172, '2025-11-02'), (5, 3, '企业导师', 91, 86, 177, '2023-10-10'), (6, 3, '校内导师', 89, 83, 172, '2023-10-14'), (7, 5, '企业导师', 93, 89, 182, '2025-01-27'), (8, 5, '自评', 85, 80, 165, '2025-01-25'), (9, 7, '企业导师', 70, 75, 145, '2024-07-02'), (10, 8, '企业导师', 94, 90, 184, '2025-11-01'), (11, 8, '校内导师', 92, 88, 180, '2025-11-05'), (12, 9, '企业导师', 90, 82, 172, '2025-02-03'), (13, 11, '企业导师', 96, 93, 189, '2025-10-09'), (14, 10, '企业导师', 87, 85, 172, '2025-11-20');
INSERT INTO credits VALUES (1, 1, 1, 6.0, '已认定', '2025-11-05'), (2, 2, 2, 6.0, '已认定', '2025-11-12'), (3, 3, 3, 6.0, '已认定', '2023-10-20'), (4, 5, 5, 4.0, '已认定', '2025-02-28'), (5, 7, 6, 0.0, '不通过', '2024-07-15'), (6, 8, 7, 6.0, '已认定', '2025-11-18'), (7, 9, 8, 4.0, '已认定', '2025-03-03'), (8, 11, 13, 6.0, '已认定', '2025-11-10'), (9, 4, 4, 0.0, '待认定', NULL), (10, 6, 6, 0.0, '待认定', NULL), (11, 10, 11, 0.0, '待认定', NULL), (12, 12, 15, 0.0, '待认定', NULL);
INSERT INTO safety_trainings VALUES (1, 1, '2025-03-28', '通识安全', 88, '合格'), (2, 2, '2025-03-28', '通识安全', 94, '合格'), (3, 4, '2025-03-30', '岗位安全', 76, '合格'), (4, 4, '2025-04-02', '应急演练', 69, '补考'), (5, 5, '2024-09-25', '通识安全', 91, '合格'), (6, 6, '2025-04-15', '岗位安全', 82, '合格'), (7, 7, '2025-03-29', '岗位安全', 87, '合格'), (8, 8, '2024-09-26', '通识安全', 58, '不合格'), (9, 11, '2025-04-10', '岗位安全', 90, '合格'), (10, 13, '2025-03-27', '通识安全', 85, '合格'), (11, 14, '2025-04-18', '应急演练', 72, '合格'), (12, 15, '2026-03-31', '通识安全', 96, '合格');
INSERT INTO subsidies VALUES (1, 1, 1, '交通补贴', 600.00, '已发放', '2025-05-10'), (2, 2, 2, '住宿补贴', 1200.00, '已发放', '2025-05-12'), (3, 4, 4, '交通补贴', 600.00, '待发放', NULL), (4, 5, 5, '伙食补贴', 900.00, '已发放', '2024-11-15'), (5, 6, 6, '住宿补贴', 1200.00, '已发放', '2025-06-01'), (6, 7, 8, '伙食补贴', 900.00, '已发放', '2025-06-03'), (7, 8, 9, '交通补贴', 600.00, '已发放', '2024-12-01'), (8, 11, 10, '伙食补贴', 900.00, '已驳回', NULL), (9, 13, 11, '住宿补贴', 1200.00, '已发放', '2025-05-20'), (10, 6, 7, '交通补贴', 600.00, '待发放', NULL);
INSERT INTO visits VALUES (1, 1, 1, '2025-06-10', '现场巡查', 0, '车间秩序良好'), (2, 2, 2, '2025-06-18', '线上回访', 1, '企业导师反馈沟通频次不足'), (3, 3, 3, '2023-06-30', '现场巡查', 1, '凭证归档滞后'), (4, 4, 4, '2025-07-08', '现场巡查', 2, '宿舍空调报修与安全网警示缺失'), (5, 5, 5, '2024-12-06', '线上回访', 0, '教学任务衔接顺畅'), (6, 3, 6, '2025-08-15', '线上回访', 0, '数据权限已开通'), (7, 6, 8, '2025-08-20', '现场巡查', 1, '检测仪器台账待更新'), (8, 8, 10, '2025-08-22', '线上回访', 1, '化验室通风待改进');
INSERT INTO disputes VALUES (1, 7, '超时加班', '2024-05-20', '已解决', 3600.00), (2, 4, '工伤争议', '2025-08-02', '调解中', 88000.00), (3, 12, '岗位不符', '2026-05-11', '受理中', 0.00), (4, 9, '薪酬纠纷', '2025-01-08', '已解决', 5400.00), (5, 6, '超时加班', '2025-09-12', '调解中', 7200.00), (6, 2, '薪酬纠纷', '2025-10-05', '已关闭', 0.00);
