-- SQLSparrow schema s0278 · 领域=政务 · naming=en · comments=no
-- 业务子域：公共租赁住房保障（辖区/项目房源/申请审核/摇号配租/合同租金/资格复核/诉求工单）
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    district_name TEXT NOT NULL,
    hotline TEXT NOT NULL,
    officer_count INTEGER NOT NULL
);
CREATE TABLE housing_projects (
    project_id INTEGER PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    project_name TEXT NOT NULL,
    address TEXT NOT NULL,
    total_units INTEGER NOT NULL,
    completed_year INTEGER NOT NULL
);
CREATE TABLE buildings (
    building_id INTEGER PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES housing_projects(project_id),
    building_no TEXT NOT NULL,
    floors INTEGER NOT NULL,
    has_elevator TEXT NOT NULL
);
CREATE TABLE housing_units (
    unit_id INTEGER PRIMARY KEY,
    building_id INTEGER NOT NULL REFERENCES buildings(building_id),
    room_no TEXT NOT NULL,
    area_sqm REAL NOT NULL,
    unit_type TEXT NOT NULL,
    unit_status TEXT NOT NULL
);
CREATE TABLE applicants (
    applicant_id INTEGER PRIMARY KEY,
    head_name TEXT NOT NULL,
    id_card_no TEXT NOT NULL,
    household_size INTEGER NOT NULL,
    income_monthly REAL NOT NULL,
    register_date TEXT NOT NULL
);
CREATE TABLE family_members (
    member_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    member_name TEXT NOT NULL,
    relation TEXT NOT NULL,
    age INTEGER NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    apply_date TEXT NOT NULL,
    application_type TEXT NOT NULL,
    houhou_score REAL,
    review_status TEXT NOT NULL
);
CREATE TABLE document_checks (
    check_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    check_item TEXT NOT NULL,
    check_date TEXT NOT NULL,
    check_result TEXT NOT NULL,
    checker_name TEXT NOT NULL,
    material_pages INTEGER NOT NULL
);
CREATE TABLE lotteries (
    lottery_id INTEGER PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES housing_projects(project_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    lottery_date TEXT NOT NULL,
    quota INTEGER NOT NULL,
    lottery_status TEXT NOT NULL
);
CREATE TABLE lottery_results (
    result_id INTEGER PRIMARY KEY,
    lottery_id INTEGER NOT NULL REFERENCES lotteries(lottery_id),
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    rank_no INTEGER NOT NULL,
    is_selected TEXT NOT NULL
);
CREATE TABLE contracts (
    contract_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    unit_id INTEGER NOT NULL REFERENCES housing_units(unit_id),
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    monthly_rent REAL NOT NULL,
    contract_status TEXT NOT NULL
);
CREATE TABLE rent_payments (
    payment_id INTEGER PRIMARY KEY,
    contract_id INTEGER NOT NULL REFERENCES contracts(contract_id),
    pay_month TEXT NOT NULL,
    due_amount REAL NOT NULL,
    paid_amount REAL NOT NULL,
    pay_date TEXT,
    pay_status TEXT NOT NULL
);
CREATE TABLE maintenance_requests (
    request_id INTEGER PRIMARY KEY,
    unit_id INTEGER NOT NULL REFERENCES housing_units(unit_id),
    contract_id INTEGER REFERENCES contracts(contract_id),
    report_date TEXT NOT NULL,
    issue_type TEXT NOT NULL,
    repair_status TEXT NOT NULL,
    cost REAL NOT NULL
);
CREATE TABLE annual_reviews (
    review_id INTEGER PRIMARY KEY,
    contract_id INTEGER NOT NULL REFERENCES contracts(contract_id),
    review_year INTEGER NOT NULL,
    family_income REAL NOT NULL,
    still_eligible TEXT NOT NULL,
    review_date TEXT NOT NULL
);
CREATE TABLE complaint_tickets (
    ticket_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    submit_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    content_type TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO districts VALUES (1, '江汉区', '027-85481200', 12), (2, '武昌区', '027-88926530', 15), (3, '汉阳区', '027-84765219', 10), (4, '洪山区', '027-87653120', 13), (5, '硚口区', '027-83792560', 9);
INSERT INTO housing_projects VALUES (1, 1, '常青公寓', '常青路124号', 480, 2019), (2, 2, '南湖家园', '南湖大道旁', 620, 2020), (3, 3, '四新茗筑', '四新大道59号', 350, 2021), (4, 2, '白沙洲雅苑', '白沙洲大道208号', 410, 2022), (5, 4, '关山悦居', '关山大道311号', 520, 2023), (6, 1, '杨春湖畔', '杨春湖路66号', 300, 2024);
INSERT INTO buildings VALUES (1, 1, '1栋', 18, '是'), (2, 1, '2栋', 18, '是'), (3, 2, '3栋', 26, '是'), (4, 3, '1栋', 22, '是'), (5, 4, '5栋', 24, '是'), (6, 5, '2栋', 28, '是'), (7, 6, '1栋', 20, '是'), (8, 4, '6栋', 24, '否');
INSERT INTO housing_units VALUES (1, 1, '101', 48.5, '一居室', '已配租'), (2, 1, '502', 52.3, '一居室', '已配租'), (3, 2, '1103', 61.8, '二居室', '已退出'), (4, 3, '305', 58.4, '二居室', '待配租'), (5, 3, '1502', 66.2, '二居室', '待配租'), (6, 4, '806', 66.2, '二居室', '已配租'), (7, 5, '1704', 78.9, '三居室', '已配租'), (8, 5, '902', 78.9, '三居室', '维修中'), (9, 6, '1206', 62.5, '二居室', '已配租'), (10, 6, '601', 62.5, '二居室', '待配租'), (11, 7, '1808', 45.7, '一居室', '待配租'), (12, 2, '304', 52.3, '一居室', '已退出'), (13, 7, '903', 45.7, '一居室', '待配租'), (14, 8, '1205', 78.9, '三居室', '待配租'), (15, 4, '707', 58.4, '二居室', '待配租'), (16, 1, '804', 48.5, '一居室', '待配租');
INSERT INTO applicants VALUES (1, '李春华', '420106198503124421', 3, 3260.00, '2022-03-15'), (2, '王建军', '420102197907223312', 4, 4180.00, '2022-06-08'), (3, '张小凤', '420111199201095528', 1, 2470.00, '2022-11-20'), (4, '陈志强', '420105198605175530', 3, 3690.00, '2023-02-14'), (5, '刘丽娟', '420107199306234426', 1, 2150.00, '2023-08-05'), (6, '杨国富', '420103197411122230', 5, 4750.00, '2024-01-19'), (7, '赵美玲', '420112199802146631', 3, 2830.00, '2024-05-27'), (8, '黄文斌', '420104199509087715', 1, 3010.00, '2022-10-13'), (9, '周淑芬', '420108196305246620', 3, 3340.00, '2024-03-06'), (10, '吴俊杰', '420115200001128816', 1, 1980.00, '2025-09-21');
INSERT INTO family_members VALUES (1, 1, '周晓芸', '配偶', 38), (2, 1, '李小雨', '子女', 12), (3, 2, '何秀兰', '配偶', 45), (4, 2, '王浩宇', '子女', 17), (5, 2, '王浩然', '子女', 14), (6, 4, '吴桂芳', '配偶', 37), (7, 4, '陈思远', '子女', 9), (8, 6, '郑秀珍', '配偶', 49), (9, 6, '杨明轩', '子女', 20), (10, 6, '杨明杰', '子女', 16), (11, 6, '杨秀兰', '母亲', 74), (12, 7, '孙丽', '配偶', 27), (13, 9, '钱卫东', '配偶', 59), (14, 9, '周天磊', '子女', 24), (15, 7, '赵子墨', '子女', 3);
INSERT INTO applications VALUES (1, 1, 1, '2022-04-02', '新申请', 58.5, '通过'), (2, 2, 2, '2022-07-11', '新申请', 62.0, '通过'), (3, 3, 3, '2022-12-05', '新申请', 41.0, '通过'), (4, 4, 2, '2023-03-01', '新申请', 55.5, '通过'), (5, 5, 1, '2023-09-12', '新申请', 38.5, '通过'), (6, 6, 3, '2024-02-20', '新申请', 49.0, '通过'), (7, 7, 4, '2024-06-14', '新申请', 60.5, '通过'), (8, 8, 2, '2022-12-20', '新申请', 36.0, '通过'), (9, 9, 4, '2024-07-05', '新申请', 44.0, '通过'), (10, 10, 1, '2025-10-15', '新申请', 33.5, '待审核'), (11, 1, 1, '2025-08-03', '续租', NULL, '通过'), (12, 2, 2, '2025-07-19', '续租', NULL, '不通过'), (13, 5, 1, '2026-03-01', '变更', 40.0, '公示中'), (14, 8, 2, '2026-06-18', '新申请', 37.5, '审核中');
INSERT INTO document_checks VALUES (1, 1, '收入核验', '2022-04-10', '通过', '马晓峰', 12), (2, 1, '住房核验', '2022-04-10', '通过', '马晓峰', 8), (3, 1, '户籍核验', '2022-04-11', '通过', '李文娟', 6), (4, 2, '收入核验', '2022-07-18', '通过', '马晓峰', 15), (5, 2, '住房核验', '2022-07-18', '通过', '李文娟', 9), (6, 3, '收入核验', '2022-12-12', '退回补件', '高倩', 5), (7, 3, '收入核验', '2022-12-24', '通过', '高倩', 11), (8, 4, '社保核验', '2023-03-08', '通过', '高倩', 14), (9, 4, '住房核验', '2023-03-08', '通过', '马晓峰', 7), (10, 5, '收入核验', '2023-09-18', '通过', '李文娟', 10), (11, 6, '户籍核验', '2024-02-27', '通过', '高倩', 8), (12, 6, '社保核验', '2024-02-27', '通过', '马晓峰', 13), (13, 7, '收入核验', '2024-06-21', '通过', '李文娟', 9), (14, 8, '收入核验', '2024-11-15', '通过', '高倩', 10), (15, 12, '住房核验', '2025-07-25', '退回补件', '马晓峰', 4);
INSERT INTO lotteries VALUES (1, 1, 1, '2022-06-10', 60, '已完成'), (2, 2, 2, '2023-01-16', 80, '已完成'), (3, 3, 3, '2024-04-22', 50, '已完成'), (4, 5, 4, '2024-08-30', 70, '已完成'), (5, 6, 1, '2026-03-20', 45, '未开始');
INSERT INTO lottery_results VALUES (1, 1, 1, 3, '中签'), (2, 1, 5, 41, '候补'), (3, 2, 2, 1, '中签'), (4, 2, 4, 18, '中签'), (5, 3, 3, 7, '中签'), (6, 3, 6, 22, '中签'), (7, 4, 7, 12, '中签'), (8, 2, 8, 88, '未中签'), (9, 4, 9, 55, '未中签');
INSERT INTO contracts VALUES (1, 1, 1, '2025-08-15', '2028-08-14', 640.00, '履约中'), (2, 2, 3, '2023-02-01', '2026-01-31', 780.00, '已退租'), (3, 3, 6, '2024-06-01', '2027-05-31', 690.00, '履约中'), (4, 4, 4, '2023-05-01', '2026-04-30', 740.00, '已到期'), (5, 5, 2, '2023-11-01', '2026-10-31', 650.00, '履约中'), (6, 6, 9, '2024-05-01', '2027-04-30', 700.00, '履约中'), (7, 7, 7, '2024-09-01', '2027-08-31', 820.00, '履约中');
INSERT INTO rent_payments VALUES (1, 5, '2025-08', 650.00, 650.00, '2025-08-05', '正常缴纳'), (2, 5, '2025-09', 650.00, 650.00, '2025-09-04', '正常缴纳'), (3, 5, '2025-10', 650.00, 650.00, '2025-11-02', '逾期补缴'), (4, 5, '2025-11', 650.00, 650.00, '2025-11-06', '正常缴纳'), (5, 3, '2025-09', 690.00, 690.00, '2025-09-08', '正常缴纳'), (6, 3, '2025-10', 690.00, 690.00, '2025-10-09', '正常缴纳'), (7, 3, '2025-11', 690.00, 345.00, '2025-11-10', '欠缴'), (8, 1, '2025-09', 640.00, 640.00, '2025-09-06', '正常缴纳'), (9, 1, '2025-10', 640.00, 640.00, '2025-10-07', '正常缴纳'), (10, 1, '2026-04', 640.00, 640.00, '2026-04-06', '正常缴纳'), (11, 6, '2025-12', 700.00, 700.00, '2025-12-05', '正常缴纳'), (12, 6, '2026-05', 700.00, 700.00, '2026-05-08', '正常缴纳'), (13, 7, '2026-06', 820.00, 820.00, '2026-06-09', '正常缴纳'), (14, 7, '2026-10', 820.00, 0.00, NULL, '欠缴');
INSERT INTO maintenance_requests VALUES (1, 1, 1, '2025-09-20', '水电', '已完成', 180.00), (2, 2, 5, '2025-11-03', '管道', '已完成', 460.00), (3, 6, 3, '2026-02-17', '门窗', '已完成', 220.00), (4, 9, 6, '2026-03-29', '墙面', '已完成', 350.00), (5, 8, NULL, '2026-05-14', '水电', '待派单', 0.00), (6, 7, 7, '2026-06-21', '管道', '维修中', 780.00);
INSERT INTO annual_reviews VALUES (1, 1, 2025, 3480.00, '符合', '2025-08-01'), (2, 3, 2025, 2590.00, '符合', '2025-05-20'), (3, 5, 2025, 2430.00, '符合', '2025-11-10'), (4, 6, 2025, 5130.00, '不再符合', '2025-04-15'), (5, 7, 2025, 3010.00, '符合', '2025-09-08');
INSERT INTO complaint_tickets VALUES (1, 2, '2026-02-10', '12345热线', '分配不公', '已答复'), (2, 9, '2025-01-20', '现场窗口', '流程拖延', '已答复'), (3, 5, '2025-12-03', '网上信访', '租金异议', '不满意重办'), (4, 7, '2024-10-18', '12345热线', '房屋质量', '已答复'), (5, 8, '2023-02-14', '网上信访', '流程拖延', '待答复');
