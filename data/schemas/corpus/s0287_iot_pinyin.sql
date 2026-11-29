-- SQLSparrow schema s0287 · 领域=IoT · naming=pinyin · comments=yes
-- 业务子域：IoT智能门锁平台（小区楼栋覆盖/门锁设备/住户授权/开锁流水/临时密码/告警与运维）
-- 命名规则：表名/列名取汉字拼音首字母缩写（xqb=小区表, msb=门锁表, yhb=用户表, syqxb=使用授权表, kjjlb=开锁记录表, mmglb=密码管理表, bjjlb=报警记录表, whjlb=维护记录表），全库规则一致
-- >>> DDL
CREATE TABLE xqb (
    xq_id INTEGER PRIMARY KEY,          -- 小区ID（xiaoqu ID）
    xqmc TEXT NOT NULL,                 -- 小区名称（xiaoqu mingcheng）
    cs TEXT NOT NULL,                   -- 所在城市（chengshi）
    ldsl INTEGER NOT NULL,              -- 楼栋数量（loudong shuliang）
    rzhs INTEGER NOT NULL,              -- 入住户数（ruzhu hushu）
    ktrq TEXT NOT NULL                  -- 项目开通日期（kaitong riqi）YYYY-MM-DD
);
CREATE TABLE msb (
    ms_id INTEGER PRIMARY KEY,          -- 门锁设备ID（mensuo ID）
    xq_id INTEGER NOT NULL REFERENCES xqb(xq_id), -- 所属小区ID
    wz TEXT NOT NULL,                   -- 安装位置（weizhi）如3栋2单元1201
    xh TEXT NOT NULL,                   -- 设备型号（xinghao）
    dl INTEGER NOT NULL,                -- 当前电量（dianliang）百分比
    gjbb TEXT NOT NULL,                 -- 固件版本（gujian banben）
    zt TEXT NOT NULL,                   -- 设备状态 在线/离线/低电量/故障/已拆除
    azrq TEXT NOT NULL                  -- 安装日期（anzhuang riqi）YYYY-MM-DD
);
CREATE TABLE yhb (
    yh_id INTEGER PRIMARY KEY,          -- 用户ID（yonghu ID）
    xm TEXT NOT NULL,                   -- 姓名（xingming）
    sjh TEXT NOT NULL,                  -- 手机号（shoujihao）
    yhlx TEXT NOT NULL,                 -- 用户类型 业主/家庭成员/租客/物业管家
    zcrq TEXT NOT NULL,                 -- 注册日期（zhuce riqi）YYYY-MM-DD
    jqkjcs INTEGER NOT NULL             -- 近30天开锁次数（jin30tian kaisuo cishu）
);
CREATE TABLE syqxb (
    qx_id INTEGER PRIMARY KEY,          -- 授权ID（shouquan ID）
    ms_id INTEGER NOT NULL REFERENCES msb(ms_id), -- 门锁ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 用户ID
    qxjb TEXT NOT NULL,                 -- 权限级别 管理员/常用/临时
    sqrq TEXT NOT NULL,                 -- 授权日期（shouquan riqi）YYYY-MM-DD
    yxqz TEXT NOT NULL,                 -- 有效期至（youxiaoqi zhi）YYYY-MM-DD，永久2099-12-31
    zt TEXT NOT NULL                    -- 授权状态 生效中/已过期/已撤销
);
CREATE TABLE kjjlb (
    kj_id INTEGER PRIMARY KEY,          -- 开锁记录ID（kaisuo ID）
    ms_id INTEGER NOT NULL REFERENCES msb(ms_id), -- 门锁ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 开锁用户ID
    kjrq TEXT NOT NULL,                 -- 开锁日期（kaisuo riqi）YYYY-MM-DD
    kjsj TEXT NOT NULL,                 -- 开锁时间（kaisuo shijian）HH:MM
    kjfs TEXT NOT NULL,                 -- 开锁方式 指纹/人脸识别/密码/NFC卡/蓝牙/远程开锁/机械钥匙
    kjzt TEXT NOT NULL,                 -- 开锁结果 成功/失败/告警
    xysc INTEGER NOT NULL               -- 响应时长（xiangying shichang）毫秒
);
CREATE TABLE mmglb (
    mm_id INTEGER PRIMARY KEY,          -- 临时密码ID（mima ID）
    ms_id INTEGER NOT NULL REFERENCES msb(ms_id), -- 门锁ID
    czry_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 创建人ID
    yt TEXT NOT NULL,                   -- 密码用途 装修施工/保洁服务/亲友临时入住/维修上门
    qssj TEXT NOT NULL,                 -- 起始时间（qishi shijian）YYYY-MM-DD
    zzsj TEXT NOT NULL,                 -- 截止时间（jiezhi shijian）YYYY-MM-DD
    syzt TEXT NOT NULL                  -- 使用状态 使用中/已失效/未启用
);
CREATE TABLE bjjlb (
    bj_id INTEGER PRIMARY KEY,          -- 报警记录ID（baojing ID）
    ms_id INTEGER NOT NULL REFERENCES msb(ms_id), -- 门锁ID
    bjlx TEXT NOT NULL,                 -- 报警类型 防撬告警/连续试错告警/胁迫指纹告警/门未关提醒/低电量提醒/离线告警
    bjrq TEXT NOT NULL,                 -- 报警日期（baojing riqi）YYYY-MM-DD
    cljg TEXT NOT NULL,                 -- 处理结果 待处理/已处理/误报已忽略
    clsj INTEGER NOT NULL               -- 处置时长（chuli shichang）分钟
);
CREATE TABLE whjlb (
    wh_id INTEGER PRIMARY KEY,          -- 维护记录ID（weihu ID）
    ms_id INTEGER NOT NULL REFERENCES msb(ms_id), -- 门锁ID
    whlx TEXT NOT NULL,                 -- 维护类型 更换电池/固件升级/上门维修/重新配网
    whrq TEXT NOT NULL,                 -- 维护日期（weihu riqi）YYYY-MM-DD
    wgr TEXT NOT NULL,                  -- 维护人员（weihu renyuan）
    fy REAL NOT NULL                    -- 维护费用（feiyong）元
);
-- >>> SEEDS
INSERT INTO xqb VALUES (1, '云栖玫瑰园', '杭州', 12, 860, '2022-05-10'), (2, '滨江和院', '苏州', 9, 640, '2022-09-18'), (3, '麓湖天玑湾', '成都', 15, 1120, '2023-03-22'), (4, '翠湖天地雅苑', '上海', 6, 420, '2023-08-14'), (5, '龙湖春森彼岸', '武汉', 11, 780, '2024-04-02'), (6, '望京金茂府', '北京', 8, 560, '2024-09-26');
INSERT INTO msb VALUES (1, 1, '1栋1单元101', 'X1 Pro', 85, 'v3.1.2', '在线', '2022-05-20'), (2, 1, '1栋1单元502', 'S8Max', 62, 'v3.0.4', '在线', '2022-05-20'), (3, 1, '3栋2单元303', 'K7Face', 15, 'v3.0.4', '低电量', '2022-05-21'), (4, 1, '5栋1单元802', 'D2mini', 0, 'v2.1.6', '离线', '2022-06-01'), (5, 2, '2栋1单元102', 'X1 Pro', 92, 'v3.1.2', '在线', '2022-09-30'), (6, 2, '6栋2单元201', 'S8Max', 73, 'v3.0.4', '在线', '2022-10-02'), (7, 3, '8栋1单元1101', 'K7Face', 88, 'v3.1.2', '在线', '2023-04-01'), (8, 3, '8栋1单元1102', 'K7Face', 5, 'v3.1.2', '故障', '2023-04-01'), (9, 5, '4栋2单元601', 'X1 Pro', 96, 'v3.1.2', '在线', '2024-04-15'), (10, 6, '3栋1单元1802', 'S8Max', 91, 'v3.1.2', '在线', '2024-10-08');
INSERT INTO yhb VALUES (1, '沈亦舟', '13857211092', '业主', '2022-05-20', 42), (2, '林晚', '15906782341', '家庭成员', '2022-05-21', 18), (3, '周砚清', '13656782019', '业主', '2022-05-20', 35), (4, '韩若彤', '18867532107', '租客', '2023-02-15', 8), (5, '高子墨', '13587642910', '业主', '2022-09-30', 26), (6, '苏婉', '17706582134', '家庭成员', '2022-10-01', 12), (7, '陆知行', '15867402398', '业主', '2023-04-01', 30), (8, '何雨桐', '18605771260', '业主', '2023-04-02', 15), (9, '白宇轩', '13906589271', '租客', '2024-05-20', 22), (10, '蒋一帆', '17506421238', '业主', '2024-04-15', 28), (11, '钱进', '13735690082', '物业管家', '2022-05-12', 54), (12, '秦朗', '15811023467', '业主', '2024-10-08', 33);
INSERT INTO syqxb VALUES (1, 1, 1, '管理员', '2022-05-20', '2099-12-31', '生效中'), (2, 1, 2, '常用', '2022-05-21', '2099-12-31', '生效中'), (3, 1, 11, '临时', '2024-08-01', '2024-08-31', '已过期'), (4, 2, 3, '管理员', '2022-05-20', '2099-12-31', '生效中'), (5, 3, 3, '常用', '2022-05-21', '2099-12-31', '生效中'), (6, 4, 3, '管理员', '2022-06-01', '2099-12-31', '已撤销'), (7, 5, 5, '管理员', '2022-09-30', '2099-12-31', '生效中'), (8, 5, 6, '常用', '2022-10-01', '2099-12-31', '生效中'), (9, 7, 7, '管理员', '2023-04-01', '2099-12-31', '生效中'), (10, 8, 8, '管理员', '2023-04-02', '2099-12-31', '生效中'), (11, 7, 9, '临时', '2024-05-20', '2024-12-31', '已过期'), (12, 9, 10, '管理员', '2024-04-15', '2099-12-31', '生效中'), (13, 10, 12, '管理员', '2024-10-08', '2099-12-31', '生效中');
INSERT INTO kjjlb VALUES (1, 1, 1, '2026-07-01', '07:32', '指纹', '成功', 820), (2, 1, 2, '2026-07-01', '08:15', '指纹', '成功', 905), (3, 1, 2, '2026-07-03', '19:04', '人脸识别', '成功', 1120), (4, 2, 3, '2026-07-02', '22:10', '密码', '失败', 2400), (5, 3, 3, '2026-07-04', '06:58', 'NFC卡', '成功', 640), (6, 4, 3, '2023-11-12', '09:20', '远程开锁', '成功', 1580), (7, 5, 5, '2026-07-05', '07:40', '指纹', '成功', 780), (8, 5, 6, '2026-07-05', '12:22', '密码', '成功', 1010), (9, 6, 5, '2026-07-06', '18:30', '蓝牙', '成功', 690), (10, 7, 9, '2024-11-03', '14:05', '密码', '告警', 2600), (11, 7, 7, '2025-02-08', '09:15', '指纹', '成功', 830), (12, 8, 8, '2026-07-07', '08:02', '人脸识别', '失败', 3600), (13, 9, 10, '2026-07-08', '07:55', '指纹', '成功', 760), (14, 10, 12, '2026-07-08', '20:41', '远程开锁', '成功', 1490), (15, 5, 5, '2026-07-09', '07:36', '指纹', '成功', 795), (16, 3, 3, '2026-07-09', '08:12', '人脸识别', '成功', 1080);
INSERT INTO mmglb VALUES (1, 2, 3, '装修施工', '2026-07-10', '2026-08-30', '使用中'), (2, 5, 5, '保洁服务', '2026-07-06', '2026-07-06', '已失效'), (3, 7, 7, '亲友临时入住', '2025-01-28', '2025-02-06', '已失效'), (4, 9, 10, '维修上门', '2026-07-09', '2026-07-09', '已失效'), (5, 10, 12, '保洁服务', '2026-09-01', '2026-09-30', '未启用'), (6, 1, 1, '装修施工', '2024-06-01', '2024-07-15', '已失效'), (7, 3, 3, '亲友临时入住', '2026-05-01', '2026-05-07', '已失效');
INSERT INTO bjjlb VALUES (1, 3, '低电量提醒', '2026-07-04', '已处理', 25), (2, 4, '离线告警', '2026-06-28', '待处理', 0), (3, 7, '连续试错告警', '2024-11-03', '已处理', 18), (4, 8, '门未关提醒', '2026-06-30', '误报已忽略', 5), (5, 8, '低电量提醒', '2026-07-01', '已处理', 30), (6, 3, '门未关提醒', '2026-07-09', '待处理', 0), (7, 10, '防撬告警', '2026-07-08', '已处理', 12), (8, 5, '门未关提醒', '2026-07-05', '已处理', 8);
INSERT INTO whjlb VALUES (1, 3, '更换电池', '2026-07-06', '物业工程部-刘海洋', 35.00), (2, 4, '重新配网', '2025-03-14', '物业工程部-刘海洋', 0.00), (3, 8, '上门维修', '2026-07-02', '厂商工程师-吴凯', 120.00), (4, 1, '固件升级', '2026-05-18', '远程OTA', 0.00), (5, 5, '固件升级', '2026-04-22', '远程OTA', 0.00), (6, 6, '固件升级', '2026-04-22', '远程OTA', 0.00), (7, 7, '更换电池', '2025-03-09', '物业工程部-刘海洋', 35.00), (8, 10, '上门维修', '2025-01-16', '厂商工程师-吴凯', 80.00);
