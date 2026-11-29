-- SQLSparrow schema s0418 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE bidders (
    bidder_id INTEGER PRIMARY KEY,
    bidder_name TEXT NOT NULL,
    legal_person TEXT NOT NULL,
    qualification TEXT NOT NULL,
    city TEXT NOT NULL,
    bid_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE projects (
    project_id INTEGER PRIMARY KEY,
    project_name TEXT NOT NULL,
    owner_name TEXT NOT NULL,
    budget REAL NOT NULL,
    procurement_mode TEXT NOT NULL,
    region TEXT NOT NULL,
    publish_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE sections (
    section_id INTEGER PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(project_id),
    section_name TEXT NOT NULL,
    control_price REAL NOT NULL,
    scope TEXT NOT NULL
);
CREATE TABLE registrations (
    reg_id INTEGER PRIMARY KEY,
    bidder_id INTEGER NOT NULL REFERENCES bidders(bidder_id),
    section_id INTEGER NOT NULL REFERENCES sections(section_id),
    reg_date TEXT NOT NULL,
    doc_fee REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE bid_bonds (
    bond_id INTEGER PRIMARY KEY,
    reg_id INTEGER NOT NULL REFERENCES registrations(reg_id),
    amount REAL NOT NULL,
    pay_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE bid_documents (
    doc_id INTEGER PRIMARY KEY,
    reg_id INTEGER NOT NULL REFERENCES registrations(reg_id),
    submit_time TEXT NOT NULL,
    price REAL NOT NULL,
    construction_period INTEGER NOT NULL
);
CREATE TABLE open_records (
    open_id INTEGER PRIMARY KEY,
    section_id INTEGER NOT NULL REFERENCES sections(section_id),
    open_time TEXT NOT NULL,
    open_officer TEXT NOT NULL,
    bidders_present INTEGER NOT NULL,
    anomaly TEXT NOT NULL
);
CREATE TABLE experts (
    expert_id INTEGER PRIMARY KEY,
    expert_name TEXT NOT NULL,
    field TEXT NOT NULL,
    title TEXT NOT NULL,
    region TEXT NOT NULL,
    extract_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE expert_draws (
    draw_id INTEGER PRIMARY KEY,
    section_id INTEGER NOT NULL REFERENCES sections(section_id),
    expert_id INTEGER NOT NULL REFERENCES experts(expert_id),
    draw_time TEXT NOT NULL,
    draw_mode TEXT NOT NULL,
    seq_no INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE evaluations (
    eval_id INTEGER PRIMARY KEY,
    section_id INTEGER NOT NULL REFERENCES sections(section_id),
    doc_id INTEGER NOT NULL REFERENCES bid_documents(doc_id),
    technical_score REAL NOT NULL,
    commercial_score REAL NOT NULL,
    total_score REAL NOT NULL,
    rank_no INTEGER NOT NULL
);
CREATE TABLE win_notices (
    notice_id INTEGER PRIMARY KEY,
    section_id INTEGER NOT NULL REFERENCES sections(section_id),
    bidder_id INTEGER NOT NULL REFERENCES bidders(bidder_id),
    win_price REAL NOT NULL,
    publish_date TEXT NOT NULL,
    objection TEXT NOT NULL
);
CREATE TABLE contracts (
    contract_id INTEGER PRIMARY KEY,
    section_id INTEGER NOT NULL REFERENCES sections(section_id),
    bidder_id INTEGER NOT NULL REFERENCES bidders(bidder_id),
    sign_date TEXT NOT NULL,
    contract_amount REAL NOT NULL,
    payment_terms TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE complaints (
    complaint_id INTEGER PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(project_id),
    complainant_id INTEGER NOT NULL REFERENCES bidders(bidder_id),
    complaint_date TEXT NOT NULL,
    complaint_type TEXT NOT NULL,
    involved_amount REAL NOT NULL,
    status TEXT NOT NULL,
    handle_result TEXT
);
-- >>> SEEDS
INSERT INTO bidders VALUES (1, '浙江恒基建工集团有限公司', '陈国栋', '施工总承包一级', '杭州', 18), (2, '华东机电安装股份有限公司', '刘伟民', '机电安装一级', '上海', 14), (3, '苏州园林建设有限公司', '周明华', '园林绿化一级', '苏州', 9), (4, '南京华讯软件开发有限公司', '吴俊杰', '软件企业认证', '南京', 12), (5, '杭州天恒建筑设计院', '郑海涛', '设计甲级', '杭州', 7), (6, '安徽中路桩基工程有限公司', '孙立成', '地基基础一级', '合肥', 5), (7, '上海瑞和电梯工程有限公司', '蒋文龙', '电梯安装改造许可', '上海', 6), (8, '浙江绿城环境工程有限公司', '林芳华', '环保工程三级', '杭州', 8), (9, '江苏中天消防设施检测有限公司', '徐国强', '消防设施检测资质', '南京', 4), (10, '无锡蓝海精密机械有限公司', '唐伟健', '机械制造许可', '无锡', 3);
INSERT INTO projects VALUES (1, '市政道路改造提升工程', '市住房和城乡建设局', 8600.00, '公开招标', '杭州', '2022-03-15', '已定标'), (2, '智慧社区综合管理平台建设项目', '区数据资源管理局', 1280.00, '公开招标', '杭州', '2022-09-20', '已定标'), (3, '产业园区绿化景观工程', '园区管委会', 2350.00, '邀请招标', '苏州', '2023-04-18', '已定标'), (4, '全区中小学智慧教育系统采购', '区教育局', 980.00, '竞争性磋商', '南京', '2023-10-26', '已定标'), (5, '老旧小区加装电梯工程（第二批）', '区住房和城乡建设局', 1560.00, '公开招标', '上海', '2024-05-14', '已定标'), (6, '城市内河水质监测设备采购', '市生态环境局', 720.00, '公开招标', '杭州', '2024-11-08', '流标'), (7, '高层办公楼消防设施年度检测服务', '机关事务管理局', 95.00, '竞争性磋商', '南京', '2025-06-17', '已定标'), (8, '地铁站点桩基加固工程', '轨道交通集团', 5200.00, '公开招标', '合肥', '2026-03-10', '评标中');
INSERT INTO sections VALUES (1, 1, '一标段（主路面沥青摊铺）', 4200.00, '主干道沥青摊铺及标线'), (2, 1, '二标段（雨污水管网）', 3600.00, '雨污水管网改造'), (3, 1, '三标段（绿化迁移恢复）', 800.00, '行道树迁移与绿化恢复'), (4, 2, '平台软件开发标', 880.00, '平台开发与部署'), (5, 2, '硬件设备采购标', 400.00, '服务器与感知设备采购'), (6, 3, '一标段（核心区绿化）', 1500.00, '核心区景观绿化施工'), (7, 3, '二标段（水景与廊架）', 850.00, '水景廊架施工'), (8, 5, '一标段（电梯采购安装）', 980.00, '电梯采购安装'), (9, 5, '二标段（井道土建改造）', 580.00, '井道土建施工'), (10, 6, '监测浮标采购标', 720.00, '水质浮标采购'), (11, 7, '检测服务标', 95.00, '消防设施检测'), (12, 8, '桩基施工一标段', 5200.00, '桩基加固施工');
INSERT INTO registrations VALUES (1, 1, 1, '2022-03-18', 500.00, '已投标'), (2, 6, 1, '2022-03-18', 500.00, '已投标'), (3, 2, 2, '2022-03-21', 500.00, '已投标'), (4, 1, 2, '2022-03-22', 500.00, '已弃标'), (5, 8, 3, '2022-03-25', 300.00, '已投标'), (6, 4, 4, '2022-09-24', 400.00, '已投标'), (7, 1, 6, '2023-04-21', 300.00, '已投标'), (8, 3, 6, '2023-04-22', 300.00, '已投标'), (9, 8, 7, '2023-04-25', 300.00, '已投标'), (10, 1, 8, '2024-05-18', 600.00, '已投标'), (11, 7, 8, '2024-05-19', 600.00, '已投标'), (12, 2, 9, '2024-05-20', 600.00, '已投标'), (13, 8, 10, '2024-11-12', 400.00, '已投标'), (14, 2, 10, '2024-11-13', 400.00, '已投标'), (15, 9, 11, '2025-06-20', 200.00, '已投标'), (16, 10, 11, '2025-06-21', 200.00, '已投标'), (17, 6, 12, '2026-03-14', 800.00, '已投标'), (18, 1, 12, '2026-03-15', 800.00, '已投标'), (19, 3, 1, '2022-03-19', 500.00, '已弃标'), (20, 4, 5, '2022-09-26', 400.00, '已报名');
INSERT INTO bid_bonds VALUES (1, 1, 84.00, '2022-03-19', '已退还'), (2, 2, 84.00, '2022-03-19', '已转履约'), (3, 3, 72.00, '2022-03-22', '已退还'), (4, 5, 16.00, '2022-03-26', '已退还'), (5, 6, 17.60, '2022-09-25', '已退还'), (6, 7, 30.00, '2023-04-22', '已转履约'), (7, 8, 30.00, '2023-04-23', '已退还'), (8, 9, 17.00, '2023-04-26', '已退还'), (9, 10, 19.60, '2024-05-19', '已转履约'), (10, 11, 19.60, '2024-05-20', '已退还'), (11, 12, 11.60, '2024-05-21', '已退还'), (12, 13, 14.40, '2024-11-13', '没收'), (13, 14, 14.40, '2024-11-14', '没收'), (14, 15, 1.90, '2025-06-21', '已退还'), (15, 17, 104.00, '2026-03-16', '已缴纳'), (16, 18, 104.00, '2026-03-17', '已缴纳'), (17, 16, 1.90, '2025-06-21', '已退还');
INSERT INTO bid_documents VALUES (1, 1, '2022-04-06 09:15:00', 4128.00, 210), (2, 2, '2022-04-06 09:22:00', 4186.00, 195), (3, 3, '2022-04-06 09:48:00', 3512.00, 240), (4, 5, '2022-04-06 10:05:00', 776.00, 120), (5, 6, '2022-10-11 09:10:00', 856.00, 180), (6, 7, '2023-05-09 09:20:00', 1428.00, 150), (7, 8, '2023-05-09 09:35:00', 1462.00, 140), (8, 9, '2023-05-09 09:50:00', 812.00, 90), (9, 10, '2024-05-27 09:12:00', 942.00, 160), (10, 11, '2024-05-27 09:30:00', 968.00, 150), (11, 12, '2024-05-27 09:44:00', 552.00, 90), (12, 13, '2024-11-25 09:18:00', 708.00, 45), (13, 14, '2024-11-25 09:36:00', 716.00, 45), (14, 15, '2025-07-03 09:25:00', 92.60, 30), (15, 16, '2025-07-03 09:40:00', 91.20, 30), (16, 17, '2026-04-01 09:15:00', 5060.00, 300), (17, 18, '2026-04-01 09:32:00', 5148.00, 280);
INSERT INTO open_records VALUES (1, 1, '2022-04-06 09:00:00', '周正明', 2, '无'), (2, 2, '2022-04-06 14:00:00', '周正明', 1, '无'), (3, 3, '2022-04-06 15:30:00', '吴丽华', 1, '无'), (4, 4, '2022-10-11 09:00:00', '吴丽华', 1, '报价异常'), (5, 6, '2023-05-09 09:00:00', '周正明', 2, '无'), (6, 7, '2023-05-09 10:30:00', '周正明', 1, '无'), (7, 8, '2024-05-27 09:00:00', '吴丽华', 2, '无'), (8, 9, '2024-05-27 10:30:00', '吴丽华', 1, '无'), (9, 10, '2024-11-25 09:00:00', '周正明', 2, '串标嫌疑'), (10, 11, '2025-07-03 09:00:00', '吴丽华', 2, '无'), (11, 12, '2026-04-01 09:00:00', '周正明', 2, '无');
INSERT INTO experts VALUES (1, '沈志刚', '土建工程', '教授级高工', '杭州', 23), (2, '黄丽敏', '工程造价', '注册造价工程师', '苏州', 19), (3, '马建国', '机电安装', '高级工程师', '上海', 16), (4, '顾晓峰', '软件工程', '高级工程师', '南京', 21), (5, '郁美娟', '市政工程', '教授级高工', '杭州', 27), (6, '冯春华', '园林绿化', '高级工程师', '苏州', 12), (7, '章伟东', '电梯设备', '高级工程师', '上海', 9), (8, '韩丽梅', '消防安全', '注册消防工程师', '南京', 11);
INSERT INTO expert_draws VALUES (1, 1, 1, '2022-04-08 08:30:00', '库内随机', 1, '已到场'), (2, 1, 2, '2022-04-08 08:30:00', '库内随机', 2, '已到场'), (3, 1, 5, '2022-04-08 08:30:00', '库内随机', 3, '已到场'), (4, 2, 4, '2022-04-09 08:30:00', '库内随机', 1, '已到场'), (5, 2, 2, '2022-04-09 08:30:00', '库内随机', 2, '已到场'), (6, 4, 4, '2022-10-13 08:30:00', '现场补抽', 1, '已到场'), (7, 6, 5, '2023-05-11 08:30:00', '库内随机', 1, '已到场'), (8, 6, 1, '2023-05-11 08:30:00', '回避重抽', 2, '已回避'), (9, 6, 2, '2023-05-11 08:35:00', '回避重抽', 2, '已到场'), (10, 8, 7, '2024-05-29 08:30:00', '库内随机', 1, '已到场'), (11, 8, 3, '2024-05-29 08:30:00', '库内随机', 2, '已到场'), (12, 10, 2, '2024-11-27 08:30:00', '库内随机', 1, '已到场'), (13, 11, 8, '2025-07-05 08:30:00', '库内随机', 1, '已到场'), (14, 12, 1, '2026-04-03 08:30:00', '库内随机', 1, '已到场'), (15, 12, 5, '2026-04-03 08:30:00', '库内随机', 2, '已到场'), (16, 12, 3, '2026-04-03 08:31:00', '现场补抽', 3, '未到场');
INSERT INTO evaluations VALUES (1, 1, 1, 88.5, 96.2, 92.4, 1), (2, 1, 2, 85.0, 94.8, 89.9, 2), (3, 2, 3, 82.5, 97.5, 91.0, 1), (4, 3, 4, 86.0, 96.8, 92.1, 1), (5, 4, 5, 79.5, 98.5, 90.4, 1), (6, 6, 6, 90.2, 95.2, 92.5, 1), (7, 6, 7, 87.6, 94.0, 91.2, 2), (8, 7, 8, 84.8, 95.6, 90.9, 1), (9, 8, 9, 89.4, 96.0, 93.0, 1), (10, 8, 10, 86.2, 94.4, 90.7, 2), (11, 9, 11, 83.5, 95.2, 90.1, 1), (12, 10, 12, 78.2, 96.6, 88.9, 1), (13, 10, 13, 75.8, 96.0, 87.4, 2), (14, 11, 14, 91.5, 97.8, 95.1, 1), (15, 11, 15, 88.0, 98.2, 93.7, 2), (16, 12, 16, 87.5, 97.2, 93.0, 1), (17, 12, 17, 84.0, 95.4, 90.5, 2);
INSERT INTO win_notices VALUES (1, 1, 1, 4128.00, '2022-04-12', '无'), (2, 2, 6, 856.00, '2022-10-15', '无'), (3, 3, 8, 776.00, '2022-04-11', '无'), (4, 4, 4, 856.00, '2022-10-18', '无'), (5, 6, 1, 1428.00, '2023-05-14', '有异议'), (6, 7, 8, 812.00, '2023-05-14', '无'), (7, 8, 1, 942.00, '2024-05-31', '无'), (8, 9, 2, 552.00, '2024-05-31', '无'), (9, 11, 9, 92.60, '2025-07-08', '异议成立'), (10, 11, 10, 91.20, '2025-07-25', '无');
INSERT INTO contracts VALUES (1, 1, 1, '2022-04-26', 4100.00, '按月计量支付进度款', '已完工'), (2, 2, 6, '2022-10-20', 850.00, '验收后一次性支付', '已完工'), (3, 3, 8, '2022-04-24', 770.00, '竣工验收后支付95%', '已完工'), (4, 4, 4, '2022-10-28', 852.00, '分三期支付', '已完工'), (5, 6, 1, '2023-05-22', 1415.00, '按月计量支付进度款', '已完工'), (6, 7, 8, '2023-05-22', 806.00, '竣工验收后支付90%', '已完工'), (7, 8, 1, '2024-06-12', 938.00, '按台分期支付', '已完工'), (8, 9, 2, '2024-06-12', 548.00, '隐蔽工程分段验收支付', '已验收'), (9, 11, 10, '2025-08-05', 91.20, '检测完成后支付', '履行中');
INSERT INTO complaints VALUES (1, 1, 2, '2022-04-14', '评标不公', 4200.00, '已办结', '评标结果维持'), (2, 2, 5, '2022-10-16', '资质造假', 880.00, '已办结', '查证不实，维持原结果'), (3, 3, 3, '2023-04-28', '围标串标', 1500.00, '已办结', '移送公安处理'), (4, 5, 2, '2024-06-02', '评标不公', 980.00, '已办结', '重新评审后维持'), (5, 6, 7, '2024-11-28', '低价抢标', 720.00, '不予受理', '非利害关系人'), (6, 8, 3, '2026-04-10', '资质造假', 5200.00, '受理中', NULL), (7, 8, 6, '2026-04-15', '围标串标', 5200.00, '移送处理', '转公共资源交易监管处'), (8, 7, 2, '2025-07-10', '评标不公', 95.00, '已办结', '重新评审后变更中标人');
