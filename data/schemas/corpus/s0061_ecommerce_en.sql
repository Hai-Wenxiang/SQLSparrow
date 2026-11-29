-- SQLSparrow schema s0061 · 领域=电商 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,               -- 客户姓名
    email TEXT NOT NULL,
    city TEXT NOT NULL,                        -- 常住城市
    level TEXT NOT NULL,                       -- 会员等级 VIP/Regular/New
    points INTEGER NOT NULL DEFAULT 0,         -- 会员积分
    registered_at TEXT NOT NULL                -- 注册日期 YYYY-MM-DD
);
CREATE TABLE addresses (
    address_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    province TEXT NOT NULL,
    city TEXT NOT NULL,
    detail TEXT NOT NULL,                      -- 详细街道地址
    is_default INTEGER NOT NULL                -- 是否默认地址 1是/0否
);
CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL,               -- 品类名称
    parent_id INTEGER REFERENCES categories(category_id), -- 上级品类，顶级为空
    sort_order INTEGER NOT NULL                -- 前台排序值
);
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    product_name TEXT NOT NULL,
    brand TEXT NOT NULL,
    price REAL NOT NULL,                       -- 在售价（元）
    stock INTEGER NOT NULL,                    -- 当前库存
    status TEXT NOT NULL,                      -- on_sale/off_sale
    listed_at TEXT NOT NULL                    -- 上架日期
);
CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL,               -- 供应商名称
    contact_person TEXT NOT NULL,
    phone TEXT NOT NULL,
    city TEXT NOT NULL,
    supply_score REAL NOT NULL                 -- 供货评分 1~5
);
CREATE TABLE product_suppliers (
    ps_id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    supply_price REAL NOT NULL,                -- 供货价（元）
    lead_days INTEGER NOT NULL                 -- 补货周期（天）
);
CREATE TABLE warehouses (
    warehouse_id INTEGER PRIMARY KEY,
    warehouse_name TEXT NOT NULL,              -- 仓库名称
    city TEXT NOT NULL,
    capacity INTEGER NOT NULL                  -- 设计库容（SKU数）
);
CREATE TABLE inventory (
    inventory_id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    warehouse_id INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    quantity INTEGER NOT NULL,                 -- 在库数量
    updated_at TEXT NOT NULL                   -- 盘点时间
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date TEXT NOT NULL,                  -- 下单日期，跨 2022~2026
    status TEXT NOT NULL,                      -- pending/shipped/completed/cancelled
    total_amount REAL NOT NULL,                -- 订单应付总额（元）
    pay_method TEXT NOT NULL,                  -- alipay/wechat_pay/credit_card
    warehouse_id INTEGER NOT NULL REFERENCES warehouses(warehouse_id)
);
CREATE TABLE order_items (
    item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,                  -- 成交单价（元）
    discount REAL NOT NULL DEFAULT 0           -- 该行优惠金额（元）
);
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    paid_at TEXT NOT NULL,                     -- 支付时间
    amount REAL NOT NULL,                      -- 实付金额（元）
    channel TEXT NOT NULL,                     -- alipay/wechat_pay/credit_card
    status TEXT NOT NULL                       -- success/pending/refunded
);
CREATE TABLE shipments (
    shipment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    shipped_at TEXT NOT NULL,                  -- 发货时间
    delivered_at TEXT,                         -- 签收时间，运输中为空
    carrier TEXT NOT NULL,                     -- 承运快递公司
    tracking_no TEXT NOT NULL,                 -- 运单号
    package_count INTEGER NOT NULL,            -- 包裹件数
    status TEXT NOT NULL                       -- delivered/in_transit
);
CREATE TABLE reviews (
    review_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    rating INTEGER NOT NULL,                   -- 评分 1~5 星
    content TEXT NOT NULL,                     -- 评价内容
    created_at TEXT NOT NULL
);
CREATE TABLE coupons (
    coupon_id INTEGER PRIMARY KEY,
    coupon_name TEXT NOT NULL,                 -- 券名称
    discount_type TEXT NOT NULL,               -- fixed(固定金额)/percent(百分比)
    discount_value REAL NOT NULL,              -- 固定元数或百分比数
    min_amount REAL NOT NULL,                  -- 使用门槛金额（元）
    valid_from TEXT NOT NULL,                  -- 生效日期
    valid_to TEXT NOT NULL                     -- 失效日期
);
-- >>> SEEDS
INSERT INTO customers VALUES
(1,'Emma Johnson','emma.j@example.com','Hangzhou','VIP',8600,'2021-11-03'),
(2,'Liam Smith','liam.smith@example.com','Shanghai','Regular',1520,'2022-02-15'),
(3,'Olivia Brown','olivia.b@example.com','Beijing','VIP',6340,'2022-06-20'),
(4,'Noah Wilson','noah.w@example.com','Guangzhou','Regular',980,'2022-09-08'),
(5,'Ava Davis','ava.d@example.com','Chengdu','Regular',2140,'2023-01-12'),
(6,'Ethan Miller','ethan.m@example.com','Shenzhen','VIP',7080,'2023-04-27'),
(7,'Sophia Garcia','sophia.g@example.com','Hangzhou','Regular',640,'2023-08-30'),
(8,'Mason Martinez','mason.m@example.com','Wuhan','Regular',430,'2024-02-18'),
(9,'Isabella Lee','isabella.l@example.com','Nanjing','VIP',5260,'2024-05-05'),
(10,'James Taylor','james.t@example.com','Xian','Regular',760,'2024-11-22'),
(11,'Mia Anderson','mia.a@example.com','Suzhou','Regular',1150,'2025-03-09'),
(12,'Lucas Thomas','lucas.t@example.com','Qingdao','New',50,'2025-10-01');
INSERT INTO addresses VALUES
(1,1,'Zhejiang','Hangzhou','No.88 Yanan Road',1),
(2,2,'Shanghai','Shanghai','No.12 Nanjing West Road',1),
(3,3,'Beijing','Beijing','No.5 Chaoyang North Road',1),
(4,1,'Zhejiang','Hangzhou','No.21 Wenhua Road',0),
(5,4,'Guangdong','Guangzhou','No.77 Tianhe Road',1),
(6,6,'Guangdong','Shenzhen','No.9 Nanshan Avenue',1),
(7,9,'Jiangsu','Nanjing','No.30 Zhongshan Road',1),
(8,5,'Sichuan','Chengdu','No.15 Renmin South Road',1),
(9,10,'Shaanxi','Xian','No.6 Weiyang Road',1),
(10,12,'Shandong','Qingdao','No.40 Hong Kong East Road',1);
INSERT INTO categories VALUES
(1,'Electronics',NULL,1),
(2,'Mobile Phones',1,2),
(3,'Laptops',1,3),
(4,'Home Appliances',NULL,4),
(5,'Air Purifiers',4,5),
(6,'Books',NULL,6),
(7,'Fashion',NULL,7),
(8,'Sports Shoes',7,8);
INSERT INTO products VALUES
(1,2,'Galaxy S23 Smartphone','Samsung',5999.00,120,'on_sale','2022-03-01'),
(2,2,'iPhone 14','Apple',6799.00,85,'on_sale','2022-09-16'),
(3,3,'ThinkPad X1 Carbon','Lenovo',9999.00,40,'on_sale','2022-05-20'),
(4,3,'MacBook Air M2','Apple',9499.00,55,'on_sale','2022-12-08'),
(5,5,'Mi Air Purifier 4 Pro','Xiaomi',1499.00,200,'on_sale','2023-03-15'),
(6,5,'Dyson Purifier Cool','Dyson',4290.00,30,'on_sale','2023-07-01'),
(7,6,'The Pragmatic Programmer','Addison Wesley',89.00,500,'on_sale','2022-01-10'),
(8,6,'Sapiens','Harper',68.00,350,'on_sale','2022-04-22'),
(9,8,'Nike Air Zoom Pegasus 39','Nike',899.00,150,'on_sale','2023-09-01'),
(10,8,'Adidas Ultraboost 22','Adidas',1099.00,130,'on_sale','2022-06-15'),
(11,4,'Roborock S7 Robot Vacuum','Roborock',2799.00,90,'on_sale','2022-11-11'),
(12,2,'Xiaomi 13 Smartphone','Xiaomi',3999.00,160,'on_sale','2023-01-05'),
(13,7,'Uniqlo Down Jacket','Uniqlo',599.00,300,'on_sale','2023-11-01'),
(14,5,'Philips Air Purifier AC2889','Philips',1199.00,0,'off_sale','2022-08-18');
INSERT INTO suppliers VALUES
(1,'Shenzhen Star Electronics','Wang Lei','13800001111','Shenzhen',4.8),
(2,'Shanghai Digital Trading','Chen Min','13900002222','Shanghai',4.5),
(3,'Beijing Book Distribution','Zhao Qiang','13700003333','Beijing',4.2),
(4,'Guangzhou Sports Gear','Liu Yang','13600004444','Guangzhou',4.6),
(5,'Hangzhou Home Appliances','Zhou Fang','13500005555','Hangzhou',4.1),
(6,'Suzhou Fashion Import','Wu Na','13400006666','Suzhou',3.9);
INSERT INTO product_suppliers VALUES
(1,1,1,4200.00,5),
(2,2,1,5600.00,7),
(3,3,2,7800.00,10),
(4,4,2,7600.00,12),
(5,7,3,55.00,3),
(6,9,4,560.00,6),
(7,10,4,700.00,8),
(8,11,5,1980.00,9),
(9,5,5,950.00,4),
(10,13,6,380.00,5);
INSERT INTO warehouses VALUES
(1,'Hangzhou Central Warehouse','Hangzhou',50000),
(2,'Shanghai East Warehouse','Shanghai',80000),
(3,'Guangzhou South Warehouse','Guangzhou',60000),
(4,'Chengdu West Warehouse','Chengdu',35000),
(5,'Beijing North Warehouse','Beijing',45000);
INSERT INTO inventory VALUES
(1,1,1,60,'2026-01-05'),
(2,1,2,60,'2026-01-08'),
(3,2,2,85,'2026-01-10'),
(4,3,1,40,'2025-12-20'),
(5,4,2,55,'2025-12-28'),
(6,5,1,120,'2026-02-01'),
(7,5,4,80,'2026-02-03'),
(8,7,1,500,'2026-01-15'),
(9,9,3,150,'2026-01-20'),
(10,11,3,90,'2025-11-30'),
(11,13,4,300,'2026-02-05'),
(12,12,2,160,'2026-01-25'),
(13,3,5,25,'2026-02-08');
INSERT INTO orders VALUES
(1,1,'2022-03-15','completed',6799.00,'credit_card',2),
(2,2,'2022-10-01','completed',9499.00,'alipay',2),
(3,3,'2023-01-20','completed',5499.00,'wechat_pay',1),
(4,4,'2023-06-18','completed',899.00,'alipay',3),
(5,5,'2023-11-11','completed',3087.00,'wechat_pay',4),
(6,6,'2024-02-14','completed',2799.00,'credit_card',3),
(7,7,'2024-06-01','completed',247.00,'alipay',1),
(8,8,'2024-09-09','cancelled',1099.00,'credit_card',3),
(9,9,'2024-12-25','completed',1098.00,'wechat_pay',4),
(10,10,'2025-03-08','completed',68.00,'alipay',1),
(11,11,'2025-07-19','completed',3999.00,'credit_card',2),
(12,1,'2025-11-11','completed',4126.00,'alipay',1),
(13,3,'2025-12-31','completed',68.00,'wechat_pay',1),
(14,2,'2026-01-15','pending',899.00,'alipay',2),
(15,6,'2026-02-01','shipped',9499.00,'credit_card',3),
(16,9,'2026-02-10','pending',1199.00,'wechat_pay',4);
INSERT INTO order_items VALUES
(1,1,2,1,6799.00,0.00),
(2,2,4,1,9499.00,0.00),
(3,3,1,1,5999.00,500.00),
(4,4,9,1,899.00,0.00),
(5,5,5,2,1499.00,0.00),
(6,5,7,1,89.00,0.00),
(7,6,11,1,2799.00,0.00),
(8,7,7,3,89.00,20.00),
(9,8,10,1,1099.00,0.00),
(10,9,13,2,599.00,100.00),
(11,10,8,1,68.00,0.00),
(12,11,12,1,3999.00,0.00),
(13,12,6,1,4290.00,300.00),
(14,12,8,2,68.00,0.00),
(15,13,8,1,68.00,0.00),
(16,14,9,1,899.00,0.00),
(17,15,4,1,9499.00,0.00),
(18,16,14,1,1199.00,0.00);
INSERT INTO payments VALUES
(1,1,'2022-03-15',6799.00,'credit_card','success'),
(2,2,'2022-10-01',9499.00,'alipay','success'),
(3,3,'2023-01-20',5499.00,'wechat_pay','success'),
(4,4,'2023-06-18',899.00,'alipay','success'),
(5,5,'2023-11-11',3087.00,'wechat_pay','success'),
(6,6,'2024-02-14',2799.00,'credit_card','success'),
(7,7,'2024-06-01',247.00,'alipay','success'),
(8,9,'2024-12-25',1098.00,'wechat_pay','success'),
(9,10,'2025-03-08',68.00,'alipay','success'),
(10,11,'2025-07-19',3999.00,'credit_card','success'),
(11,12,'2025-11-11',4126.00,'alipay','success'),
(12,13,'2025-12-31',68.00,'wechat_pay','success'),
(13,14,'2026-01-15',899.00,'alipay','pending'),
(14,15,'2026-02-01',9499.00,'credit_card','success'),
(15,16,'2026-02-10',1199.00,'wechat_pay','pending');
INSERT INTO shipments VALUES
(1,1,'2022-03-16','2022-03-19','SF Express','SF1234567890',1,'delivered'),
(2,2,'2022-10-02','2022-10-05','YTO Express','YTO2233445566',1,'delivered'),
(3,3,'2023-01-21','2023-01-24','SF Express','SF9876543210',1,'delivered'),
(4,4,'2023-06-19','2023-06-22','ZTO Express','ZTO1122334455',1,'delivered'),
(5,5,'2023-11-12','2023-11-15','Yunda','YD5566778899',2,'delivered'),
(6,6,'2024-02-15','2024-02-18','SF Express','SF6677889900',1,'delivered'),
(7,7,'2024-06-02','2024-06-05','YTO Express','YTO9988776655',1,'delivered'),
(8,9,'2024-12-26','2024-12-29','JD Logistics','JD1020304050',2,'delivered'),
(9,10,'2025-03-09','2025-03-12','ZTO Express','ZTO2030405060',1,'delivered'),
(10,11,'2025-07-20','2025-07-23','SF Express','SF3040506070',1,'delivered'),
(11,12,'2025-11-12','2025-11-15','Yunda','YD4050607080',3,'delivered'),
(12,13,'2026-01-01','2026-01-04','JD Logistics','JD5060708090',1,'delivered'),
(13,15,'2026-02-02',NULL,'EMS','EMS6070809010',1,'in_transit');
INSERT INTO reviews VALUES
(1,1,2,1,5,'Great camera and battery life.','2022-03-20'),
(2,2,4,2,5,'Light and fast, love the M2 chip.','2022-10-08'),
(3,3,1,3,4,'Good screen but a bit heavy.','2023-01-26'),
(4,4,9,4,4,'Comfortable for daily running.','2023-06-25'),
(5,5,5,5,5,'Quiet and effective purifier.','2023-11-18'),
(6,6,11,6,3,'Mopping is average, suction is strong.','2024-02-22'),
(7,7,7,7,5,'A classic every developer should read.','2024-06-08'),
(8,9,13,9,4,'Warm and light jacket.','2025-01-02'),
(9,11,12,11,4,'Good value flagship phone.','2025-07-25'),
(10,12,6,1,5,'Expensive but worth it.','2025-11-20');
INSERT INTO coupons VALUES
(1,'New User 50 Off','fixed',50.00,199.00,'2022-01-01','2026-12-31'),
(2,'VIP Exclusive 100 Off','fixed',100.00,999.00,'2023-01-01','2026-12-31'),
(3,'Double 11 Five Percent Off','percent',5.00,0.00,'2023-11-01','2023-11-15'),
(4,'Summer Sale Ten Percent Off','percent',10.00,100.00,'2024-06-01','2024-08-31'),
(5,'New Year 2026 30 Off','fixed',30.00,99.00,'2026-01-01','2026-02-28'),
(6,'Member Day Eight Percent Off','percent',8.00,50.00,'2025-05-01','2025-05-31');
