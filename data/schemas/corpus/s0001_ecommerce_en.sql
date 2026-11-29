-- SQLSparrow schema s0001 · 领域=电商 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,               -- 客户姓名
    email TEXT,
    city TEXT,                                 -- 收货城市
    vip_level INTEGER NOT NULL DEFAULT 0,      -- 会员等级 0普通 1银 2金 3钻
    registered_date TEXT NOT NULL,             -- 注册日期 YYYY-MM-DD
    loyalty_points INTEGER NOT NULL DEFAULT 0  -- 积分
);
CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL,               -- 品类名称
    parent_category_id INTEGER REFERENCES categories(category_id), -- 父品类ID
    display_order INTEGER NOT NULL DEFAULT 0   -- 前台展示排序号
);
CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL,               -- 供应商名称
    contact_phone TEXT,
    city TEXT,
    rating REAL NOT NULL DEFAULT 0             -- 供应商评级 0~5
);
CREATE TABLE warehouses (
    warehouse_id INTEGER PRIMARY KEY,
    warehouse_name TEXT NOT NULL,              -- 仓库名称
    city TEXT,
    capacity INTEGER NOT NULL                  -- 仓储面积（平方米）
);
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,                -- 商品名称
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    unit_price REAL NOT NULL,                  -- 单价（元）
    stock_qty INTEGER NOT NULL DEFAULT 0,      -- 库存数量
    status TEXT NOT NULL DEFAULT 'active'      -- 商品状态 active/discontinued
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    warehouse_id INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    order_date TEXT NOT NULL,                  -- 下单日期 YYYY-MM-DD，跨 2022~2026
    total_amount REAL NOT NULL,                -- 订单总金额
    status TEXT NOT NULL                       -- completed/shipped/pending/cancelled
);
CREATE TABLE order_items (
    item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL,                 -- 购买数量
    unit_price REAL NOT NULL,                  -- 成交单价
    subtotal REAL NOT NULL                     -- 小计金额
);
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    payment_method TEXT NOT NULL,              -- 支付方式 credit_card/paypal/apple_pay/bank_transfer
    paid_amount REAL NOT NULL,                 -- 实付金额
    paid_at TEXT NOT NULL                      -- 支付时间 YYYY-MM-DD HH:MM:SS
);
CREATE TABLE shipments (
    shipment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    carrier TEXT NOT NULL,                     -- 承运商
    tracking_no TEXT NOT NULL,                 -- 运单号
    shipped_date TEXT NOT NULL,                -- 发货日期
    delivered_date TEXT,                       -- 签收日期
    shipping_fee REAL NOT NULL DEFAULT 0       -- 运费
);
CREATE TABLE reviews (
    review_id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    rating INTEGER NOT NULL,                   -- 评分 1~5
    review_text TEXT,                          -- 评价内容
    review_date TEXT NOT NULL                  -- 评价日期
);
-- >>> SEEDS
INSERT INTO customers VALUES (1, 'Emma Johnson', 'emma.j@gmail.com', 'New York', 3, '2022-03-15', 12400), (2, 'Liam Smith', 'liam.s@gmail.com', 'Chicago', 1, '2022-06-02', 3100), (3, 'Olivia Brown', 'olivia.b@gmail.com', 'Los Angeles', 2, '2022-09-21', 7800), (4, 'Noah Davis', 'noah.d@gmail.com', 'Houston', 0, '2023-01-11', 450), (5, 'Ava Wilson', 'ava.w@gmail.com', 'New York', 1, '2023-04-08', 2900), (6, 'Ethan Moore', 'ethan.m@gmail.com', 'Seattle', 2, '2023-07-19', 6600), (7, 'Sophia Taylor', 'sophia.t@gmail.com', 'Boston', 0, '2023-10-30', 120), (8, 'James Anderson', 'james.a@gmail.com', 'Denver', 1, '2024-02-14', 3800), (9, 'Mia Thomas', 'mia.t@gmail.com', 'Miami', 2, '2024-05-27', 9200), (10, 'William Jackson', 'w.jackson@gmail.com', 'Atlanta', 0, '2024-08-05', 600), (11, 'Isabella White', 'isabella.w@gmail.com', 'San Francisco', 3, '2024-11-18', 15600), (12, 'Lucas Harris', 'lucas.h@gmail.com', 'Austin', 1, '2025-03-09', 2200), (13, 'Amelia Martin', 'amelia.m@gmail.com', 'Philadelphia', 0, '2025-06-23', 90), (14, 'Henry Clark', 'henry.c@gmail.com', 'Portland', 2, '2025-09-12', 5400), (15, 'Grace Lewis', 'grace.l@gmail.com', 'San Diego', 1, '2026-01-30', 1500);
INSERT INTO categories VALUES (1, 'Electronics', NULL, 1), (2, 'Computers', 1, 2), (3, 'Mobile Phones', 1, 3), (4, 'Home & Kitchen', NULL, 4), (5, 'Books', NULL, 5), (6, 'Fashion', NULL, 6), (7, 'Mens Clothing', 6, 7), (8, 'Sports', NULL, 8);
INSERT INTO suppliers VALUES (1, 'TechSource Ltd', '+1-212-555-0134', 'New York', 4.5), (2, 'Pacific Gadgets', '+1-415-555-0198', 'San Francisco', 4.2), (3, 'HomeCraft Co', '+1-312-555-0176', 'Chicago', 3.8), (4, 'BrightBooks Inc', '+1-617-555-0142', 'Boston', 4.7), (5, 'UrbanStyle Apparel', '+1-213-555-0110', 'Los Angeles', 3.5), (6, 'SportPro Gear', '+1-305-555-0166', 'Miami', 4.0);
INSERT INTO warehouses VALUES (1, 'East Warehouse', 'New Jersey', 12000), (2, 'West Warehouse', 'Oakland', 15000), (3, 'Central Warehouse', 'Dallas', 9000), (4, 'South Warehouse', 'Atlanta', 8000), (5, 'North Warehouse', 'Chicago', 11000);
INSERT INTO products VALUES (1, 'Wireless Mouse M280', 2, 1, 24.99, 320, 'active'), (2, 'Mechanical Keyboard K87', 2, 1, 89.00, 150, 'active'), (3, 'UltraBook 14 Pro', 2, 2, 999.00, 45, 'active'), (4, 'Smartphone X12 128G', 3, 2, 649.00, 210, 'active'), (5, 'Smartphone X12 Pro 256G', 3, 2, 899.00, 80, 'active'), (6, 'Bluetooth Earbuds Air3', 1, 1, 59.99, 400, 'active'), (7, 'Smart Watch Fit5', 1, 2, 129.00, 175, 'active'), (8, 'LED Desk Lamp L9', 4, 3, 34.50, 260, 'active'), (9, 'Air Fryer 5.5L', 4, 3, 119.00, 95, 'active'), (10, 'Ceramic Cookware Set', 4, 3, 159.00, 60, 'active'), (11, 'Novel: The Long Road', 5, 4, 14.99, 500, 'active'), (12, 'Cookbook: Easy Baking', 5, 4, 22.00, 230, 'active'), (13, 'Business Strategy Handbook', 5, 4, 39.00, 120, 'active'), (14, 'Cotton T-Shirt Classic', 7, 5, 12.99, 800, 'active'), (15, 'Denim Jacket Blue', 7, 5, 49.00, 210, 'active'), (16, 'Running Shoes FlexRun', 8, 6, 79.00, 190, 'active'), (17, 'Yoga Mat Pro 6mm', 8, 6, 29.00, 340, 'active'), (18, 'Dumbbell Set 20kg', 8, 6, 99.00, 70, 'active'), (19, 'USB-C Hub 7in1', 2, 1, 45.00, 280, 'active'), (20, 'Tablet Tab 10', 2, 2, 329.00, 55, 'discontinued');
INSERT INTO orders VALUES (1, 1, 1, '2022-04-18', 109.97, 'completed'), (2, 3, 2, '2022-08-25', 649.00, 'completed'), (3, 2, 5, '2022-12-03', 59.99, 'completed'), (4, 5, 1, '2023-03-14', 89.00, 'completed'), (5, 6, 2, '2023-06-21', 1028.00, 'completed'), (6, 9, 2, '2023-09-09', 129.00, 'completed'), (7, 4, 3, '2023-11-28', 34.50, 'completed'), (8, 11, 1, '2024-05-16', 999.00, 'completed'), (9, 7, 4, '2024-08-11', 22.00, 'completed'), (10, 10, 3, '2024-10-07', 128.00, 'completed'), (11, 13, 1, '2025-01-19', 12.99, 'completed'), (12, 14, 2, '2025-04-22', 148.00, 'completed'), (13, 12, 5, '2025-07-08', 29.00, 'cancelled'), (14, 15, 1, '2025-10-15', 649.00, 'completed'), (15, 1, 2, '2026-02-11', 79.00, 'shipped'), (16, 9, 1, '2026-08-19', 329.00, 'pending');
INSERT INTO order_items VALUES (1, 1, 1, 2, 24.99, 49.98), (2, 1, 6, 1, 59.99, 59.99), (3, 2, 4, 1, 649.00, 649.00), (4, 3, 6, 1, 59.99, 59.99), (5, 4, 2, 1, 89.00, 89.00), (6, 5, 5, 1, 899.00, 899.00), (7, 5, 7, 1, 129.00, 129.00), (8, 6, 7, 1, 129.00, 129.00), (9, 7, 8, 1, 34.50, 34.50), (10, 8, 3, 1, 999.00, 999.00), (11, 9, 12, 1, 22.00, 22.00), (12, 10, 15, 1, 49.00, 49.00), (13, 10, 16, 1, 79.00, 79.00), (14, 11, 14, 1, 12.99, 12.99), (15, 12, 9, 1, 119.00, 119.00), (16, 12, 17, 1, 29.00, 29.00), (17, 13, 17, 1, 29.00, 29.00), (18, 14, 4, 1, 649.00, 649.00), (19, 15, 16, 1, 79.00, 79.00), (20, 16, 20, 1, 329.00, 329.00);
INSERT INTO payments VALUES (1, 1, 'credit_card', 109.97, '2022-04-18 10:22:00'), (2, 2, 'paypal', 649.00, '2022-08-25 14:05:00'), (3, 3, 'apple_pay', 59.99, '2022-12-03 09:41:00'), (4, 4, 'credit_card', 89.00, '2023-03-14 11:30:00'), (5, 5, 'paypal', 1028.00, '2023-06-21 16:18:00'), (6, 6, 'credit_card', 129.00, '2023-09-09 08:55:00'), (7, 7, 'apple_pay', 34.50, '2023-11-28 13:47:00'), (8, 8, 'credit_card', 999.00, '2024-05-16 19:02:00'), (9, 9, 'paypal', 22.00, '2024-08-11 10:14:00'), (10, 10, 'credit_card', 128.00, '2024-10-07 15:36:00'), (11, 11, 'apple_pay', 12.99, '2025-01-19 12:08:00'), (12, 12, 'paypal', 148.00, '2025-04-22 17:25:00'), (13, 14, 'credit_card', 649.00, '2025-10-15 09:12:00'), (14, 15, 'apple_pay', 79.00, '2026-02-11 20:44:00');
INSERT INTO shipments VALUES (1, 1, 'FedEx', '7483920181', '2022-04-19', '2022-04-23', 5.99), (2, 2, 'UPS', '1Z999AA10123456784', '2022-08-26', '2022-08-30', 12.50), (3, 3, 'FedEx', '7483920245', '2022-12-04', '2022-12-08', 5.99), (4, 4, 'USPS', '9400111899560001234', '2023-03-15', '2023-03-18', 4.99), (5, 5, 'UPS', '1Z999AA10123459999', '2023-06-22', '2023-06-27', 15.00), (6, 6, 'DHL', '4356789123', '2023-09-10', '2023-09-14', 9.99), (7, 7, 'USPS', '9400111899560005678', '2023-11-29', '2023-12-02', 4.99), (8, 8, 'FedEx', '7483920999', '2024-05-17', '2024-05-21', 18.00), (9, 9, 'USPS', '9400111899560009012', '2024-08-12', '2024-08-15', 4.99), (10, 10, 'UPS', '1Z999AA10123457777', '2024-10-08', '2024-10-13', 11.50), (11, 11, 'FedEx', '7483921000', '2025-01-20', '2025-01-24', 5.99), (12, 12, 'DHL', '4356789456', '2025-04-23', '2025-04-28', 9.99), (13, 14, 'UPS', '1Z999AA10123458888', '2025-10-16', '2025-10-21', 12.50), (14, 15, 'FedEx', '7483921122', '2026-02-12', '2026-02-16', 6.99);
INSERT INTO reviews VALUES (1, 1, 1, 4, 'Solid mouse for daily office work', '2022-05-02'), (2, 4, 3, 5, 'Screen is bright and battery lasts two days', '2022-09-10'), (3, 6, 2, 3, 'Sound quality is average for the price', '2022-12-20'), (4, 2, 5, 5, 'Typing feel is fantastic', '2023-04-01'), (5, 5, 6, 4, 'Fast charging but a bit heavy', '2023-07-05'), (6, 7, 9, 5, 'Sleep tracking is surprisingly accurate', '2023-09-25'), (7, 8, 4, 2, 'Brightness is weaker than advertised', '2023-12-11'), (8, 3, 11, 5, 'Best laptop I have owned', '2024-06-01'), (9, 12, 7, 4, 'Recipes are easy to follow', '2024-08-30'), (10, 15, 10, 4, 'Fits well and the fabric is thick', '2024-10-20'), (11, 14, 13, 3, 'Color is slightly different from photos', '2025-02-08'), (12, 9, 14, 5, 'Fries come out crispy every time', '2025-05-06'), (13, 17, 12, 4, 'Good grip and no smell', '2025-07-15'), (14, 4, 15, 5, 'Camera quality exceeds expectation', '2025-11-03'), (15, 16, 1, 4, 'Cushioning holds up on long runs', '2026-03-17');
