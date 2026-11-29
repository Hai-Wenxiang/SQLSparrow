-- SQLSparrow schema s0108 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE government_departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    service_hotline TEXT,
    office_address TEXT,
    staff_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE service_items (
    item_id INTEGER PRIMARY KEY,
    item_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES government_departments(dept_id),
    handling_days INTEGER NOT NULL,
    fee REAL NOT NULL DEFAULT 0,
    is_online INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE applicants (
    applicant_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    id_card_no TEXT NOT NULL,
    phone TEXT,
    district TEXT,
    visit_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    submit_date TEXT NOT NULL,
    is_urgent INTEGER NOT NULL DEFAULT 0,
    status TEXT NOT NULL,
    result_date TEXT
);
CREATE TABLE evaluations (
    evaluation_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    satisfaction_score INTEGER NOT NULL,
    comment TEXT,
    evaluation_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO government_departments VALUES (1, '市公安局户政管理处', '0571-87280110', '市政路88号', 45), (2, '市市场监督管理局', '0571-85592266', '解放东路200号', 60), (3, '市人力资源和社会保障局', '0571-12333', '凤起路580号', 82), (4, '市不动产登记中心', '0571-87612345', '江锦路50号', 38), (5, '市医疗保障局', '0571-85112393', '体育场路379号', 51), (6, '市住房公积金管理中心', '0571-12329', '延安路456号', 40);
INSERT INTO service_items VALUES (1, '户口迁移办理', 1, 5, 0.00, 1), (2, '居民身份证换领', 1, 7, 20.00, 1), (3, '营业执照设立登记', 2, 3, 0.00, 1), (4, '食品经营许可证核发', 2, 12, 0.00, 0), (5, '社保卡申领', 3, 10, 0.00, 1), (6, '职工养老保险关系转移', 3, 15, 0.00, 1), (7, '不动产首次登记', 4, 15, 80.00, 0), (8, '不动产抵押登记', 4, 5, 80.00, 0), (9, '医保异地就医备案', 5, 1, 0.00, 1), (10, '门诊费用报销', 5, 10, 0.00, 0), (11, '公积金提取审批', 6, 2, 0.00, 1), (12, '公积金贷款申请', 6, 20, 0.00, 0);
INSERT INTO applicants VALUES (1, '陈志斌', '330102199203154433', '13857001122', '上城区', 4), (2, '黄雅静', '330105198811026677', '13957002233', '拱墅区', 2), (3, '吴俊杰', '330108199507209911', '15057003344', '西湖区', 3), (4, '徐丽华', '330106197903093320', '13657004455', '滨江区', 5), (5, '高翔宇', '330103200001125512', '18757005566', '上城区', 1), (6, '林淑芬', '330104198506186629', '15857006677', '钱塘区', 2), (7, '郑凯', '330111199212258866', '13557007788', '余杭区', 3), (8, '王梦洁', '330102199709304421', '15157008899', '临平区', 1), (9, '罗建国', '330105196511087734', '13857009900', '拱墅区', 6), (10, '赵一诺', '330109200207173315', '17757001002', '萧山区', 2);
INSERT INTO applications VALUES (1, 1, 1, '2022-03-14', 0, '已办结', '2022-03-18'), (2, 3, 2, '2022-06-21', 0, '已办结', '2022-06-23'), (3, 5, 3, '2022-10-11', 0, '已办结', '2022-10-19'), (4, 11, 4, '2023-01-09', 1, '已办结', '2023-01-10'), (5, 2, 5, '2023-05-16', 0, '已办结', '2023-05-22'), (6, 7, 6, '2023-09-27', 0, '已办结', '2023-10-11'), (7, 9, 7, '2023-12-05', 0, '已办结', '2023-12-05'), (8, 4, 8, '2024-04-18', 0, '已办结', '2024-04-29'), (9, 12, 9, '2024-08-22', 0, '已办结', '2024-09-10'), (10, 1, 10, '2024-11-30', 0, '已退回', '2024-12-04'), (11, 6, 1, '2025-03-19', 0, '已办结', '2025-04-02'), (12, 8, 2, '2025-06-25', 0, '已办结', '2025-06-30'), (13, 10, 3, '2025-09-08', 0, '已办结', '2025-09-17'), (14, 11, 4, '2025-12-15', 1, '已办结', '2025-12-16'), (15, 2, 5, '2026-02-10', 0, '受理中', NULL), (16, 3, 6, '2026-05-28', 0, '已办结', '2026-05-30'), (17, 9, 7, '2026-08-14', 1, '已办结', '2026-08-14'), (18, 11, 8, '2026-10-06', 0, '受理中', NULL);
INSERT INTO evaluations VALUES (1, 1, 5, '材料一次通过，效率很高', '2022-03-19'), (2, 2, 4, '窗口排队久了点，其他都顺利', '2022-06-25'), (3, 4, 5, '手机上就能办，很方便', '2023-01-11'), (4, 6, 3, '材料补了两次才通过', '2023-10-13'), (5, 7, 5, '当天备案当天生效', '2023-12-06'), (6, 8, 4, '现场核验等了半小时', '2024-05-06'), (7, 9, 2, '流程说明不够清楚，来回跑了两趟', '2024-09-18'), (8, 11, 5, '线上提交第二天就到账', '2025-04-04'), (9, 12, 5, '比预期快很多', '2025-07-01'), (10, 16, 5, '全程网办，体验很好', '2026-06-02');
