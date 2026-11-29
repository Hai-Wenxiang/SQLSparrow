-- SQLSparrow schema s0158 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE agencies (
    agency_id INTEGER PRIMARY KEY,
    agency_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT,
    hotline TEXT,
    staff_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE services (
    service_id INTEGER PRIMARY KEY,
    service_name TEXT NOT NULL,
    agency_id INTEGER NOT NULL REFERENCES agencies(agency_id),
    category TEXT NOT NULL,
    handling_days INTEGER NOT NULL,
    fee REAL NOT NULL DEFAULT 0,
    is_online TEXT NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    service_id INTEGER NOT NULL REFERENCES services(service_id),
    applicant_name TEXT NOT NULL,
    apply_date TEXT NOT NULL,
    finish_date TEXT,
    status TEXT NOT NULL,
    satisfaction INTEGER
);
CREATE TABLE complaints (
    complaint_id INTEGER PRIMARY KEY,
    agency_id INTEGER NOT NULL REFERENCES agencies(agency_id),
    complainant_name TEXT NOT NULL,
    complaint_type TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    status TEXT NOT NULL,
    satisfaction INTEGER
);
-- >>> SEEDS
INSERT INTO agencies VALUES (1, '市市场监督管理局', '西湖区', '文一西路500号', '12315', 86), (2, '市公安局出入境管理局', '上城区', '钱江路1000号', '12367', 45), (3, '市人力资源和社会保障局', '拱墅区', '莫干山路120号', '12333', 120), (4, '市住房和城乡建设局', '滨江区', '江南大道200号', '12345', 95), (5, '市税务局', '西湖区', '黄龙路8号', '12366', 110), (6, '市民政局', '上城区', '凤起路300号', '12349', 70);
INSERT INTO services VALUES (1, '公司设立登记', 1, '行政许可', 3, 0, '是'), (2, '食品经营许可证核发', 1, '行政许可', 10, 0, '是'), (3, '特种设备使用登记', 1, '备案登记', 5, 0, '否'), (4, '普通护照签发', 2, '行政许可', 7, 120, '是'), (5, '往来港澳通行证签发', 2, '行政许可', 7, 80, '是'), (6, '社会保险参保登记', 3, '公共服务', 1, 0, '是'), (7, '养老保险关系转移接续', 3, '公共服务', 15, 0, '是'), (8, '职业资格证书核发', 3, '行政确认', 20, 0, '否'), (9, '商品房预售许可证核发', 4, '行政许可', 8, 0, '否'), (10, '住房公积金提取审批', 4, '公共服务', 3, 0, '是'), (11, '增值税一般纳税人登记', 5, '备案登记', 2, 0, '是'), (12, '发票领用核定', 5, '行政许可', 3, 0, '是'), (13, '社会团体成立登记', 6, '行政许可', 30, 0, '否'), (14, '低收入家庭认定', 6, '行政确认', 12, 0, '否');
INSERT INTO applications VALUES (1, 1, '杭州云帆网络科技有限公司', '2022-03-02', '2022-03-05', '已办结', 5), (2, 2, '沈丽娟', '2022-06-13', '2022-06-21', '已办结', 4), (3, 4, '王振宇', '2022-10-09', '2022-10-14', '已办结', 5), (4, 6, '周文静', '2023-01-11', '2023-01-12', '已办结', 5), (5, 5, '吴一帆', '2023-04-17', '2023-04-24', '已办结', 4), (6, 11, '杭州晨曦贸易有限公司', '2023-07-06', '2023-07-08', '已办结', 5), (7, 3, '郑州重工杭州分公司', '2023-11-20', NULL, '退回补正', NULL), (8, 7, '林芳', '2024-02-26', '2024-03-12', '已办结', 3), (9, 10, '黄浩然', '2024-05-15', '2024-05-18', '已办结', 4), (10, 12, '杭州锦禾商贸有限公司', '2024-08-27', '2024-08-29', '已办结', 5), (11, 2, '陈晓峰', '2024-11-08', NULL, '办理中', NULL), (12, 13, '杭州书画爱好者协会', '2025-03-19', '2025-04-15', '已办结', 4), (13, 4, '刘思颖', '2025-06-10', '2025-06-16', '已办结', 5), (14, 14, '赵桂芳', '2025-09-03', '2025-09-17', '已办结', 5), (15, 1, '杭州启明星教育科技有限公司', '2025-12-02', '2025-12-05', '已办结', 4), (16, 8, '孙建国', '2026-01-20', NULL, '办理中', NULL), (17, 9, '绿城铭泰置业有限公司', '2026-04-14', '2026-04-21', '已办结', 4), (18, 6, '钱多多', '2026-07-01', '2026-07-01', '已办结', 5), (19, 2, '冯丽', '2026-09-18', NULL, '办理中', NULL), (20, 11, '联通（浙江）产业互联网有限公司', '2026-10-29', NULL, '退回补正', NULL);
INSERT INTO complaints VALUES (1, 1, '王志强', '材料要求', '2023-05-12', '已办结', 4), (2, 3, '李晓东', '办理时限', '2023-09-25', '已办结', 3), (3, 2, '张倩', '服务态度', '2024-03-14', '已办结', 4), (4, 4, '陈国栋', '系统故障', '2024-07-22', '已办结', 5), (5, 1, '周雅', '系统故障', '2025-02-18', '已办结', 4), (6, 5, '吴桐', '办理时限', '2025-06-30', '已办结', 3), (7, 6, '郑海生', '服务态度', '2025-11-11', '已办结', 5), (8, 3, '孙一诺', '材料要求', '2026-03-05', '办理中', NULL), (9, 2, '林晚晴', '办理时限', '2026-08-17', '办理中', NULL), (10, 1, '高翔', '系统故障', '2026-10-08', '已办结', 4);
