-- SQLSparrow schema s0009 · 领域=餐饮 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE restaurants (
    restaurant_id INTEGER PRIMARY KEY,
    restaurant_name TEXT NOT NULL,             -- 门店名称
    branch TEXT,                               -- 分店区域
    city TEXT,                                 -- 所在城市
    address TEXT,                              -- 门店地址
    opened_date TEXT NOT NULL,                 -- 开业日期
    seats INTEGER NOT NULL                     -- 餐位数量
);
CREATE TABLE menu_categories (
    menu_cat_id INTEGER PRIMARY KEY,
    cat_name TEXT NOT NULL,                    -- 菜单分区名称
    description TEXT,                          -- 分区说明
    display_order INTEGER NOT NULL DEFAULT 0   -- 菜单排序号
);
CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL,               -- 供应商名称
    category TEXT NOT NULL,                    -- 供货品类
    contact_phone TEXT,
    city TEXT,
    rating INTEGER NOT NULL DEFAULT 3          -- 合作评级 1~5
);
CREATE TABLE dishes (
    dish_id INTEGER PRIMARY KEY,
    dish_name TEXT NOT NULL,                   -- 菜品名称
    menu_cat_id INTEGER NOT NULL REFERENCES menu_categories(menu_cat_id),
    price REAL NOT NULL,                       -- 单价（元）
    spicy_level INTEGER NOT NULL DEFAULT 0,    -- 辣度 0~3
    calories INTEGER,                          -- 热量（千卡）
    status TEXT NOT NULL DEFAULT 'available'   -- available/seasonal/sold_out
);
CREATE TABLE ingredients (
    ingredient_id INTEGER PRIMARY KEY,
    ingredient_name TEXT NOT NULL,             -- 原料名称
    unit TEXT NOT NULL,                        -- 采购单位
    unit_cost REAL NOT NULL,                   -- 单位成本（元）
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id)
);
CREATE TABLE recipe_items (
    recipe_id INTEGER PRIMARY KEY,
    dish_id INTEGER NOT NULL REFERENCES dishes(dish_id),
    ingredient_id INTEGER NOT NULL REFERENCES ingredients(ingredient_id),
    quantity_needed REAL NOT NULL              -- 单份用量（对应采购单位）
);
CREATE TABLE dining_tables (
    table_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    table_no TEXT NOT NULL,                    -- 桌号
    capacity INTEGER NOT NULL,                 -- 可坐人数
    area TEXT                                  -- 用餐区 indoor/outdoor/private/window/garden
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    staff_name TEXT NOT NULL,                  -- 员工姓名
    role TEXT NOT NULL,                        -- 岗位 head_chef/sous_chef/server/cashier/barista
    hire_date TEXT NOT NULL,                   -- 入职日期
    monthly_salary REAL NOT NULL,              -- 月薪（元）
    phone TEXT
);
CREATE TABLE members (
    member_id INTEGER PRIMARY KEY,
    member_name TEXT NOT NULL,                 -- 会员姓名
    phone TEXT NOT NULL,                       -- 手机号
    join_date TEXT NOT NULL,                   -- 入会日期 YYYY-MM-DD，跨 2022~2026
    points INTEGER NOT NULL DEFAULT 0,         -- 会员积分
    level TEXT NOT NULL                        -- 会员等级 silver/gold/platinum
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    table_id INTEGER NOT NULL REFERENCES dining_tables(table_id),
    member_id INTEGER REFERENCES members(member_id), -- 非会员散客为 NULL
    order_date TEXT NOT NULL,                  -- 消费日期
    guests INTEGER NOT NULL,                   -- 用餐人数
    total_amount REAL NOT NULL,                -- 消费总额
    pay_method TEXT NOT NULL,                  -- credit_card/cash/mobile_pay
    status TEXT NOT NULL                       -- paid/open
);
CREATE TABLE order_items (
    oi_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    dish_id INTEGER NOT NULL REFERENCES dishes(dish_id),
    quantity INTEGER NOT NULL,                 -- 数量
    unit_price REAL NOT NULL,                  -- 成交单价
    subtotal REAL NOT NULL                     -- 小计
);
CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    member_id INTEGER REFERENCES members(member_id),
    table_id INTEGER NOT NULL REFERENCES dining_tables(table_id),
    reserve_date TEXT NOT NULL,                -- 预约用餐日期
    reserve_time TEXT NOT NULL,                -- 预约时间 HH:MM
    guests INTEGER NOT NULL,                   -- 预约人数
    status TEXT NOT NULL                       -- completed/confirmed/cancelled/no_show
);
CREATE TABLE feedback (
    feedback_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    rating INTEGER NOT NULL,                   -- 评分 1~5
    comment TEXT,                              -- 评价内容
    feedback_date TEXT NOT NULL                -- 评价日期
);
CREATE TABLE purchase_orders (
    po_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    po_date TEXT NOT NULL,                     -- 采购日期
    total_cost REAL NOT NULL,                  -- 采购总额
    status TEXT NOT NULL,                      -- received/pending
    received_date TEXT                         -- 到货日期
);
-- >>> SEEDS
INSERT INTO restaurants VALUES (1, 'Sunny Garden Bistro', 'Riverside', 'Shanghai', '88 Riverside Ave', '2019-04-12', 120), (2, 'Sunny Garden Bistro', 'Old Town', 'Hangzhou', '15 West Lake Rd', '2020-08-30', 90), (3, 'Harbor Coffee & Kitchen', 'Marina', 'Shanghai', '220 Harbor Way', '2021-03-25', 140), (4, 'Golden Wok House', 'Tech Park', 'Shenzhen', '8 Innovation Dr', '2022-05-18', 200), (5, 'Green Leaf Vegan Cafe', 'University', 'Hangzhou', '42 Campus St', '2023-09-06', 60);
INSERT INTO menu_categories VALUES (1, 'Appetizers', 'Light starters and salads', 1), (2, 'Soups', 'House-made soups', 2), (3, 'Main Courses', 'Signature entrees', 3), (4, 'Pasta & Noodles', 'Fresh pasta and noodles', 4), (5, 'Desserts', 'Sweet endings', 5), (6, 'Beverages', 'Coffee, tea and drinks', 6);
INSERT INTO suppliers VALUES (1, 'Ocean Fresh Seafood', 'seafood', '+86-21-5566-0101', 'Shanghai', 5), (2, 'Green Valley Produce', 'vegetables', '+86-57-1234-5678', 'Hangzhou', 4), (3, 'Prime Meat Co', 'meat', '+86-755-8800-2020', 'Shenzhen', 4), (4, 'Alpine Dairy', 'dairy', '+86-21-5566-0303', 'Shanghai', 5), (5, 'Golden Grain Farms', 'grains', '+86-571-8765-4321', 'Hangzhou', 3), (6, 'Roast Bros Coffee', 'coffee', '+86-755-8800-4040', 'Shenzhen', 5);
INSERT INTO dishes VALUES (1, 'Garden Salad', 1, 8.50, 0, 180, 'available'), (2, 'Bruschetta Trio', 1, 9.00, 0, 240, 'available'), (3, 'Crispy Spring Rolls', 1, 7.50, 1, 320, 'available'), (4, 'Tomato Basil Soup', 2, 6.50, 0, 210, 'available'), (5, 'Corn Chowder', 2, 7.00, 0, 280, 'available'), (6, 'Hot & Sour Soup', 2, 5.50, 2, 190, 'available'), (7, 'Grilled Salmon Fillet', 3, 22.00, 0, 520, 'available'), (8, 'Ribeye Steak 300g', 3, 38.00, 0, 780, 'available'), (9, 'Kung Pao Chicken', 3, 16.50, 2, 640, 'available'), (10, 'Mapo Tofu', 3, 13.00, 3, 480, 'available'), (11, 'Roast Duck Half', 3, 28.00, 0, 900, 'available'), (12, 'Spaghetti Carbonara', 4, 15.00, 0, 720, 'available'), (13, 'Beef Lasagna', 4, 17.50, 0, 810, 'available'), (14, 'Dan Dan Noodles', 4, 12.00, 3, 560, 'available'), (15, 'Seafood Udon', 4, 18.00, 1, 650, 'available'), (16, 'Tiramisu', 5, 7.50, 0, 420, 'available'), (17, 'Mango Pudding', 5, 6.00, 0, 260, 'available'), (18, 'Cheesecake Slice', 5, 8.00, 0, 450, 'available'), (19, 'Latte', 6, 4.50, 0, 150, 'available'), (20, 'Fresh Orange Juice', 6, 5.00, 0, 110, 'seasonal');
INSERT INTO ingredients VALUES (1, 'Atlantic Salmon Fillet', 'kg', 18.50, 1), (2, 'Ribeye Beef', 'kg', 26.00, 3), (3, 'Chicken Thigh', 'kg', 7.20, 3), (4, 'Duck Half', 'piece', 9.80, 3), (5, 'Romaine Lettuce', 'kg', 3.20, 2), (6, 'Tomato', 'kg', 2.80, 2), (7, 'Basil', 'bunch', 1.50, 2), (8, 'Potato', 'kg', 1.80, 2), (9, 'Heavy Cream', 'liter', 4.60, 4), (10, 'Parmesan Cheese', 'kg', 15.00, 4), (11, 'Egg', 'dozen', 2.40, 4), (12, 'Wheat Noodles', 'kg', 2.20, 5), (13, 'Jasmine Rice', 'kg', 3.00, 5), (14, 'Sichuan Peppercorn', 'kg', 12.00, 5), (15, 'Espresso Beans', 'kg', 9.50, 6);
INSERT INTO recipe_items VALUES (1, 1, 5, 0.15), (2, 1, 6, 0.10), (3, 4, 6, 0.20), (4, 4, 7, 0.02), (5, 5, 8, 0.15), (6, 5, 9, 0.10), (7, 7, 1, 0.22), (8, 8, 2, 0.30), (9, 9, 3, 0.18), (10, 9, 14, 0.005), (11, 10, 14, 0.004), (12, 12, 11, 0.10), (13, 12, 10, 0.05), (14, 13, 2, 0.15), (15, 15, 12, 0.20), (16, 16, 9, 0.08), (17, 19, 15, 0.02), (18, 11, 4, 0.5), (19, 6, 6, 0.15), (20, 18, 11, 0.15);
INSERT INTO dining_tables VALUES (1, 1, 'T01', 2, 'indoor'), (2, 1, 'T02', 4, 'indoor'), (3, 1, 'T03', 4, 'indoor'), (4, 1, 'T04', 8, 'private'), (5, 2, 'T01', 2, 'outdoor'), (6, 2, 'T02', 4, 'indoor'), (7, 2, 'T03', 6, 'indoor'), (8, 3, 'C01', 2, 'window'), (9, 3, 'C02', 4, 'indoor'), (10, 4, 'W01', 10, 'private'), (11, 4, 'W02', 4, 'indoor'), (12, 5, 'G01', 4, 'garden');
INSERT INTO staff VALUES (1, 1, 'Chen Wei', 'head chef', '2019-04-15', 9800, '+86-138-0001-0001'), (2, 1, 'Liu Yang', 'sous chef', '2020-06-01', 7200, '+86-138-0001-0002'), (3, 1, 'Wang Fang', 'server', '2021-03-18', 4800, '+86-138-0001-0003'), (4, 1, 'Zhao Ming', 'server', '2022-07-05', 4600, '+86-138-0001-0004'), (5, 1, 'Xu Jia', 'cashier', '2020-11-20', 5200, '+86-138-0001-0005'), (6, 2, 'Li Hong', 'head chef', '2020-09-01', 9200, '+86-138-0001-0006'), (7, 2, 'Zhou Tao', 'server', '2021-05-14', 4500, '+86-138-0001-0007'), (8, 2, 'Wu Qian', 'server', '2023-02-27', 4300, '+86-138-0001-0008'), (9, 3, 'Sun Lei', 'barista', '2021-04-02', 5600, '+86-138-0001-0009'), (10, 3, 'Ma Yun', 'head chef', '2021-03-30', 10500, '+86-138-0001-0010'), (11, 3, 'He Jing', 'server', '2022-10-09', 4700, '+86-138-0001-0011'), (12, 4, 'Gao Feng', 'head chef', '2022-06-20', 11500, '+86-138-0001-0012'), (13, 4, 'Lin Xue', 'server', '2023-08-15', 4900, '+86-138-0001-0013'), (14, 5, 'Ye Lan', 'head chef', '2023-09-10', 8800, '+86-138-0001-0014'), (15, 5, 'Du Ke', 'server', '2024-03-22', 4200, '+86-138-0001-0015');
INSERT INTO members VALUES (1, 'Alice Zhang', '+86-139-1000-0001', '2022-01-20', 4820, 'gold'), (2, 'Bob Wang', '+86-139-1000-0002', '2022-04-11', 1240, 'silver'), (3, 'Cindy Liu', '+86-139-1000-0003', '2022-08-05', 3660, 'gold'), (4, 'David Chen', '+86-139-1000-0004', '2022-12-18', 820, 'silver'), (5, 'Emma Zhao', '+86-139-1000-0005', '2023-03-09', 5410, 'platinum'), (6, 'Frank Li', '+86-139-1000-0006', '2023-06-27', 1560, 'silver'), (7, 'Grace Sun', '+86-139-1000-0007', '2023-10-14', 2240, 'gold'), (8, 'Henry Zhou', '+86-139-1000-0008', '2024-02-02', 460, 'silver'), (9, 'Ivy Wu', '+86-139-1000-0009', '2024-07-23', 3180, 'gold'), (10, 'Jack Xu', '+86-139-1000-0010', '2024-11-11', 980, 'silver'), (11, 'Kelly Ma', '+86-139-1000-0011', '2025-04-08', 6520, 'platinum'), (12, 'Leo Gao', '+86-139-1000-0012', '2025-08-30', 720, 'silver'), (13, 'Mona Lin', '+86-139-1000-0013', '2025-12-06', 1890, 'gold'), (14, 'Nick Ye', '+86-139-1000-0014', '2026-03-17', 350, 'silver'), (15, 'Olive Du', '+86-139-1000-0015', '2026-06-25', 150, 'silver');
INSERT INTO orders VALUES (1, 1, 2, 1, '2022-05-18', 2, 47.00, 'credit_card', 'paid'), (2, 1, 3, NULL, '2022-09-12', 4, 41.50, 'cash', 'paid'), (3, 2, 6, 3, '2023-01-25', 3, 39.00, 'mobile_pay', 'paid'), (4, 4, 10, 5, '2023-05-06', 8, 172.00, 'credit_card', 'paid'), (5, 3, 8, 2, '2023-08-19', 2, 22.00, 'mobile_pay', 'paid'), (6, 1, 4, NULL, '2023-12-30', 8, 35.00, 'credit_card', 'paid'), (7, 2, 7, 7, '2024-03-22', 5, 45.00, 'cash', 'paid'), (8, 4, 11, 1, '2024-06-15', 4, 63.50, 'mobile_pay', 'paid'), (9, 3, 9, 5, '2024-09-28', 3, 15.00, 'credit_card', 'paid'), (10, 5, 12, 7, '2025-01-16', 4, 36.00, 'mobile_pay', 'paid'), (11, 1, 2, 4, '2025-04-09', 2, 22.00, 'cash', 'paid'), (12, 2, 5, 6, '2025-07-21', 2, 18.00, 'mobile_pay', 'paid'), (13, 4, 10, NULL, '2026-03-21', 10, 190.00, 'credit_card', 'paid'), (14, 3, 8, 1, '2026-10-12', 2, 36.00, 'mobile_pay', 'open');
INSERT INTO order_items VALUES (1, 1, 8, 1, 38.00, 38.00), (2, 1, 19, 2, 4.50, 9.00), (3, 2, 9, 2, 16.50, 33.00), (4, 2, 1, 1, 8.50, 8.50), (5, 3, 11, 1, 28.00, 28.00), (6, 3, 6, 2, 5.50, 11.00), (7, 4, 8, 4, 38.00, 152.00), (8, 4, 20, 4, 5.00, 20.00), (9, 5, 7, 1, 22.00, 22.00), (10, 6, 13, 2, 17.50, 35.00), (11, 7, 12, 2, 15.00, 30.00), (12, 7, 16, 2, 7.50, 15.00), (13, 8, 9, 3, 16.50, 49.50), (14, 8, 5, 2, 7.00, 14.00), (15, 9, 12, 1, 15.00, 15.00), (16, 10, 14, 3, 12.00, 36.00), (17, 11, 7, 1, 22.00, 22.00), (18, 12, 15, 1, 18.00, 18.00), (19, 13, 8, 5, 38.00, 190.00), (20, 14, 15, 2, 18.00, 36.00);
INSERT INTO reservations VALUES (1, 1, 1, 2, '2022-06-01', '18:30', 2, 'completed'), (2, 1, 3, 3, '2022-10-05', '19:00', 4, 'completed'), (3, 2, 3, 7, '2023-02-14', '18:00', 5, 'completed'), (4, 4, 5, 10, '2023-06-18', '18:30', 8, 'completed'), (5, 3, 2, 8, '2023-09-09', '12:00', 2, 'no_show'), (6, 1, NULL, 4, '2024-01-01', '18:00', 8, 'completed'), (7, 2, 1, 6, '2024-05-20', '19:00', 4, 'completed'), (8, 4, 3, 11, '2024-08-15', '18:30', 4, 'completed'), (9, 3, 2, 9, '2024-11-23', '12:30', 3, 'cancelled'), (10, 5, 5, 12, '2025-02-08', '12:00', 4, 'completed'), (11, 1, 4, 2, '2025-05-30', '18:30', 2, 'completed'), (12, 2, 6, 5, '2025-09-12', '19:30', 2, 'completed'), (13, 4, 10, 11, '2026-01-24', '18:00', 4, 'no_show'), (14, 5, 12, 12, '2026-05-01', '12:30', 4, 'completed'), (15, 1, 5, 3, '2026-10-31', '19:00', 4, 'confirmed');
INSERT INTO feedback VALUES (1, 1, 5, 'Steak was perfectly cooked and service was warm', '2022-05-18'), (2, 2, 4, 'Good flavors, a bit noisy at dinner rush', '2022-09-13'), (3, 3, 4, 'Roast duck skin was crispy, will come again', '2023-01-26'), (4, 4, 5, 'Great for our team dinner, the private room is spacious', '2023-05-07'), (5, 5, 3, 'Salmon was slightly overcooked', '2023-08-20'), (6, 6, 4, 'Lasagna portion is generous', '2024-01-02'), (7, 7, 5, 'Carbonara and tiramisu were both excellent', '2024-03-23'), (8, 8, 4, 'Kung pao has real wok flavor', '2024-06-16'), (9, 9, 3, 'Waited 25 minutes for the pasta', '2024-09-29'), (10, 10, 5, 'Dan dan noodles are the best in town', '2025-01-17'), (11, 11, 4, 'Cozy place for a date', '2025-04-10'), (12, 13, 4, 'Ribeye for ten people all came out right', '2026-03-22');
INSERT INTO purchase_orders VALUES (1, 1, 3, '2022-04-14', 1860.00, 'received', '2022-04-16'), (2, 2, 1, '2022-07-06', 940.00, 'received', '2022-07-08'), (3, 3, 4, '2022-11-22', 2540.00, 'received', '2022-11-24'), (4, 4, 3, '2023-03-16', 720.00, 'received', '2023-03-17'), (5, 5, 2, '2023-08-09', 560.00, 'received', '2023-08-11'), (6, 6, 3, '2024-01-18', 1180.00, 'received', '2024-01-20'), (7, 2, 5, '2024-07-03', 480.00, 'received', '2024-07-05'), (8, 1, 1, '2025-02-27', 2150.00, 'received', '2025-03-01'), (9, 3, 4, '2025-09-15', 3080.00, 'received', '2025-09-17'), (10, 4, 3, '2026-04-09', 890.00, 'pending', NULL);
