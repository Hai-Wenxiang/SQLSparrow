-- SQLSparrow schema s0548 · 领域=政务 · naming=en · comments=no
-- 子域=12345政务服务便民热线（受理/派单/办理/督办/回访/重复来电/知识库/话务员绩效）
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    district_name TEXT NOT NULL,
    city TEXT NOT NULL,
    population_wan REAL NOT NULL
);
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    dept_type TEXT NOT NULL
);
CREATE TABLE agents (
    agent_id INTEGER PRIMARY KEY,
    agent_name TEXT NOT NULL,
    center TEXT NOT NULL,
    team TEXT NOT NULL,
    onboard_date TEXT NOT NULL,
    skill_level INTEGER NOT NULL
);
CREATE TABLE callers (
    caller_id INTEGER PRIMARY KEY,
    caller_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    register_date TEXT NOT NULL
);
CREATE TABLE ticket_categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL,
    main_dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    typical_days INTEGER NOT NULL
);
CREATE TABLE tickets (
    ticket_id INTEGER PRIMARY KEY,
    caller_id INTEGER NOT NULL REFERENCES callers(caller_id),
    agent_id INTEGER NOT NULL REFERENCES agents(agent_id),
    category_id INTEGER NOT NULL REFERENCES ticket_categories(category_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    accept_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    summary TEXT NOT NULL,
    urgency TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE dispatches (
    dispatch_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    dispatch_date TEXT NOT NULL,
    deadline_date TEXT NOT NULL,
    dispatcher TEXT NOT NULL
);
CREATE TABLE handling_records (
    record_id INTEGER PRIMARY KEY,
    dispatch_id INTEGER NOT NULL REFERENCES dispatches(dispatch_id),
    handler TEXT NOT NULL,
    handle_date TEXT NOT NULL,
    action_type TEXT NOT NULL,
    hours REAL NOT NULL,
    result_summary TEXT NOT NULL
);
CREATE TABLE escalations (
    escalation_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    escalate_date TEXT NOT NULL,
    reason TEXT NOT NULL,
    supervisor_name TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE followup_calls (
    followup_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    caller_id INTEGER NOT NULL REFERENCES callers(caller_id),
    agent_id INTEGER NOT NULL REFERENCES agents(agent_id),
    followup_date TEXT NOT NULL,
    satisfaction TEXT NOT NULL,
    note TEXT NOT NULL
);
CREATE TABLE repeat_calls (
    repeat_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    repeat_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    reason_type TEXT NOT NULL
);
CREATE TABLE knowledge_base (
    kb_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    category_id INTEGER NOT NULL REFERENCES ticket_categories(category_id),
    publish_date TEXT NOT NULL,
    view_count INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE agent_monthly_perf (
    perf_id INTEGER PRIMARY KEY,
    agent_id INTEGER NOT NULL REFERENCES agents(agent_id),
    stat_month TEXT NOT NULL,
    answered_calls INTEGER NOT NULL,
    avg_seconds INTEGER NOT NULL,
    satisfaction_rate REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO districts VALUES (1, '城东区', '江州市', 68.5), (2, '城西区', '江州市', 52.3), (3, '城南区', '江州市', 74.1), (4, '城北区', '江州市', 45.8), (5, '高新区', '江州市', 38.2), (6, '港口区', '江州市', 29.6), (7, '临江县', '江州市', 41.5), (8, '云溪县', '江州市', 33.9);
INSERT INTO departments VALUES (1, '城东区住房和城乡建设局', 1, '委办局'), (2, '城东区城市管理综合执法局', 1, '委办局'), (3, '城西生态环境分局', 2, '委办局'), (4, '城南市场监督管理局', 3, '委办局'), (5, '城北人力资源和社会保障局', 4, '委办局'), (6, '高新区行政审批局', 5, '委办局'), (7, '港口区交通运输局', 6, '委办局'), (8, '临江街道办事处', 7, '街道乡镇'), (9, '云溪镇人民政府', 8, '街道乡镇'), (10, '江州水务集团', 2, '公用事业单位'), (11, '江州供电公司', 1, '公用事业单位'), (12, '城南公共交通集团', 3, '公用事业单位');
INSERT INTO agents VALUES (1, '沈知微', '第一话务中心', '综合受理一组', '2022-03-14', 3), (2, '韩听澜', '第一话务中心', '综合受理一组', '2022-08-01', 4), (3, '简若初', '第一话务中心', '综合受理二组', '2023-01-09', 2), (4, '池晚吟', '第二话务中心', '专席受理组', '2021-06-21', 5), (5, '顾秋白', '第二话务中心', '综合受理三组', '2023-05-16', 3), (6, '温子珩', '第二话务中心', '综合受理三组', '2024-02-26', 2), (7, '祁明霜', '第一话务中心', '专席受理组', '2022-11-08', 4), (8, '尉迟晓', '第二话务中心', '综合受理一组', '2024-07-15', 1), (9, '岑聿风', '第一话务中心', '综合受理二组', '2023-09-03', 3), (10, '洛清妍', '第二话务中心', '专席受理组', '2025-04-20', 2);
INSERT INTO callers VALUES (1, '傅晓东', '13974201356', 1, '2022-05-18'), (2, '阮春霞', '13807412963', 2, '2022-09-26'), (3, '冀成林', '13705283471', 3, '2023-02-11'), (4, '桑艺菲', '15820173496', 1, '2023-06-07'), (5, '蔺天佑', '13608425179', 4, '2023-10-15'), (6, '宰文静', '13575129084', 5, '2024-01-22'), (7, '越梦琪', '13826174092', 6, '2024-05-30'), (8, '蒯泽楷', '13790281654', 7, '2024-08-13'), (9, '靳湘琳', '15907128635', 2, '2025-03-05'), (10, '岑立诚', '13852940176', 8, '2025-07-19'), (11, '苗雨桐', '18627405931', 3, '2025-11-28'), (12, '江浩渺', '13507419268', 1, '2026-04-08');
INSERT INTO ticket_categories VALUES (1, '物业管理纠纷', 1, 7), (2, '侵占公共绿地', 2, 10), (3, '餐饮油烟扰民', 3, 8), (4, '农民工工资拖欠', 5, 15), (5, '供水管道漏损', 10, 3), (6, '小区供电频繁跳闸', 11, 5), (7, '公交班次稀疏', 12, 12), (8, '无证占道经营', 2, 6), (9, '装修噪音扰民', 3, 5), (10, '证照办理咨询', 6, 2);
INSERT INTO tickets VALUES (1, 1, 1, 1, 1, '2025-03-12', '电话', '恒安小区电梯频繁停运物业拖延维修', '紧急', '已归档'), (2, 2, 2, 5, 2, '2025-04-03', 'APP', '小区二次供水水压不足', '普通', '已归档'), (3, 3, 1, 3, 3, '2025-05-20', '微信小程序', '夜市烧烤摊油烟直排', '普通', '已归档'), (4, 4, 3, 4, 1, '2025-06-14', '电话', '装饰公司拖欠农民工工资', '紧急', '已办结'), (5, 5, 2, 6, 4, '2025-07-08', '网页', '回迁楼电压不稳频繁跳闸', '普通', '已归档'), (6, 6, 4, 10, 5, '2025-08-19', '电话', '高新技术企业认定材料咨询', '普通', '已归档'), (7, 7, 5, 7, 6, '2025-09-23', 'APP', '港口区晚班公交收班过早', '普通', '回访中'), (8, 8, 6, 8, 7, '2025-10-11', '电话', '临江老街流动摊贩占道经营', '普通', '已归档'), (9, 9, 7, 9, 2, '2025-11-06', '微信小程序', '邻居装修电钻噪音清晨扰民', '紧急', '已办结'), (10, 10, 8, 1, 8, '2025-12-15', '电话', '云溪安置房外墙渗水物业不管', '普通', '办理中'), (11, 11, 1, 2, 3, '2026-01-09', 'APP', '江滨公园绿化带被圈占种菜', '普通', '已归档'), (12, 12, 2, 5, 1, '2026-02-13', '电话', '老城区供水管爆裂三日未修', '紧急', '已归档'), (13, 1, 3, 3, 1, '2026-03-17', '电话', '楼下餐馆排风机噪音扰人', '紧急', '已办结'), (14, 3, 5, 4, 3, '2026-04-21', 'APP', '建筑劳务公司欠薪情况问询', '普通', '待派单'), (15, 5, 4, 6, 4, '2026-05-25', '微信小程序', '夏季用电高峰频繁跳闸', '普通', '办理中'), (16, 6, 6, 1, 5, '2026-06-29', '电话', '公寓物业电梯年检过期仍运行', '紧急', '回访中'), (17, 7, 1, 7, 6, '2026-07-31', 'APP', '产业园通勤班车班次太少', '普通', '已办结'), (18, 9, 2, 9, 2, '2026-08-27', '电话', '隔壁仓库深夜装卸噪音扰民', '紧急', '办理中'), (19, 11, 7, 8, 3, '2026-09-24', '电话', '学校门口小摊无证经营', '紧急', '已办结'), (20, 12, 9, 10, 1, '2026-10-15', '网页', '灵活就业社保补贴申领咨询', '普通', '已归档');
INSERT INTO dispatches VALUES (1, 1, 1, '2025-03-13', '2025-03-20', '冯敬亭'), (2, 2, 10, '2025-04-04', '2025-04-07', '姚一诺'), (3, 3, 4, '2025-05-21', '2025-05-29', '冯敬亭'), (4, 4, 5, '2025-06-15', '2025-06-30', '姚一诺'), (5, 5, 11, '2025-07-09', '2025-07-14', '霍青芷'), (6, 6, 6, '2025-08-20', '2025-08-27', '姚一诺'), (7, 7, 12, '2025-09-24', '2025-10-06', '冯敬亭'), (8, 8, 8, '2025-10-12', '2025-10-18', '霍青芷'), (9, 9, 3, '2025-11-07', '2025-11-12', '冯敬亭'), (10, 11, 2, '2026-01-10', '2026-01-20', '姚一诺'), (11, 12, 10, '2026-02-14', '2026-02-16', '霍青芷'), (12, 13, 3, '2026-03-18', '2026-03-23', '冯敬亭'), (13, 15, 11, '2026-05-26', '2026-05-31', '姚一诺'), (14, 16, 1, '2026-06-30', '2026-07-07', '霍青芷'), (15, 17, 12, '2026-08-01', '2026-08-12', '冯敬亭'), (16, 18, 3, '2026-08-28', '2026-09-02', '姚一诺');
INSERT INTO handling_records VALUES (1, 1, '宋俊驰', '2025-03-16', '上门核查', 3.5, '已督促物业更换电梯曳引机部件'), (2, 2, '甘雨浓', '2025-04-05', '上门核查', 2.0, '二次供水泵房已清洗并调压'), (3, 3, '阚兴邦', '2025-05-23', '行政执法', 4.0, '烧烤摊已加装油烟净化器'), (4, 4, '华清越', '2025-06-18', '协调会商', 6.5, '劳动监察介入公司承诺分期支付'), (5, 5, '封云鹤', '2025-07-11', '上门核查', 2.5, '更换老旧变压器供电恢复'), (6, 6, '佟安琪', '2025-08-22', '政策解释', 1.5, '已告知认定申报材料清单'), (7, 7, '昝立群', '2025-09-26', '协调会商', 5.0, '公交公司增开一班晚班车'), (8, 8, '管彤彤', '2025-10-14', '行政执法', 3.0, '流动摊贩已引导入市经营'), (9, 9, '申屠野', '2025-11-09', '电话调解', 1.5, '双方约定装修限时施工'), (10, 11, '尉迟明轩', '2026-01-13', '上门核查', 2.0, '圈占菜地已清理并复绿'), (11, 12, '甘雨浓', '2026-02-15', '上门核查', 4.5, '爆裂水管当日修复供水恢复'), (12, 13, '阚兴邦', '2026-03-19', '行政执法', 3.5, '排风机已加装隔音罩'), (13, 15, '封云鹤', '2026-05-27', '上门核查', 2.0, '线路负荷已重新分配'), (14, 16, '宋俊驰', '2026-07-01', '行政执法', 2.5, '责令物业停用电梯并申报年检'), (15, 15, '昝立群', '2026-08-03', '协调会商', 4.0, '开通产业园区接驳班车'), (16, 16, '申屠野', '2026-08-29', '电话调解', 1.0, '约定装卸时段避开夜间'),(17, 5, '华清越', '2025-07-13', '政策解释', 1.0, '已说明供电设施权属划分'), (18, 10, '佟安琪', '2025-12-18', '上门核查', 3.0, '已约谈物业启动维修基金程序');
INSERT INTO escalations VALUES (1, 10, '2026-01-05', '超期未办', '屠维桢', '督办中'), (2, 4, '2025-07-05', '群众不满意', '詹佳妮', '已销号'), (3, 12, '2026-02-20', '媒体关注', '屠维桢', '已整改'), (4, 16, '2026-07-15', '重复来电', '詹佳妮', '督办中'), (5, 7, '2025-10-20', '超期未办', '屠维桢', '已销号'), (6, 9, '2025-11-20', '群众不满意', '詹佳妮', '已整改');
INSERT INTO followup_calls VALUES (1, 1, 1, 2, '2025-03-24', '满意', '问题解决及时'), (2, 2, 2, 4, '2025-04-10', '满意', '水压已恢复正常'), (3, 3, 3, 1, '2025-05-30', '基本满意', '净化器已安装完成'), (4, 4, 4, 5, '2025-07-02', '不满意', '工资只支付了一部分'), (5, 5, 5, 3, '2025-07-16', '满意', '跳闸现象不再发生'), (6, 6, 6, 6, '2025-08-28', '满意', '材料清单答复明确'), (7, 7, 7, 2, '2025-10-08', '基本满意', '末班车时间仍偏早'), (8, 9, 9, 4, '2025-11-14', '不满意', '噪音问题依旧存在'), (9, 12, 1, 5, '2026-02-18', '满意', '当日即恢复供水'), (10, 13, 3, 6, '2026-03-24', '满意', '隔音罩效果明显'), (11, 16, 6, 1, '2026-07-10', '不满意', '电梯仍未恢复运行'), (12, 17, 7, 9, '2026-08-15', '满意', '接驳班车已开通'), (13, 19, 11, 3, '2026-09-28', '满意', '门口摊贩已被清理'), (14, 20, 12, 7, '2026-10-18', '基本满意', '答复口径清晰完整');
INSERT INTO repeat_calls VALUES (1, 4, '2025-06-25', '电话', '催办'), (2, 7, '2025-10-02', 'APP', '问题未解决'), (3, 9, '2025-11-18', '微信小程序', '问题未解决'), (4, 10, '2025-12-28', '电话', '催办'), (5, 16, '2026-07-08', '电话', '补充诉求'), (6, 18, '2026-09-01', '电话', '催办'), (7, 12, '2026-02-17', '网页', '补充诉求'), (8, 13, '2026-03-30', 'APP', '问题未解决');
INSERT INTO knowledge_base VALUES (1, '物业维修基金启用流程指引', 1, '2024-06-10', 3240, '生效'), (2, '装修施工时间规范与投诉渠道', 9, '2024-08-15', 2875, '生效'), (3, '农民工欠薪维权绿色通道办理指南', 4, '2023-12-01', 5621, '生效'), (4, '二次供水设施清洗消毒规定', 5, '2025-03-20', 1548, '修订中'), (5, '高峰用电错峰倡议与报装增容流程', 6, '2025-05-11', 986, '已下架'), (6, '占道经营整治法规与疏导点名录', 8, '2024-04-18', 1204, '生效'), (7, '公交线网优化征集与反馈机制', 7, '2025-09-02', 742, '修订中'), (8, '灵活就业社保补贴申领材料清单', 10, '2026-01-08', 2689, '生效');
INSERT INTO agent_monthly_perf VALUES (1, 1, '2025-09', 612, 46, 0.962), (2, 2, '2025-09', 708, 41, 0.971), (3, 3, '2025-09', 534, 58, 0.938), (4, 4, '2025-09', 458, 72, 0.985), (5, 5, '2025-10', 596, 44, 0.958), (6, 6, '2025-10', 489, 63, 0.927), (7, 7, '2025-10', 651, 47, 0.964), (8, 8, '2025-11', 377, 81, 0.905), (9, 9, '2025-11', 628, 52, 0.949), (10, 1, '2026-09', 655, 43, 0.966), (11, 2, '2026-09', 730, 39, 0.974), (12, 4, '2026-09', 512, 68, 0.982);
