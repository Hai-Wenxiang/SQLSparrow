-- SQLSparrow schema s0288 · 领域=政务 · naming=en · comments=no
-- 业务子域：社区矫正管理（矫正对象/司法所与矫正官/风险评估/定期报告/社区服务/教育学习/请销假/电子定位监管/违规惩处/解除矫正）
-- >>> DDL
CREATE TABLE judicial_offices (
    office_id INTEGER PRIMARY KEY,
    office_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT NOT NULL,
    phone TEXT NOT NULL,
    active_cases INTEGER NOT NULL
);
CREATE TABLE correction_officers (
    officer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    office_id INTEGER NOT NULL REFERENCES judicial_offices(office_id),
    role TEXT NOT NULL,
    years_of_service INTEGER NOT NULL
);
CREATE TABLE correction_persons (
    person_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_year INTEGER NOT NULL,
    correction_type TEXT NOT NULL,
    offense_type TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    risk_level TEXT NOT NULL,
    management_level TEXT NOT NULL,
    status TEXT NOT NULL,
    community_hours_required INTEGER NOT NULL,
    office_id INTEGER NOT NULL REFERENCES judicial_offices(office_id)
);
CREATE TABLE risk_grading (
    grade_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    grade_date TEXT NOT NULL,
    grade_level TEXT NOT NULL,
    assessor_id INTEGER NOT NULL REFERENCES correction_officers(officer_id),
    basis TEXT NOT NULL,
    assessment_score INTEGER NOT NULL,
    next_grade_date TEXT NOT NULL
);
CREATE TABLE monthly_reports (
    report_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    report_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    report_type TEXT NOT NULL,
    word_count INTEGER NOT NULL,
    review_status TEXT NOT NULL
);
CREATE TABLE service_orders (
    order_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    office_id INTEGER NOT NULL REFERENCES judicial_offices(office_id),
    assign_date TEXT NOT NULL,
    hours_required INTEGER NOT NULL,
    service_type TEXT NOT NULL,
    completed_hours INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE education_classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    topic TEXT NOT NULL,
    class_date TEXT NOT NULL,
    hours INTEGER NOT NULL,
    office_id INTEGER NOT NULL REFERENCES judicial_offices(office_id),
    lecturer TEXT NOT NULL
);
CREATE TABLE attendance_logs (
    log_id INTEGER PRIMARY KEY,
    class_id INTEGER NOT NULL REFERENCES education_classes(class_id),
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    checkin_status TEXT NOT NULL,
    behavior_score INTEGER NOT NULL
);
CREATE TABLE leave_requests (
    leave_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    leave_type TEXT NOT NULL,
    leave_start TEXT NOT NULL,
    leave_end TEXT NOT NULL,
    destination_city TEXT NOT NULL,
    leave_days INTEGER NOT NULL,
    approval_status TEXT NOT NULL,
    approver_id INTEGER NOT NULL REFERENCES correction_officers(officer_id)
);
CREATE TABLE tracking_devices (
    device_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    device_type TEXT NOT NULL,
    bind_date TEXT NOT NULL,
    report_count INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE location_alerts (
    alert_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES tracking_devices(device_id),
    alert_type TEXT NOT NULL,
    alert_date TEXT NOT NULL,
    handle_hours REAL NOT NULL,
    handle_status TEXT NOT NULL
);
CREATE TABLE violation_records (
    violation_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    violation_type TEXT NOT NULL,
    violation_date TEXT NOT NULL,
    penalty TEXT NOT NULL,
    deduct_points INTEGER NOT NULL,
    officer_id INTEGER NOT NULL REFERENCES correction_officers(officer_id)
);
CREATE TABLE case_closures (
    closure_id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES correction_persons(person_id),
    closure_date TEXT NOT NULL,
    closure_type TEXT NOT NULL,
    summary_note TEXT NOT NULL,
    correction_months INTEGER NOT NULL,
    officer_id INTEGER NOT NULL REFERENCES correction_officers(officer_id)
);
-- >>> SEEDS
INSERT INTO judicial_offices VALUES (1, '朝晖街道司法所', '杭州市拱墅区', '朝晖路97号', '0571-85322107', 23), (2, '文新街道司法所', '杭州市西湖区', '文新路318号', '0571-87055213', 19), (3, '望江街道司法所', '杭州市上城区', '望江路266号', '0571-86041168', 21), (4, '中南路司法所', '武汉市武昌区', '中南路59号', '027-87332045', 17), (5, '天府街道司法所', '成都市武侯区', '天府二街138号', '028-85921142', 15), (6, '观澜街道司法所', '深圳市龙华区', '观澜大道120号', '0755-28021166', 12);
INSERT INTO correction_officers VALUES (1, '郑国海', 1, '矫正警官', 12), (2, '李文静', 1, '社区矫正社会工作者', 6), (3, '王雅芝', 1, '心理咨询师', 8), (4, '陈立群', 2, '矫正警官', 15), (5, '徐小燕', 2, '社区矫正社会工作者', 4), (6, '赵鹏程', 3, '矫正警官', 9), (7, '孙美琳', 3, '心理咨询师', 5), (8, '周建安', 4, '矫正警官', 18), (9, '吴晓梅', 5, '社区矫正社会工作者', 7), (10, '林书桓', 6, '矫正警官', 11);
INSERT INTO correction_persons VALUES (1, '何俊杰', '男', 1990, '缓刑', '交通肇事罪', '2022-03-10', '2024-03-09', '中风险', '普管', '已解除', 24, 1), (2, '马晓峰', '男', 1985, '缓刑', '盗窃罪', '2022-06-18', '2025-06-17', '低风险', '宽管', '已解除', 16, 1), (3, '曾宪文', '男', 1978, '缓刑', '危险驾驶罪', '2022-09-05', '2023-09-04', '低风险', '宽管', '已解除', 12, 3), (4, '邓丽娟', '女', 1992, '假释', '诈骗罪', '2023-01-12', '2025-07-11', '中风险', '普管', '已解除', 32, 2), (5, '高志彬', '男', 1995, '缓刑', '帮助信息网络犯罪活动罪', '2023-04-20', '2026-12-19', '中风险', '普管', '在矫', 24, 4), (6, '罗晨曦', '男', 1999, '缓刑', '寻衅滋事罪', '2023-08-15', '2025-08-14', '低风险', '宽管', '已解除', 16, 5), (7, '谢雨薇', '女', 1994, '缓刑', '非法吸收公众存款罪', '2024-02-26', '2027-02-25', '高风险', '严管', '在矫', 40, 2), (8, '唐文博', '男', 1988, '假释', '故意伤害罪', '2024-05-30', '2026-11-29', '中风险', '普管', '在矫', 28, 6), (9, '韩雪莹', '女', 2000, '缓刑', '掩饰、隐瞒犯罪所得罪', '2024-09-08', '2026-09-07', '低风险', '宽管', '已解除', 14, 1), (10, '方志强', '男', 1975, '暂予监外执行', '非国家工作人员受贿罪', '2024-12-01', '2027-05-31', '中风险', '严管', '在矫', 20, 3), (11, '曹嘉树', '男', 1997, '缓刑', '侵犯公民个人信息罪', '2025-03-14', '2027-03-13', '中风险', '普管', '在矫', 24, 4), (12, '金曼丽', '女', 1983, '缓刑', '合同诈骗罪', '2025-06-22', '2028-06-21', '中风险', '严管', '在矫', 36, 5), (13, '魏子豪', '男', 2001, '管制', '非法捕捞水产品罪', '2025-09-10', '2026-09-09', '低风险', '宽管', '已解除', 12, 6), (14, '白芷晴', '女', 1996, '缓刑', '生产、销售伪劣产品罪', '2026-01-15', '2028-01-14', '中风险', '普管', '在矫', 28, 2), (15, '龚俊驰', '男', 1993, '缓刑', '敲诈勒索罪', '2026-05-20', '2027-11-19', '中风险', '普管', '收监执行', 32, 4);
INSERT INTO risk_grading VALUES (1, 1, '2022-03-15', 'II级中风险', 1, '综合研判', 63, '2022-09-15'), (2, 2, '2022-06-22', 'I级低风险', 1, '再犯风险评估量表', 21, '2022-12-22'), (3, 4, '2023-01-18', 'II级中风险', 4, '心理测评量表', 58, '2023-07-18'), (4, 5, '2023-04-25', 'II级中风险', 4, '再犯风险评估量表', 55, '2023-10-25'), (5, 7, '2024-03-01', 'III级高风险', 4, '综合研判', 82, '2024-06-01'), (6, 8, '2024-06-05', 'II级中风险', 6, '再犯风险评估量表', 57, '2024-12-05'), (7, 9, '2024-09-12', 'I级低风险', 1, '再犯风险评估量表', 18, '2025-03-12'), (8, 10, '2024-12-05', 'II级中风险', 6, '心理测评量表', 60, '2025-06-05'), (9, 11, '2025-03-18', 'II级中风险', 4, '再犯风险评估量表', 54, '2025-09-18'), (10, 12, '2025-06-28', 'II级中风险', 9, '综合研判', 66, '2025-12-28'), (11, 13, '2025-09-15', 'I级低风险', 10, '再犯风险评估量表', 16, '2026-03-15'), (12, 15, '2026-05-25', 'III级高风险', 8, '综合研判', 85, '2026-08-25');
INSERT INTO monthly_reports VALUES (1, 1, '2022-04-10', '当面报告', '思想汇报', 860, '已审核'), (2, 2, '2022-07-15', '电话报告', '工作生活情况', 300, '已审核'), (3, 4, '2023-02-10', '书面报告', '思想汇报', 1120, '已审核'), (4, 5, '2023-05-20', 'APP定位打卡报告', '工作生活情况', 260, '已审核'), (5, 7, '2024-03-15', '当面报告', '思想汇报', 980, '已审核'), (6, 8, '2024-07-05', 'APP定位打卡报告', '工作生活情况', 310, '已审核'), (7, 9, '2024-10-08', '电话报告', '遵纪守法承诺', 150, '已审核'), (8, 10, '2025-01-06', '当面报告', '思想汇报', 760, '已审核'), (9, 11, '2025-04-18', '书面报告', '思想汇报', 1240, '已审核'), (10, 12, '2025-07-22', '当面报告', '工作生活情况', 690, '已审核'), (11, 13, '2025-10-15', 'APP定位打卡报告', '工作生活情况', 280, '已审核'), (12, 14, '2026-02-16', '当面报告', '思想汇报', 1020, '待审核'), (13, 15, '2026-06-20', '电话报告', '工作生活情况', 210, '已逾期'), (14, 11, '2026-10-18', '书面报告', '思想汇报', 1180, '待审核');
INSERT INTO service_orders VALUES (1, 1, 1, '2022-04-20', 8, '社区保洁', 8, '已完成'), (2, 2, 1, '2022-08-01', 10, '敬老院志愿服务', 10, '已完成'), (3, 4, 2, '2023-03-01', 12, '交通文明劝导', 12, '已完成'), (4, 5, 4, '2023-05-10', 8, '垃圾分类督导', 6, '未达标'), (5, 6, 5, '2023-09-01', 10, '植树护绿', 10, '已完成'), (6, 7, 2, '2024-04-01', 16, '社区保洁', 16, '已完成'), (7, 8, 6, '2024-06-15', 12, '敬老院志愿服务', 12, '已完成'), (8, 10, 3, '2025-01-10', 8, '交通文明劝导', 0, '待执行'), (9, 11, 4, '2025-04-01', 10, '垃圾分类督导', 10, '已完成'), (10, 12, 5, '2025-07-10', 14, '敬老院志愿服务', 9, '进行中'), (11, 13, 6, '2025-10-01', 8, '植树护绿', 8, '已完成'), (12, 14, 2, '2026-02-01', 10, '社区保洁', 4, '进行中');
INSERT INTO education_classes VALUES (1, '民法典与日常生活专题法治课', '法治教育', '2023-03-21', 3, 1, '外聘律师-宋佳'), (2, '心理调适与情绪管理团体辅导', '心理健康辅导', '2023-06-15', 2, 1, '王雅芝'), (3, '缓刑考验期权利义务解读', '法治教育', '2024-04-18', 3, 2, '陈立群'), (4, '电子商务创业技能培训', '职业技能培训', '2024-09-12', 6, 4, '区就业服务中心讲师'), (5, '警示教育：身边的撤销缓刑案例', '警示教育', '2025-05-20', 2, 5, '赵鹏程'), (6, '家风家训与道德讲堂', '道德教育', '2025-08-14', 2, 3, '孙美琳'), (7, '社区矫正实施办法新规宣讲', '法治教育', '2026-03-10', 3, 6, '林书桓'), (8, '面点师职业技能培训', '职业技能培训', '2026-06-16', 6, 5, '吴晓梅');
INSERT INTO attendance_logs VALUES (1, 1, 1, '正常', 92), (2, 1, 2, '正常', 88), (3, 1, 4, '迟到', 75), (4, 2, 1, '正常', 90), (5, 3, 5, '正常', 85), (6, 3, 6, '请假', 0), (7, 4, 11, '正常', 93), (8, 5, 8, '正常', 87), (9, 5, 11, '缺席', 0), (10, 6, 10, '请假', 0), (11, 7, 11, '正常', 91), (12, 8, 13, '正常', 89);
INSERT INTO leave_requests VALUES (1, 1, '就医诊疗', '2022-10-12', '2022-10-14', '上海', 3, '已批准', 2), (2, 5, '务工经营需要', '2023-11-06', '2023-11-20', '苏州', 15, '已批准', 5), (3, 7, '直系亲属奔丧', '2024-07-08', '2024-07-11', '南昌', 4, '已批准', 5), (4, 8, '务工经营需要', '2024-10-15', '2024-11-14', '广州', 31, '已批准', 6), (5, 12, '家庭重大变故', '2025-09-02', '2025-09-05', '绵阳', 4, '已批准', 9), (6, 11, '务工经营需要', '2025-11-10', '2025-12-10', '杭州', 31, '已驳回', 4), (7, 14, '就医诊疗', '2026-04-07', '2026-04-09', '南京', 3, '待审批', 5), (8, 10, '直系亲属奔丧', '2026-08-18', '2026-08-21', '合肥', 4, '已批准', 6);
INSERT INTO tracking_devices VALUES (1, 1, '手机APP', '2022-03-12', 1420, '已解除绑定'), (2, 5, '定位腕带', '2023-04-22', 2600, '正常使用'), (3, 7, '定位手机', '2024-03-02', 1980, '拆除告警'), (4, 8, '手机APP', '2024-06-02', 1310, '正常使用'), (5, 10, '定位腕带', '2024-12-03', 1120, '正常使用'), (6, 11, '手机APP', '2025-03-16', 940, '离线超24小时'), (7, 12, '定位手机', '2025-06-24', 1010, '正常使用'), (8, 13, '手机APP', '2025-09-12', 730, '正常使用'), (9, 14, '手机APP', '2026-01-17', 560, '正常使用'), (10, 15, '定位腕带', '2026-05-22', 180, '已解除绑定');
INSERT INTO location_alerts VALUES (1, 2, '定位漂移', '2025-11-03', 2.5, '误报'), (2, 3, '拆除告警', '2025-06-18', 6.0, '已核实处理'), (3, 6, '关机告警', '2026-03-04', 4.5, '已核实处理'), (4, 7, '越界告警', '2026-01-12', 0.0, '待核实'), (5, 5, '长时间静止告警', '2026-05-02', 3.0, '误报'), (6, 10, '拆除告警', '2026-06-01', 5.5, '已核实处理'), (7, 6, '定位漂移', '2026-09-10', 1.5, '误报'), (8, 4, '关机告警', '2026-08-15', 0.0, '待核实');
INSERT INTO violation_records VALUES (1, 15, '擅自离开所居住市县', '2026-06-18', '提请收监', 50, 8), (2, 4, '未按规定时间报告', '2024-06-10', '警告', 10, 4), (3, 7, '擅自离开所居住市县', '2025-04-02', '警告', 15, 4), (4, 11, '拒不参加教育学习', '2025-11-20', '批评教育', 5, 4), (5, 12, '违反会客规定', '2026-01-15', '警告', 10, 9), (6, 8, '未按规定时间报告', '2025-12-28', '批评教育', 5, 6), (7, 10, '拒不参加教育学习', '2026-04-01', '警告', 10, 6), (8, 6, '违反会客规定', '2024-11-15', '批评教育', 5, 9);
INSERT INTO case_closures VALUES (1, 1, '2024-03-10', '矫正期满解除', '考验期内表现良好按期解除', 24, 2), (2, 2, '2025-06-17', '矫正期满解除', '按期解除并转入安置帮教', 36, 1), (3, 3, '2023-09-05', '矫正期满解除', '按期解除', 12, 6), (4, 4, '2025-07-11', '假释期满解除', '按期解除', 30, 4), (5, 6, '2025-08-14', '矫正期满解除', '按期解除', 24, 9), (6, 9, '2026-09-08', '矫正期满解除', '按期解除', 24, 1), (7, 15, '2026-06-25', '收监执行', '违反监管规定撤销缓刑收监', 1, 8), (8, 13, '2026-09-09', '矫正期满解除', '管制期满按期解除', 12, 10);
