-- SQLSparrow BENCH schema s0314 · 领域=物流 · naming=en · comments=no
-- >>> DDL
CREATE TABLE warehouses (
    warehouse_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    zone_type TEXT NOT NULL,
    capacity_ton INTEGER NOT NULL,
    area_sqm REAL NOT NULL
);
CREATE TABLE vehicles (
    vehicle_id INTEGER PRIMARY KEY,
    plate_no TEXT NOT NULL,
    model TEXT NOT NULL,
    temp_min_c REAL NOT NULL,
    temp_max_c REAL NOT NULL,
    load_ton REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE drivers (
    driver_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    license_class TEXT NOT NULL,
    hired_date TEXT NOT NULL,
    safety_score REAL NOT NULL
);
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    industry TEXT NOT NULL,
    contact TEXT NOT NULL,
    city TEXT NOT NULL,
    annual_contract_value REAL NOT NULL
);
CREATE TABLE cargo_types (
    cargo_id INTEGER PRIMARY KEY,
    cargo_name TEXT NOT NULL,
    temp_req_c REAL NOT NULL,
    shelf_days INTEGER NOT NULL,
    storage_note TEXT NOT NULL
);
CREATE TABLE shipments (
    shipment_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    cargo_id INTEGER NOT NULL REFERENCES cargo_types(cargo_id),
    origin_city TEXT NOT NULL,
    dest_city TEXT NOT NULL,
    pickup_date TEXT NOT NULL,
    delivered_date TEXT,
    weight_kg REAL NOT NULL,
    freight_amount REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE vehicle_assignments (
    assignment_id INTEGER PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id),
    driver_id INTEGER NOT NULL REFERENCES drivers(driver_id),
    depart_time TEXT NOT NULL,
    return_time TEXT
);
CREATE TABLE temperature_logs (
    log_id INTEGER PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    record_time TEXT NOT NULL,
    temp_c REAL NOT NULL,
    humidity REAL NOT NULL,
    is_alarm INTEGER NOT NULL
);
CREATE TABLE alarm_records (
    alarm_id INTEGER PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    alarm_time TEXT NOT NULL,
    alarm_type TEXT NOT NULL,
    severity TEXT NOT NULL,
    handle_status TEXT NOT NULL
);
CREATE TABLE insurance_policies (
    policy_id INTEGER PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    insurer TEXT NOT NULL,
    premium REAL NOT NULL,
    coverage_amount REAL NOT NULL,
    claim_status TEXT NOT NULL
);
CREATE TABLE vehicle_maintenance (
    maint_id INTEGER PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id),
    maint_date TEXT NOT NULL,
    maint_type TEXT NOT NULL,
    cost REAL NOT NULL,
    service_shop TEXT NOT NULL
);
CREATE TABLE settlement_invoices (
    invoice_id INTEGER PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    amount REAL NOT NULL,
    invoice_date TEXT NOT NULL,
    settle_status TEXT NOT NULL,
    payer TEXT NOT NULL
);
CREATE TABLE customer_reviews (
    review_id INTEGER PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    rating INTEGER NOT NULL,
    damage_flag INTEGER NOT NULL,
    review_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO warehouses VALUES (1, '华东冷链一号库', '上海', 'frozen', 8000, 12000.0), (2, '华东冷链二号库', '上海', 'chilled', 5000, 9000.0), (3, '华北冷链中心库', '北京', 'frozen', 10000, 15000.0), (4, '华南生鲜配送库', '广州', 'chilled', 6000, 10500.0), (5, '西南恒温库', '成都', 'ambient', 3000, 6000.0), (6, '华中冷链分拨库', '武汉', 'frozen', 4500, 8000.0);
INSERT INTO vehicles VALUES (1, '沪A D12807', '解放J7冷藏车', -20.0, 12.0, 18.0, 'idle'), (2, '沪A F33615', '东风天龙冷藏车', -18.0, 8.0, 15.0, 'on_route'), (3, '京A Q88230', '福田欧马可冷藏车', -15.0, 10.0, 8.0, 'on_route'), (4, '京A T55671', '重汽豪沃冷藏车', -20.0, 12.0, 20.0, 'idle'), (5, '粤B D90234', '福田奥铃冷藏车', -10.0, 8.0, 6.0, 'maintenance'), (6, '粤B G77418', '江淮骏铃冷藏车', -15.0, 8.0, 9.0, 'on_route'), (7, '川A H20855', '解放龙V冷藏车', -18.0, 10.0, 12.0, 'idle'), (8, '鄂A K63290', '东风多利卡冷藏车', -12.0, 8.0, 7.0, 'on_route'), (9, '浙A C74612', '五十铃KV600冷藏车', -18.0, 10.0, 10.0, 'maintenance'), (10, '浙A M38105', '福田图雅诺冷藏车', -8.0, 8.0, 4.0, 'idle');
INSERT INTO drivers VALUES (1, '赵铁柱', '13905712345', 'A2', '2021-03-15', 96.5), (2, '钱进', '13806654812', 'A2', '2020-08-20', 98.0), (3, '孙立军', '13705128763', 'B2', '2022-01-10', 93.5), (4, '李长顺', '13605897412', 'A2', '2019-05-06', 97.0), (5, '周凯', '13505612378', 'B2', '2023-04-18', 89.0), (6, '吴桂芳', '13406985214', 'B2', '2022-09-25', 93.5), (7, '郑云山', '13306745128', 'A2', '2021-11-30', 95.0), (8, '王海涛', '13205846937', 'C1', '2024-02-14', 87.5);
INSERT INTO customers VALUES (1, '光明乳业华东事业部', 'dairy', '徐婷', '上海', 2860000.00), (2, '蒙牛鲜奶配送中心', 'dairy', '孙浩', '北京', 1920000.00), (3, '极洋海鲜进出口公司', 'seafood', '陈耀祖', '舟山', 3580000.00), (4, '和路雪华东分公司', 'ice_cream', '梁静', '上海', 2650000.00), (5, '华润医药商业集团', 'pharma', '吴丽敏', '武汉', 4120000.00), (6, '盒马鲜生供应链', 'fresh_produce', '黄伟杰', '上海', 3380000.00), (7, '百果园华东仓', 'fresh_produce', '郑丽', '上海', 1920000.00), (8, '科兴生物配送中心', 'pharma', '许志强', '北京', 2960000.00);
INSERT INTO cargo_types VALUES (1, '巴氏鲜奶', 2.0, 7, '2~6℃避光'), (2, '冰淇淋', -18.0, 180, '-18℃以下'), (3, '冻虾', -20.0, 180, '-18℃以下'), (4, '冷鲜肉', 0.0, 7, '0~4℃'), (5, 'mRNA疫苗', -70.0, 30, '超低温存储'), (6, '胰岛素', 4.0, 540, '2~8℃避光'), (7, '车厘子', 1.0, 20, '0~4℃高湿'), (8, '速冻水饺', -18.0, 365, '-18℃以下'), (9, '黄油奶酪', 4.0, 90, '2~6℃'), (10, '深海鱼排', -22.0, 270, '-20℃以下');
INSERT INTO shipments VALUES (1, 1, 1, '上海', '杭州', '2022-05-10', '2022-05-11', 8500.0, 6800.00, 'delivered'), (2, 2, 1, '北京', '天津', '2022-08-18', '2022-08-19', 9200.0, 5200.00, 'delivered'), (3, 3, 3, '舟山', '上海', '2022-11-25', '2022-11-26', 12000.0, 9800.00, 'delivered'), (4, 4, 2, '上海', '南京', '2023-03-14', '2023-03-15', 7800.0, 6200.00, 'delivered'), (5, 5, 5, '北京', '武汉', '2023-05-20', '2023-05-22', 320.0, 8800.00, 'delivered'), (6, 6, 7, '上海', '杭州', '2023-08-08', '2023-08-09', 6400.0, 5600.00, 'delivered'), (7, 1, 4, '上海', '苏州', '2023-11-16', '2023-11-17', 5600.0, 3800.00, 'delivered'), (8, 3, 10, '舟山', '北京', '2024-01-22', '2024-01-24', 15000.0, 12800.00, 'delivered'), (9, 2, 8, '北京', '石家庄', '2024-04-15', '2024-04-16', 11000.0, 7400.00, 'delivered'), (10, 4, 2, '上海', '成都', '2024-07-09', '2024-07-11', 8500.0, 13800.00, 'delivered'), (11, 5, 6, '北京', '郑州', '2024-10-12', '2024-10-13', 420.0, 4600.00, 'delivered'), (12, 6, 1, '上海', '宁波', '2025-02-18', '2025-02-19', 7800.0, 5400.00, 'delivered'), (13, 7, 7, '上海', '合肥', '2025-05-22', '2025-05-23', 5200.0, 4900.00, 'delivered'), (14, 8, 6, '北京', '济南', '2025-08-15', '2025-08-16', 380.0, 5200.00, 'delivered'), (15, 1, 9, '上海', '温州', '2025-11-20', '2025-11-21', 4600.0, 4200.00, 'delivered'), (16, 3, 3, '舟山', '广州', '2026-03-10', '2026-03-12', 13500.0, 15600.00, 'delivered'), (17, 4, 2, '上海', '武汉', '2026-08-16', NULL, 9200.0, 11200.00, 'exception'), (18, 5, 5, '北京', '上海', '2026-10-20', '2026-10-21', 280.0, 7600.00, 'delivered'), (19, 6, 4, '上海', '杭州', '2026-11-12', NULL, 5800.0, 3900.00, 'line_haul'), (20, 3, 8, '舟山', '西安', '2026-11-13', NULL, 9800.0, 9200.00, 'pending_pickup');
INSERT INTO vehicle_assignments VALUES (1, 1, 1, 1, '2022-05-10 06:30:00', '2022-05-11 14:20:00'), (2, 2, 4, 4, '2022-08-18 05:40:00', '2022-08-19 12:10:00'), (3, 3, 2, 2, '2022-11-25 04:50:00', '2022-11-26 16:30:00'), (4, 4, 6, 6, '2023-03-14 06:10:00', '2023-03-15 11:45:00'), (5, 5, 3, 3, '2023-05-20 05:00:00', '2023-05-22 09:20:00'), (6, 6, 10, 7, '2023-08-08 05:20:00', '2023-08-09 10:40:00'), (7, 7, 7, 7, '2023-11-16 06:40:00', '2023-11-17 09:10:00'), (8, 8, 4, 2, '2024-01-22 04:30:00', '2024-01-24 20:15:00'), (9, 9, 3, 3, '2024-04-15 05:30:00', '2024-04-16 13:20:00'), (10, 10, 1, 1, '2024-07-09 04:00:00', '2024-07-11 22:40:00'), (11, 11, 7, 4, '2024-10-12 05:10:00', '2024-10-13 08:30:00'), (12, 12, 2, 6, '2025-02-18 05:50:00', '2025-02-19 12:20:00'), (13, 13, 8, 6, '2025-05-22 06:20:00', '2025-05-23 13:40:00'), (14, 14, 3, 3, '2025-08-15 05:00:00', '2025-08-16 10:20:00'), (15, 15, 10, 8, '2025-11-20 06:00:00', '2025-11-21 15:30:00'), (16, 16, 4, 4, '2026-03-10 04:20:00', '2026-03-12 23:50:00'), (17, 17, 2, 1, '2026-08-16 05:30:00', NULL), (18, 18, 9, 5, '2026-10-20 04:40:00', '2026-10-21 11:00:00'), (19, 19, 6, 2, '2026-11-12 06:00:00', NULL);
INSERT INTO temperature_logs VALUES (1, 1, '2022-05-10 08:00:00', 2.8, 85.0, 0), (2, 1, '2022-05-10 14:00:00', 3.5, 82.0, 0), (3, 2, '2022-08-18 09:00:00', 3.2, 80.0, 0), (4, 3, '2022-11-25 10:00:00', -19.5, 78.0, 0), (5, 3, '2022-11-26 02:00:00', -16.8, 80.0, 0), (6, 4, '2023-03-14 12:00:00', -17.2, 76.0, 0), (7, 5, '2023-05-21 03:00:00', -68.0, 0.0, 0), (8, 5, '2023-05-21 09:00:00', -61.0, 0.0, 1), (9, 6, '2023-08-08 15:00:00', 2.5, 88.0, 0), (10, 8, '2024-01-23 06:00:00', -20.5, 75.0, 0), (11, 9, '2024-04-15 20:00:00', -18.5, 74.0, 0), (12, 10, '2024-07-10 14:00:00', -17.0, 72.0, 0), (13, 10, '2024-07-11 05:00:00', -12.5, 70.0, 1), (14, 11, '2024-10-12 18:00:00', 4.2, 68.0, 0), (15, 12, '2025-02-18 21:00:00', 3.0, 84.0, 0), (16, 14, '2025-08-15 22:00:00', 4.8, 66.0, 0), (17, 16, '2026-03-11 08:00:00', -20.5, 77.0, 0), (18, 17, '2026-08-16 20:00:00', -10.2, 71.0, 1), (19, 18, '2026-10-20 10:00:00', -66.0, 0.0, 0), (20, 19, '2026-11-12 12:00:00', 1.5, 83.0, 0);
INSERT INTO alarm_records VALUES (1, 5, '2023-05-21 09:30:00', 'overtemp', 'warning', 'closed'), (2, 5, '2023-05-21 10:15:00', 'equipment', 'critical', 'closed'), (3, 10, '2024-07-11 05:30:00', 'overtemp', 'warning', 'closed'), (4, 17, '2026-08-16 20:30:00', 'overtemp', 'critical', 'processing'), (5, 17, '2026-08-17 09:00:00', 'delay', 'info', 'closed'), (6, 17, '2026-08-16 21:00:00', 'equipment', 'critical', 'closed'), (7, 3, '2022-11-26 01:30:00', 'overtemp', 'info', 'closed'), (8, 13, '2025-05-23 08:00:00', 'delay', 'warning', 'closed'), (9, 19, '2026-11-12 10:00:00', 'equipment', 'warning', 'processing'), (10, 8, '2024-01-23 07:00:00', 'delay', 'info', 'closed'), (11, 16, '2026-03-11 09:00:00', 'overtemp', 'info', 'closed'), (12, 12, '2025-02-19 06:00:00', 'equipment', 'info', 'closed');
INSERT INTO insurance_policies VALUES (1, 1, '人保财险', 340.00, 60000.00, 'none'), (2, 3, '太平洋保险', 490.00, 90000.00, 'paid'), (3, 5, '平安产险', 880.00, 150000.00, 'none'), (4, 8, '人保财险', 640.00, 120000.00, 'none'), (5, 10, '太平洋保险', 690.00, 130000.00, 'claiming'), (6, 13, '平安产险', 420.00, 80000.00, 'none'), (7, 14, '人保财险', 450.00, 85000.00, 'none'), (8, 16, '太平洋保险', 780.00, 140000.00, 'none'), (9, 17, '平安产险', 560.00, 100000.00, 'claiming'), (10, 18, '人保财险', 380.00, 70000.00, 'none'), (11, 20, '太平洋保险', 460.00, 85000.00, 'none'), (12, 6, '平安产险', 280.00, 50000.00, 'denied');
INSERT INTO vehicle_maintenance VALUES (1, 5, '2026-09-12', 'routine', 1280.00, '沪上冷链车辆服务中心'), (2, 9, '2026-10-08', 'repair', 5600.00, '杭州骏达汽修厂'), (3, 1, '2025-03-20', 'annual_inspection', 860.00, '上海第三检测站'), (4, 2, '2025-06-15', 'routine', 1150.00, '沪上冷链车辆服务中心'), (5, 3, '2024-11-08', 'repair', 3200.00, '北京京诚汽修'), (6, 4, '2026-05-18', 'annual_inspection', 860.00, '北京第三检测站'), (7, 6, '2025-09-30', 'routine', 1080.00, '广州穗联汽修'), (8, 7, '2024-12-12', 'repair', 2800.00, '成都川渝汽修'), (9, 8, '2026-03-25', 'routine', 980.00, '武汉江城汽修'), (10, 5, '2025-02-14', 'repair', 4300.00, '广州穗联汽修');
INSERT INTO settlement_invoices VALUES (1, 1, 6800.00, '2022-05-12', 'settled', '光明乳业华东事业部'), (2, 2, 5200.00, '2022-08-20', 'settled', '蒙牛鲜奶配送中心'), (3, 3, 9800.00, '2022-11-28', 'settled', '极洋海鲜进出口公司'), (4, 4, 6200.00, '2023-03-16', 'settled', '和路雪华东分公司'), (5, 5, 8800.00, '2023-05-24', 'settled', '华润医药商业集团'), (6, 6, 5600.00, '2023-08-10', 'settled', '盒马鲜生供应链'), (7, 7, 3800.00, '2023-11-18', 'unsettled', '光明乳业华东事业部'), (8, 8, 12800.00, '2024-01-26', 'settled', '极洋海鲜进出口公司'), (9, 9, 7400.00, '2024-04-17', 'settled', '蒙牛鲜奶配送中心'), (10, 10, 13800.00, '2024-07-13', 'partial', '和路雪华东分公司'), (11, 11, 4600.00, '2024-10-14', 'settled', '华润医药商业集团'), (12, 12, 5400.00, '2025-02-20', 'unsettled', '盒马鲜生供应链'), (13, 13, 4900.00, '2025-05-24', 'settled', '百果园华东仓'), (14, 14, 5200.00, '2025-08-17', 'settled', '科兴生物配送中心'), (15, 15, 4200.00, '2025-11-22', 'settled', '光明乳业华东事业部'), (16, 16, 15600.00, '2026-03-14', 'partial', '极洋海鲜进出口公司');
INSERT INTO customer_reviews VALUES (1, 1, 1, 5, 0, '2022-05-12'), (2, 2, 2, 4, 0, '2022-08-20'), (3, 3, 3, 3, 1, '2022-11-28'), (4, 4, 4, 5, 0, '2023-03-16'), (5, 5, 5, 5, 0, '2023-05-24'), (6, 6, 6, 4, 0, '2023-08-10'), (7, 7, 1, 4, 0, '2023-11-18'), (8, 8, 3, 5, 0, '2024-01-26'), (9, 9, 2, 4, 0, '2024-04-17'), (10, 10, 4, 2, 1, '2024-07-13'), (11, 11, 5, 5, 0, '2024-10-14'), (12, 12, 6, 3, 0, '2025-02-20'), (13, 13, 7, 4, 0, '2025-05-24'), (14, 16, 3, 5, 0, '2026-03-14');
