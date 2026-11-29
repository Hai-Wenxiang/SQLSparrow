-- SQLSparrow schema s0037 · 领域=IoT · naming=en · comments=yes
-- >>> DDL
CREATE TABLE sites (
    site_id INTEGER PRIMARY KEY,               -- Site unique ID
    site_name TEXT NOT NULL,                   -- Site name
    city TEXT NOT NULL,                        -- City where site is located
    address TEXT NOT NULL,                     -- Street address
    commissioned_date TEXT NOT NULL            -- Date site went live YYYY-MM-DD
);
CREATE TABLE gateways (
    gateway_id INTEGER PRIMARY KEY,            -- Gateway unique ID
    gateway_name TEXT NOT NULL,                -- Gateway name
    site_id INTEGER NOT NULL REFERENCES sites(site_id), -- Owning site
    firmware_ver TEXT NOT NULL,                -- Firmware version string
    ip_address TEXT NOT NULL,                  -- LAN IPv4 address
    status TEXT NOT NULL                       -- online/degraded/offline
);
CREATE TABLE devices (
    device_id INTEGER PRIMARY KEY,             -- Device unique ID
    device_name TEXT NOT NULL,                 -- Device display name
    device_type TEXT NOT NULL,                 -- Device type e.g. pump/transformer
    model TEXT NOT NULL,                       -- Vendor model string
    site_id INTEGER NOT NULL REFERENCES sites(site_id), -- Installed site
    status TEXT NOT NULL,                      -- active/offline/maintenance/decommissioned
    installed_date TEXT NOT NULL               -- Commissioned date YYYY-MM-DD
);
CREATE TABLE sensors (
    sensor_id INTEGER PRIMARY KEY,             -- Sensor unique ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id), -- Parent device
    sensor_type TEXT NOT NULL,                 -- Metric type e.g. vibration/flow_rate
    unit TEXT NOT NULL,                        -- Unit of measure
    min_threshold REAL NOT NULL,               -- Lower alarm threshold
    max_threshold REAL NOT NULL                -- Upper alarm threshold
);
CREATE TABLE sensor_readings (
    reading_id INTEGER PRIMARY KEY,            -- Reading unique ID
    sensor_id INTEGER NOT NULL REFERENCES sensors(sensor_id),
    reading_time TEXT NOT NULL,                -- Sample timestamp YYYY-MM-DD HH:MM:SS
    value_num REAL NOT NULL,                   -- Measured value
    is_alert INTEGER NOT NULL                  -- 1 if value breached threshold
);
CREATE TABLE alert_rules (
    rule_id INTEGER PRIMARY KEY,               -- Rule unique ID
    rule_name TEXT NOT NULL,                   -- Rule display name
    sensor_type TEXT NOT NULL,                 -- Applies to sensor type
    condition_op TEXT NOT NULL,                -- Operator e.g. > or <
    threshold_value REAL NOT NULL,             -- Trigger threshold
    severity TEXT NOT NULL,                    -- info/warning/critical
    is_enabled INTEGER NOT NULL                -- 1 enabled 0 disabled
);
CREATE TABLE alerts (
    alert_id INTEGER PRIMARY KEY,              -- Alert unique ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    alert_type TEXT NOT NULL,                  -- Alert category code
    severity TEXT NOT NULL,                    -- info/warning/critical
    trigger_time TEXT NOT NULL,                -- When alert fired
    resolved_time TEXT,                        -- When alert cleared, NULL if open
    description TEXT NOT NULL                  -- Human readable description
);
CREATE TABLE technicians (
    tech_id INTEGER PRIMARY KEY,               -- Technician unique ID
    name TEXT NOT NULL,                        -- Technician name
    skill_level TEXT NOT NULL,                 -- junior/mid/senior
    cert_no TEXT NOT NULL,                     -- Certification number
    hire_date TEXT NOT NULL                    -- Hire date
);
CREATE TABLE maintenance_logs (
    maint_id INTEGER PRIMARY KEY,              -- Maintenance record ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    tech_id INTEGER NOT NULL REFERENCES technicians(tech_id),
    maint_type TEXT NOT NULL,                  -- preventive/corrective
    start_time TEXT NOT NULL,                  -- Work start timestamp
    end_time TEXT NOT NULL,                    -- Work end timestamp
    cost REAL NOT NULL,                        -- Maintenance cost in USD
    notes TEXT NOT NULL                        -- Work summary
);
CREATE TABLE firmware_versions (
    fw_id INTEGER PRIMARY KEY,                 -- Firmware release ID
    version_no TEXT NOT NULL,                  -- Version string
    release_date TEXT NOT NULL,                -- Release date
    release_notes TEXT NOT NULL,               -- Change summary
    is_stable INTEGER NOT NULL                 -- 1 stable 0 beta
);
CREATE TABLE device_firmware (
    df_id INTEGER PRIMARY KEY,                 -- Upgrade record ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    fw_id INTEGER NOT NULL REFERENCES firmware_versions(fw_id),
    upgraded_at TEXT NOT NULL,                 -- Upgrade timestamp
    upgrade_status TEXT NOT NULL               -- success/rolled_back
);
CREATE TABLE operators (
    operator_id INTEGER PRIMARY KEY,           -- Operator account ID
    username TEXT NOT NULL,                    -- Login name
    full_name TEXT NOT NULL,                   -- Real name
    role TEXT NOT NULL,                        -- administrator/operator/viewer
    site_id INTEGER NOT NULL REFERENCES sites(site_id), -- Home site
    last_login TEXT NOT NULL                   -- Last login timestamp
);
CREATE TABLE commands (
    cmd_id INTEGER PRIMARY KEY,                -- Command unique ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    command_name TEXT NOT NULL,                -- Command verb e.g. reboot
    operator_id INTEGER NOT NULL REFERENCES operators(operator_id),
    issue_time TEXT NOT NULL,                  -- When command was issued
    status TEXT NOT NULL,                      -- success/failed
    result_code INTEGER NOT NULL               -- 0 OK, non-zero error code
);
CREATE TABLE energy_consumption (
    energy_id INTEGER PRIMARY KEY,             -- Record unique ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    log_date TEXT NOT NULL,                    -- Aggregation date (monthly)
    kwh_used REAL NOT NULL,                    -- Energy consumed in kWh
    peak_kw REAL NOT NULL                      -- Peak demand in kW
);
CREATE TABLE connectivity_logs (
    conn_id INTEGER PRIMARY KEY,               -- Log unique ID
    device_id INTEGER NOT NULL REFERENCES devices(device_id),
    gateway_id INTEGER NOT NULL REFERENCES gateways(gateway_id),
    event_type TEXT NOT NULL,                  -- connect/reconnect/disconnect
    event_time TEXT NOT NULL,                  -- Event timestamp
    rssi INTEGER NOT NULL,                     -- Signal strength dBm
    protocol TEXT NOT NULL                     -- MQTT/LoRaWAN
);
-- >>> SEEDS
INSERT INTO sites VALUES
(1,'Riverside Waterworks','Springfield','2000 Industrial Pkwy','2019-05-20'),
(2,'Northgate Substation','Springfield','88 Grid Ave','2018-11-02'),
(3,'Harbor Logistics Hub','Portside','15 Dock Rd','2020-03-15'),
(4,'Greenfield Solar Farm','Fairview','2600 Solar Way','2021-07-08'),
(5,'Metro Tower Campus','Downtown','1 Skyline Blvd','2019-12-01'),
(6,'Westfield Cold Storage','Fairview','74 Frost Ln','2022-02-14');
INSERT INTO gateways VALUES
(1,'GW-RIVER-01',1,'v3.4.2','10.20.1.10','online'),
(2,'GW-RIVER-02',1,'v3.4.2','10.20.1.11','online'),
(3,'GW-NORTH-01',2,'v3.5.0','10.20.2.10','online'),
(4,'GW-HARBOR-01',3,'v3.3.9','10.20.3.10','degraded'),
(5,'GW-SOLAR-01',4,'v3.5.0','10.20.4.10','online'),
(6,'GW-METRO-01',5,'v3.4.2','10.20.5.10','offline');
INSERT INTO devices VALUES
(1,'Pump-A1','pump','HydroX-300',1,'active','2020-06-15'),
(2,'Pump-A2','pump','HydroX-300',1,'active','2020-06-15'),
(3,'Pump-B1','pump','HydroX-450',1,'maintenance','2022-08-01'),
(4,'FlowMeter-F2','flow_meter','AquaSense-2',1,'active','2020-07-10'),
(5,'Transformer-T1','transformer','VoltGuard-800',2,'active','2019-12-05'),
(6,'Transformer-T2','transformer','VoltGuard-800',2,'offline','2019-12-05'),
(7,'PanelMeter-P3','power_meter','VoltGuard-200',2,'active','2020-01-20'),
(8,'Forklift-Cam-01','ip_camera','CamStream-HD4',3,'active','2021-02-18'),
(9,'Dock-Sensor-D5','proximity_sensor','RangeLink-X2',3,'active','2021-03-22'),
(10,'TempCtrl-C1','thermostat','Climatrol-S7',6,'active','2022-03-10'),
(11,'TempCtrl-C2','thermostat','Climatrol-S7',6,'active','2022-03-10'),
(12,'Inverter-INV1','solar_inverter','SunGrid-5K',4,'active','2021-08-30'),
(13,'Inverter-INV2','solar_inverter','SunGrid-5K',4,'active','2021-08-30'),
(14,'HVAC-AHU2','hvac','AirFlow-X9',5,'active','2020-04-14'),
(15,'Elevator-M1','elevator','LiftTech-900',5,'active','2020-05-25'),
(16,'Legacy-SCADA-01','scada_node','SCADA-legacy',1,'decommissioned','2018-06-01');
INSERT INTO sensors VALUES
(1,1,'vibration','mm/s',0.5,7.1),
(2,1,'temperature','°C',-10,85),
(3,2,'vibration','mm/s',0.5,7.1),
(4,2,'bearing_temp','°C',-10,85),
(5,3,'flow_rate','m3/h',0,120),
(6,3,'pressure','bar',0,10),
(7,4,'flow_rate','m3/h',5,400),
(8,5,'oil_temp','°C',-20,95),
(9,5,'load_ratio','%',0,100),
(10,6,'winding_temp','°C',-20,110),
(11,7,'voltage','V',210,250),
(12,8,'motion','events/h',0,50),
(13,9,'distance','m',0.2,12),
(14,10,'room_temp','°C',2,12),
(15,11,'room_temp','°C',2,12),
(16,12,'dc_output','kW',0,5.5),
(17,12,'panel_temp','°C',-15,90),
(18,13,'dc_output','kW',0,5.5),
(19,14,'supply_air_temp','°C',10,30),
(20,15,'cabin_speed','m/s',0,3.5);
INSERT INTO sensor_readings VALUES
(1,1,'2025-01-08 06:00:00',2.4,0),
(2,1,'2025-03-14 06:05:00',6.8,0),
(3,1,'2025-06-02 06:10:00',8.3,1),
(4,2,'2025-01-08 06:00:00',41.5,0),
(5,4,'2025-02-20 12:00:00',91.2,1),
(6,5,'2025-04-11 09:30:00',96.0,0),
(7,6,'2025-05-05 09:35:00',11.4,1),
(8,8,'2025-07-19 15:00:00',88.7,0),
(9,9,'2025-08-03 15:05:00',98.6,0),
(10,10,'2025-09-12 10:00:00',114.5,1),
(11,11,'2025-10-21 08:00:00',243.5,0),
(12,12,'2025-11-30 14:00:00',52.0,1),
(13,13,'2026-01-17 11:20:00',0.15,1),
(14,14,'2026-02-25 13:45:00',9.8,0),
(15,14,'2026-03-09 13:50:00',13.2,1),
(16,16,'2026-04-18 12:10:00',5.1,0),
(17,17,'2026-05-29 12:15:00',92.6,1),
(18,19,'2026-06-24 09:00:00',28.3,0),
(19,20,'2026-08-15 09:05:00',2.9,0),
(20,20,'2026-10-02 09:10:00',3.9,1);
INSERT INTO alert_rules VALUES
(1,'vibration_over_limit','vibration','>',7.1,'warning',1),
(2,'temp_high','temperature','>',85,'critical',1),
(3,'pressure_over','pressure','>',10,'critical',1),
(4,'winding_temp_high','winding_temp','>',110,'critical',1),
(5,'motion_spike','motion','>',50,'warning',0),
(6,'distance_anomaly','distance','<',0.2,'warning',1);
INSERT INTO alerts VALUES
(1,3,'over_pressure','critical','2025-05-05 09:36:00','2025-05-06 14:00:00','Pressure exceeded 10 bar limit'),
(2,2,'bearing_wear','warning','2025-02-20 12:05:00','2025-02-23 10:30:00','Bearing temperature above threshold'),
(3,6,'transformer_overheat','critical','2025-09-12 10:02:00','2025-09-12 18:45:00','Winding temp reached 114.5 C'),
(4,12,'inverter_derating','warning','2026-05-29 12:16:00','2026-05-30 09:20:00','Panel overheating caused output derating'),
(5,10,'temp_out_of_range','warning','2026-03-09 13:51:00','2026-03-09 17:40:00','Cold room temperature exceeded 12 C'),
(6,1,'excessive_vibration','warning','2025-06-02 06:11:00','2025-06-04 11:15:00','Vibration above 7.1 mm/s'),
(7,15,'overspeed','critical','2026-10-02 09:11:00','2026-10-02 09:30:00','Elevator car speed above limit'),
(8,6,'power_loss','info','2025-04-10 22:00:00','2025-04-11 06:30:00','Transformer T2 went offline');
INSERT INTO technicians VALUES
(1,'Marcus Webb','senior','CERT-2019-3341','2019-04-15'),
(2,'Priya Nair','senior','CERT-2018-2210','2018-09-03'),
(3,'Diego Alvarez','mid','CERT-2021-4102','2021-01-25'),
(4,'Hannah Lee','mid','CERT-2020-3527','2020-06-30'),
(5,'Tom Brennan','junior','CERT-2022-5188','2022-08-12'),
(6,'Aisha Karim','senior','CERT-2017-1205','2017-11-20');
INSERT INTO maintenance_logs VALUES
(1,3,1,'preventive','2025-05-06 09:00:00','2025-05-06 15:30:00',420.00,'Replaced pressure valve'),
(2,2,2,'corrective','2025-02-23 08:00:00','2025-02-23 16:00:00',860.00,'Bearing replacement'),
(3,6,3,'corrective','2025-09-12 12:00:00','2025-09-12 18:00:00',1240.00,'Cooling fan assembly replaced'),
(4,12,1,'preventive','2026-05-30 08:30:00','2026-05-30 12:00:00',280.00,'Cleaned panel surfaces'),
(5,15,4,'corrective','2026-10-02 10:00:00','2026-10-02 13:45:00',930.00,'Speed governor recalibrated'),
(6,1,5,'preventive','2024-11-18 09:00:00','2024-11-18 14:00:00',350.00,'Lubrication and alignment'),
(7,8,2,'corrective','2025-12-09 13:00:00','2025-12-09 17:30:00',410.00,'Replaced camera lens'),
(8,14,6,'preventive','2026-08-21 09:00:00','2026-08-21 15:00:00',560.00,'Filter replacement and duct cleaning');
INSERT INTO firmware_versions VALUES
(1,'v3.3.9','2023-04-18','Security patch for TLS handshake',1),
(2,'v3.4.2','2024-02-11','MQTT buffer optimization',1),
(3,'v3.5.0','2024-09-30','OTA delta upgrade support',1),
(4,'v3.6.0-beta','2025-05-20','Edge analytics preview',0),
(5,'v3.6.1','2025-11-08','Edge analytics general availability',1),
(6,'v3.7.0-beta','2026-04-14','Matter protocol support preview',0);
INSERT INTO device_firmware VALUES
(1,1,2,'2024-03-05 10:00:00','success'),
(2,2,2,'2024-03-05 10:12:00','success'),
(3,3,2,'2024-03-06 09:30:00','success'),
(4,4,2,'2024-03-06 09:45:00','success'),
(5,5,3,'2024-10-15 08:00:00','success'),
(6,6,3,'2024-10-15 08:20:00','success'),
(7,7,2,'2024-03-07 11:00:00','success'),
(8,12,3,'2024-10-16 07:30:00','success'),
(9,13,3,'2024-10-16 07:50:00','success'),
(10,14,5,'2025-11-20 13:00:00','success'),
(11,15,5,'2025-11-20 13:15:00','success'),
(12,10,5,'2025-11-21 10:00:00','success'),
(13,8,4,'2025-06-01 09:00:00','rolled_back'),
(14,9,2,'2024-03-07 11:20:00','success');
INSERT INTO operators VALUES
(1,'admin_rw','T. Wilder','administrator',1,'2026-11-05 08:30:00'),
(2,'ops_grid','M. Chen','operator',2,'2026-11-10 22:15:00'),
(3,'ops_port','R. Okafor','operator',3,'2026-11-08 14:40:00'),
(4,'sec_cam','L. Vargas','viewer',3,'2026-10-19 09:20:00'),
(5,'solar_ops','K. Dunne','operator',4,'2026-11-11 07:05:00'),
(6,'metro_fm','A. Rossi','administrator',5,'2026-11-01 16:45:00');
INSERT INTO commands VALUES
(1,3,'restart_service',3,'2025-05-06 14:58:00','success',0),
(2,6,'reboot',3,'2025-04-11 06:30:00','success',0),
(3,10,'set_temp',1,'2026-03-09 15:00:00','success',0),
(4,15,'stop',1,'2026-10-02 09:12:00','success',0),
(5,12,'set_output_limit',2,'2026-05-29 13:00:00','success',0),
(6,14,'fan_speed',2,'2026-08-21 09:10:00','success',0),
(7,8,'capture_snapshot',4,'2025-12-09 13:05:00','failed',502),
(8,13,'status_query',1,'2026-04-18 08:00:00','success',0),
(9,2,'vibration_calibrate',5,'2025-02-24 09:00:00','success',0),
(10,3,'set_pressure_limit',3,'2025-05-06 15:00:00','success',0);
INSERT INTO energy_consumption VALUES
(1,1,'2025-01-31',4260.5,15.2),
(2,2,'2025-01-31',4180.2,14.8),
(3,5,'2025-02-28',15230.0,62.4),
(4,6,'2025-02-28',0.0,0.0),
(5,7,'2025-03-31',1180.4,5.6),
(6,12,'2025-06-30',8940.0,5.1),
(7,13,'2025-06-30',8620.5,4.9),
(8,14,'2025-09-30',12480.0,18.6),
(9,15,'2025-12-31',3120.0,11.2),
(10,10,'2026-01-31',640.5,1.8),
(11,11,'2026-01-31',655.2,1.9),
(12,8,'2026-03-31',210.0,0.9),
(13,12,'2026-06-30',9110.0,5.3),
(14,13,'2026-06-30',8890.3,5.0),
(15,3,'2026-09-30',4390.8,16.0),
(16,1,'2026-09-30',4310.6,15.4);
INSERT INTO connectivity_logs VALUES
(1,1,1,'connect','2025-01-08 05:58:00',-67,'MQTT'),
(2,2,1,'connect','2025-01-08 05:59:00',-71,'MQTT'),
(3,3,1,'reconnect','2025-05-06 15:02:00',-74,'MQTT'),
(4,6,3,'disconnect','2025-04-10 22:00:00',-92,'LoRaWAN'),
(5,5,3,'connect','2025-01-09 06:01:00',-58,'MQTT'),
(6,7,3,'connect','2025-01-09 06:03:00',-64,'MQTT'),
(7,8,4,'connect','2025-01-10 06:00:00',-55,'MQTT'),
(8,9,4,'connect','2025-01-10 06:02:00',-60,'MQTT'),
(9,12,5,'connect','2025-01-11 05:57:00',-63,'MQTT'),
(10,13,5,'connect','2025-01-11 05:58:00',-66,'MQTT'),
(11,14,6,'connect','2025-01-12 06:00:00',-70,'MQTT'),
(12,15,6,'connect','2025-01-12 06:01:00',-72,'MQTT'),
(13,10,6,'reconnect','2025-11-21 10:05:00',-69,'MQTT'),
(14,6,3,'disconnect','2025-08-22 03:15:00',-97,'LoRaWAN'),
(15,3,1,'connect','2026-09-30 08:00:00',-68,'MQTT'),
(16,1,1,'disconnect','2026-10-30 21:40:00',-88,'MQTT');
