-- SQLSparrow schema s0460 · 领域=图书馆 · naming=mixed · comments=no
-- 子域=馆际互借与文献传递
-- >>> DDL
CREATE TABLE "成员馆表" (
    library_id INTEGER PRIMARY KEY,
    library_name TEXT NOT NULL,
    city TEXT NOT NULL,
    library_type TEXT NOT NULL,
    join_date TEXT NOT NULL,
    deposit_balance REAL NOT NULL
);
CREATE TABLE "服务点表" (
    service_point_id INTEGER PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES "成员馆表"(library_id),
    point_name TEXT NOT NULL,
    contact_person TEXT NOT NULL,
    phone TEXT NOT NULL,
    monthly_quota INTEGER NOT NULL
);
CREATE TABLE "读者表" (
    reader_id INTEGER PRIMARY KEY,
    reader_name TEXT NOT NULL,
    unit TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    email TEXT NOT NULL,
    register_date TEXT NOT NULL,
    credit_balance REAL NOT NULL
);
CREATE TABLE "馆员表" (
    staff_id INTEGER PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES "成员馆表"(library_id),
    staff_name TEXT NOT NULL,
    role TEXT NOT NULL,
    on_duty_since TEXT NOT NULL,
    years_of_service INTEGER NOT NULL
);
CREATE TABLE "文献请求表" (
    request_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    service_point_id INTEGER NOT NULL REFERENCES "服务点表"(service_point_id),
    title TEXT NOT NULL,
    doc_type TEXT NOT NULL,
    source_library_id INTEGER,
    submit_date TEXT NOT NULL,
    need_before TEXT NOT NULL,
    status TEXT NOT NULL,
    est_cost REAL NOT NULL,
    FOREIGN KEY (source_library_id) REFERENCES "成员馆表"(library_id)
);
CREATE TABLE "处理流水表" (
    process_id INTEGER PRIMARY KEY,
    request_id INTEGER NOT NULL REFERENCES "文献请求表"(request_id),
    handler_id INTEGER NOT NULL REFERENCES "馆员表"(staff_id),
    process_step TEXT NOT NULL,
    process_time TEXT NOT NULL,
    duration_min INTEGER NOT NULL
);
CREATE TABLE "外发订单表" (
    outbound_id INTEGER PRIMARY KEY,
    request_id INTEGER NOT NULL REFERENCES "文献请求表"(request_id),
    target_library_id INTEGER NOT NULL REFERENCES "成员馆表"(library_id),
    outbound_date TEXT NOT NULL,
    cost REAL NOT NULL,
    shipping_method TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "物流寄送表" (
    shipping_id INTEGER PRIMARY KEY,
    outbound_id INTEGER NOT NULL REFERENCES "外发订单表"(outbound_id),
    courier_no TEXT NOT NULL,
    ship_date TEXT NOT NULL,
    receive_date TEXT,
    shipping_fee REAL NOT NULL,
    state TEXT NOT NULL
);
CREATE TABLE "交付记录表" (
    delivery_id INTEGER PRIMARY KEY,
    request_id INTEGER NOT NULL REFERENCES "文献请求表"(request_id),
    delivery_method TEXT NOT NULL,
    delivery_date TEXT NOT NULL,
    pages INTEGER NOT NULL,
    file_size_mb REAL NOT NULL
);
CREATE TABLE "版权声明表" (
    copyright_id INTEGER PRIMARY KEY,
    request_id INTEGER NOT NULL REFERENCES "文献请求表"(request_id),
    declare_date TEXT NOT NULL,
    purpose TEXT NOT NULL,
    is_compliant TEXT NOT NULL,
    review_days INTEGER NOT NULL
);
CREATE TABLE "费用账单表" (
    bill_id INTEGER PRIMARY KEY,
    request_id INTEGER NOT NULL REFERENCES "文献请求表"(request_id),
    bill_month TEXT NOT NULL,
    service_fee REAL NOT NULL,
    shipping_fee REAL NOT NULL,
    total REAL NOT NULL,
    pay_status TEXT NOT NULL
);
CREATE TABLE "押金表" (
    deposit_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    amount REAL NOT NULL,
    paid_date TEXT NOT NULL,
    refund_date TEXT,
    state TEXT NOT NULL
);
CREATE TABLE "催还表" (
    recall_id INTEGER PRIMARY KEY,
    outbound_id INTEGER NOT NULL REFERENCES "外发订单表"(outbound_id),
    recall_date TEXT NOT NULL,
    reason TEXT NOT NULL,
    is_resolved TEXT NOT NULL,
    overdue_days INTEGER NOT NULL
);
CREATE TABLE "服务协议表" (
    agreement_id INTEGER PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES "成员馆表"(library_id),
    agreement_no TEXT NOT NULL,
    sign_date TEXT NOT NULL,
    price_per_page REAL NOT NULL,
    response_hours INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "月度统计表" (
    stat_id INTEGER PRIMARY KEY,
    service_point_id INTEGER NOT NULL REFERENCES "服务点表"(service_point_id),
    stat_month TEXT NOT NULL,
    requests_in INTEGER NOT NULL,
    fulfilled INTEGER NOT NULL,
    fill_rate REAL NOT NULL,
    avg_cost REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO "成员馆表" VALUES (1, '钱塘大学图书馆', '杭州', '高校馆', '2022-03-15', 58000.00), (2, '临江市图书馆', '杭州', '公共馆', '2022-05-20', 42000.00), (3, '沪上交通大学图书馆', '上海', '高校馆', '2022-06-11', 66000.00), (4, '国家科学情报研究所文献中心', '北京', '科研馆', '2022-09-01', 88000.00), (5, '中原医科大学图书馆', '武汉', '高校馆', '2022-04-18', 35000.00), (6, '岭南省立图书馆', '广州', '公共馆', '2022-08-25', 50000.00), (7, '西部财经大学图书馆', '成都', '高校馆', '2023-03-06', 28000.00), (8, '北方工业大学图书馆', '北京', '高校馆', '2023-10-12', 31000.00);
INSERT INTO "服务点表" VALUES (1, 1, '钱塘大学主馆文献传递中心', '阮静秋', '0571-88273045', 400), (2, 1, '钱塘大学医学分馆服务台', '齐沐晨', '0571-88273112', 150), (3, 2, '临江市馆参考咨询部', '池晓岚', '0571-87068912', 260), (4, 3, '沪交大主馆互借岗', '柯泽宇', '021-54740086', 320), (5, 4, '国科文中心互借组', '康滢', '010-62554120', 500), (6, 6, '岭南馆地方文献互借点', '谭湘灵', '020-83325017', 200);
INSERT INTO "读者表" VALUES (1, '聂风眠', '钱塘大学计算机学院', '教师', 'niefm@qtb.edu.cn', '2022-10-08', 120.00), (2, '简屿', '钱塘大学生命科学学院', '研究生', 'jianyu@qtb.edu.cn', '2022-03-22', 45.50), (3, '谯月', '临江市政设计研究院', '社会读者', 'qiaoyue@163.com', '2022-09-14', 60.00), (4, '凤知远', '沪上交通大学机械学院', '研究生', 'fengzy@sjtu.edu.cn', '2022-11-30', 88.00), (5, '米兰', '国家科学情报研究所', '教师', 'milan@is.ac.cn', '2023-04-05', 150.00), (6, '竹清让', '钱塘大学医学院', '研究生', 'zhuqr@qtb.edu.cn', '2022-12-11', 35.00), (7, '柏舟', '岭南省社会科学院', '教师', 'baizhou@gdlib.cn', '2023-08-19', 72.00), (8, '水亦寒', '临江市审计局', '社会读者', 'shuiyh@163.com', '2024-03-27', 20.00), (9, '火靖雯', '国家科学情报研究所联合培养点', '本科生', 'huojw@is.ac.cn', '2024-10-15', 25.00), (10, '金默存', '钱塘大学人文学院', '研究生', 'jinc@qtb.edu.cn', '2023-01-09', 95.00), (11, '柳映雪', '临江第二中学', '社会读者', 'liuyx@ljez.edu.cn', '2024-06-02', 30.00), (12, '云在川', '国家科学情报研究所', '研究生', 'yunzc@is.ac.cn', '2025-02-18', 40.00);
INSERT INTO "馆员表" VALUES (1, 1, '阮静秋', '文献传递员', '2019-07-01', 7), (2, 1, '齐沐晨', '借阅员', '2021-03-15', 5), (3, 2, '池晓岚', '文献传递员', '2020-05-11', 6), (4, 2, '苗舟衡', '结算员', '2022-02-01', 4), (5, 3, '柯泽宇', '文献传递员', '2018-09-03', 8), (6, 3, '白鸽', '借阅员', '2023-06-12', 3), (7, 4, '康滢', '文献传递员', '2017-04-10', 9), (8, 4, '屠维夏', '结算员', '2021-08-23', 5), (9, 6, '谭湘灵', '文献传递员', '2022-10-09', 4), (10, 5, '卞云舟', '借阅员', '2023-03-20', 3);
INSERT INTO "文献请求表" VALUES (1, 1, 1, 'Attention Is All You Need', '期刊论文', 4, '2023-03-10', '2023-03-25', '已交付', 12.00), (2, 2, 1, '单细胞转录组测序数据分析方法综述', '期刊论文', 5, '2024-04-02', '2024-04-20', '已交付', 15.00), (3, 3, 3, '城市更新中的历史街区保护规划研究', '学位论文', 6, '2023-06-15', '2023-07-10', '已交付', 20.00), (4, 4, 4, '涡轮叶片气动优化设计方法', '期刊论文', 3, '2022-05-20', '2022-06-10', '已交付', 18.00), (5, 5, 5, '大语言模型幻觉缓解技术综述', '期刊论文', 1, '2025-11-03', '2025-11-20', '已交付', 15.00), (6, 6, 2, '儿童哮喘长期管理指南2022版', '标准', 4, '2024-09-12', '2024-09-30', '已交付', 10.00), (7, 7, 6, '珠三角产业转移与区域协调研究', '图书章节', 8, '2023-11-05', '2023-12-01', '已交付', 16.00), (8, 8, 3, '政府审计质量影响因素实证研究', '学位论文', 7, '2024-05-22', '2024-06-15', '已交付', 22.00), (9, 9, 5, '星系演化模拟中的数值方法', '期刊论文', 4, '2025-03-14', '2025-04-01', '无法满足', 0.00), (10, 10, 1, '明清江南刻书业个案研究', '图书章节', 2, '2023-02-27', '2023-03-15', '已交付', 14.00), (11, 11, 3, '高中语文整本书阅读教学设计', '期刊论文', 6, '2024-10-08', '2024-10-25', '已交付', 10.00), (12, 12, 5, '高温超导带材临界电流测试标准', '标准', 4, '2025-06-18', '2025-07-05', '已交付', 10.00), (13, 1, 1, '稀疏注意力机制的推理加速', '期刊论文', 3, '2024-11-25', '2024-12-10', '已交付', 12.00), (14, 4, 4, '数字孪生车间调度优化', '学位论文', 8, '2025-04-09', '2025-04-28', '已交付', 20.00), (15, 2, 1, '肿瘤免疫治疗耐药机制', '期刊论文', 5, '2025-08-21', '2025-09-08', '已获取', 15.00), (16, 3, 3, '既有建筑加装电梯结构安全评估', '期刊论文', 1, '2026-01-13', '2026-02-01', '已获取', 12.00), (17, 5, 5, '多智能体强化学习在物流调度中的应用', '专利', 7, '2026-04-07', '2026-04-25', '检索中', 8.00), (18, 6, 2, '新生儿护理循证实践指南', '学位论文', 5, '2026-06-30', '2026-07-18', '已交付', 20.00), (19, 10, 1, '宋代笔记小说史料辑佚方法', '图书章节', 2, '2026-09-05', '2026-09-22', '读者取消', 14.00), (20, 7, 6, '粤港澳大湾区港口经济协同发展报告', '期刊论文', 6, '2026-10-26', '2026-11-10', '待受理', 15.00);
INSERT INTO "处理流水表" VALUES (1, 1, 1, '受理', '2023-03-10 09:20', 15), (2, 1, 1, '检索', '2023-03-11 10:05', 45), (3, 1, 7, '外发', '2023-03-12 14:30', 30), (4, 1, 2, '收文', '2023-03-15 09:40', 20), (5, 1, 1, '交付', '2023-03-15 16:20', 18), (6, 2, 1, '受理', '2024-04-02 08:50', 12), (7, 2, 1, '检索', '2024-04-03 09:40', 60), (8, 2, 1, '交付', '2024-04-06 15:20', 25), (9, 4, 7, '受理', '2022-05-20 10:10', 18), (10, 4, 7, '检索', '2022-05-21 11:00', 55), (11, 4, 7, '交付', '2022-05-24 09:15', 20), (12, 8, 3, '受理', '2024-05-22 09:00', 10), (13, 8, 3, '检索', '2024-05-23 10:30', 70), (14, 8, 3, '交付', '2024-05-27 14:45', 22), (15, 9, 7, '受理', '2025-03-14 09:05', 14), (16, 9, 7, '检索', '2025-03-16 15:40', 90), (17, 5, 7, '受理', '2025-11-03 09:10', 14), (18, 5, 7, '外发', '2025-11-05 09:30', 28), (19, 5, 7, '收文', '2025-11-09 14:00', 35), (20, 5, 7, '交付', '2025-11-10 16:05', 20);
INSERT INTO "外发订单表" VALUES (1, 1, 4, '2023-03-12', 8.00, '系统直传', '已答复'), (2, 2, 5, '2024-04-04', 9.00, '邮箱直传', '已答复'), (3, 3, 6, '2023-06-18', 12.00, '快递', '已答复'), (4, 4, 3, '2022-05-22', 10.00, '快递', '已答复'), (5, 5, 1, '2025-11-05', 9.00, '系统直传', '已答复'), (6, 7, 8, '2023-11-08', 14.00, '快递', '已答复'), (7, 8, 7, '2024-05-24', 12.00, '快递', '已答复'), (8, 10, 2, '2023-03-01', 8.00, '快递', '已答复'), (9, 9, 4, '2025-03-17', 9.00, '系统直传', '超时未复'), (10, 13, 3, '2024-11-27', 8.00, '邮箱直传', '已答复'), (11, 16, 1, '2026-01-15', 10.00, '快递', '已答复'), (12, 17, 7, '2026-04-09', 8.00, '系统直传', '退回');
INSERT INTO "物流寄送表" VALUES (1, 3, 'YD8827344102', '2023-06-18', '2023-06-21', 12.00, '已签收'), (2, 4, 'YD8827401187', '2022-05-22', '2022-05-25', 10.00, '已签收'), (3, 6, 'SF1029944372', '2023-11-08', '2023-11-12', 14.00, '已签收'), (4, 7, 'YD8829154063', '2024-05-24', '2024-05-27', 12.00, '已签收'), (5, 8, 'YD8830127548', '2023-03-02', '2023-03-04', 8.00, '已签收'), (6, 11, 'YD8831240957', '2026-01-15', NULL, 10.00, '在途');
INSERT INTO "交付记录表" VALUES (1, 1, '邮件附件', '2023-03-15', 14, 2.8), (2, 2, '邮件附件', '2024-04-06', 18, 3.5), (3, 3, '到馆自取', '2023-07-05', 86, 0.0), (4, 4, '邮件附件', '2022-05-24', 12, 2.2), (5, 5, '系统直传', '2025-11-10', 22, 4.6), (6, 6, '系统直传', '2024-09-28', 48, 8.2), (7, 7, '到馆自取', '2023-12-01', 32, 0.0), (8, 8, '邮件附件', '2024-05-27', 62, 11.4), (9, 10, '邮件附件', '2023-03-12', 26, 5.1), (10, 11, '邮件附件', '2024-10-22', 15, 2.9), (11, 12, '系统直传', '2025-07-02', 9, 1.6), (12, 13, '邮件附件', '2024-12-06', 11, 2.1), (13, 14, '邮件附件', '2025-04-25', 74, 12.8), (14, 18, '系统直传', '2026-07-15', 56, 9.8);
INSERT INTO "版权声明表" VALUES (1, 1, '2023-03-10', '个人学习', '合规', 1), (2, 2, '2024-04-02', '科研引用', '合规', 1), (3, 5, '2025-11-03', '科研引用', '合规', 2), (4, 8, '2024-05-22', '课题申报', '合规', 2), (5, 12, '2025-06-18', '科研引用', '合规', 2), (6, 17, '2026-04-07', '课题申报', '待审查', 3), (7, 19, '2026-09-05', '个人学习', '需删除', 4), (8, 10, '2023-03-01', '个人学习', '合规', 1);
INSERT INTO "费用账单表" VALUES (1, 1, '2023-03', 12.00, 0.00, 12.00, '已支付'), (2, 2, '2024-04', 15.00, 0.00, 15.00, '已支付'), (3, 3, '2023-07', 20.00, 12.00, 32.00, '已支付'), (4, 4, '2022-06', 18.00, 10.00, 28.00, '已支付'), (5, 5, '2025-11', 15.00, 0.00, 15.00, '已支付'), (6, 6, '2024-10', 10.00, 0.00, 10.00, '已支付'), (7, 7, '2023-12', 16.00, 14.00, 30.00, '已支付'), (8, 8, '2024-06', 22.00, 12.00, 34.00, '已支付'), (9, 9, '2025-03', 0.00, 0.00, 0.00, '已减免'), (10, 10, '2023-03', 14.00, 8.00, 22.00, '已支付'), (11, 16, '2026-01', 12.00, 10.00, 22.00, '未支付'), (12, 18, '2026-07', 20.00, 0.00, 20.00, '已支付');
INSERT INTO "押金表" VALUES (1, 3, 100.00, '2022-09-14', NULL, '冻结中'), (2, 8, 100.00, '2024-03-27', '2025-05-30', '已退还'), (3, 11, 100.00, '2024-06-02', NULL, '冻结中'), (4, 1, 100.00, '2022-10-08', '2024-12-20', '已退还'), (5, 9, 100.00, '2024-10-15', NULL, '抵扣'), (6, 12, 100.00, '2025-02-18', NULL, '冻结中');
INSERT INTO "催还表" VALUES (1, 6, '2023-12-10', '借阅超期', '是', 7), (2, 7, '2024-06-01', '对方馆催要', '是', 3), (3, 4, '2022-06-05', '借阅超期', '是', 10), (4, 10, '2024-12-02', '版权到期', '是', 0), (5, 12, '2025-07-20', '借阅超期', '否', 15), (6, 8, '2023-03-20', '对方馆催要', '是', 5);
INSERT INTO "服务协议表" VALUES (1, 1, 'ILLXY-2022-001', '2022-03-15', 0.30, 48, '生效中'), (2, 2, 'ILLXY-2022-002', '2022-05-20', 0.25, 48, '生效中'), (3, 3, 'ILLXY-2022-003', '2022-06-11', 0.35, 72, '已到期'), (4, 4, 'ILLXY-2022-004', '2022-09-01', 0.40, 48, '生效中'), (5, 5, 'ILLXY-2022-005', '2022-04-18', 0.30, 72, '生效中'), (6, 6, 'ILLXY-2022-006', '2022-08-25', 0.28, 72, '生效中'), (7, 7, 'ILLXY-2023-007', '2023-03-06', 0.25, 96, '终止'), (8, 3, 'ILLXY-2025-008', '2025-05-06', 0.38, 72, '生效中');
INSERT INTO "月度统计表" VALUES (1, 1, '2023-03', 12, 10, 0.83, 13.20), (2, 1, '2024-04', 15, 13, 0.87, 14.50), (3, 3, '2023-06', 9, 7, 0.78, 18.60), (4, 4, '2022-05', 11, 9, 0.82, 16.40), (5, 5, '2025-11', 10, 9, 0.90, 13.80), (6, 3, '2024-05', 14, 11, 0.79, 19.20), (7, 6, '2023-11', 8, 6, 0.75, 15.00), (8, 5, '2026-04', 12, 10, 0.83, 11.60);
