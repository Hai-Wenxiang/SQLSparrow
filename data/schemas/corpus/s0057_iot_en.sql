-- SQLSparrow schema s0057 · 领域=IoT · naming=en · comments=yes
-- >>> DDL
CREATE TABLE factories (
    factory_id INTEGER PRIMARY KEY,
    factory_name TEXT NOT NULL,            -- 工厂名称
    city TEXT NOT NULL,
    annual_capacity INTEGER NOT NULL       -- 年产能，单位 件
);
CREATE TABLE workshops (
    workshop_id INTEGER PRIMARY KEY,
    factory_id INTEGER NOT NULL REFERENCES factories(factory_id),
    workshop_name TEXT NOT NULL,           -- 车间名称
    shift_count INTEGER NOT NULL,          -- 每日班次数
    operator_count INTEGER NOT NULL        -- 车间操作工人数
);
CREATE TABLE devices (
    device_id INTEGER PRIMARY KEY,
    workshop_id INTEGER NOT NULL REFERENCES workshops(workshop_id),
    device_model TEXT NOT NULL,            -- 设备型号
    vendor TEXT NOT NULL,                  -- 设备厂商
    install_date TEXT NOT NULL,            -- 安装日期，跨 2022~2026
    rated_power REAL NOT NULL,             -- 额定功率，单位 kW
    status TEXT NOT NULL                   -- 运行中 / 维修中 / 停机
);
CREATE TABLE sensors (
    sensor_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    sensor_type TEXT NOT NULL,             -- 采集量类型：温度/振动/电流/湿度
    unit TEXT NOT NULL,                    -- 计量单位
    min_threshold REAL NOT NULL,           -- 报警下限
    max_threshold REAL NOT NULL            -- 报警上限
);
CREATE TABLE operators (
    operator_id INTEGER PRIMARY KEY,
    operator_name TEXT NOT NULL,
    workshop_id INTEGER NOT NULL REFERENCES workshops(workshop_id),
    hire_date TEXT NOT NULL,
    skill_level INTEGER NOT NULL           -- 技能等级 1~5
);
CREATE TABLE maintenance_records (
    record_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    operator_id INTEGER NOT NULL REFERENCES operators(operator_id),
    maintenance_date TEXT NOT NULL,        -- 维护日期
    maintenance_type TEXT NOT NULL,        -- 定期保养/故障维修/更换部件/校准调试/固件升级
    cost REAL NOT NULL,                    -- 维护费用，单位 元
    downtime_minutes INTEGER NOT NULL      -- 停机时长，单位 分钟
);
CREATE TABLE alerts (
    alert_id INTEGER PRIMARY KEY,
    sensor_id INTEGER NOT NULL REFERENCES sensors(sensor_id),
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    alert_time TEXT NOT NULL,              -- 格式 YYYY-MM-DD HH:MM
    alert_level TEXT NOT NULL,             -- 轻微 / 严重 / 紧急
    resolved INTEGER NOT NULL,             -- 1 已处置 / 0 未处置
    handle_minutes INTEGER                 -- 处置耗时，未处置为 NULL
);
CREATE TABLE readings (
    reading_id INTEGER PRIMARY KEY,
    sensor_id INTEGER NOT NULL REFERENCES sensors(sensor_id),
    reading_time TEXT NOT NULL,            -- 格式 YYYY-MM-DD HH:MM
    value REAL NOT NULL                    -- 采集值
);
CREATE TABLE production_batches (
    batch_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    batch_no TEXT NOT NULL,                -- 批次号
    start_time TEXT NOT NULL,              -- 格式 YYYY-MM-DD HH:MM
    end_time TEXT NOT NULL,
    output_count INTEGER NOT NULL,         -- 合格品数量
    defect_count INTEGER NOT NULL          -- 不良品数量
);
CREATE TABLE energy_consumption (
    energy_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    stat_date TEXT NOT NULL,               -- 统计月份月末日期
    kwh REAL NOT NULL,                     -- 月用电量，单位 千瓦时
    cost REAL NOT NULL                     -- 月电费，单位 元
);
CREATE TABLE firmware_versions (
    firmware_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    version_code TEXT NOT NULL,            -- 固件版本号
    release_date TEXT NOT NULL,
    size_mb REAL NOT NULL,                 -- 固件包大小，单位 MB
    is_stable INTEGER NOT NULL             -- 1 正式版 / 0 测试版
);
CREATE TABLE environment_logs (
    env_id INTEGER PRIMARY KEY,
    workshop_id INTEGER NOT NULL REFERENCES workshops(workshop_id),
    log_time TEXT NOT NULL,                -- 格式 YYYY-MM-DD HH:MM
    temperature REAL NOT NULL,             -- 车间温度，单位 ℃
    humidity REAL NOT NULL,                -- 相对湿度，单位 %RH
    pm25 REAL NOT NULL                     -- PM2.5 浓度
);
-- >>> SEEDS
INSERT INTO factories VALUES
(1,'星桥智造一厂','苏州',1200000),
(2,'星桥智造二厂','合肥',850000),
(3,'蓝湾精密广州厂','广州',640000),
(4,'中原装备郑州厂','郑州',520000),
(5,'星桥研发试制中心','上海',50000);
INSERT INTO workshops VALUES
(1,1,'SMT贴片车间',3,120),
(2,1,'整机组装车间',3,260),
(3,1,'质量检测车间',2,60),
(4,2,'注塑成型车间',3,90),
(5,2,'整机组装车间',2,140),
(6,3,'CNC加工车间',3,75),
(7,4,'装配调试车间',2,55),
(8,5,'试制实验车间',1,18);
INSERT INTO devices VALUES
(1,1,'CM402贴片机','松下','2022-03-15',18.5,'运行中'),
(2,1,'CM602贴片机','松下','2023-05-20',21.0,'运行中'),
(3,2,'HZ-500组装线','华卓自动化','2022-08-10',35.0,'运行中'),
(4,3,'AOI检测仪-01','神视科技','2023-02-14',4.2,'运行中'),
(5,3,'AOI检测仪-02','神视科技','2025-06-18',4.2,'运行中'),
(6,4,'HT-280注塑机','海天塑机','2022-05-06',45.0,'维修中'),
(7,5,'HZ-400组装线','华卓自动化','2024-09-12',28.0,'运行中'),
(8,6,'VMC-850加工中心','沈机机床','2022-11-25',22.0,'运行中'),
(9,6,'VMC-1060加工中心','沈机机床','2024-03-30',26.5,'运行中'),
(10,7,'装配机械臂R12','爱普生','2023-10-08',6.8,'运行中'),
(11,7,'装配机械臂R12','爱普生','2025-04-21',6.8,'停机'),
(12,8,'环境试验箱-01','林频仪器','2022-04-18',12.0,'运行中');
INSERT INTO sensors VALUES
(1,1,'温度','℃',15.0,45.0),
(2,1,'振动','mm/s',0.0,7.5),
(3,2,'温度','℃',15.0,45.0),
(4,3,'电流','A',0.0,120.0),
(5,4,'温度','℃',10.0,40.0),
(6,5,'温度','℃',10.0,40.0),
(7,6,'液压油温','℃',20.0,60.0),
(8,6,'振动','mm/s',0.0,9.0),
(9,7,'电流','A',0.0,95.0),
(10,8,'主轴温度','℃',15.0,55.0),
(11,9,'主轴温度','℃',15.0,55.0),
(12,10,'谐波电流','A',0.0,12.0),
(13,11,'振动','mm/s',0.0,6.0),
(14,12,'湿度','%RH',20.0,80.0);
INSERT INTO operators VALUES
(1,'刘志强',1,'2021-04-12',4),
(2,'陈美玲',2,'2022-06-20',3),
(3,'王铁军',4,'2020-11-08',5),
(4,'李慧敏',3,'2023-02-27',3),
(5,'张东旭',6,'2021-09-15',4),
(6,'赵晓芸',5,'2024-03-18',2),
(7,'孙立军',7,'2022-12-05',4),
(8,'周文静',8,'2023-08-21',3);
INSERT INTO maintenance_records VALUES
(1,6,3,'2023-03-14','定期保养',3200.00,240),
(2,1,1,'2023-09-27','更换部件',15800.00,480),
(3,3,2,'2024-05-08','故障维修',6800.00,360),
(4,8,5,'2024-11-20','定期保养',2600.00,180),
(5,6,3,'2024-12-11','故障维修',12300.00,600),
(6,10,7,'2025-03-03','校准调试',1900.00,120),
(7,2,1,'2025-07-16','更换部件',9400.00,300),
(8,9,5,'2025-10-09','定期保养',2400.00,150),
(9,4,4,'2026-01-25','故障维修',3700.00,210),
(10,11,7,'2026-08-05','固件升级',800.00,90);
INSERT INTO alerts VALUES
(1,2,1,'2023-04-11 08:42','轻微',1,25),
(2,4,3,'2024-05-08 10:15','严重',1,95),
(3,7,6,'2024-12-11 14:03','紧急',1,210),
(4,8,6,'2025-02-19 09:27','轻微',1,40),
(5,10,8,'2025-04-02 16:48','严重',1,130),
(6,1,1,'2025-06-14 11:20','轻微',1,30),
(7,9,7,'2025-09-08 07:55','严重',1,110),
(8,14,12,'2025-12-21 13:34','轻微',0,NULL),
(9,2,1,'2026-02-27 10:08','轻微',1,20),
(10,6,5,'2026-05-17 15:41','严重',1,85),
(11,11,9,'2026-08-29 09:12','轻微',1,35),
(12,3,2,'2026-10-06 17:26','紧急',0,NULL);
INSERT INTO readings VALUES
(1,1,'2026-09-01 08:00',32.5),
(2,1,'2026-09-01 12:00',41.8),
(3,2,'2026-09-02 08:00',4.2),
(4,2,'2026-09-02 16:00',7.1),
(5,4,'2026-09-03 09:00',86.0),
(6,4,'2026-09-03 17:00',118.5),
(7,7,'2026-09-05 10:00',55.4),
(8,8,'2026-09-05 10:00',8.6),
(9,10,'2026-09-06 11:00',48.2),
(10,10,'2026-09-06 15:00',52.7),
(11,14,'2026-09-08 09:00',65.0),
(12,14,'2026-09-08 15:00',78.5),
(13,3,'2026-09-09 08:00',36.4),
(14,5,'2026-09-10 10:00',31.2),
(15,6,'2026-09-10 14:00',33.9),
(16,9,'2026-09-12 09:00',74.0),
(17,12,'2026-09-12 13:00',8.9),
(18,13,'2026-09-14 10:00',3.4),
(19,11,'2026-09-14 14:00',47.1),
(20,1,'2026-09-15 08:00',30.2);
INSERT INTO production_batches VALUES
(1,3,'BAT-20240312-A','2024-03-12 08:00','2024-03-14 20:00',12500,86),
(2,3,'BAT-20240720-B','2024-07-20 08:00','2024-07-22 18:00',11800,74),
(3,1,'BAT-20241105-C','2024-11-05 08:00','2024-11-06 22:00',8600,41),
(4,7,'BAT-20250218-D','2025-02-18 08:30','2025-02-20 19:00',9800,55),
(5,8,'BAT-20250427-E','2025-04-27 08:00','2025-04-30 20:00',2400,12),
(6,3,'BAT-20250815-F','2025-08-15 08:00','2025-08-17 21:00',13100,92),
(7,10,'BAT-20251010-G','2025-10-10 09:00','2025-10-13 18:00',6400,28),
(8,2,'BAT-20260109-H','2026-01-09 08:00','2026-01-11 20:00',8900,63),
(9,5,'BAT-20260322-I','2026-03-22 08:00','2026-03-23 20:00',7500,33),
(10,7,'BAT-20260611-J','2026-06-11 08:30','2026-06-13 19:00',10200,48),
(11,9,'BAT-20260818-K','2026-08-18 08:00','2026-08-20 21:30',3100,15),
(12,3,'BAT-20260930-L','2026-09-30 08:00','2026-10-02 22:00',12400,71);
INSERT INTO energy_consumption VALUES
(1,1,'2025-01-31',2960.0,2368.00),
(2,2,'2025-01-31',3120.0,2496.00),
(3,3,'2025-01-31',5400.0,4320.00),
(4,6,'2025-02-28',5800.0,4640.00),
(5,8,'2025-03-31',3520.0,2816.00),
(6,9,'2025-04-30',4180.0,3344.00),
(7,3,'2025-06-30',5650.0,4520.00),
(8,1,'2025-09-30',3010.0,2408.00),
(9,7,'2025-12-31',4460.0,3568.00),
(10,10,'2026-03-31',1010.0,808.00),
(11,2,'2026-04-30',3240.0,2592.00),
(12,3,'2026-06-30',5880.0,4704.00),
(13,8,'2026-08-31',3660.0,2928.00),
(14,9,'2026-09-30',4390.0,3512.00);
INSERT INTO firmware_versions VALUES
(1,1,'v2.3.1','2023-01-15',48.6,1),
(2,1,'v3.0.4','2024-06-20',52.3,1),
(3,2,'v3.0.4','2024-06-20',52.3,1),
(4,3,'v1.8.2','2023-05-12',36.1,1),
(5,3,'v2.1.0','2025-03-08',41.7,0),
(6,6,'v4.2.7','2024-02-19',60.4,1),
(7,8,'v2.6.1','2023-11-30',33.8,1),
(8,9,'v2.7.0','2025-05-22',35.2,0),
(9,10,'v1.4.9','2024-08-14',18.9,1),
(10,11,'v1.4.9','2024-08-14',18.9,1);
INSERT INTO environment_logs VALUES
(1,1,'2026-06-01 08:00',24.6,55.2,18.0),
(2,1,'2026-06-01 14:00',26.1,51.8,21.5),
(3,2,'2026-06-02 08:00',23.8,58.4,15.2),
(4,4,'2026-06-03 09:00',25.4,47.6,32.8),
(5,4,'2026-06-03 15:00',27.2,44.9,41.5),
(6,6,'2026-06-05 08:00',22.9,60.1,25.4),
(7,6,'2026-06-05 16:00',24.8,57.3,28.9),
(8,3,'2026-06-08 10:00',23.2,52.0,14.6),
(9,5,'2026-06-12 09:00',24.9,54.7,19.8),
(10,7,'2026-06-15 08:00',25.6,49.2,22.3),
(11,8,'2026-06-20 10:00',23.5,56.8,12.4),
(12,2,'2026-07-02 14:00',26.8,53.1,17.9),
(13,1,'2026-07-10 09:00',25.9,50.6,20.1),
(14,6,'2026-08-05 15:00',27.4,55.9,30.6),
(15,5,'2026-09-11 08:00',24.2,58.9,16.7),
(16,3,'2026-09-25 14:00',25.1,51.2,18.3);
