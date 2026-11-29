-- SQLSparrow schema s0168 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    dept_level TEXT NOT NULL,
    address TEXT NOT NULL,
    phone TEXT NOT NULL,
    window_count INTEGER NOT NULL
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    staff_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    position TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    is_leader INTEGER NOT NULL
);
CREATE TABLE service_items (
    item_id INTEGER PRIMARY KEY,
    item_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    category TEXT NOT NULL,
    process_days INTEGER NOT NULL,
    fee REAL NOT NULL
);
CREATE TABLE applicants (
    applicant_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    cert_no TEXT NOT NULL,
    phone TEXT NOT NULL,
    applicant_type TEXT NOT NULL,
    apply_count INTEGER NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    apply_date TEXT NOT NULL,
    handler_id INTEGER NOT NULL REFERENCES staff(staff_id),
    status TEXT NOT NULL,
    finish_date TEXT,
    urgency_level INTEGER NOT NULL
);
CREATE TABLE materials (
    material_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    material_name TEXT NOT NULL,
    copy_count INTEGER NOT NULL,
    check_result TEXT NOT NULL,
    check_date TEXT NOT NULL
);
CREATE TABLE approvals (
    approval_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    step_name TEXT NOT NULL,
    step_order INTEGER NOT NULL,
    approver_id INTEGER NOT NULL REFERENCES staff(staff_id),
    approve_date TEXT NOT NULL,
    result TEXT NOT NULL,
    opinion TEXT
);
CREATE TABLE certificates (
    cert_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    cert_no TEXT NOT NULL,
    issue_date TEXT NOT NULL,
    valid_until TEXT NOT NULL,
    renew_count INTEGER NOT NULL
);
CREATE TABLE complaints (
    complaint_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    complaint_content TEXT NOT NULL,
    complaint_date TEXT NOT NULL,
    status TEXT NOT NULL,
    reply TEXT,
    satisfaction INTEGER
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '市场监督管理局', '市级', '杭州市解放东路18号', '0571-87111111', 12), (2, '公安局出入境管理处', '市级', '杭州市惠民路66号', '0571-87222222', 8), (3, '人力资源和社会保障局', '市级', '杭州市天目山路35号', '0571-87333333', 10), (4, '住房和城乡建设局', '市级', '杭州市钱江路268号', '0571-87444444', 6), (5, '国家税务总局杭州市税务局', '市级', '杭州市建国南路306号', '0571-87555555', 9), (6, '医疗保障局上城分局', '区级', '杭州市惠民路22号', '0571-87666666', 4);
INSERT INTO staff VALUES (1, '陈慧敏', 1, '首席代表', '2015-03-10', 1), (2, '李国庆', 1, '受理岗', '2018-06-01', 0), (3, '王雪梅', 2, '审批岗', '2016-09-20', 1), (4, '张明浩', 2, '受理岗', '2020-11-15', 0), (5, '刘芳芳', 3, '审批岗', '2017-04-12', 1), (6, '赵春生', 3, '咨询岗', '2021-08-30', 0), (7, '孙丽华', 4, '审批岗', '2019-02-25', 1), (8, '周建国', 4, '受理岗', '2022-05-09', 0), (9, '吴雅琴', 5, '审批岗', '2016-12-05', 1), (10, '郑晓峰', 6, '咨询岗', '2023-03-18', 0);
INSERT INTO service_items VALUES (1, '营业执照办理', 1, '市场主体登记', 5, 0.00), (2, '食品经营许可证核发', 1, '行政许可', 12, 0.00), (3, '普通护照签发', 2, '出入境管理', 7, 120.00), (4, '港澳通行证签注', 2, '出入境管理', 5, 15.00), (5, '社保卡挂失与补办', 3, '社会保险', 3, 20.00), (6, '公积金提取审批', 3, '住房公积金', 4, 0.00), (7, '建筑工程施工许可证核发', 4, '工程建设', 15, 0.00), (8, '个人所得税年度汇算清缴', 5, '税收征管', 2, 0.00), (9, '医保异地就医备案', 6, '医疗保险', 1, 0.00);
INSERT INTO applicants VALUES (1, '杭州云帆网络科技有限公司', '91330106MA2H3XY45K', '13805711223', '企业', 4), (2, '杭州锦时餐饮管理有限公司', '91330105MA2B9ZL77Q', '13906622334', '企业', 2), (3, '张伟明', '330102198803124512', '13899112233', '个人', 3), (4, '李晓琳', '330106199205096728', '13755664477', '个人', 2), (5, '王建国', '330108197906152334', '15988776655', '个人', 2), (6, '浙江宏图建设工程有限公司', '91330108MA2C7QWW9X', '13666554433', '企业', 1), (7, '陈美玲', '330103199110284466', '18966778899', '个人', 3), (8, '刘志强', '330104198507193311', '13788990022', '个人', 1), (9, '杭州晨曦教育咨询有限公司', '91330106MA2D1KPL3M', '15868779900', '企业', 2), (10, '赵雅静', '330105199607214400', '18605718899', '个人', 1);
INSERT INTO applications VALUES (1, 1, 1, '2022-03-14', 2, '已办结', '2022-03-18', 1), (2, 2, 2, '2022-06-20', 1, '已办结', '2022-07-01', 1), (3, 3, 3, '2022-10-09', 3, '已办结', '2022-10-16', 1), (4, 5, 4, '2023-01-11', 5, '已办结', '2023-01-13', 1), (5, 6, 4, '2023-04-18', 6, '已办结', '2023-04-21', 1), (6, 7, 6, '2023-08-22', 7, '已办结', '2023-09-05', 1), (7, 8, 5, '2024-02-29', 9, '已办结', '2024-03-01', 1), (8, 3, 7, '2024-05-16', 4, '已办结', '2024-05-23', 1), (9, 9, 8, '2024-09-03', 10, '已办结', '2024-09-03', 1), (10, 1, 9, '2024-11-25', 2, '已办结', '2024-12-02', 1), (11, 4, 10, '2025-03-06', 3, '已办结', '2025-03-11', 1), (12, 2, 1, '2025-06-17', 1, '已办结', '2025-07-01', 2), (13, 5, 3, '2025-09-10', 5, '已办结', '2025-09-12', 1), (14, 6, 7, '2025-12-08', 6, '已办结', '2025-12-11', 1), (15, 8, 8, '2026-01-20', 9, '已办结', '2026-01-21', 1), (16, 9, 5, '2026-02-14', 10, '已办结', '2026-02-14', 1), (17, 7, 2, '2026-03-02', 8, '审批中', NULL, 2), (18, 3, 9, '2026-03-10', 4, '待受理', NULL, 3);
INSERT INTO materials VALUES (1, 1, '公司章程', 2, '合格', '2022-03-14'), (2, 1, '股东会决议', 1, '合格', '2022-03-14'), (3, 1, '经营场所租赁合同', 1, '合格', '2022-03-15'), (4, 2, '食品经营操作流程文件', 1, '合格', '2022-06-21'), (5, 2, '从业人员健康证明', 6, '合格', '2022-06-22'), (6, 2, '经营场所平面图', 2, '需补正', '2022-06-22'), (7, 2, '经营场所平面图(补正)', 2, '合格', '2022-06-26'), (8, 3, '居民身份证', 1, '合格', '2022-10-09'), (9, 3, '近期免冠照片', 2, '合格', '2022-10-09'), (10, 6, '施工图设计文件审查合格书', 2, '合格', '2023-08-23'), (11, 6, '建设工程中标通知书', 1, '合格', '2023-08-23'), (12, 7, '年度收入明细', 1, '合格', '2024-02-29'), (13, 7, '专项附加扣除资料', 1, '合格', '2024-02-29'), (14, 10, '全体投资人签署的申请文件', 1, '合格', '2024-11-25'), (15, 12, '食品安全管理制度文本', 1, '合格', '2025-06-18'), (16, 14, '购房合同及发票', 2, '合格', '2025-12-09'), (17, 17, '施工合同备案表', 1, '合格', '2026-03-02'), (18, 17, '安全生产承诺书', 1, '需补正', '2026-03-03'), (19, 16, '异地就医登记备案表', 1, '合格', '2026-02-14'), (20, 15, '全年收入及扣除凭证', 2, '合格', '2026-01-20');
INSERT INTO approvals VALUES (1, 1, '收件初审', 1, 2, '2022-03-14', '通过', '材料齐全，予以受理'), (2, 1, '核准登记', 2, 1, '2022-03-17', '通过', '符合登记条件'), (3, 2, '收件初审', 1, 2, '2022-06-20', '通过', '材料齐全，予以受理'), (4, 2, '现场核查', 2, 1, '2022-06-28', '通过', '后厨布局符合要求'), (5, 2, '许可决定', 3, 1, '2022-06-30', '通过', '同意核发许可证'), (6, 3, '受理审核', 1, 3, '2022-10-10', '通过', '信息一致'), (7, 3, '制证签发', 2, 3, '2022-10-15', '通过', '同意签发'), (8, 6, '初步审核', 1, 7, '2023-08-24', '通过', '图纸资料齐备'), (9, 6, '联合踏勘', 2, 7, '2023-08-29', '通过', '现场条件满足'), (10, 6, '许可决定', 3, 7, '2023-09-04', '通过', '同意核发施工许可'), (11, 7, '受理审核', 1, 9, '2024-03-01', '通过', '汇算数据比对无误'), (12, 9, '备案审核', 1, 10, '2024-09-03', '通过', '备案信息有效'), (13, 12, '收件初审', 1, 1, '2025-06-17', '通过', '予以受理'), (14, 12, '现场核查', 2, 1, '2025-06-24', '通过', '现场符合要求'), (15, 12, '许可决定', 3, 1, '2025-06-30', '通过', '同意核发许可证'), (16, 17, '收件初审', 1, 8, '2026-03-03', '退回', '安全生产承诺书需补正'), (17, 16, '备案审核', 1, 10, '2026-02-14', '通过', '即时办结'), (18, 13, '受理审核', 1, 5, '2025-09-11', '通过', '材料齐全'), (19, 10, '核准登记', 2, 2, '2024-12-01', '通过', '符合登记条件'), (20, 18, '收件初审', 1, 4, '2026-03-11', '待定', '排队等候受理');
INSERT INTO certificates VALUES (1, 1, '91330106MA2H3XY45K', '2022-03-18', '2032-03-17', 0), (2, 2, 'JY13301050012345', '2022-07-01', '2027-06-30', 0), (3, 3, 'E12345678', '2022-10-16', '2032-10-15', 0), (4, 4, '330106199205096728', '2023-01-13', '2028-01-12', 1), (5, 6, '330108202309005566', '2023-09-05', '2026-09-04', 0), (6, 10, '91330106MA2D1KPL3M', '2024-12-02', '2034-12-01', 0), (7, 11, 'E98765432', '2025-03-11', '2035-03-10', 0), (8, 12, 'JY13301050067890', '2025-07-01', '2030-06-30', 0);
INSERT INTO complaints VALUES (1, 6, '窗口告知材料清单不清晰导致多跑一次', '2023-08-30', '已办结', '已向申请人致歉并重新梳理办事指南', 4), (2, 12, '现场核查预约时间过长', '2025-06-25', '已办结', '已增加核查排期班次', 4), (3, 17, '退回意见未一次性告知全部问题', '2026-03-05', '办理中', NULL, NULL), (4, 4, '制证进度查询电话无人接听', '2023-01-15', '已办结', '已开通线上进度查询', 3), (5, 13, '材料邮寄签收反馈不及时', '2025-09-15', '已办结', '已对接EMS签收短信提醒', 5), (6, 7, '汇算清缴页面卡顿', '2024-03-02', '已办结', '系统已完成升级优化', 2);
