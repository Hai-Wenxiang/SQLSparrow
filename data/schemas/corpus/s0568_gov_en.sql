-- SQLSparrow schema s0568 · 领域=政务 · naming=en · comments=no
-- 子域=12345政务服务便民热线（话务受理/工单转办/部门办理/回访评价/知识库与督办升级）
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    dept_type TEXT NOT NULL,
    domain TEXT NOT NULL,
    district TEXT NOT NULL,
    manager_name TEXT NOT NULL,
    staff_count INTEGER NOT NULL,
    annual_cases INTEGER NOT NULL
);
CREATE TABLE operators (
    operator_id INTEGER PRIMARY KEY,
    operator_name TEXT NOT NULL,
    shift_class TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    monthly_answers INTEGER NOT NULL,
    skill_grade TEXT NOT NULL
);
CREATE TABLE callers (
    caller_id INTEGER PRIMARY KEY,
    caller_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    district TEXT NOT NULL,
    caller_type TEXT NOT NULL,
    first_call_date TEXT NOT NULL
);
CREATE TABLE tickets (
    ticket_id INTEGER PRIMARY KEY,
    caller_id INTEGER NOT NULL REFERENCES callers(caller_id),
    operator_id INTEGER NOT NULL REFERENCES operators(operator_id),
    channel TEXT NOT NULL,
    category TEXT NOT NULL,
    create_time TEXT NOT NULL,
    urgency TEXT NOT NULL,
    ticket_status TEXT NOT NULL
);
CREATE TABLE transfers (
    transfer_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    from_dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    to_dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    transfer_date TEXT NOT NULL,
    deadline TEXT NOT NULL,
    transfer_status TEXT NOT NULL
);
CREATE TABLE handle_records (
    handle_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    handler_name TEXT NOT NULL,
    handle_date TEXT NOT NULL,
    handle_method TEXT NOT NULL,
    handle_result TEXT NOT NULL,
    days_used INTEGER NOT NULL
);
CREATE TABLE follow_ups (
    follow_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    follow_date TEXT NOT NULL,
    satisfaction TEXT NOT NULL,
    follow_channel TEXT NOT NULL
);
CREATE TABLE knowledge_base (
    kb_id INTEGER PRIMARY KEY,
    kb_title TEXT NOT NULL,
    category TEXT NOT NULL,
    publish_date TEXT NOT NULL,
    view_count INTEGER NOT NULL,
    apply_count INTEGER NOT NULL,
    effective_status TEXT NOT NULL
);
CREATE TABLE escalations (
    escalation_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    escalate_date TEXT NOT NULL,
    reason TEXT NOT NULL,
    escalate_level TEXT NOT NULL,
    resolved_date TEXT
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '12345热线受理中心', '受理机构', '综合', '鼓楼区', '郗望舒', 120, 860000), (2, '市城市管理局综合执法支队', '职能部门', '市容环卫', '鼓楼区', '阚洪毅', 85, 42000), (3, '市市场监督管理局12315指挥中心', '职能部门', '消费维权', '晋安区', '简予安', 64, 31000), (4, '市住房和城乡建设局物业处', '职能部门', '物业管理', '台江区', '江梦白', 38, 18500), (5, '市交通运输局运输管理处', '职能部门', '交通出行', '仓山区', '覃峰', 45, 15600), (6, '市人社局劳动监察支队', '职能部门', '劳动保障', '晋安区', '尹松涛', 52, 22000), (7, '市生态环境局噪声管理处', '职能部门', '噪声扰民', '马尾区', '燕南笙', 30, 9800), (8, '市教育局政策法规处', '职能部门', '教育政策', '鼓楼区', '湛月白', 36, 12400);
INSERT INTO operators VALUES (1, '越清嘉', '白班', '2021-03-15', 5200, '中级'), (2, '都书瑶', '白班', '2019-07-01', 6800, '资深'), (3, '蔺朝雨', '中班', '2022-05-20', 4600, '初级'), (4, '谯春霓', '夜班', '2023-01-10', 4100, '初级'), (5, '靖远舟', '白班', '2020-08-24', 6100, '资深'), (6, '麦知秋', '中班', '2021-11-08', 5000, '中级'), (7, '缪云端', '夜班', '2022-09-16', 4400, '中级'), (8, '满向晚', '白班', '2024-03-01', 3800, '初级');
INSERT INTO callers VALUES (1, '印秀娥', '138****2607', '鼓楼区', '市民', '2022-01-18'), (2, '宣岳霖', '137****9415', '台江区', '市民', '2022-05-06'), (3, '汇泉物业服务有限公司', '0591-8342****', '台江区', '企业', '2022-08-12'), (4, '宦少卿', '136****7582', '晋安区', '个体户', '2023-02-27'), (5, '皮窈君', '135****3069', '仓山区', '市民', '2023-06-15'), (6, '盖博裕', '139****8124', '马尾区', '市民', '2023-10-02'), (7, '通源商贸有限公司', '0591-8711****', '晋安区', '企业', '2024-01-22'), (8, '宫玉兰', '137****5230', '鼓楼区', '市民', '2024-07-30'), (9, '牧云舒', '135****6481', '仓山区', '市民', '2025-03-11'), (10, '通山海味商行', '0591-8395****', '马尾区', '个体户', '2025-09-19');
INSERT INTO tickets VALUES (1, 1, 1, '电话', '噪声扰民', '2022-03-04 21:15', '普通', '已回访'), (2, 2, 2, '电话', '消费维权', '2022-07-12 10:32', '普通', '已回访'), (3, 3, 5, '网站', '物业管理', '2022-11-08 14:05', '紧急', '已回访'), (4, 4, 1, '电话', '劳动保障', '2023-03-16 09:40', '普通', '已回访'), (5, 5, 3, '微信小程序', '交通出行', '2023-08-25 18:22', '紧急', '已办结'), (6, 6, 4, '电话', '市容环卫', '2023-12-02 08:50', '普通', '已回访'), (7, 7, 6, '网站', '劳动保障', '2024-04-18 11:26', '普通', '已办结'), (8, 8, 2, '电话', '教育政策', '2024-08-06 15:48', '普通', '已回访'), (9, 9, 7, 'APP', '噪声扰民', '2025-01-14 22:07', '特急', '已办结'), (10, 10, 5, '电话', '消费维权', '2025-05-28 13:12', '普通', '已回访'), (11, 1, 8, 'APP', '物业管理', '2025-09-09 19:36', '紧急', '已回访'), (12, 5, 1, '电话', '交通出行', '2026-01-22 07:58', '紧急', '办理中'), (13, 9, 3, '微信小程序', '市容环卫', '2026-03-17 16:44', '普通', '已办结'), (14, 4, 6, '电话', '消费维权', '2026-06-05 11:20', '普通', '已回访'), (15, 2, 2, '网站', '噪声扰民', '2026-09-26 20:31', '普通', '已转办'), (16, 8, 4, 'APP', '教育政策', '2026-11-08 09:15', '普通', '待受理');
INSERT INTO transfers VALUES (1, 1, 1, 7, '2022-03-05', '2022-03-12', '已反馈'), (2, 2, 1, 3, '2022-07-13', '2022-07-20', '已反馈'), (3, 3, 1, 4, '2022-11-09', '2022-11-23', '已反馈'), (4, 4, 1, 6, '2023-03-17', '2023-03-31', '已反馈'), (5, 5, 1, 5, '2023-08-26', '2023-09-02', '已反馈'), (6, 6, 1, 2, '2023-12-03', '2023-12-10', '已反馈'), (7, 7, 1, 6, '2024-04-19', '2024-05-03', '已退回'), (8, 7, 1, 6, '2024-04-26', '2024-05-06', '已反馈'), (9, 9, 1, 7, '2025-01-15', '2025-01-22', '已反馈'), (10, 15, 1, 7, '2026-09-27', '2026-10-10', '承办中'), (11, 12, 1, 5, '2026-01-23', '2026-02-05', '承办中');
INSERT INTO handle_records VALUES (1, 1, 7, '蓝向葵', '2022-03-08', '现场核查', '已解决', 3), (2, 2, 3, '龚亦驰', '2022-07-15', '电话调解', '已解决', 2), (3, 3, 4, '湛书槐', '2022-11-14', '协调督办', '已解决', 5), (4, 4, 6, '蔺山岚', '2023-03-20', '电话调解', '部分解决', 4), (5, 5, 5, '温既明', '2023-08-28', '现场核查', '已解决', 3), (6, 6, 2, '康叙尧', '2023-12-05', '行政处罚', '已解决', 2), (7, 7, 6, '蔺山岚', '2024-04-28', '政策解释', '部分解决', 2), (8, 7, 6, '蔺山岚', '2024-05-02', '电话调解', '已解决', 3), (9, 10, 3, '龚亦驰', '2025-05-30', '电话调解', '已解决', 3), (10, 9, 7, '蓝向葵', '2025-01-16', '现场核查', '已解决', 2), (11, 11, 4, '湛书槐', '2025-09-12', '协调督办', '已解决', 6), (12, 13, 2, '康叙尧', '2026-03-19', '现场核查', '已解决', 3);
INSERT INTO follow_ups VALUES (1, 1, '2022-03-14', '满意', '电话回访'), (2, 2, '2022-07-20', '满意', '电话回访'), (3, 3, '2022-11-25', '基本满意', '短信评价'), (4, 4, '2023-03-28', '不满意', '电话回访'), (5, 6, '2023-12-10', '满意', 'APP评价'), (6, 8, '2024-05-08', '基本满意', '电话回访'), (7, 9, '2025-01-24', '满意', 'APP评价'), (8, 10, '2025-06-03', '满意', '短信评价'), (9, 11, '2025-09-20', '基本满意', '电话回访'), (10, 14, '2026-06-10', '满意', 'APP评价');
INSERT INTO knowledge_base VALUES (1, '12345热线受理范围与转办口径', '消费维权', '2022-01-10', 12400, 3200, '现行有效'), (2, '城市夜间施工噪声投诉办理指引', '噪声扰民', '2022-06-15', 8600, 2100, '已修订'), (3, '物业维修基金使用争议处理规程', '物业管理', '2023-03-08', 7200, 1500, '现行有效'), (4, '二手车过户政策解读手册', '交通出行', '2023-09-20', 5400, 980, '已废止'), (5, '外卖食品安全投诉处理流程', '消费维权', '2024-02-14', 9800, 2400, '现行有效'), (6, '农民工工资拖欠线索核查指引', '劳动保障', '2024-07-30', 15600, 4100, '现行有效'), (7, '中小学学区划分常见问题口径', '教育政策', '2025-04-22', 21000, 6800, '已修订'), (8, '沿街占道经营处置标准', '市容环卫', '2025-10-16', 6800, 1700, '现行有效');
INSERT INTO escalations VALUES (1, 4, '2023-03-30', '群众不满', '普通督办', '2023-04-02'), (2, 7, '2024-04-24', '办理超期', '重点督办', '2024-05-03'), (3, 9, '2025-01-15', '媒体关注', '挂牌督办', '2025-01-19'), (4, 11, '2025-09-14', '重复来电', '普通督办', '2025-09-18'), (5, 12, '2026-01-30', '办理超期', '重点督办', '2026-02-04');
