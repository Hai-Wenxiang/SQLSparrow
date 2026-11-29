-- SQLSparrow schema s0118 · 领域=政务 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE citizens (
    citizen_id INTEGER PRIMARY KEY,     -- 公民编号
    name TEXT NOT NULL,                 -- 姓名
    gender TEXT NOT NULL,               -- 性别
    id_number TEXT NOT NULL,            -- 身份证号
    birth_date TEXT NOT NULL,           -- 出生日期
    age INTEGER NOT NULL,               -- 年龄
    phone TEXT NOT NULL,                -- 联系电话
    district TEXT NOT NULL              -- 所属区划
);
CREATE TABLE offices (
    office_id INTEGER PRIMARY KEY,      -- 办理网点编号
    office_name TEXT NOT NULL,          -- 网点名称
    district TEXT NOT NULL,             -- 所在区
    address TEXT NOT NULL,              -- 网点地址
    phone TEXT NOT NULL,                -- 咨询电话
    service_rating REAL NOT NULL        -- 网点服务评分（满分5）
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,       -- 工作人员编号
    name TEXT NOT NULL,                 -- 姓名
    office_id INTEGER NOT NULL REFERENCES offices(office_id),
    position TEXT NOT NULL,             -- 岗位
    hire_date TEXT NOT NULL,            -- 入职日期
    service_score REAL NOT NULL         -- 年度服务考核分（满分100）
);
CREATE TABLE service_items (
    item_id INTEGER PRIMARY KEY,        -- 事项编号
    item_name TEXT NOT NULL,            -- 事项名称
    category TEXT NOT NULL,             -- 事项分类
    office_id INTEGER NOT NULL REFERENCES offices(office_id),  -- 承办网点
    required_days INTEGER NOT NULL,     -- 承诺办结天数
    fee REAL NOT NULL                   -- 收费标准（元）
);
CREATE TABLE applications (
    app_id INTEGER PRIMARY KEY,         -- 办件编号
    citizen_id INTEGER NOT NULL REFERENCES citizens(citizen_id),
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    apply_date TEXT NOT NULL,           -- 申请日期
    status TEXT NOT NULL,               -- 状态（已办结/审核中）
    finish_date TEXT,                   -- 办结日期，未办结为NULL
    channel TEXT NOT NULL,              -- 办理渠道（窗口/网办/自助终端）
    priority INTEGER NOT NULL           -- 优先级（0普通/1加急）
);
CREATE TABLE materials (
    material_id INTEGER PRIMARY KEY,    -- 材料记录编号
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    material_name TEXT NOT NULL,        -- 材料名称
    is_approved INTEGER NOT NULL        -- 材料核验（1通过/0退补）
);
CREATE TABLE approvals (
    approval_id INTEGER PRIMARY KEY,    -- 审批记录编号
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id),      -- 审批人
    step_name TEXT NOT NULL,            -- 环节名称
    approve_date TEXT NOT NULL,         -- 审批日期
    duration_hours REAL NOT NULL,       -- 该环节办理用时（小时）
    opinion TEXT NOT NULL               -- 审批意见
);
CREATE TABLE certificates (
    cert_id INTEGER PRIMARY KEY,        -- 证照编号
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    cert_number TEXT NOT NULL,          -- 证照号码
    issue_date TEXT NOT NULL,           -- 颁发日期
    valid_until TEXT NOT NULL,          -- 有效期至
    renew_count INTEGER NOT NULL        -- 换发次数
);
CREATE TABLE complaints (
    complaint_id INTEGER PRIMARY KEY,   -- 投诉编号
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    complaint_date TEXT NOT NULL,       -- 投诉日期
    content TEXT NOT NULL,              -- 投诉内容
    status TEXT NOT NULL,               -- 状态（已办结/办理中）
    resolution_date TEXT,               -- 办结日期
    handle_days INTEGER                 -- 办结用时（天）
);
CREATE TABLE satisfaction (
    survey_id INTEGER PRIMARY KEY,      -- 评价编号
    app_id INTEGER NOT NULL REFERENCES applications(app_id),
    rating INTEGER NOT NULL,            -- 评分（1-5星）
    comment TEXT NOT NULL,              -- 评价内容
    survey_date TEXT NOT NULL           -- 评价日期
);
-- >>> SEEDS
INSERT INTO citizens VALUES (1, '王建国', '男', '330102198503142233', '1985-03-14', 41, '13805710101', '上城区'), (2, '李秀英', '女', '330105198706225544', '1987-06-22', 39, '13805710202', '拱墅区'), (3, '陈志强', '男', '330106199001123366', '1990-01-12', 36, '13805710303', '西湖区'), (4, '张丽', '女', '330108199204097788', '1992-04-09', 34, '13805710404', '滨江区'), (5, '刘志明', '男', '330103198805206677', '1988-05-20', 38, '13805710505', '拱墅区'), (6, '赵雅芳', '女', '330109199311251122', '1993-11-25', 33, '13805710606', '萧山区'), (7, '孙伟', '男', '330110199507183344', '1995-07-18', 31, '13805710707', '余杭区'), (8, '周敏', '女', '330100199812095566', '1998-12-09', 28, '13805710808', '临平区'), (9, '吴刚', '男', '330103197504287799', '1975-04-28', 51, '13805710909', '钱塘区'), (10, '郑晓燕', '女', '330106199902143355', '1999-02-14', 27, '13805711010', '西湖区');
INSERT INTO offices VALUES (1, '上城区行政服务中心', '上城区', '解放东路58号', '0571-87021111', 4.6), (2, '拱墅区行政服务中心', '拱墅区', '湖墅南路358号', '0571-87022222', 4.3), (3, '西湖区行政服务中心', '西湖区', '文一西路150号', '0571-87023333', 4.5), (4, '滨江区行政服务中心', '滨江区', '江南大道100号', '0571-87024444', 4.8), (5, '萧山区行政服务中心', '萧山区', '市心中路1069号', '0571-87025555', 4.1), (6, '余杭区行政服务中心', '余杭区', '南苑街道世纪大道188号', '0571-87026666', 4.4);
INSERT INTO staff VALUES (1, '马建国', 1, '综合受理岗', '2018-03-01', 92.5), (2, '朱丽丽', 1, '审批岗', '2019-06-15', 95.0), (3, '高翔', 2, '综合受理岗', '2020-09-01', 88.0), (4, '林芳', 2, '审批岗', '2017-11-20', 93.5), (5, '郑海涛', 3, '综合受理岗', '2021-04-12', 90.0), (6, '王雪梅', 3, '审批岗', '2019-02-25', 94.5), (7, '徐建军', 4, '审批岗', '2016-08-08', 96.0), (8, '黄晓芸', 5, '综合受理岗', '2022-05-16', 87.5);
INSERT INTO service_items VALUES (1, '不动产权证办理', '不动产登记', 1, 5, 80.00), (2, '居住证办理', '户政服务', 2, 3, 0.00), (3, '医保关系转移', '医保服务', 3, 7, 0.00), (4, '营业执照办理', '市场准入', 4, 3, 0.00), (5, '社保卡申领', '社保服务', 5, 2, 0.00), (6, '公积金提取', '公积金服务', 3, 1, 0.00), (7, '护照办理', '出入境服务', 2, 7, 120.00), (8, '道路运输许可证', '交通运输', 5, 10, 0.00);
INSERT INTO applications VALUES (1, 1, 1, '2022-03-10', '已办结', '2022-03-16', '窗口', 0), (2, 2, 2, '2022-07-18', '已办结', '2022-07-20', '网办', 0), (3, 3, 3, '2022-11-05', '已办结', '2022-11-14', '窗口', 0), (4, 4, 4, '2023-02-20', '已办结', '2023-02-23', '网办', 0), (5, 5, 5, '2023-06-12', '已办结', '2023-06-13', '自助终端', 0), (6, 6, 6, '2023-09-08', '已办结', '2023-09-09', '网办', 0), (7, 7, 7, '2024-01-15', '已办结', '2024-01-24', '窗口', 0), (8, 8, 8, '2024-05-22', '已办结', '2024-06-05', '窗口', 0), (9, 9, 1, '2024-10-11', '已办结', '2024-10-18', '窗口', 0), (10, 10, 4, '2025-03-06', '已办结', '2025-03-10', '网办', 0), (11, 1, 6, '2025-07-14', '已办结', '2025-07-15', '网办', 0), (12, 3, 7, '2025-12-03', '已办结', '2025-12-12', '窗口', 0), (13, 6, 2, '2026-04-15', '已办结', '2026-04-17', '自助终端', 0), (14, 8, 3, '2026-07-08', '审核中', NULL, '网办', 0), (15, 5, 4, '2026-09-02', '审核中', NULL, '网办', 1), (16, 2, 5, '2026-10-26', '审核中', NULL, '窗口', 0);
INSERT INTO materials VALUES (1, 1, '不动产权属来源证明', 1), (2, 1, '申请人身份证明', 1), (3, 2, '租赁合同备案凭证', 1), (4, 4, '经营场所证明', 1), (5, 4, '公司章程', 1), (6, 7, '出入境证件照片回执', 1), (7, 8, '车辆行驶证复印件', 0), (8, 8, '企业法人营业执照', 1), (9, 9, '购房合同', 1), (10, 10, '经营场所租赁合同', 1), (11, 12, '户口簿原件', 1), (12, 3, '参保凭证', 1);
INSERT INTO approvals VALUES (1, 1, 2, '初审', '2022-03-11', 4.5, '材料齐全，同意受理'), (2, 1, 2, '复核', '2022-03-14', 6.0, '权属清晰，准予登记'), (3, 2, 4, '初审', '2022-07-19', 3.5, '符合办理条件'), (4, 4, 7, '初审', '2023-02-21', 5.0, '名称预核通过'), (5, 4, 7, '复核', '2023-02-23', 4.0, '准予设立登记'), (6, 6, 6, '初审', '2023-09-08', 2.5, '提取条件符合'), (7, 7, 2, '初审', '2024-01-16', 5.5, '无不良记录，同意受理'), (8, 9, 2, '复核', '2024-10-15', 6.5, '权属资料完备'), (9, 10, 7, '复核', '2025-03-09', 4.2, '经营范围合规'), (10, 12, 4, '初审', '2025-12-04', 3.8, '证件照片符合要求'), (11, 13, 8, '初审', '2026-04-16', 2.6, '居住登记满半年'), (12, 15, 7, '初审', '2026-09-03', 7.5, '场地材料待补充');
INSERT INTO certificates VALUES (1, 1, '浙(2022)杭州市不动产权第003821号', '2022-03-16', '2027-03-15', 0), (2, 2, '浙居住证杭字第2022-08856号', '2022-07-20', '2025-07-19', 1), (3, 3, '医保转移接续凭证2022-0662号', '2022-11-14', '2026-11-13', 0), (4, 4, '91330106MA2HXX1234', '2023-02-23', '2043-02-22', 0), (5, 7, '中国护照E98227656', '2024-01-24', '2034-01-23', 0), (6, 8, '浙交运管许可杭字3301080025号', '2024-06-05', '2028-06-04', 1), (7, 9, '浙(2024)杭州市不动产权第015766号', '2024-10-18', '2029-10-17', 0), (8, 12, '中国护照E11223344', '2025-12-12', '2035-12-11', 0);
INSERT INTO complaints VALUES (1, 2, '2022-07-19', '办理窗口排队时间过长', '已办结', '2022-07-26', 7), (2, 4, '2023-02-22', '名称审核反复退回', '已办结', '2023-02-28', 6), (3, 8, '2024-05-24', '材料清单公示与实际要求不符', '已办结', '2024-06-03', 10), (4, 9, '2024-10-13', '网办系统上传附件失败', '已办结', '2024-10-20', 7), (5, 13, '2026-04-18', '短信通知延迟', '已办结', '2026-04-25', 7), (6, 15, '2026-09-10', '审核进度无反馈', '办理中', NULL, NULL);
INSERT INTO satisfaction VALUES (1, 1, 5, '窗口服务态度好，一次办成', '2022-03-17'), (2, 2, 3, '排队久，希望能网上预约', '2022-07-21'), (3, 4, 5, '网办流程顺畅', '2023-02-24'), (4, 6, 4, '到账速度快', '2023-09-10'), (5, 7, 4, '护照办理顺利，取证稍慢', '2024-01-26'), (6, 9, 5, '材料一次性告知，很专业', '2024-10-19'), (7, 13, 5, '自助终端很方便', '2026-04-18'), (8, 12, 4, '窗口人多，建议错峰', '2025-12-13');
