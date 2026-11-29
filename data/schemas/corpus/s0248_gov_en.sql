-- SQLSparrow schema s0248 · 领域=政务 · naming=en · comments=no
-- 业务子域：地名管理（行政区划/地名类别/地名档案/命名申请/公示意见/更名记录/地名标志/标志维护工单）
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    district_name TEXT NOT NULL,
    city TEXT NOT NULL,
    province TEXT NOT NULL,
    level_type TEXT NOT NULL,
    population_wan REAL NOT NULL
);
CREATE TABLE place_categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL,
    approval_authority TEXT NOT NULL
);
CREATE TABLE place_names (
    name_id INTEGER PRIMARY KEY,
    standard_name TEXT NOT NULL,
    category_id INTEGER NOT NULL REFERENCES place_categories(category_id),
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    location_desc TEXT NOT NULL,
    named_year INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE naming_applications (
    application_id INTEGER PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    category_id INTEGER NOT NULL REFERENCES place_categories(category_id),
    proposed_name TEXT NOT NULL,
    applicant TEXT NOT NULL,
    apply_date TEXT NOT NULL,
    reason TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE public_comments (
    comment_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES naming_applications(application_id),
    citizen_name TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    opinion_type TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
CREATE TABLE rename_records (
    rename_id INTEGER PRIMARY KEY,
    name_id INTEGER NOT NULL REFERENCES place_names(name_id),
    old_name TEXT NOT NULL,
    new_name TEXT NOT NULL,
    rename_date TEXT NOT NULL,
    reason_type TEXT NOT NULL
);
CREATE TABLE street_signs (
    sign_id INTEGER PRIMARY KEY,
    name_id INTEGER NOT NULL REFERENCES place_names(name_id),
    sign_type TEXT NOT NULL,
    install_date TEXT NOT NULL,
    sign_condition TEXT NOT NULL
);
CREATE TABLE maintenance_works (
    work_id INTEGER PRIMARY KEY,
    sign_id INTEGER NOT NULL REFERENCES street_signs(sign_id),
    report_date TEXT NOT NULL,
    work_type TEXT NOT NULL,
    crew TEXT NOT NULL,
    cost REAL NOT NULL,
    work_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO districts VALUES (1, '上城区', '杭州', '浙江省', '市辖区', 79.0), (2, '拱墅区', '杭州', '浙江省', '市辖区', 71.0), (3, '余杭区', '杭州', '浙江省', '市辖区', 122.0), (4, '慈溪市', '宁波', '浙江省', '县级市', 106.0), (5, '永嘉县', '温州', '浙江省', '县', 73.0), (6, '义乌市', '金华', '浙江省', '县级市', 130.0), (7, '吴兴区', '湖州', '浙江省', '市辖区', 76.0);
INSERT INTO place_categories VALUES (1, '城市道路', '市政府'), (2, '桥梁', '市政府'), (3, '公园绿地', '市民政局'), (4, '广场', '市民政局'), (5, '水域', '市政府'), (6, '轨道交通站点', '市民政局');
INSERT INTO place_names VALUES (1, '凤起东路', 1, 1, '东起秋涛路，西至中河中路', 1988, '使用中'), (2, '大运河桥', 2, 2, '横跨京杭大运河主河道', 2001, '使用中'), (3, '武林门广场', 4, 2, '环城北路与湖墅南路交汇处', 1996, '使用中'), (4, '西湖大道', 1, 1, '南起解放路，北至湖滨', 1999, '使用中'), (5, '丁山湖湿地', 5, 3, '余杭塘河北岸片区', 2015, '使用中'), (6, '永兴公园', 3, 4, '慈溪中心城区南侧', 2009, '使用中'), (7, '瓯北大桥', 2, 5, '跨越瓯江连接永嘉瓯北', 2012, '使用中'), (8, '绣湖广场', 4, 6, '义乌老城核心区', 1997, '更名审批中'), (9, '龙溪港绿道', 3, 7, '龙溪港两岸带状绿地', 2018, '使用中'), (10, '地铁凤起路站', 6, 1, '地铁1号线与2号线换乘站', 2012, '使用中'), (11, '仓前老街', 1, 3, '余杭仓前街道东西向主街', 2021, '使用中'), (12, '三堡船闸桥', 2, 1, '京杭运河三堡段', 1993, '已废止');
INSERT INTO naming_applications VALUES (1, 3, 3, '云湖公园', '余杭区住建局', '2022-05-16', '新建片区公园命名', '已批准'), (2, 6, 1, '望道大道', '义乌市城投集团', '2022-11-08', '纪念陈望道先生，新建主干道', '已批准'), (3, 2, 2, '拱宸新桥', '拱墅区城建中心', '2023-04-19', '大运河桥重建后启用新名', '公示中'), (4, 5, 5, '鹅浦溪', '永嘉县水利局', '2023-09-27', '恢复历史水系名称', '已驳回'), (5, 4, 3, '浒山滨河公园', '慈溪市园林绿化处', '2024-06-14', '滨河带状公园命名', '已批准'), (6, 1, 6, '钱塘通行站', '杭州市地铁集团', '2024-12-03', '9号线换乘站命名', '审核中'), (7, 7, 4, '龙溪广场', '吴兴区城建投', '2025-07-22', '新区公共广场命名', '公示中'), (8, 3, 1, '数智一路', '余杭未来科技城管委会', '2026-02-11', '科技城新增道路命名', '待受理');
INSERT INTO public_comments VALUES (1, 2, '陈守义', '2022-11-20', '支持', '已回复'), (2, 2, '楼建华', '2022-11-25', '建议修改', '已回复'), (3, 3, '金雅琴', '2023-05-04', '支持', '已回复'), (4, 3, '郑阿宝', '2023-05-10', '反对', '未回复'), (5, 4, '胡冬生', '2023-10-12', '支持', '已回复'), (6, 4, '徐彩英', '2023-10-18', '反对', '已回复'), (7, 6, '沈一舟', '2024-12-15', '建议修改', '未回复'), (8, 7, '费雪梅', '2025-08-03', '支持', '未回复'), (9, 7, '严立成', '2025-08-09', '建议修改', '未回复');
INSERT INTO rename_records VALUES (1, 8, '绣湖广场', '宾王广场', '2026-03-18', '历史地名恢复'), (2, 11, '仓前老街', '灵源街', '2022-08-25', '历史地名恢复'), (3, 4, '西湖大道', '涌金大道', '2023-05-30', '避免重名'), (4, 12, '三堡船闸桥', '钱塘二桥', '1998-04-10', '城市更新'), (5, 9, '龙溪港绿道', '苕溪绿道', '2024-10-16', '避免重名'), (6, 1, '凤起东路', '凤起路', '2025-04-08', '群众诉求');
INSERT INTO street_signs VALUES (1, 1, '路名牌', '2019-06-12', '待更换'), (2, 4, '路名牌', '2020-03-18', '完好'), (3, 2, '桥牌', '2021-05-22', '完好'), (4, 3, '广场牌', '2018-09-30', '破损'), (5, 8, '广场牌', '2017-04-14', '待更换'), (6, 6, '公园牌', '2022-07-09', '完好'), (7, 7, '桥牌', '2023-10-26', '完好'), (8, 10, '站牌', '2022-11-15', '破损'), (9, 11, '路名牌', '2024-03-21', '完好'), (10, 9, '公园牌', '2024-08-08', '完好'), (11, 5, '指路牌', '2023-04-02', '缺失'), (12, 7, '门牌', '2021-12-01', '完好');
INSERT INTO maintenance_works VALUES (1, 1, '2025-09-03', '更换牌面', '市政设施二队', 850, '已验收'), (2, 4, '2024-11-15', '重新立牌', '市政设施一队', 2600, '已验收'), (3, 5, '2026-01-20', '更换牌面', '市政设施二队', 900, '施工中'), (4, 8, '2025-05-12', '重新立牌', '市政设施三队', 2400, '待派单'), (5, 11, '2025-03-27', '重新立牌', '市政设施一队', 2800, '已验收'), (6, 8, '2026-02-08', '清洗保养', '市政设施三队', 300, '待派单'), (7, 10, '2026-03-15', '更换牌面', '市政设施二队', 780, '施工中'), (8, 9, '2025-10-22', '位置迁移', '市政设施一队', 1500, '已完工'), (9, 4, '2025-11-30', '清洗保养', '市政设施三队', 260, '已验收');
