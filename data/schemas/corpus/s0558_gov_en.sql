-- SQLSparrow schema s0558 · 领域=政务 · naming=en · comments=no
-- 子域=法律援助中心（案件申请受理/经济状况核查/律师指派/办案进度/办案补贴/满意度回访）
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    district_name TEXT NOT NULL,
    resident_count INTEGER NOT NULL,
    legal_aid_budget REAL NOT NULL
);
CREATE TABLE aid_centers (
    center_id INTEGER PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    center_name TEXT NOT NULL,
    address TEXT NOT NULL,
    phone TEXT NOT NULL,
    open_year INTEGER NOT NULL,
    staff_count INTEGER NOT NULL
);
CREATE TABLE lawyers (
    lawyer_id INTEGER PRIMARY KEY,
    center_id INTEGER NOT NULL REFERENCES aid_centers(center_id),
    lawyer_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    specialty TEXT NOT NULL,
    cases_handled INTEGER NOT NULL,
    license_year INTEGER NOT NULL
);
CREATE TABLE case_categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL,
    legal_basis TEXT NOT NULL,
    is_priority TEXT NOT NULL
);
CREATE TABLE applicants (
    applicant_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    phone TEXT NOT NULL,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    occupation TEXT NOT NULL,
    group_type TEXT NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    category_id INTEGER NOT NULL REFERENCES case_categories(category_id),
    center_id INTEGER NOT NULL REFERENCES aid_centers(center_id),
    apply_date TEXT NOT NULL,
    monthly_income REAL NOT NULL,
    case_brief TEXT NOT NULL,
    application_status TEXT NOT NULL
);
CREATE TABLE income_verifications (
    verification_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    verifier TEXT NOT NULL,
    verify_date TEXT NOT NULL,
    income_declared REAL NOT NULL,
    income_confirmed REAL NOT NULL,
    result TEXT NOT NULL
);
CREATE TABLE assignments (
    assignment_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    lawyer_id INTEGER NOT NULL REFERENCES lawyers(lawyer_id),
    assign_date TEXT NOT NULL,
    case_stage TEXT NOT NULL,
    assign_status TEXT NOT NULL
);
CREATE TABLE case_updates (
    update_id INTEGER PRIMARY KEY,
    assignment_id INTEGER NOT NULL REFERENCES assignments(assignment_id),
    update_date TEXT NOT NULL,
    update_type TEXT NOT NULL,
    update_note TEXT NOT NULL,
    next_action TEXT NOT NULL
);
CREATE TABLE subsidies (
    subsidy_id INTEGER PRIMARY KEY,
    lawyer_id INTEGER NOT NULL REFERENCES lawyers(lawyer_id),
    assignment_id INTEGER NOT NULL REFERENCES assignments(assignment_id),
    subsidy_date TEXT NOT NULL,
    base_subsidy REAL NOT NULL,
    bonus REAL NOT NULL,
    total REAL NOT NULL,
    payout_status TEXT NOT NULL
);
CREATE TABLE satisfaction_surveys (
    survey_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    survey_date TEXT NOT NULL,
    service_score INTEGER NOT NULL,
    outcome_score INTEGER NOT NULL,
    comment TEXT NOT NULL,
    follow_up TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO districts VALUES (1, '上城区', 730000, 5200000.00), (2, '拱墅区', 980000, 6500000.00), (3, '西湖区', 1120000, 7800000.00), (4, '滨江区', 520000, 3900000.00), (5, '余杭区', 1450000, 8600000.00), (6, '临平区', 1080000, 6100000.00);
INSERT INTO aid_centers VALUES (1, 1, '上城区法律援助中心', '惠民路 21 号', '0571-87812991', 1999, 12), (2, 2, '拱墅区法律援助中心', '可乐东路 188 号', '0571-88290367', 2002, 15), (3, 3, '西湖区法律援助中心', '文一西路 56 号', '0571-87062845', 1998, 18), (4, 3, '西湖区玉古工作站', '玉古路 173 号', '0571-87972233', 2015, 6), (5, 4, '滨江区法律援助中心', '江南大道 100 号', '0571-86602917', 2004, 9), (6, 5, '余杭区法律援助中心', '南苑街道迎宾路 366 号', '0571-86223458', 2001, 14), (7, 5, '余杭区未来科技城工作站', '文一西路 998 号', '0571-88695502', 2019, 8), (8, 6, '临平区法律援助中心', '临平大道 28 号', '0571-86110577', 2003, 11);
INSERT INTO lawyers VALUES (1, 1, '沈望舒', '女', '劳动争议', 216, 2008), (2, 1, '祁明远', '男', '工伤赔偿', 178, 2011), (3, 2, '阮朝云', '女', '婚姻家事', 305, 2006), (4, 2, '穆子期', '男', '刑事案件', 142, 2014), (5, 3, '柳拂衣', '女', '劳动争议', 267, 2010), (6, 3, '傅青崖', '男', '交通事故', 198, 2012), (7, 4, '顾晚舟', '女', '消费者权益', 96, 2018), (8, 5, '岑砚秋', '男', '工伤赔偿', 154, 2013), (9, 5, '白雪衣', '女', '赡养抚养', 133, 2016), (10, 6, '聂怀远', '男', '刑事案件', 187, 2009), (11, 6, '孟疏影', '女', '婚姻家事', 241, 2012), (12, 7, '宋照野', '男', '劳动争议', 88, 2020), (13, 8, '秦晚棠', '女', '赡养抚养', 117, 2015), (14, 8, '霍去疾', '男', '交通事故', 105, 2017);
INSERT INTO case_categories VALUES (1, '劳动争议', '《劳动合同法》《劳动争议调解仲裁法》', '是'), (2, '工伤赔偿', '《工伤保险条例》', '是'), (3, '婚姻家事', '《民法典》婚姻家庭编', '否'), (4, '赡养抚养', '《民法典》婚姻家庭编', '是'), (5, '交通事故', '《民法典》侵权责任编', '否'), (6, '刑事案件', '《刑事诉讼法》', '是'), (7, '消费者权益', '《消费者权益保护法》', '否');
INSERT INTO applicants VALUES (1, '吴长贵', '男', '13735680291', 3, '建筑瓦工', '农民工'), (2, '郑秀兰', '女', '13869240715', 2, '退休纺织工', '老年人'), (3, '高远航', '男', '13650784923', 1, '快递员', '农民工'), (4, '林晚音', '女', '13981756204', 3, '服装厂缝纫工', '农民工'), (5, '赵铁柱', '男', '13578429610', 5, '装修工', '农民工'), (6, '孙玉梅', '女', '13409257836', 4, '保洁员', '低保户'), (7, '周柏松', '男', '13378469520', 6, '货车司机', '无'), (8, '陈默', '男', '13259671408', 3, '软件工程师', '无'), (9, '黄彩霞', '女', '13184520973', 2, '保姆', '农民工'), (10, '徐鸿飞', '男', '13074936582', 5, '外卖骑手', '农民工'), (11, '马春花', '女', '13935087264', 1, '个体摊主', '无'), (12, '方志明', '男', '13826475091', 6, '机械操作工', '残疾人'), (13, '许晴川', '女', '13791580346', 5, '幼教老师', '无'), (14, '石磊', '男', '13690841257', 4, '焊工', '农民工'), (15, '罗香凝', '女', '13541798062', 1, '超市理货员', '老年人'), (16, '唐启铭', '男', '13480539716', 6, '退役士兵', '军人军属');
INSERT INTO applications VALUES (1, 1, 1, 3, '2022-03-14', 4600.00, '幕墙项目欠薪 3.2 万元', '已批准'), (2, 2, 4, 2, '2022-06-20', 3200.00, '追索赡养费', '已批准'), (3, 3, 7, 1, '2022-09-08', 5800.00, '网购二手事故车欺诈', '已批准'), (4, 4, 1, 3, '2022-12-15', 4200.00, '违法解除劳动合同', '已批准'), (5, 5, 2, 6, '2023-03-27', 5100.00, '脚手架坠落十级伤残', '已批准'), (6, 6, 2, 5, '2023-05-16', 2900.00, '保洁作业烧伤赔偿', '材料补正'), (7, 7, 5, 8, '2023-08-03', 7200.00, '货运事故车损索赔', '已批准'), (8, 8, 7, 3, '2023-10-11', 15000.00, '课程机构闭店退款', '已驳回'), (9, 9, 1, 2, '2024-01-22', 3800.00, '家政公司拖欠工资', '已批准'), (10, 10, 1, 6, '2024-04-09', 6500.00, '骑手工伤认定争议', '已批准'), (11, 11, 3, 1, '2024-07-18', 8900.00, '离婚财产分割', '已批准'), (12, 12, 2, 8, '2024-09-25', 4700.00, '冲床压伤七级伤残', '已批准'), (13, 13, 3, 7, '2025-01-14', 6800.00, '抚养权变更', '已批准'), (14, 14, 2, 5, '2025-04-30', 5400.00, '电弧灼伤赔偿', '审核中'), (15, 15, 7, 1, '2025-08-12', 3600.00, '超市过期食品赔偿', '已批准'), (16, 16, 6, 8, '2025-11-06', 5900.00, '军人军属涉法纠纷', '已批准'), (17, 1, 1, 3, '2026-02-19', 4800.00, '新项目再次欠薪', '已批准'), (18, 6, 4, 5, '2026-06-24', 3100.00, '追索赡养费并变更', '待受理');
INSERT INTO income_verifications VALUES (1, 1, '沈望舒', '2022-03-18', 4600.00, 4500.00, '相符'), (2, 2, '阮朝云', '2022-06-24', 3200.00, 3200.00, '相符'), (3, 3, '祁明远', '2022-09-12', 5800.00, 6100.00, '相符'), (4, 4, '柳拂衣', '2022-12-19', 4200.00, 3900.00, '相符'), (5, 5, '聂怀远', '2023-04-02', 5100.00, 4800.00, '相符'), (6, 7, '孟疏影', '2023-08-08', 7200.00, 7000.00, '相符'), (7, 9, '阮朝云', '2024-01-26', 3800.00, 3600.00, '不符'), (8, 10, '宋照野', '2024-04-15', 6500.00, 6600.00, '相符'), (9, 11, '沈望舒', '2024-07-22', 8900.00, 8900.00, '相符'), (10, 12, '秦晚棠', '2024-10-09', 4700.00, 4500.00, '相符'), (11, 15, '顾晚舟', '2025-08-15', 3600.00, 3400.00, '相符'), (12, 16, '霍去疾', '2025-11-11', 5900.00, 5900.00, '待复核');
INSERT INTO assignments VALUES (1, 1, 5, '2022-03-22', '仲裁', '已结案'), (2, 2, 3, '2022-06-28', '一审', '已结案'), (3, 3, 6, '2022-09-15', '一审', '已结案'), (4, 4, 1, '2022-12-21', '仲裁', '已结案'), (5, 5, 8, '2023-04-10', '一审', '已结案'), (6, 7, 10, '2023-08-14', '一审', '已结案'), (7, 9, 3, '2024-02-01', '仲裁', '已结案'), (8, 10, 12, '2024-04-22', '劳动监察', '已更换律师'), (9, 11, 1, '2024-07-25', '一审', '已结案'), (10, 12, 13, '2024-10-15', '一审', '已结案'), (11, 15, 7, '2025-08-20', '调解', '已结案'), (12, 16, 14, '2025-11-12', '调解', '已结案'), (13, 17, 5, '2026-02-26', '仲裁', '进行中'), (14, 10, 5, '2024-06-03', '仲裁', '已结案');
INSERT INTO case_updates VALUES (1, 1, '2022-04-06', '立案', '向区劳动人事争议仲裁委递交申请', '等待开庭'), (2, 1, '2022-05-18', '调解', '单位同意分期支付欠薪', '监督履行'), (3, 1, '2022-08-30', '结案', '三期工资全部到账', '归档'), (4, 2, '2022-07-15', '开庭', '一审判决被告按月支付赡养费', '如有上诉应对'), (5, 2, '2022-09-01', '结案', '判决生效', '归档'), (6, 3, '2022-10-20', '开庭', '主张退一赔三', '待判决'), (7, 3, '2022-11-24', '结案', '调解结案退车赔款', '归档'), (8, 4, '2023-01-10', '开庭', '仲裁庭组织质证', '待裁决'), (9, 4, '2023-02-14', '结案', '裁决赔偿 4.8 万元', '归档'), (10, 5, '2023-05-22', '立案', '工伤等级已评定', '开庭索赔'), (11, 5, '2023-07-08', '结案', '获赔 16.5 万元', '归档'), (12, 6, '2023-09-05', '开庭', '保险公司对车损金额有异议', '补充评估'), (13, 6, '2023-10-16', '结案', '按评估价 70% 调解', '归档'), (14, 7, '2024-03-12', '立案', '仲裁申请已受理', '等待开庭'), (15, 8, '2024-05-10', '开庭', '劳动监察现场核查考勤记录', '责令补发'), (16, 14, '2024-07-01', '结案', '公司补发工资并缴社保', '归档'), (17, 9, '2024-08-15', '调解', '一审调解分割房产', '按协议履行'), (18, 13, '2026-04-10', '立案', '仲裁申请受理', '等待开庭');
INSERT INTO subsidies VALUES (1, 5, 1, '2022-09-10', 1500.00, 300.00, 1800.00, '已发放'), (2, 3, 2, '2022-09-20', 1500.00, 0.00, 1500.00, '已发放'), (3, 6, 3, '2022-12-02', 1800.00, 400.00, 2200.00, '已发放'), (4, 1, 4, '2023-03-01', 1500.00, 0.00, 1500.00, '已发放'), (5, 8, 5, '2023-08-10', 2000.00, 500.00, 2500.00, '已发放'), (6, 10, 6, '2023-11-06', 1800.00, 200.00, 2000.00, '已发放'), (7, 3, 7, '2024-04-10', 1500.00, 0.00, 1500.00, '待发放'), (8, 5, 14, '2024-08-01', 1200.00, 0.00, 1200.00, '退回重算'), (9, 1, 9, '2024-09-12', 1800.00, 300.00, 2100.00, '已发放'), (10, 13, 10, '2025-01-20', 2000.00, 600.00, 2600.00, '待发放');
INSERT INTO satisfaction_surveys VALUES (1, 1, '2022-09-15', 5, 4, '律师很负责，工资追回来了', '否'), (2, 2, '2022-09-05', 4, 4, '流程慢了点，结果满意', '否'), (3, 3, '2022-12-01', 5, 5, '车退了钱也赔了', '否'), (4, 4, '2023-03-05', 4, 5, '裁决赔偿比预期高', '否'), (5, 5, '2023-08-12', 5, 5, '从认定到索赔全程帮忙', '否'), (6, 7, '2023-11-10', 3, 3, '开庭排期等太久', '是'), (7, 9, '2024-04-15', 4, 4, '工资到账了', '否'), (8, 10, '2024-07-20', 2, 3, '换了律师才推进，前期沟通差', '是'), (9, 11, '2024-09-01', 5, 4, '分割方案还算公平', '否'), (10, 12, '2025-02-10', 5, 5, '伤残赔偿很顺利', '否'), (11, 15, '2025-09-05', 4, 5, '超市赔付很快', '否'), (12, 16, '2026-01-15', 5, 5, '军属优先受理很暖心', '否');
