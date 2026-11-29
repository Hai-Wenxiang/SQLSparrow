-- SQLSparrow schema s0024 · 领域=物流 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "仓库表" (
    warehouse_id INTEGER PRIMARY KEY,
    warehouse_name TEXT NOT NULL,
    city TEXT NOT NULL,
    address TEXT NOT NULL,
    area_m2 REAL NOT NULL,
    manager TEXT NOT NULL
);
CREATE TABLE "车辆表" (
    vehicle_id INTEGER PRIMARY KEY,
    plate_no TEXT NOT NULL UNIQUE,
    vehicle_type TEXT NOT NULL,
    load_kg INTEGER NOT NULL,
    status TEXT NOT NULL,
    purchase_date TEXT NOT NULL
);
CREATE TABLE "司机表" (
    driver_id INTEGER PRIMARY KEY,
    driver_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    license_class TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    total_km INTEGER NOT NULL
);
CREATE TABLE "客户表" (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,
    industry TEXT NOT NULL,
    contact TEXT NOT NULL,
    phone TEXT NOT NULL,
    contract_amount REAL NOT NULL
);
CREATE TABLE "网点表" (
    branch_id INTEGER PRIMARY KEY,
    branch_name TEXT NOT NULL,
    city TEXT NOT NULL,
    warehouse_id INTEGER NOT NULL REFERENCES "仓库表"(warehouse_id),
    staff_count INTEGER NOT NULL
);
CREATE TABLE "运单表" (
    waybill_id INTEGER PRIMARY KEY,
    waybill_no TEXT NOT NULL UNIQUE,
    customer_id INTEGER NOT NULL REFERENCES "客户表"(customer_id),
    origin_city TEXT NOT NULL,
    dest_city TEXT NOT NULL,
    goods_name TEXT NOT NULL,
    weight_kg REAL NOT NULL,
    volume_m3 REAL NOT NULL,
    freight REAL NOT NULL,
    created_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "揽收表" (
    pickup_id INTEGER PRIMARY KEY,
    waybill_id INTEGER NOT NULL REFERENCES "运单表"(waybill_id),
    driver_id INTEGER NOT NULL REFERENCES "司机表"(driver_id),
    pickup_date TEXT NOT NULL,
    pickup_fee REAL NOT NULL
);
CREATE TABLE "干线运输表" (
    trip_id INTEGER PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES "车辆表"(vehicle_id),
    driver_id INTEGER NOT NULL REFERENCES "司机表"(driver_id),
    from_warehouse_id INTEGER NOT NULL REFERENCES "仓库表"(warehouse_id),
    to_warehouse_id INTEGER NOT NULL REFERENCES "仓库表"(warehouse_id),
    depart_date TEXT NOT NULL,
    arrive_date TEXT NOT NULL,
    fuel_cost REAL NOT NULL
);
CREATE TABLE "派送表" (
    delivery_id INTEGER PRIMARY KEY,
    waybill_id INTEGER NOT NULL REFERENCES "运单表"(waybill_id),
    courier_name TEXT NOT NULL,
    delivery_date TEXT NOT NULL,
    distance_km REAL NOT NULL,
    sign_status TEXT NOT NULL
);
CREATE TABLE "异常件表" (
    exception_id INTEGER PRIMARY KEY,
    waybill_id INTEGER NOT NULL REFERENCES "运单表"(waybill_id),
    exception_type TEXT NOT NULL,
    report_date TEXT NOT NULL,
    loss_amount REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "计费表" (
    billing_id INTEGER PRIMARY KEY,
    waybill_id INTEGER NOT NULL REFERENCES "运单表"(waybill_id),
    fee_type TEXT NOT NULL,
    amount REAL NOT NULL,
    settle_status TEXT NOT NULL,
    settle_date TEXT
);
CREATE TABLE "商品表" (
    sku_id INTEGER PRIMARY KEY,
    sku_name TEXT NOT NULL,
    category TEXT NOT NULL,
    unit_price REAL NOT NULL,
    warehouse_id INTEGER NOT NULL REFERENCES "仓库表"(warehouse_id),
    stock_qty INTEGER NOT NULL
);
CREATE TABLE "入库表" (
    stock_in_id INTEGER PRIMARY KEY,
    sku_id INTEGER NOT NULL REFERENCES "商品表"(sku_id),
    warehouse_id INTEGER NOT NULL REFERENCES "仓库表"(warehouse_id),
    qty INTEGER NOT NULL,
    unit_cost REAL NOT NULL,
    in_date TEXT NOT NULL,
    supplier_name TEXT NOT NULL
);
CREATE TABLE "出库表" (
    stock_out_id INTEGER PRIMARY KEY,
    sku_id INTEGER NOT NULL REFERENCES "商品表"(sku_id),
    warehouse_id INTEGER NOT NULL REFERENCES "仓库表"(warehouse_id),
    waybill_id INTEGER REFERENCES "运单表"(waybill_id),
    qty INTEGER NOT NULL,
    out_date TEXT NOT NULL
);
CREATE TABLE "赔付表" (
    claim_id INTEGER PRIMARY KEY,
    waybill_id INTEGER NOT NULL REFERENCES "运单表"(waybill_id),
    claim_reason TEXT NOT NULL,
    claim_amount REAL NOT NULL,
    claim_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "仓库表" VALUES (1, '杭州中心仓', '杭州', '余杭区物流大道18号', 12000.0, '郑海涛'), (2, '上海青浦仓', '上海', '青浦区华新镇嘉松中路', 15000.0, '李文斌'), (3, '南京江宁仓', '南京', '江宁区天元东路56号', 9000.0, '王慧萍'), (4, '宁波北仑仓', '宁波', '北仑区永丰路88号', 8500.0, '陈国栋'), (5, '合肥经开仓', '合肥', '经开区莲花路21号', 7600.0, '赵美琳'), (6, '苏州园区仓', '苏州', '园区港田路99号', 8000.0, '孙立新');
INSERT INTO "车辆表" VALUES (1, '浙A·D8251', '厢式货车', 8000, '运营中', '2021-05-14'), (2, '浙A·E6372', '冷藏车', 6000, '运营中', '2022-03-21'), (3, '沪C·F8902', '厢式货车', 10000, '运营中', '2020-11-08'), (4, '苏A·G1256', '平板车', 12000, '运营中', '2019-08-15'), (5, '苏A·H3571', '厢式货车', 8000, '运营中', '2022-09-30'), (6, '皖A·J7524', '厢式货车', 6000, '维修中', '2021-12-17'), (7, '浙B·K5293', '冷藏车', 6000, '运营中', '2023-04-06'), (8, '沪C·L8167', '厢式货车', 10000, '运营中', '2021-07-22'), (9, '皖A·M9385', '平板车', 12000, '停用', '2018-05-10'), (10, '苏E·N2748', '厢式货车', 8000, '运营中', '2023-11-11');
INSERT INTO "司机表" VALUES (1, '张建明', '13735528914', 'A2', '2019-03-12', 486000), (2, '李国强', '13958127603', 'A2', '2020-06-18', 512300), (3, '王永康', '13567129048', 'B2', '2021-09-05', 298700), (4, '刘志斌', '15868234719', 'A2', '2018-11-20', 605400), (5, '陈晓峰', '13777492856', 'B2', '2022-04-13', 156800), (6, '赵德柱', '13906531872', 'A2', '2017-08-24', 698500), (7, '孙海洋', '13625897410', 'B2', '2023-02-27', 98600), (8, '周文彬', '15924173685', 'A2', '2021-03-08', 331200), (9, '吴建军', '13738265904', 'B2', '2022-10-16', 187300), (10, '郑春华', '15867931428', 'A2', '2020-01-09', 445900);
INSERT INTO "客户表" VALUES (1, '华创电子科技', '电子制造', '徐颖', '13805712489', 1800000.0), (2, '云上日化商贸', '日化批发', '罗成钢', '13917832560', 950000.0), (3, '锦绣服饰集团', '服装纺织', '林芝', '13735281046', 1200000.0), (4, '汇鲜食品', '冷链食品', '毛建波', '15868032914', 1500000.0), (5, '居家家具制造', '家居制造', '陈海峰', '13656892471', 800000.0), (6, '骑迹电动车业', '车辆配件', '蒋一鸣', '15906713825', 600000.0), (7, '文华教育图书', '图书出版', '何雪莉', '13777194056', 450000.0), (8, '建工建材贸易', '建筑材料', '邓志远', '15821893670', 1100000.0);
INSERT INTO "网点表" VALUES (1, '杭州文一网点', '杭州', 1, 12), (2, '杭州下沙网点', '杭州', 1, 9), (3, '上海闵行网点', '上海', 2, 15), (4, '上海浦东网点', '上海', 2, 18), (5, '南京江北网点', '南京', 3, 11), (6, '宁波鄞州网点', '宁波', 4, 10), (7, '合肥包河网点', '合肥', 5, 8), (8, '苏州相城网点', '苏州', 6, 9);
INSERT INTO "运单表" VALUES (1, 'YD202203150012', 1, '杭州', '北京', '电子元器件', 320.0, 1.8, 480.00, '2022-03-15', '已签收'), (2, 'YD202208020036', 2, '上海', '成都', '日用百货', 850.0, 4.2, 920.00, '2022-08-02', '已签收'), (3, 'YD202301190048', 3, '宁波', '武汉', '女装成衣', 560.0, 6.0, 640.00, '2023-01-19', '已签收'), (4, 'YD202305270012', 1, '上海', '广州', '机械设备零件', 1250.0, 3.5, 1580.00, '2023-05-27', '已签收'), (5, 'YD202309080021', 4, '杭州', '西安', '冷冻食品', 480.0, 2.6, 760.00, '2023-09-08', '已签收'), (6, 'YD202402140055', 5, '南京', '长沙', '实木家具', 1600.0, 8.8, 1850.00, '2024-02-14', '已签收'), (7, 'YD202405220019', 6, '苏州', '郑州', '电动车配件', 380.0, 1.2, 420.00, '2024-05-22', '已签收'), (8, 'YD202408300033', 2, '上海', '深圳', '美妆护肤品', 260.0, 1.5, 580.00, '2024-08-30', '已签收'), (9, 'YD202412110042', 7, '合肥', '杭州', '图书教材', 900.0, 5.5, 700.00, '2024-12-11', '已签收'), (10, 'YD202503040017', 3, '宁波', '青岛', '五金工具', 640.0, 2.2, 520.00, '2025-03-04', '派送中'), (11, 'YD202506170008', 1, '杭州', '武汉', '医疗器械', 420.0, 2.0, 890.00, '2025-06-17', '已签收'), (12, 'YD202509260031', 5, '上海', '重庆', '汽车配件', 1100.0, 4.8, 1420.00, '2025-09-26', '运输中'), (13, 'YD202601080044', 8, '南京', '天津', '建筑材料', 2000.0, 10.5, 2260.00, '2026-01-08', '已签收'), (14, 'YD202604160027', 4, '杭州', '济南', '冷冻水产', 760.0, 3.4, 1080.00, '2026-04-16', '已签收'), (15, 'YD202606090015', 7, '上海', '昆明', '智能手表', 85.0, 0.6, 350.00, '2026-06-09', '异常'), (16, 'YD202608210053', 6, '合肥', '南昌', '办公用品', 310.0, 2.8, 460.00, '2026-08-21', '已签收'), (17, 'YD202610050037', 2, '杭州', '沈阳', '保健食品', 240.0, 1.9, 610.00, '2026-10-05', '已取消'), (18, 'YD202610280060', 1, '上海', '西安', '精密仪器', 150.0, 0.9, 780.00, '2026-10-28', '揽收中');
INSERT INTO "揽收表" VALUES (1, 1, 3, '2022-03-15', 60.00), (2, 2, 7, '2022-08-02', 80.00), (3, 3, 5, '2023-01-19', 55.00), (4, 4, 8, '2023-05-27', 90.00), (5, 5, 2, '2023-09-08', 70.00), (6, 6, 4, '2024-02-14', 110.00), (7, 7, 9, '2024-05-22', 50.00), (8, 8, 7, '2024-08-30', 65.00), (9, 9, 10, '2024-12-11', 75.00), (10, 11, 1, '2025-06-17', 60.00), (11, 13, 6, '2026-01-08', 120.00), (12, 16, 9, '2026-08-21', 55.00);
INSERT INTO "干线运输表" VALUES (1, 3, 2, 2, 1, '2022-08-03', '2022-08-04', 1650.00), (2, 8, 4, 2, 3, '2023-05-28', '2023-05-29', 1780.00), (3, 2, 6, 1, 4, '2023-09-09', '2023-09-10', 1520.00), (4, 4, 8, 3, 1, '2024-02-15', '2024-02-16', 2100.00), (5, 1, 1, 1, 2, '2024-12-12', '2024-12-13', 1580.00), (6, 10, 3, 2, 5, '2025-09-27', '2025-09-28', 1950.00), (7, 3, 2, 2, 3, '2026-01-09', '2026-01-10', 1820.00), (8, 7, 5, 1, 4, '2026-04-17', '2026-04-18', 1690.00);
INSERT INTO "派送表" VALUES (1, 1, '马小飞', '2022-03-17', 42.5, '已签收'), (2, 2, '何晓东', '2022-08-05', 58.2, '已签收'), (3, 3, '高艳丽', '2023-01-21', 35.6, '已签收'), (4, 4, '秦浩然', '2023-05-30', 66.8, '已签收'), (5, 5, '方一鸣', '2023-09-11', 29.4, '已签收'), (6, 6, '马小飞', '2024-02-17', 48.9, '已签收'), (7, 7, '何晓东', '2024-05-24', 22.1, '已签收'), (8, 8, '高艳丽', '2024-09-01', 53.7, '已签收'), (9, 13, '秦浩然', '2026-01-11', 61.3, '已签收'), (10, 16, '方一鸣', '2026-08-23', 31.8, '已签收');
INSERT INTO "异常件表" VALUES (1, 3, '延误', '2023-02-01', 0.00, '已解决'), (2, 8, '破损', '2024-09-02', 650.00, '已解决'), (3, 9, '丢失', '2024-12-15', 1200.00, '已解决'), (4, 13, '地址错误', '2026-01-10', 0.00, '已解决'), (5, 15, '破损', '2026-06-10', 480.00, '处理中');
INSERT INTO "计费表" VALUES (1, 1, '运费', 480.00, '已结算', '2022-04-01'), (2, 1, '保价费', 20.00, '已结算', '2022-04-01'), (3, 2, '运费', 920.00, '已结算', '2022-08-20'), (4, 2, '包装费', 35.00, '已结算', '2022-08-20'), (5, 4, '运费', 1580.00, '已结算', '2023-06-15'), (6, 4, '保价费', 45.00, '已结算', '2023-06-15'), (7, 5, '运费', 760.00, '已结算', '2023-09-30'), (8, 6, '运费', 1850.00, '已结算', '2024-03-10'), (9, 6, '上楼费', 80.00, '已结算', '2024-03-10'), (10, 9, '运费', 700.00, '已结算', '2025-01-05'), (11, 11, '运费', 890.00, '已结算', '2025-07-10'), (12, 13, '运费', 2260.00, '已结算', '2026-02-05'), (13, 14, '运费', 1080.00, '未结算', NULL), (14, 15, '运费', 350.00, '未结算', NULL), (15, 16, '运费', 460.00, '已结算', '2026-09-15');
INSERT INTO "商品表" VALUES (1, '光纤收发器', '电子配件', 45.00, 1, 320), (2, '智能温控器', '家电', 129.00, 1, 180), (3, '电动工具套装', '五金', 259.00, 4, 95), (4, '食用橄榄油5L', '食品', 138.00, 2, 260), (5, '婴儿纸尿裤M码', '母婴', 89.00, 2, 410), (6, '汽车机油滤芯', '汽配', 28.00, 5, 540), (7, '笔记本电脑包', '箱包', 59.00, 1, 300), (8, '医用口罩50只装', '医疗', 19.90, 3, 880), (9, '蓝牙音箱', '数码', 199.00, 6, 150), (10, '厨房纸巾6卷', '日用品', 23.90, 2, 620);
INSERT INTO "入库表" VALUES (1, 1, 1, 200, 41.00, '2023-02-14', '深圳联创电子'), (2, 4, 2, 150, 125.00, '2023-06-08', '嘉兴粮油食品'), (3, 5, 2, 300, 80.00, '2023-09-21', '杭州贝婴商贸'), (4, 3, 4, 80, 238.00, '2023-12-15', '永康五金工具厂'), (5, 8, 3, 500, 17.50, '2024-03-06', '安徽皖美医疗'), (6, 2, 1, 120, 115.00, '2024-07-19', '杭州智控科技'), (7, 6, 5, 400, 24.50, '2024-10-25', '合肥汽配城'), (8, 9, 6, 100, 178.00, '2025-01-16', '东莞声学电子'), (9, 10, 2, 350, 20.80, '2025-05-22', '上海日用化工厂'), (10, 7, 1, 200, 52.00, '2025-08-14', '义乌箱包厂'), (11, 1, 1, 150, 40.50, '2026-03-09', '深圳联创电子'), (12, 4, 2, 180, 123.00, '2026-06-25', '嘉兴粮油食品');
INSERT INTO "出库表" VALUES (1, 1, 1, 1, 60, '2022-03-15'), (2, 10, 2, 2, 80, '2022-08-02'), (3, 8, 3, NULL, 200, '2023-04-18'), (4, 5, 2, NULL, 120, '2023-08-06'), (5, 6, 5, NULL, 150, '2024-05-12'), (6, 9, 6, NULL, 45, '2024-09-30'), (7, 2, 1, 11, 20, '2025-06-17'), (8, 4, 2, NULL, 60, '2025-11-08'), (9, 3, 4, NULL, 30, '2026-05-19'), (10, 7, 1, NULL, 25, '2026-09-12');
INSERT INTO "赔付表" VALUES (1, 15, '运输破损', 480.00, '2026-06-12', '审核中'), (2, 9, '货物丢失', 1200.00, '2024-12-18', '已赔付'), (3, 8, '外包装破损', 650.00, '2024-09-05', '已赔付'), (4, 13, '内件损坏', 900.00, '2026-01-12', '已驳回'), (5, 3, '时效延误补偿', 100.00, '2023-02-05', '已赔付');
