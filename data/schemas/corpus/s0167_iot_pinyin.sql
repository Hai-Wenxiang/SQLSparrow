-- SQLSparrow schema s0167 · 领域=IoT · naming=pinyin · comments=yes
-- >>> DDL
-- sblxb = 设备类型表
CREATE TABLE sblxb (
    lxid INTEGER PRIMARY KEY,          -- lxid=设备类型ID
    lxmc TEXT NOT NULL,                -- lxmc=设备类型名称
    cjm TEXT NOT NULL,                 -- cjm=厂家名
    bxq INTEGER NOT NULL               -- bxq=保修期(月)
);
-- cpxhb = 产品型号表
CREATE TABLE cpxhb (
    xhid INTEGER PRIMARY KEY,          -- xhid=型号ID
    xhmc TEXT NOT NULL,                -- xhmc=型号名称
    lxid INTEGER NOT NULL REFERENCES sblxb(lxid),   -- lxid=设备类型ID
    dj REAL NOT NULL                   -- dj=设备单价(元)
);
-- zdb = 站点表
CREATE TABLE zdb (
    zdid INTEGER PRIMARY KEY,          -- zdid=站点ID
    zdmc TEXT NOT NULL,                -- zdmc=站点名称
    szs TEXT NOT NULL,                 -- szs=所在省份
    szcs TEXT NOT NULL,                -- szcs=所在城市
    jd REAL NOT NULL,                  -- jd=经度
    wd REAL NOT NULL,                  -- wd=纬度
    jfrq TEXT NOT NULL                 -- jfrq=建成日期(YYYY-MM-DD)
);
-- wgb = 网关表
CREATE TABLE wgb (
    wgid INTEGER PRIMARY KEY,          -- wgid=网关ID
    wgbh TEXT NOT NULL,                -- wgbh=网关编号
    zdid INTEGER NOT NULL REFERENCES zdb(zdid),     -- zdid=站点ID
    ipdz TEXT NOT NULL,                -- ipdz=IP地址
    azrq TEXT NOT NULL,                -- azrq=安装日期(YYYY-MM-DD)
    zt TEXT NOT NULL,                  -- zt=运行状态(在线/离线)
    kzrl INTEGER NOT NULL              -- kzrl=可接入设备容量
);
-- sbb = 设备表
CREATE TABLE sbb (
    sbid INTEGER PRIMARY KEY,          -- sbid=设备ID
    sbbh TEXT NOT NULL,                -- sbbh=设备编号
    xhid INTEGER NOT NULL REFERENCES cpxhb(xhid),   -- xhid=型号ID
    zdid INTEGER NOT NULL REFERENCES zdb(zdid),     -- zdid=站点ID
    wgid INTEGER NOT NULL REFERENCES wgb(wgid),     -- wgid=网关ID
    azrq TEXT NOT NULL,                -- azrq=安装日期(YYYY-MM-DD)
    zt TEXT NOT NULL,                  -- zt=运行状态(在线/离线)
    dcdl INTEGER                       -- dcdl=电池电量百分比(市电设备为空)
);
-- sbwgglb = 设备网关关联表
CREATE TABLE sbwgglb (
    glid INTEGER PRIMARY KEY,          -- glid=关联ID
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=设备ID
    wgid INTEGER NOT NULL REFERENCES wgb(wgid),     -- wgid=网关ID
    pzsj TEXT NOT NULL,                -- pzsj=配置时间(YYYY-MM-DD)
    xhdm INTEGER NOT NULL              -- xhdm=信号强度dBm(负值)
);
-- cssjb = 采集数据表
CREATE TABLE cssjb (
    tid INTEGER PRIMARY KEY,           -- tid=数据ID
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=设备ID
    czsj TEXT NOT NULL,                -- czsj=采集时间(YYYY-MM-DD HH:MM)
    wd REAL,                           -- wd=温度(摄氏度)
    sd REAL,                           -- sd=湿度(%)
    dy REAL,                           -- dy=电压(V)
    dl REAL                            -- dl=电流(A)
);
-- gjyzb = 告警阈值表
CREATE TABLE gjyzb (
    yzid INTEGER PRIMARY KEY,          -- yzid=阈值ID
    lxid INTEGER NOT NULL REFERENCES sblxb(lxid),   -- lxid=设备类型ID
    zbl TEXT NOT NULL,                 -- zbl=指标名称
    sxz REAL NOT NULL,                 -- sxz=上限阈值
    xxz REAL NOT NULL,                 -- xxz=下限阈值
    gjjb TEXT NOT NULL                 -- gjjb=告警级别(一般/严重)
);
-- gjjlb = 告警记录表
CREATE TABLE gjjlb (
    gjid INTEGER PRIMARY KEY,          -- gjid=告警ID
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=设备ID
    yzid INTEGER NOT NULL REFERENCES gjyzb(yzid),   -- yzid=阈值ID
    gjcsj TEXT NOT NULL,               -- gjcsj=告警产生时间(YYYY-MM-DD HH:MM)
    gjnr TEXT NOT NULL,                -- gjnr=告警内容
    clzt TEXT NOT NULL,                -- clzt=处理状态(已处理/待处理)
    clys REAL                          -- clys=处理用时(小时，未处理为空)
);
-- gdt = 工单表
CREATE TABLE gdt (
    gdid TEXT PRIMARY KEY,             -- gdid=工单号(GDYYMMXX)
    gjid INTEGER NOT NULL REFERENCES gjjlb(gjid),   -- gjid=告警ID
    whry TEXT NOT NULL,                -- whry=维护人员姓名
    cjsj TEXT NOT NULL,                -- cjsj=创建时间(YYYY-MM-DD HH:MM)
    wcsj TEXT,                         -- wcsj=完成时间(YYYY-MM-DD HH:MM)
    gdzt TEXT NOT NULL,                -- gdzt=工单状态(已完成/处理中)
    pgpf INTEGER                       -- pgpf=评价评分(1~5，未完成为空)
);
-- whjlb = 维护记录表
CREATE TABLE whjlb (
    whid INTEGER PRIMARY KEY,          -- whid=维护ID
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=设备ID
    whry TEXT NOT NULL,                -- whry=维护人员姓名
    whrq TEXT NOT NULL,                -- whrq=维护日期(YYYY-MM-DD)
    whnr TEXT NOT NULL,                -- whnr=维护内容
    wxfy REAL NOT NULL                 -- wxfy=维修费用(元)
);
-- gjbbb = 固件版本表
CREATE TABLE gjbbb (
    bbid INTEGER PRIMARY KEY,          -- bbid=版本ID
    bbh TEXT NOT NULL,                 -- bbh=版本号
    xhid INTEGER NOT NULL REFERENCES cpxhb(xhid),   -- xhid=型号ID
    fbrq TEXT NOT NULL,                -- fbrq=发布日期(YYYY-MM-DD)
    bbsm TEXT NOT NULL,                -- bbsm=版本说明
    hxdx REAL NOT NULL                 -- hxdx=固件大小(MB)
);
-- sjrw = 升级任务表
CREATE TABLE sjrw (
    rwid INTEGER PRIMARY KEY,          -- rwid=任务ID
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=设备ID
    bbid INTEGER NOT NULL REFERENCES gjbbb(bbid),   -- bbid=版本ID
    jhsj TEXT NOT NULL,                -- jhsj=计划执行时间(YYYY-MM-DD HH:MM)
    wcsj TEXT,                         -- wcsj=完成时间(YYYY-MM-DD HH:MM)
    rwzt TEXT NOT NULL,                -- rwzt=任务状态(成功/待执行)
    sjsc INTEGER                       -- sjsc=升级耗时(分钟)
);
-- simkb = SIM卡表
CREATE TABLE simkb (
    simid INTEGER PRIMARY KEY,         -- simid=SIM卡ID
    iccid TEXT NOT NULL,               -- iccid=ICCID卡号
    yys TEXT NOT NULL,                 -- yys=运营商(中国移动/中国联通/中国电信)
    tcmc TEXT NOT NULL,                -- tcmc=套餐名称
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=绑定设备ID
    ktsj TEXT NOT NULL,                -- ktsj=开通时间(YYYY-MM-DD)
    zt TEXT NOT NULL,                  -- zt=卡状态(正常/停机)
    tcl INTEGER NOT NULL               -- tcl=套餐流量(MB)
);
-- nhtjb = 能耗统计表
CREATE TABLE nhtjb (
    tjid INTEGER PRIMARY KEY,          -- tjid=统计ID
    sbid INTEGER NOT NULL REFERENCES sbb(sbid),     -- sbid=设备ID
    nd INTEGER NOT NULL,               -- nd=年度
    yf INTEGER NOT NULL,               -- yf=月份
    dsd REAL NOT NULL,                 -- dsd=当月度数(kWh)
    je REAL NOT NULL                   -- je=当月电费(元)
);
-- >>> SEEDS
INSERT INTO sblxb VALUES (1, '智能水表', '杭州水星仪表', 24), (2, '智能电表', '正泰仪表', 36), (3, '温湿度传感器', '汉威科技', 18), (4, '烟感探测器', '海康消防', 36), (5, '智能门磁', '深圳宏电技术', 12);
INSERT INTO cpxhb VALUES (1, 'SX-200型远传水表', 1, 268.00), (2, 'SX-300型物联网水表', 1, 398.00), (3, 'DDZY666-Z单相电表', 2, 452.00), (4, 'TH-10S温湿度变送器', 3, 196.00), (5, 'JTY-GD-3005烟感', 4, 158.00), (6, 'MC-05无线门磁', 5, 89.00);
INSERT INTO zdb VALUES (1, '滨江智慧园区A区', '浙江省', '杭州市', 120.2118, 30.2085, '2021-05-10'), (2, '城西科创园区', '浙江省', '杭州市', 120.0122, 30.2765, '2022-03-18'), (3, '高新区软件园', '江苏省', '南京市', 118.7955, 32.0896, '2022-09-25'), (4, '经开区智造小镇', '湖北省', '武汉市', 114.2150, 30.5230, '2023-04-12'), (5, '天府软件园C区', '四川省', '成都市', 104.0668, 30.5728, '2024-02-20'), (6, '张江科学城', '上海市', '上海市', 121.5882, 31.2148, '2025-06-15');
INSERT INTO wgb VALUES (1, 'GW-HZ-001', 1, '10.20.1.11', '2021-05-20', '在线', 16), (2, 'GW-HZ-002', 2, '10.20.2.11', '2022-04-02', '在线', 16), (3, 'GW-NJ-001', 3, '10.30.1.12', '2022-10-11', '在线', 12), (4, 'GW-WH-001', 4, '10.40.1.13', '2023-05-08', '离线', 12), (5, 'GW-CD-001', 5, '10.50.1.14', '2024-03-05', '在线', 12), (6, 'GW-SH-001', 6, '10.60.1.15', '2025-07-01', '在线', 16);
INSERT INTO sbb VALUES (1, 'SB-HZ-0001', 1, 1, 1, '2021-06-01', '在线', NULL), (2, 'SB-HZ-0002', 4, 1, 1, '2021-06-05', '在线', 78), (3, 'SB-HZ-0003', 4, 2, 2, '2022-04-15', '在线', 65), (4, 'SB-HZ-0004', 3, 2, 2, '2022-04-20', '在线', NULL), (5, 'SB-HZ-0005', 4, 2, 2, '2022-05-10', '在线', 82), (6, 'SB-HZ-0006', 5, 1, 1, '2022-06-18', '离线', 12), (7, 'SB-NJ-0001', 3, 3, 3, '2022-10-20', '在线', NULL), (8, 'SB-NJ-0002', 4, 3, 3, '2022-11-02', '在线', 71), (9, 'SB-NJ-0003', 1, 3, 3, '2022-11-10', '在线', NULL), (10, 'SB-WH-0001', 3, 4, 4, '2023-05-15', '在线', NULL), (11, 'SB-WH-0002', 4, 4, 4, '2023-06-01', '在线', 58), (12, 'SB-WH-0003', 5, 4, 4, '2023-06-20', '在线', 44), (13, 'SB-CD-0001', 4, 5, 5, '2024-03-10', '在线', 90), (14, 'SB-CD-0002', 6, 5, 5, '2024-04-08', '在线', 66), (15, 'SB-SH-0001', 1, 6, 6, '2025-07-15', '在线', NULL);
INSERT INTO sbwgglb VALUES (1, 1, 1, '2021-06-01', -67), (2, 2, 1, '2021-06-05', -71), (3, 4, 2, '2022-04-20', -58), (4, 3, 2, '2022-04-15', -62), (5, 5, 2, '2022-05-10', -66), (6, 6, 1, '2022-06-18', -83), (7, 7, 3, '2022-10-20', -59), (8, 8, 3, '2022-11-02', -64), (9, 9, 3, '2022-11-10', -70), (10, 10, 4, '2023-05-15', -61), (11, 13, 5, '2024-03-10', -57), (12, 15, 6, '2025-07-15', -69);
INSERT INTO cssjb VALUES (1, 2, '2022-07-05 10:00', 26.5, 61.2, NULL, NULL), (2, 3, '2022-08-10 10:00', 24.8, 58.9, NULL, NULL), (3, 1, '2022-09-15 08:00', NULL, NULL, 220.3, 2.85), (4, 2, '2023-03-20 11:00', 22.1, 55.4, NULL, NULL), (5, 4, '2023-06-18 09:00', NULL, NULL, 221.6, 3.42), (6, 5, '2023-07-22 14:00', 31.2, 72.5, NULL, NULL), (7, 7, '2023-11-30 09:00', NULL, NULL, 219.8, 4.15), (8, 8, '2024-04-15 10:30', 19.6, 52.1, NULL, NULL), (9, 9, '2024-08-25 08:00', NULL, NULL, 222.4, 1.96), (10, 10, '2024-12-10 09:00', NULL, NULL, 223.1, 5.28), (11, 11, '2025-05-20 15:00', 28.4, 68.3, NULL, NULL), (12, 13, '2025-09-12 10:00', 21.7, 49.5, NULL, NULL), (13, 5, '2026-01-15 13:00', 8.9, 38.2, NULL, NULL), (14, 4, '2026-02-10 09:00', NULL, NULL, 220.9, 3.05), (15, 13, '2026-02-25 10:00', 15.2, 45.8, NULL, NULL), (16, 10, '2026-03-01 09:00', NULL, NULL, 221.5, 4.86), (17, 3, '2026-03-10 10:00', 12.6, 41.9, NULL, NULL), (18, 8, '2026-03-12 11:00', 14.3, 44.6, NULL, NULL);
INSERT INTO gjyzb VALUES (1, 3, '温度', 60.00, -10.00, '严重'), (2, 3, '湿度', 90.00, 10.00, '一般'), (3, 2, '电流', 10.00, 0.00, '严重'), (4, 2, '电压', 235.00, 198.00, '一般'), (5, 1, '电压', 242.00, 187.00, '一般'), (6, 4, '烟雾浓度', 25.00, 0.00, '严重'), (7, 5, '开合次数', 50.00, 0.00, '一般'), (8, 3, '温度日波动', 15.00, 0.00, '一般');
INSERT INTO gjjlb VALUES (1, 6, 6, '2023-12-05 02:10', '烟雾浓度超过阈值', '已处理', 3.5), (2, 5, 1, '2023-07-23 14:20', '温度63.2度超过上限', '已处理', 1.2), (3, 11, 1, '2025-05-21 15:10', '温度29.1度超过上限', '已处理', 2.8), (4, 4, 4, '2024-06-10 09:30', '电压196.2伏低于下限', '已处理', 5.0), (5, 7, 4, '2024-11-08 10:15', '电压196.8伏低于下限', '已处理', 4.2), (6, 12, 6, '2026-01-20 03:40', '烟雾浓度超过阈值', '已处理', 2.1), (7, 2, 2, '2024-08-12 16:00', '湿度92.3%超过上限', '已处理', 1.5), (8, 13, 2, '2026-02-20 11:30', '湿度96.4%超过上限', '待处理', NULL), (9, 14, 7, '2026-03-05 09:15', '门磁异常开启', '已处理', 0.8), (10, 10, 3, '2026-03-08 14:00', '电流10.6安超过上限', '待处理', NULL);
INSERT INTO gdt VALUES ('GD260301', 1, '张卫东', '2023-07-23 15:00', '2023-07-23 17:30', '已完成', 5), ('GD260302', 2, '李建斌', '2023-12-05 03:00', '2023-12-05 06:10', '已完成', 5), ('GD260303', 4, '张卫东', '2024-06-10 10:00', '2024-06-10 15:00', '已完成', 4), ('GD260304', 5, '王芳芳', '2024-08-12 17:00', '2024-08-12 18:30', '已完成', 4), ('GD260305', 7, '李建斌', '2024-11-08 11:00', '2024-11-08 15:20', '已完成', 3), ('GD260306', 3, '王芳芳', '2025-05-21 16:00', '2025-05-21 18:45', '已完成', 5), ('GD260307', 6, '赵铁军', '2026-01-20 04:30', '2026-01-20 06:40', '已完成', 5), ('GD260308', 8, '赵铁军', '2026-02-20 12:00', NULL, '处理中', NULL), ('GD260309', 10, '李建斌', '2026-03-08 14:30', NULL, '处理中', NULL);
INSERT INTO whjlb VALUES (1, 6, '张卫东', '2023-12-06', '更换烟感探测器主机', 260.00), (2, 4, '张卫东', '2024-06-11', '检查接线端子并紧固', 80.00), (3, 5, '王芳芳', '2024-08-13', '更换温湿度探头', 120.00), (4, 12, '赵铁军', '2026-01-21', '清洁烟感腔体并复位', 60.00), (5, 2, '王芳芳', '2024-08-13', '加装防潮罩', 90.00), (6, 7, '李建斌', '2024-11-09', '更换电压互感器', 340.00), (7, 14, '赵铁军', '2026-03-05', '调整门磁感应距离', 50.00), (8, 1, '张卫东', '2025-04-18', '年度例行校验', 150.00);
INSERT INTO gjbbb VALUES (1, 'V1.0.3', 1, '2022-03-10', '初始版本，支持NB-IoT上报', 0.8), (2, 'V1.2.0', 1, '2023-08-15', '新增低功耗模式与异常上报', 1.2), (3, 'V2.0.1', 3, '2023-01-20', '支持谐波分析功能', 2.5), (4, 'V2.1.0', 3, '2025-03-18', '优化电压采集精度', 2.8), (5, 'V1.0.8', 4, '2022-11-25', '修复高湿环境下漂移问题', 0.6), (6, 'V1.1.5', 5, '2024-06-30', '新增自检与远程消音', 0.9);
INSERT INTO sjrw VALUES (1, 1, 2, '2023-09-01 02:00', '2023-09-01 02:12', '成功', 12), (2, 9, 2, '2023-09-02 02:00', '2023-09-02 02:10', '成功', 10), (3, 4, 4, '2025-04-01 02:00', '2025-04-01 02:15', '成功', 15), (4, 10, 4, '2025-04-02 02:00', '2025-04-02 02:11', '成功', 11), (5, 2, 5, '2022-12-01 02:30', '2022-12-01 02:36', '成功', 6), (6, 13, 5, '2022-12-02 02:30', '2022-12-02 02:38', '成功', 8), (7, 12, 6, '2024-07-15 02:00', '2024-07-15 02:09', '成功', 9), (8, 15, 2, '2025-08-20 02:00', NULL, '待执行', NULL);
INSERT INTO simkb VALUES (1, '8986011912345678901', '中国移动', '物联网卡30M套餐', 1, '2021-06-01', '正常', 30), (2, '8986011912345678902', '中国移动', '物联网卡30M套餐', 9, '2022-11-10', '正常', 30), (3, '8986062112345678903', '中国联通', '物联网卡50M套餐', 7, '2022-10-20', '正常', 50), (4, '8986062112345678904', '中国联通', '物联网卡50M套餐', 10, '2023-05-15', '正常', 50), (5, '8986030812345678905', '中国电信', '物联网卡100M套餐', 4, '2022-04-20', '正常', 100), (6, '8986030812345678906', '中国电信', '物联网卡100M套餐', 5, '2022-05-10', '停机', 100), (7, '8986011912345678907', '中国移动', '物联网卡30M套餐', 13, '2024-03-10', '正常', 30), (8, '8986011912345678908', '中国移动', '物联网卡30M套餐', 15, '2025-07-15', '正常', 30);
INSERT INTO nhtjb VALUES (1, 1, 2023, 3, 152.0, 138.32), (2, 1, 2023, 9, 168.5, 153.34), (3, 4, 2023, 6, 286.0, 260.26), (4, 4, 2024, 1, 254.3, 231.41), (5, 7, 2024, 7, 312.8, 284.65), (6, 7, 2025, 1, 298.4, 271.54), (7, 9, 2024, 10, 95.6, 87.00), (8, 9, 2025, 4, 102.3, 93.09), (9, 10, 2025, 8, 418.9, 381.20), (10, 10, 2026, 1, 386.2, 351.44), (11, 15, 2025, 11, 88.4, 80.44), (12, 15, 2026, 2, 92.7, 84.36);
