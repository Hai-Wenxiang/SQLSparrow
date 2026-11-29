-- SQLSparrow schema s0077 · 领域=IoT · naming=en · comments=yes
-- >>> DDL
CREATE TABLE sites (
    site_id INTEGER PRIMARY KEY,
    site_name TEXT NOT NULL,
    city TEXT NOT NULL,
    address TEXT NOT NULL,
    area_sqm REAL NOT NULL,                -- total monitored area in square meters
    commissioned_date TEXT NOT NULL        -- YYYY-MM-DD the site went live
);
CREATE TABLE gateways (
    gateway_id INTEGER PRIMARY KEY,
    site_id INTEGER NOT NULL REFERENCES sites(site_id),
    gateway_name TEXT NOT NULL,
    model TEXT NOT NULL,                   -- e.g. LoRaWAN G128
    install_date TEXT NOT NULL,            -- YYYY-MM-DD
    max_downstream INTEGER NOT NULL,       -- max number of downstream devices
    status TEXT NOT NULL                   -- online / offline / maintenance
);
CREATE TABLE devices (
    device_id INTEGER PRIMARY KEY,
    gateway_id INTEGER NOT NULL REFERENCES gateways(gateway_id),
    device_name TEXT NOT NULL,
    device_type TEXT NOT NULL,             -- solar_inverter / water_pump / hvac_controller ...
    model TEXT NOT NULL,
    install_date TEXT NOT NULL,            -- YYYY-MM-DD
    rated_power_w REAL NOT NULL,           -- rated power in watts
    status TEXT NOT NULL                   -- active / maintenance / fault
);
CREATE TABLE sensors (
    sensor_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    sensor_type TEXT NOT NULL,             -- output_power / storage_temp / pm25 ...
    unit TEXT NOT NULL,                    -- measurement unit
    min_threshold REAL NOT NULL,           -- lower alarm limit
    max_threshold REAL NOT NULL            -- upper alarm limit
);
CREATE TABLE readings (
    reading_id INTEGER PRIMARY KEY,
    sensor_id INTEGER NOT NULL REFERENCES sensors(sensor_id),
    record_time TEXT NOT NULL,             -- YYYY-MM-DD HH:MM, spans 2022~2026
    value REAL NOT NULL                    -- measured value in the sensor unit
);
CREATE TABLE alerts (
    alert_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    alert_type TEXT NOT NULL,              -- temperature_high / comm_loss ...
    severity TEXT NOT NULL,                -- info / warning / critical
    trigger_value REAL NOT NULL,           -- reading that triggered the alert
    trigger_time TEXT NOT NULL,            -- YYYY-MM-DD HH:MM
    resolve_status TEXT NOT NULL           -- open / monitoring / resolved
);
CREATE TABLE firmware_versions (
    fw_id INTEGER PRIMARY KEY,
    version_name TEXT NOT NULL,
    release_date TEXT NOT NULL,            -- YYYY-MM-DD
    size_mb REAL NOT NULL,                 -- firmware image size in MB
    change_log TEXT NOT NULL
);
CREATE TABLE firmware_rollouts (
    rollout_id INTEGER PRIMARY KEY,
    fw_id INTEGER NOT NULL REFERENCES firmware_versions(fw_id),
    site_id INTEGER NOT NULL REFERENCES sites(site_id),
    start_date TEXT NOT NULL,              -- YYYY-MM-DD
    device_count INTEGER NOT NULL,         -- devices/gateways covered by this wave
    success_rate REAL NOT NULL             -- percentage 0~100
);
CREATE TABLE maintenance_records (
    maint_id INTEGER PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    maint_type TEXT NOT NULL,              -- preventive / corrective / calibration
    technician_name TEXT NOT NULL,
    maint_date TEXT NOT NULL,              -- YYYY-MM-DD
    cost REAL NOT NULL,                    -- in CNY
    downtime_minutes INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO sites VALUES (1, 'Riverside Solar Farm', 'Hangzhou', 'No.88 Binjiang Ave', 42000.0, '2021-06-15'), (2, 'Harbor Cold Storage', 'Ningbo', 'No.12 Beilun Port Rd', 18000.0, '2022-03-08'), (3, 'Green Park Office Tower', 'Shanghai', 'No.401 Century Ave', 65000.0, '2021-11-20'), (4, 'West Hills Water Plant', 'Suzhou', 'No.7 Taihu North Rd', 30000.0, '2022-09-14'), (5, 'Delta Logistics Hub', 'Jiaxing', 'No.256 Innovation Rd', 52000.0, '2023-05-30');
INSERT INTO gateways VALUES (1, 1, 'GW-RSF-01', 'LoRaWAN G128', '2021-07-01', 64, 'online'), (2, 1, 'GW-RSF-02', 'LoRaWAN G128', '2022-04-18', 64, 'online'), (3, 2, 'GW-HCS-01', 'Modbus M60', '2022-03-25', 32, 'online'), (4, 2, 'GW-HCS-02', 'Modbus M60', '2023-08-10', 32, 'offline'), (5, 3, 'GW-GPT-01', 'BACnet B90', '2021-12-05', 96, 'online'), (6, 3, 'GW-GPT-02', 'BACnet B90', '2023-02-14', 96, 'online'), (7, 4, 'GW-WWP-01', 'Modbus M60', '2022-10-02', 32, 'online'), (8, 4, 'GW-WWP-02', 'Modbus M60', '2024-05-21', 32, 'online'), (9, 5, 'GW-DLH-01', 'LoRaWAN G128', '2023-06-12', 64, 'online'), (10, 5, 'GW-DLH-02', 'LoRaWAN G128', '2024-11-08', 64, 'maintenance');
INSERT INTO devices VALUES (1, 1, 'INV-A01', 'solar_inverter', 'Huawei SUN2000-60KTL', '2021-07-10', 60000.0, 'active'), (2, 1, 'INV-A02', 'solar_inverter', 'Huawei SUN2000-60KTL', '2021-07-10', 60000.0, 'active'), (3, 1, 'MET-A01', 'power_meter', 'Eastron SDM630', '2021-07-15', 5.0, 'active'), (4, 9, 'WTH-A01', 'weather_station', 'Davis Vantage Pro2', '2022-05-02', 12.0, 'active'), (5, 2, 'INV-B01', 'solar_inverter', 'Sungrow SG110CX', '2023-01-20', 110000.0, 'active'), (6, 5, 'ACU-C01', 'hvac_controller', 'Honeywell CIPech', '2022-01-10', 45.0, 'active'), (7, 5, 'ACU-C02', 'hvac_controller', 'Honeywell CIPech', '2022-01-10', 45.0, 'active'), (8, 5, 'LGT-C01', 'smart_lighting', 'Philips Xitanium', '2022-02-15', 120.0, 'active'), (9, 5, 'MET-C01', 'power_meter', 'Eastron SDM630', '2022-02-20', 5.0, 'active'), (10, 6, 'ENV-C01', 'air_quality_sensor', 'Honeywell HPMA115', '2023-03-30', 3.5, 'active'), (11, 7, 'PMP-D01', 'water_pump', 'Grundfos CR15', '2022-11-01', 7500.0, 'active'), (12, 7, 'PMP-D02', 'water_pump', 'Grundfos CR15', '2022-11-01', 7500.0, 'maintenance'), (13, 8, 'FLW-D01', 'flow_meter', 'Siemens SITRANS F M', '2022-11-05', 8.0, 'active'), (14, 3, 'TMP-E01', 'cold_storage_temp', 'Eltek GD45', '2023-07-01', 4.0, 'active'), (15, 3, 'TMP-E02', 'cold_storage_temp', 'Eltek GD45', '2023-07-01', 4.0, 'active'), (16, 4, 'DOR-E01', 'dock_door_sensor', 'Maglock ML-200', '2023-07-15', 2.5, 'fault');
INSERT INTO sensors VALUES (1, 1, 'output_power', 'kW', 0.0, 62.0), (2, 1, 'dc_voltage', 'V', 400.0, 850.0), (3, 1, 'inverter_temp', 'C', 0.0, 75.0), (4, 2, 'output_power', 'kW', 0.0, 62.0), (5, 2, 'inverter_temp', 'C', 0.0, 75.0), (6, 3, 'grid_import', 'kW', 0.0, 120.0), (7, 4, 'ambient_temp', 'C', -10.0, 50.0), (8, 4, 'wind_speed', 'm/s', 0.0, 40.0), (9, 4, 'irradiance', 'W/m2', 0.0, 1300.0), (10, 5, 'output_power', 'kW', 0.0, 112.0), (11, 6, 'supply_air_temp', 'C', 16.0, 30.0), (12, 6, 'return_air_temp', 'C', 18.0, 32.0), (13, 7, 'chilled_water_flow', 'L/s', 2.0, 25.0), (14, 8, 'light_dim_level', '%', 0.0, 100.0), (15, 9, 'grid_import', 'kW', 0.0, 200.0), (16, 10, 'pm25', 'ug/m3', 0.0, 75.0), (17, 11, 'pump_pressure', 'bar', 1.0, 8.0), (18, 11, 'motor_current', 'A', 0.0, 16.0), (19, 13, 'flow_rate', 'm3/h', 5.0, 120.0), (20, 14, 'storage_temp', 'C', -25.0, -15.0);
INSERT INTO readings VALUES (1, 1, '2023-07-05 12:00', 48.6), (2, 1, '2023-07-05 13:00', 52.3), (3, 3, '2024-08-10 14:00', 71.5), (4, 3, '2024-08-10 15:00', 76.2), (5, 7, '2022-12-20 06:00', -6.5), (6, 9, '2023-09-15 11:00', 942.0), (7, 9, '2023-09-15 12:00', 1085.0), (8, 11, '2025-04-18 09:00', 27.8), (9, 12, '2025-04-18 09:00', 29.1), (10, 16, '2025-11-30 10:00', 88.0), (11, 16, '2025-11-30 11:00', 64.0), (12, 17, '2026-02-14 08:00', 8.3), (13, 18, '2026-02-14 08:00', 12.8), (14, 19, '2024-03-22 10:00', 84.5), (15, 20, '2024-06-02 04:00', -19.8), (16, 20, '2024-06-02 05:00', -26.8), (17, 20, '2024-06-02 06:00', -22.1), (18, 10, '2025-07-08 13:00', 8.5), (19, 8, '2023-05-05 15:00', 18.4), (20, 20, '2026-09-12 22:00', -18.3);
INSERT INTO alerts VALUES (1, 1, 'temperature_high', 'warning', 76.2, '2024-08-10 15:05', 'resolved'), (2, 10, 'pm25_exceed', 'critical', 88.0, '2025-11-30 10:02', 'resolved'), (3, 14, 'temp_out_of_range', 'critical', -26.8, '2024-06-02 05:01', 'resolved'), (4, 10, 'pm25_exceed', 'warning', 75.9, '2025-08-14 09:30', 'resolved'), (5, 1, 'comm_loss', 'critical', 0.0, '2025-03-18 22:14', 'resolved'), (6, 12, 'pump_vibration', 'warning', 5.8, '2025-06-25 07:40', 'monitoring'), (7, 16, 'sensor_fault', 'critical', 0.0, '2026-04-09 11:20', 'open'), (8, 2, 'grid_feed_interrupt', 'warning', 0.0, '2022-09-30 13:00', 'resolved'), (9, 11, 'pressure_high', 'warning', 8.3, '2026-02-14 08:03', 'resolved'), (10, 9, 'power_factor_low', 'info', 0.82, '2023-07-19 18:25', 'resolved'), (11, 14, 'temp_out_of_range', 'warning', -14.2, '2026-09-13 01:15', 'monitoring'), (12, 6, 'comm_loss', 'warning', 0.0, '2024-11-02 03:45', 'resolved');
INSERT INTO firmware_versions VALUES (1, 'INV_v3.2.1', '2023-04-12', 48.6, 'Improved MPPT efficiency at low irradiance'), (2, 'INV_v3.3.0', '2024-02-08', 52.1, 'Added grid support mode and fault log export'), (3, 'GW_v2.7.4', '2023-09-19', 21.4, 'Fixed MQTT reconnect storm'), (4, 'GW_v2.8.0', '2024-11-25', 24.8, 'Support for dual-SIM failover'), (5, 'HVAC_v1.9.2', '2024-05-30', 33.7, 'Optimized chilled water setpoint control');
INSERT INTO firmware_rollouts VALUES (1, 1, 1, '2023-04-20', 3, 100.0), (2, 3, 1, '2023-09-25', 2, 100.0), (3, 3, 4, '2023-10-08', 2, 50.0), (4, 2, 1, '2024-02-15', 3, 100.0), (5, 5, 3, '2024-06-05', 3, 100.0), (6, 4, 5, '2024-12-02', 2, 100.0), (7, 3, 2, '2023-11-20', 2, 100.0), (8, 5, 3, '2025-08-21', 3, 66.7);
INSERT INTO maintenance_records VALUES (1, 1, 'preventive', 'Ken Wu', '2022-06-20', 450.0, 60), (2, 3, 'corrective', 'Lina Zhao', '2024-08-11', 1280.0, 240), (3, 12, 'corrective', 'Ben Tan', '2025-06-26', 3600.0, 480), (4, 16, 'corrective', 'Ivy Song', '2026-04-10', 890.0, 120), (5, 6, 'preventive', 'Ken Wu', '2023-04-15', 520.0, 90), (6, 7, 'preventive', 'Leo Meng', '2024-04-18', 560.0, 90), (7, 11, 'preventive', 'Ben Tan', '2023-11-15', 700.0, 120), (8, 14, 'calibration', 'Ivy Song', '2025-01-09', 300.0, 30), (9, 15, 'calibration', 'Ivy Song', '2025-01-10', 300.0, 30), (10, 2, 'preventive', 'Lina Zhao', '2023-06-30', 480.0, 60), (11, 5, 'corrective', 'Leo Meng', '2025-09-03', 2100.0, 360), (12, 13, 'calibration', 'Ken Wu', '2024-10-22', 260.0, 45);
