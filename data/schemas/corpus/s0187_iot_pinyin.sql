-- SQLSparrow schema s0187 · 领域=IoT · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE yhb (
    yh_id INTEGER PRIMARY KEY,          -- 用户ID（yonghu_id）
    yhm TEXT NOT NULL,                  -- 用户名（yonghuming）
    sjh TEXT NOT NULL,                  -- 手机号（shoujihao）
    szcs TEXT NOT NULL,                 -- 所在城市（suozai chengshi）
    zcsj TEXT NOT NULL                  -- 注册时间（zhuce shijian）YYYY-MM-DD
);
CREATE TABLE jtb (
    jt_id INTEGER PRIMARY KEY,          -- 家庭ID（jiating_id）
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 所属用户ID
    jtmc TEXT NOT NULL,                 -- 家庭名称（jiating mingcheng）
    szdz TEXT NOT NULL                  -- 住宅地址（zhuzhai dizhi）
);
CREATE TABLE fjb (
    fj_id INTEGER PRIMARY KEY,          -- 房间ID（fangjian_id）
    jt_id INTEGER NOT NULL REFERENCES jtb(jt_id), -- 所属家庭ID
    fjmc TEXT NOT NULL,                 -- 房间名称（fangjian mingcheng）
    fjlx TEXT NOT NULL,                 -- 房间类型（fangjian leixing）：客厅/卧室/书房/厨房/车库
    mj REAL NOT NULL                    -- 面积（mianji），平方米
);
CREATE TABLE sbb (
    sb_id INTEGER PRIMARY KEY,          -- 设备ID（shebei_id）
    fj_id INTEGER NOT NULL REFERENCES fjb(fj_id), -- 安装房间ID
    sbmc TEXT NOT NULL,                 -- 设备名称（shebei mingcheng）
    sblx TEXT NOT NULL,                 -- 设备类型（shebei leixing）：温控器/传感器/门锁/摄像头等
    xh TEXT NOT NULL,                   -- 型号（xinghao）
    azrq TEXT NOT NULL,                 -- 安装日期（anzhuang riqi）YYYY-MM-DD
    sbzt TEXT NOT NULL                  -- 设备状态（shebei zhuangtai）：在线/离线
);
CREATE TABLE cgqb (
    cgq_id INTEGER PRIMARY KEY,         -- 传感器ID（chuanganqi_id）
    sb_id INTEGER NOT NULL REFERENCES sbb(sb_id), -- 所属设备ID
    cglx TEXT NOT NULL,                 -- 采集类型（caiji leixing）：室内温度/室内湿度/PM2.5浓度/燃气浓度
    dzx REAL NOT NULL,                  -- 最低阈值（dizhi xia），超出触发报警
    gzx REAL NOT NULL                   -- 最高阈值（gaozhi xian），超出触发报警
);
CREATE TABLE cgjlb (
    cgr_id INTEGER PRIMARY KEY,         -- 采集记录ID（caiji jilu）
    cgq_id INTEGER NOT NULL REFERENCES cgqb(cgq_id), -- 传感器ID
    czz REAL NOT NULL,                  -- 采集值（caiji zhi）
    cjsj TEXT NOT NULL                  -- 采集时间（caiji shijian）YYYY-MM-DD HH:MM
);
CREATE TABLE kzjl (
    kz_id INTEGER PRIMARY KEY,          -- 控制记录ID（kongzhi jilu）
    sb_id INTEGER NOT NULL REFERENCES sbb(sb_id), -- 被控设备ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 操作用户ID
    czlx TEXT NOT NULL,                 -- 操作类型（caozuo leixing）：开机/关机/调温/开灯/调光/开窗/播放/转动云台/远程开锁
    cssz TEXT,                          -- 参数设置（canshu shezhi），无参数为空
    czsj TEXT NOT NULL                  -- 操作时间（caozuo shijian）YYYY-MM-DD HH:MM
);
CREATE TABLE gjb (
    gj_id INTEGER PRIMARY KEY,          -- 固件ID（gujian_id）
    gjbb TEXT NOT NULL,                 -- 固件版本（gujian banben）
    fbrq TEXT NOT NULL,                 -- 发布日期（fabu riqi）YYYY-MM-DD
    dx REAL NOT NULL,                   -- 更新包大小（daxiao），MB
    syfw TEXT NOT NULL                  -- 适用设备类型（shiyong fanwei）
);
CREATE TABLE gjsjb (
    gjsj_id INTEGER PRIMARY KEY,        -- 固件升级ID（gujian shengji）
    sb_id INTEGER NOT NULL REFERENCES sbb(sb_id), -- 升级设备ID
    gj_id INTEGER NOT NULL REFERENCES gjb(gj_id), -- 目标固件ID
    gjsj TEXT NOT NULL,                 -- 升级时间（shengji shijian）YYYY-MM-DD HH:MM
    jgzt TEXT NOT NULL                  -- 结果状态（jieguo zhuangtai）：成功/失败
);
CREATE TABLE bjxx (
    bj_id INTEGER PRIMARY KEY,          -- 报警信息ID（baojing xinxi）
    sb_id INTEGER NOT NULL REFERENCES sbb(sb_id), -- 报警设备ID
    bjlx TEXT NOT NULL,                 -- 报警类型（baojing leixing）
    bjsj TEXT NOT NULL,                 -- 报警时间（baojing shijian）YYYY-MM-DD HH:MM
    bjnr TEXT NOT NULL,                 -- 报警内容（baojing neirong）
    clzt TEXT NOT NULL,                 -- 处理状态（chuli zhuangtai）：已处理/未处理
    clsj TEXT                           -- 处理时间（chuli shijian），未处理为空
);
CREATE TABLE nhyb (
    nh_id INTEGER PRIMARY KEY,          -- 能耗记录ID（nenghao jilu）
    sb_id INTEGER NOT NULL REFERENCES sbb(sb_id), -- 设备ID
    ny TEXT NOT NULL,                   -- 月份（nianyue）YYYY-MM
    dhdl REAL NOT NULL                  -- 用电度数（dianhidianliang），kWh
);
CREATE TABLE yhfk (
    fk_id INTEGER PRIMARY KEY,          -- 反馈ID（fankui_id）
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 反馈用户ID
    sb_id INTEGER NOT NULL REFERENCES sbb(sb_id), -- 相关设备ID
    fknr TEXT NOT NULL,                 -- 反馈内容（fankui neirong）
    fkrq TEXT NOT NULL,                 -- 反馈日期（fankui riqi）YYYY-MM-DD
    clzt TEXT NOT NULL                  -- 处理状态（chuli zhuangtai）：已解决/处理中/待跟进
);
-- >>> SEEDS
INSERT INTO yhb VALUES (1, '沈志远', '13905711223', '杭州', '2022-01-20'), (2, '顾晓芸', '13821009955', '上海', '2022-04-11'), (3, '罗启铭', '13509887744', '广州', '2022-09-03'), (4, '唐雨欣', '18611223344', '北京', '2023-02-18'), (5, '韩泽楷', '13766558899', '深圳', '2023-07-25'), (6, '岑佳琪', '15988997766', '南京', '2024-03-12'), (7, '阮浩宇', '15022556633', '成都', '2024-08-30'), (8, '孟诗涵', '13655448822', '武汉', '2025-04-16'), (9, '蒋易安', '18799113377', '西安', '2025-11-08'), (10, '邹明轩', '13806612255', '苏州', '2026-06-25');
INSERT INTO jtb VALUES (1, 1, '志远家', '浙江省杭州市西湖区文一西路88号'), (2, 1, '志远父母家', '浙江省杭州市拱墅区莫干山路26号'), (3, 2, '晓芸公寓', '上海市浦东新区锦绣路2001弄12号'), (4, 3, '启铭别墅', '广东省广州市番禺区南村镇兴南大道5号'), (5, 4, '雨欣家', '北京市海淀区知春路52号院'), (6, 5, '泽楷家', '广东省深圳市南山区留仙大道318号'), (7, 6, '佳琪家', '江苏省南京市鼓楼区中山北路101号'), (8, 7, '浩宇家', '四川省成都市高新区天府三街99号');
INSERT INTO fjb VALUES (1, 1, '客厅', '客厅', 32.5), (2, 1, '主卧', '卧室', 18.2), (3, 1, '书房', '书房', 10.8), (4, 2, '客厅', '客厅', 28.0), (5, 3, '客厅', '客厅', 35.6), (6, 3, '主卧', '卧室', 22.4), (7, 4, '客厅', '客厅', 41.0), (8, 4, '车库', '车库', 24.5), (9, 5, '客厅', '客厅', 30.2), (10, 5, '儿童房', '卧室', 13.5), (11, 6, '客厅', '客厅', 29.8), (12, 6, '卧室', '卧室', 15.6), (13, 7, '客厅', '客厅', 33.4), (14, 7, '书房', '书房', 12.0), (15, 8, '客厅', '客厅', 31.7), (16, 8, '厨房', '厨房', 9.6);
INSERT INTO sbb VALUES (1, 1, '智能温控面板', '温控器', 'TC-200', '2022-02-01', '在线'), (2, 1, '空调伴侣', '空调控制', 'KT-P3', '2022-02-01', '在线'), (3, 2, '智能门锁', '门锁', 'DL-S8', '2022-02-05', '在线'), (4, 3, '温湿度传感器', '传感器', 'WS-11', '2022-04-20', '在线'), (5, 3, '智能窗帘电机', '窗帘', 'CL-M2', '2022-04-20', '在线'), (6, 5, '空气净化器', '净化器', 'JH-A5', '2022-04-25', '在线'), (7, 7, '智能摄像头', '摄像头', 'SX-Q9', '2022-03-10', '在线'), (8, 8, '智能插座', '插座', 'CZ-16', '2022-03-10', '离线'), (9, 9, '温湿度传感器', '传感器', 'WS-11', '2023-03-02', '在线'), (10, 9, '智能灯泡', '灯泡', 'D-E27', '2023-03-02', '在线'), (11, 10, '空气净化器', '净化器', 'JH-A5', '2023-03-05', '在线'), (12, 11, '智能门锁', '门锁', 'DL-S8', '2024-04-01', '在线'), (13, 13, '智能音箱', '音箱', 'YX-Mini', '2024-09-15', '在线'), (14, 14, '温湿度传感器', '传感器', 'WS-11', '2024-09-16', '离线'), (15, 15, '温湿度传感器', '传感器', 'WS-12', '2025-05-10', '在线'), (16, 16, '燃气报警器', '燃气探测', 'RQ-01', '2025-05-12', '在线');
INSERT INTO cgqb VALUES (1, 1, '室内温度', 16.0, 30.0), (2, 4, '室内温度', 16.0, 30.0), (3, 4, '室内湿度', 30.0, 70.0), (4, 9, '室内温度', 16.0, 30.0), (5, 9, '室内湿度', 30.0, 70.0), (6, 14, '室内温度', 16.0, 30.0), (7, 15, '室内温度', 16.0, 30.0), (8, 16, '燃气浓度', 0.0, 50.0), (9, 6, 'PM2.5浓度', 0.0, 75.0), (10, 11, 'PM2.5浓度', 0.0, 75.0);
INSERT INTO cgjlb VALUES (1, 1, 22.6, '2022-05-10 09:00'), (2, 1, 28.4, '2022-07-18 14:00'), (3, 1, 15.2, '2023-01-08 07:00'), (4, 2, 24.1, '2022-05-10 09:05'), (5, 2, 19.8, '2022-12-20 22:00'), (6, 3, 41.5, '2022-06-30 10:00'), (7, 3, 63.2, '2023-04-22 11:00'), (8, 4, 18.9, '2023-11-15 08:00'), (9, 5, 55.0, '2024-02-10 12:00'), (10, 4, 31.7, '2024-10-18 15:00'), (11, 6, 12.4, '2024-10-18 15:05'), (12, 7, 23.3, '2025-08-21 10:00'), (13, 7, 29.6, '2026-06-14 16:00'), (14, 8, 46.0, '2025-09-03 07:30'), (15, 8, 2.1, '2026-01-11 07:30'), (16, 9, 18.2, '2025-10-12 09:00'), (17, 9, 27.8, '2026-08-02 14:00'), (18, 10, 88.0, '2025-12-16 20:00'), (19, 10, 35.2, '2026-03-19 20:00'), (20, 6, 63.5, '2026-10-05 18:00');
INSERT INTO kzjl VALUES (1, 1, 1, '调温', '制热22度', '2023-01-08 07:05'), (2, 2, 1, '开机', '制冷26度', '2022-07-18 14:05'), (3, 2, 1, '关机', '无参数', '2022-07-18 23:30'), (4, 5, 1, '开窗', '50%开度', '2022-06-30 10:05'), (5, 6, 2, '开机', '自动档', '2023-12-15 19:00'), (6, 7, 4, '转动云台', '巡视模式', '2024-08-10 22:00'), (7, 10, 5, '开灯', '暖光60%', '2023-11-15 18:30'), (8, 11, 5, '开机', '睡眠档', '2024-04-20 12:05'), (9, 12, 6, '远程开锁', '临时密码', '2024-05-01 09:12'), (10, 13, 7, '播放', '晨间新闻', '2024-10-01 08:00'), (11, 13, 7, '关机', '无参数', '2025-06-14 07:30'), (12, 10, 5, '调光', '亮度80%', '2026-06-11 19:45');
INSERT INTO gjb VALUES (1, 'v1.0.6', '2022-03-15', 8.6, '温控器/空调控制'), (2, 'v1.2.0', '2023-05-20', 12.4, '传感器'), (3, 'v2.0.1', '2024-06-18', 15.8, '门锁'), (4, 'v2.1.3', '2025-03-27', 16.2, '净化器/灯泡/插座'), (5, 'v2.2.0', '2026-02-10', 18.5, '摄像头/音箱');
INSERT INTO gjsjb VALUES (1, 1, 1, '2022-03-20 02:10', '成功'), (2, 2, 1, '2022-03-20 02:14', '成功'), (3, 4, 2, '2023-05-25 03:00', '成功'), (4, 7, 5, '2026-02-15 02:30', '成功'), (5, 3, 3, '2024-06-22 02:40', '成功'), (6, 12, 3, '2024-06-22 02:45', '成功'), (7, 6, 4, '2025-04-02 02:20', '成功'), (8, 11, 4, '2025-04-02 02:26', '失败');
INSERT INTO bjxx VALUES (1, 3, '门锁异常告警', '2022-08-14 02:30', '连续三次密码输入错误，已临时锁定', '已处理', '2022-08-14 09:10'), (2, 8, '插座过载告警', '2023-06-02 15:20', '功率超过2200W上限，已自动断电', '已处理', '2023-06-02 16:05'), (3, 16, '燃气泄漏告警', '2025-09-03 07:32', '燃气浓度46%LEL超标，已联动关闭阀门', '已处理', '2025-09-03 07:50'), (4, 6, '滤芯更换提醒', '2024-11-20 10:00', '净化器滤芯寿命低于10%', '未处理', NULL), (5, 7, '移动侦测告警', '2026-03-06 23:15', '客厅检测到异常移动', '已处理', '2026-03-06 23:20'), (6, 16, '燃气泄漏告警', '2026-01-11 07:31', '燃气浓度轻微升高，已自动关阀', '已处理', '2026-01-11 07:36'), (7, 9, '温度超标告警', '2024-10-18 15:01', '温度31.7度超过上限30度', '已处理', '2024-10-18 18:40'), (8, 11, '空气质量告警', '2025-12-16 20:01', 'PM2.5浓度88超过上限75', '未处理', NULL);
INSERT INTO nhyb VALUES (1, 6, '2022-08', 35.6), (2, 6, '2023-08', 38.2), (3, 6, '2024-07', 38.5), (4, 6, '2024-08', 41.2), (5, 6, '2025-07', 36.8), (6, 6, '2025-08', 44.6), (7, 6, '2026-07', 33.9), (8, 6, '2026-08', 40.2), (9, 11, '2025-07', 29.3), (10, 11, '2026-07', 27.5);
INSERT INTO yhfk VALUES (1, 4, 8, '车库插座经常掉线，重启后恢复', '2023-07-12', '已解决'), (2, 1, 1, '温控面板显示延迟明显', '2024-01-18', '已解决'), (3, 5, 10, '灯泡偶发闪烁', '2024-12-05', '处理中'), (4, 6, 12, '门锁APP远程响应慢', '2025-06-30', '已解决'), (5, 8, 15, '传感器数据半小时才更新一次', '2025-09-21', '已解决'), (6, 1, 4, '湿度读数偏差大', '2026-05-14', '待跟进');
