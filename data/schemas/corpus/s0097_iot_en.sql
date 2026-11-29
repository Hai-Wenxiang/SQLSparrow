-- SQLSparrow schema s0097 · 领域=IoT · naming=en · comments=yes
-- >>> DDL
CREATE TABLE sites (
    site_id INTEGER PRIMARY KEY,         -- 场站点位主键
    site_name TEXT NOT NULL,             -- 场站名称
    city TEXT NOT NULL,                  -- 所在城市
    region TEXT NOT NULL,                -- 所属大区
    area_sqm REAL NOT NULL               -- 场地面积，单位：平方米
);
CREATE TABLE devices (
    device_id INTEGER PRIMARY KEY,       -- 设备主键
    site_id INTEGER NOT NULL REFERENCES sites(site_id),  -- 所属场站
    device_name TEXT NOT NULL,           -- 设备名称
    device_type TEXT NOT NULL,           -- 设备类型
    model TEXT NOT NULL,                 -- 设备型号
    installed_date TEXT NOT NULL,        -- 安装日期，格式 YYYY-MM-DD，跨 2022~2026
    status TEXT NOT NULL,                -- active/maintenance/fault
    rated_power_w INTEGER NOT NULL       -- 额定功率，单位：瓦
);
CREATE TABLE sensor_readings (
    reading_id INTEGER PRIMARY KEY,      -- 采集记录主键
    device_id INTEGER NOT NULL REFERENCES devices(device_id),  -- 采集设备
    read_time TEXT NOT NULL,             -- 采集时间，格式 YYYY-MM-DD HH:MM:SS
    temperature_c REAL NOT NULL,         -- 温度，单位：摄氏度
    humidity_pct REAL NOT NULL,          -- 相对湿度，单位：%
    battery_pct REAL NOT NULL            -- 电池电量，单位：%
);
CREATE TABLE alerts (
    alert_id INTEGER PRIMARY KEY,        -- 告警主键
    device_id INTEGER NOT NULL REFERENCES devices(device_id),  -- 告警设备
    alert_type TEXT NOT NULL,            -- 告警类型
    severity INTEGER NOT NULL,           -- 严重级别 1~5，5 最高
    triggered_at TEXT NOT NULL,          -- 触发时间，格式 YYYY-MM-DD HH:MM:SS，跨 2022~2026
    resolved_at TEXT,                    -- 解决时间，未解决为 NULL
    downtime_minutes REAL NOT NULL       -- 停机时长，单位：分钟
);
CREATE TABLE maintenance_logs (
    log_id INTEGER PRIMARY KEY,          -- 维护记录主键
    device_id INTEGER NOT NULL REFERENCES devices(device_id),  -- 维护设备
    technician TEXT NOT NULL,            -- 技术员姓名
    maintenance_date TEXT NOT NULL,      -- 维护日期，格式 YYYY-MM-DD
    cost_usd REAL NOT NULL,              -- 维护费用，单位：美元
    action TEXT NOT NULL                 -- 维护动作描述
);
CREATE TABLE energy_usage (
    usage_id INTEGER PRIMARY KEY,        -- 用能记录主键
    device_id INTEGER NOT NULL REFERENCES devices(device_id),  -- 设备
    usage_date TEXT NOT NULL,            -- 统计日期，格式 YYYY-MM-DD，跨 2023~2026
    kwh REAL NOT NULL                    -- 当日用电量，单位：千瓦时
);
-- >>> SEEDS
INSERT INTO sites VALUES
(1,'Harbor Logistics Hub','Rotterdam','Europe',18500),
(2,'Fremont Assembly Plant','Fremont','North America',42000),
(3,'Shenzhen Cloud Center','Shenzhen','Asia',26000),
(4,'Dortmund Distribution Yard','Dortmund','Europe',12000),
(5,'Austin Solar Farm','Austin','North America',88000);
INSERT INTO devices VALUES
(1,1,'TempMonitor-H1','temperature sensor','TZ-220','2022-03-14','active',5),
(2,1,'TempMonitor-H2','temperature sensor','TZ-220','2022-03-14','active',5),
(3,1,'GateController-A','access controller','GX-90','2022-06-20','active',45),
(4,2,'AssemblyRobot-R1','industrial robot','KR-700','2022-11-02','active',12000),
(5,2,'AssemblyRobot-R2','industrial robot','KR-700','2022-11-02','maintenance',12000),
(6,2,'AirQuality-S1','air quality sensor','AQ-45','2023-04-18','active',8),
(7,3,'RackCooling-C1','cooling unit','CL-300','2023-08-25','active',3500),
(8,3,'RackCooling-C2','cooling unit','CL-300','2023-08-25','fault',3500),
(9,3,'PowerMeter-P1','power meter','PM-110','2024-02-09','active',3),
(10,4,'ForkliftTracker-F1','GPS tracker','GT-50','2024-07-30','active',2),
(11,5,'Inverter-X1','solar inverter','IV-800','2025-05-16','active',900),
(12,5,'WeatherStation-W1','weather station','WS-10','2025-09-21','active',6);
INSERT INTO sensor_readings VALUES
(1,1,'2022-07-01 08:00:00',22.4,55.2,96),
(2,2,'2022-07-01 08:05:00',23.1,54.8,94),
(3,1,'2023-01-15 08:00:00',18.9,58.4,90),
(4,6,'2023-05-01 12:00:00',24.6,61.3,88),
(5,8,'2023-09-01 00:05:00',31.2,40.1,100),
(6,1,'2024-04-10 09:00:00',21.7,57.0,85),
(7,2,'2024-04-10 09:05:00',22.5,56.2,83),
(8,6,'2024-08-20 13:00:00',27.8,66.5,81),
(9,8,'2024-08-20 13:05:00',33.6,38.9,99),
(10,1,'2025-02-12 07:30:00',16.4,62.1,78),
(11,6,'2025-03-18 12:00:00',23.9,59.8,76),
(12,1,'2025-07-22 14:00:00',29.3,51.6,71),
(13,2,'2025-07-22 14:05:00',30.1,50.9,69),
(14,12,'2025-10-01 06:00:00',14.3,72.6,97),
(15,12,'2025-11-05 06:00:00',9.8,80.4,93),
(16,8,'2026-01-08 00:05:00',28.4,41.3,98),
(17,6,'2026-04-14 12:00:00',25.2,63.7,66),
(18,12,'2026-06-30 06:00:00',21.6,68.9,88),
(19,1,'2026-09-05 08:00:00',24.8,53.4,62),
(20,2,'2026-11-01 09:00:00',20.6,55.8,58);
INSERT INTO alerts VALUES
(1,3,'DoorHeldOpen',3,'2022-12-05 17:45:00','2022-12-05 18:10:00',25),
(2,8,'Overtemperature',4,'2023-09-01 00:10:00','2023-09-01 03:40:00',210),
(3,5,'ActuatorFault',5,'2024-03-12 14:22:00','2024-03-15 09:05:00',4163),
(4,8,'CompressorFailure',5,'2024-08-20 13:20:00','2024-08-23 11:00:00',4240),
(5,10,'SignalLoss',3,'2025-01-14 06:30:00','2025-01-14 08:05:00',95),
(6,11,'GridVoltageDrop',4,'2025-06-02 12:15:00','2025-06-02 13:00:00',45),
(7,1,'LowBattery',2,'2025-10-20 08:00:00','2025-10-22 10:30:00',0),
(8,4,'EmergencyStop',5,'2025-11-03 10:12:00','2025-11-03 12:48:00',156),
(9,2,'LowBattery',2,'2026-01-18 09:00:00','2026-01-19 14:20:00',0),
(10,7,'FanSpeedAbnormal',3,'2026-03-09 05:40:00','2026-03-09 09:15:00',215),
(11,12,'SensorDrift',2,'2026-05-27 06:00:00','2026-05-28 15:30:00',0),
(12,6,'HighHumidity',3,'2026-08-14 13:05:00','2026-08-14 16:20:00',195);
INSERT INTO maintenance_logs VALUES
(1,3,'Lena Brandt','2022-12-05',120.00,'Door sensor recalibration'),
(2,8,'Sarah Okafor','2023-09-01',480.00,'Compressor replacement'),
(3,5,'Miguel Torres','2024-03-15',2150.00,'Actuator module replacement'),
(4,6,'Priya Nair','2024-09-10',130.00,'Filter replacement'),
(5,8,'Sarah Okafor','2024-08-23',890.00,'Compressor overhaul'),
(6,10,'Priya Nair','2025-01-14',85.00,'SIM card replacement'),
(7,11,'Daniel Weiss','2025-06-02',60.00,'Grid power check'),
(8,1,'Hannah Cho','2025-10-22',45.00,'Battery pack replacement'),
(9,4,'Miguel Torres','2025-11-03',320.00,'E-stop circuit inspection'),
(10,2,'Hannah Cho','2026-01-19',45.00,'Battery pack replacement'),
(11,7,'Sarah Okafor','2026-03-09',260.00,'Fan assembly replacement'),
(12,12,'Daniel Weiss','2026-05-28',75.00,'Sensor recalibration');
INSERT INTO energy_usage VALUES
(1,4,'2023-01-10',96.5),
(2,5,'2023-01-10',94.2),
(3,7,'2023-10-01',78.4),
(4,8,'2023-10-01',81.0),
(5,4,'2024-01-10',99.8),
(6,5,'2024-01-10',41.3),
(7,7,'2024-10-01',80.2),
(8,8,'2024-10-01',96.7),
(9,3,'2025-01-05',24.6),
(10,4,'2025-01-10',101.2),
(11,5,'2025-01-10',98.9),
(12,11,'2025-08-01',612.4),
(13,7,'2025-10-01',79.5),
(14,8,'2025-10-01',102.3),
(15,4,'2026-01-10',97.6),
(16,5,'2026-01-10',95.1),
(17,11,'2026-08-01',587.2),
(18,8,'2026-10-01',88.9);
