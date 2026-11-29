-- SQLSparrow schema s0049 · 领域=餐饮 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE restaurants (
    restaurant_id INTEGER PRIMARY KEY,    -- 门店编号
    restaurant_name TEXT NOT NULL,        -- 门店名称
    city TEXT NOT NULL,                   -- 所在城市
    cuisine_type TEXT NOT NULL,           -- 菜系类型
    open_date TEXT NOT NULL,              -- 开业日期 YYYY-MM-DD
    rating REAL NOT NULL                  -- 综合评分(0~5)
);
CREATE TABLE menu_items (
    item_id INTEGER PRIMARY KEY,          -- 菜品编号
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),  -- 所属门店
    item_name TEXT NOT NULL,              -- 菜品名称
    category TEXT NOT NULL,               -- 菜品类别: Main/Starter/Dessert/Drink/Bread/Sushi
    price REAL NOT NULL,                  -- 单价(元)
    is_signature TEXT NOT NULL            -- 是否招牌菜: Yes/No
);
CREATE TABLE chefs (
    chef_id INTEGER PRIMARY KEY,          -- 厨师编号
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),  -- 所属门店
    chef_name TEXT NOT NULL,              -- 厨师姓名
    specialty TEXT NOT NULL,              -- 擅长领域
    experience_years INTEGER NOT NULL,    -- 从业年限
    hire_date TEXT NOT NULL,              -- 入职日期 YYYY-MM-DD
    rank_level TEXT NOT NULL              -- 职级: Head Chef/Sous Chef/Pastry Chef
);
CREATE TABLE dining_tables (
    table_id INTEGER PRIMARY KEY,         -- 餐桌编号
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),  -- 所属门店
    table_code TEXT NOT NULL,             -- 桌台代码
    seats INTEGER NOT NULL,               -- 座位数
    area TEXT NOT NULL                    -- 区域: Hall Area/Window Side/Private Room等
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,         -- 订单编号
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),  -- 消费门店
    table_id INTEGER NOT NULL REFERENCES dining_tables(table_id),          -- 用餐桌台
    order_date TEXT NOT NULL,             -- 点单日期 YYYY-MM-DD
    guest_count INTEGER NOT NULL,         -- 用餐人数
    waiter TEXT NOT NULL,                 -- 服务员姓名
    total_amount REAL NOT NULL            -- 订单总金额(元)
);
CREATE TABLE order_details (
    detail_id INTEGER PRIMARY KEY,        -- 明细编号
    order_id INTEGER NOT NULL REFERENCES orders(order_id),  -- 所属订单
    item_id INTEGER NOT NULL REFERENCES menu_items(item_id),  -- 菜品
    quantity INTEGER NOT NULL,            -- 数量
    line_amount REAL NOT NULL             -- 小计金额(元)
);
CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,   -- 预订编号
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),  -- 预订门店
    guest_name TEXT NOT NULL,             -- 预订人姓名
    phone TEXT NOT NULL,                  -- 联系电话
    reserve_date TEXT NOT NULL,           -- 预订到店日期 YYYY-MM-DD
    party_size INTEGER NOT NULL,          -- 预订人数
    status TEXT NOT NULL                  -- 状态: Completed/Confirmed/Cancelled/No-show
);
CREATE TABLE reviews (
    review_id INTEGER PRIMARY KEY,        -- 点评编号
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),  -- 被点评门店
    guest_name TEXT NOT NULL,             -- 点评人姓名
    review_date TEXT NOT NULL,            -- 点评日期 YYYY-MM-DD
    food_score REAL NOT NULL,             -- 菜品评分(0~5)
    service_score REAL NOT NULL,          -- 服务评分(0~5)
    comment TEXT NOT NULL                 -- 点评内容
);
-- >>> SEEDS
INSERT INTO restaurants VALUES (1, 'Golden Wok', 'Beijing', 'Chinese', '2015-03-12', 4.6), (2, 'Pasta Fresca', 'Shanghai', 'Italian', '2018-06-25', 4.4), (3, 'Sakura Sushi', 'Shenzhen', 'Japanese', '2019-09-30', 4.8), (4, 'La Baguette', 'Chengdu', 'French', '2020-11-15', 4.2), (5, 'Spice Junction', 'Beijing', 'Indian', '2021-04-08', 4.5), (6, 'Green Fork', 'Hangzhou', 'Vegetarian', '2023-02-20', 4.3);
INSERT INTO menu_items VALUES (1, 1, 'Kung Pao Chicken', 'Main', 68.00, 'Yes'), (2, 1, 'Braised Beef Noodle Soup', 'Main', 58.00, 'No'), (3, 1, 'Dandan Noodles', 'Main', 42.00, 'No'), (4, 1, 'Jasmine Tea', 'Drink', 18.00, 'No'), (5, 2, 'Margherita Pizza', 'Main', 88.00, 'Yes'), (6, 2, 'Carbonara', 'Main', 78.00, 'No'), (7, 2, 'Tiramisu', 'Dessert', 48.00, 'No'), (8, 2, 'Minestrone Soup', 'Starter', 36.00, 'No'), (9, 3, 'Salmon Nigiri (8 pcs)', 'Sushi', 128.00, 'Yes'), (10, 3, 'Uni Don', 'Sushi', 168.00, 'No'), (11, 3, 'Miso Soup', 'Starter', 22.00, 'No'), (12, 3, 'Matcha Ice Cream', 'Dessert', 35.00, 'No'), (13, 4, 'Foie Gras Toast', 'Starter', 98.00, 'Yes'), (14, 4, 'Beef Bourguignon', 'Main', 168.00, 'No'), (15, 4, 'Creme Brulee', 'Dessert', 56.00, 'No'), (16, 5, 'Butter Chicken', 'Main', 72.00, 'Yes'), (17, 5, 'Garlic Naan', 'Bread', 18.00, 'No'), (18, 6, 'Mushroom Truffle Risotto', 'Main', 86.00, 'Yes'), (19, 6, 'Seasonal Greens Salad', 'Starter', 38.00, 'No');
INSERT INTO chefs VALUES (1, 1, 'Wang Lei', 'Sichuan Cuisine', 18, '2016-04-01', 'Head Chef'), (2, 1, 'Liu Yang', 'Noodle Making', 9, '2019-08-15', 'Sous Chef'), (3, 2, 'Marco Rossi', 'Pasta', 22, '2018-07-10', 'Head Chef'), (4, 2, 'Anna Lee', 'Dessert', 8, '2021-03-22', 'Pastry Chef'), (5, 3, 'Tanaka Hiro', 'Sushi', 25, '2019-10-05', 'Head Chef'), (6, 3, 'Sato Yuki', 'Sashimi', 10, '2022-05-18', 'Sous Chef'), (7, 4, 'Pierre Dubois', 'French Pastry', 20, '2020-12-01', 'Head Chef'), (8, 5, 'Arjun Mehta', 'Curry', 15, '2021-05-10', 'Head Chef'), (9, 5, 'Priya Sharma', 'Tandoor', 7, '2023-01-20', 'Sous Chef'), (10, 6, 'Chen Mo', 'Plant-based Cuisine', 12, '2023-03-01', 'Head Chef');
INSERT INTO dining_tables VALUES (1, 1, 'T01', 4, 'Hall Area'), (2, 1, 'T02', 4, 'Hall Area'), (3, 1, 'T08', 8, 'Private Room 1'), (4, 2, 'T05', 2, 'Window Side'), (5, 2, 'T06', 4, 'Hall Area'), (6, 2, 'T11', 6, 'Private Room 2'), (7, 3, 'S01', 2, 'Counter'), (8, 3, 'S04', 4, 'Hall Area'), (9, 4, 'B02', 4, 'Hall Area'), (10, 4, 'B07', 6, 'Private Room'), (11, 5, 'G01', 4, 'Hall Area'), (12, 6, 'V03', 2, 'Garden Side');
INSERT INTO orders VALUES (1, 1, 1, '2022-05-01', 3, 'Li Na', 184.00), (2, 1, 3, '2022-10-02', 8, 'Zhang Wei', 276.00), (3, 2, 5, '2023-02-14', 2, 'Wang Fang', 136.00), (4, 3, 7, '2023-06-18', 2, 'Lin Xiao', 172.00), (5, 4, 9, '2023-11-11', 4, 'Zhao Min', 434.00), (6, 5, 11, '2024-03-09', 3, 'Ahmed Khan', 162.00), (7, 6, 12, '2024-09-07', 2, 'Sun Yue', 124.00), (8, 3, 8, '2025-05-20', 4, 'Lin Xiao', 424.00), (9, 4, 10, '2025-12-24', 6, 'Zhao Min', 616.00), (10, 2, 6, '2026-06-06', 6, 'Zhang Hui', 332.00);
INSERT INTO order_details VALUES (1, 1, 1, 1, 68.00), (2, 1, 2, 2, 116.00), (3, 2, 1, 3, 204.00), (4, 2, 4, 4, 72.00), (5, 3, 5, 1, 88.00), (6, 3, 7, 1, 48.00), (7, 4, 9, 1, 128.00), (8, 4, 11, 2, 44.00), (9, 5, 13, 1, 98.00), (10, 5, 14, 2, 336.00), (11, 6, 16, 2, 144.00), (12, 6, 17, 1, 18.00), (13, 7, 18, 1, 86.00), (14, 7, 19, 1, 38.00), (15, 8, 9, 2, 256.00), (16, 8, 10, 1, 168.00), (17, 9, 14, 3, 504.00), (18, 9, 15, 2, 112.00), (19, 10, 5, 2, 176.00), (20, 10, 6, 2, 156.00);
INSERT INTO reservations VALUES (1, 1, 'Chen Rui', '13811223344', '2022-04-30', 4, 'Completed'), (2, 3, 'Yamada Ken', '13722334455', '2023-06-17', 2, 'Completed'), (3, 4, 'Li Meng', '15855667788', '2023-11-10', 4, 'Completed'), (4, 5, 'Rahul Verma', '13677889900', '2024-03-08', 3, 'Completed'), (5, 2, 'Gao Yuan', '18700998877', '2024-06-20', 2, 'No-show'), (6, 1, 'Zhao Lei', '13555662211', '2024-08-15', 6, 'Completed'), (7, 3, 'Wang Ting', '18644553322', '2025-05-19', 4, 'Completed'), (8, 6, 'Lin Yue', '17788990011', '2025-09-05', 2, 'Cancelled'), (9, 2, 'Qian Jin', '16633445566', '2026-02-13', 2, 'Completed'), (10, 4, 'Sun Qin', '15522776688', '2026-11-20', 5, 'Confirmed'), (11, 5, 'Kumar Anil', '17822665544', '2026-11-28', 3, 'Confirmed'), (12, 6, 'Zhou Wan', '18999112233', '2026-12-05', 2, 'Confirmed');
INSERT INTO reviews VALUES (1, 1, 'Chen Rui', '2022-05-03', 4.5, 4.0, 'Kung Pao chicken is authentic, service a bit slow during holidays'), (2, 1, 'Zhao Lei', '2022-10-04', 4.0, 4.5, 'Private room is spacious, good for family gatherings'), (3, 2, 'Gao Yuan', '2023-02-15', 4.8, 4.6, 'Best Margherita in town, crust is perfect'), (4, 3, 'Yamada Ken', '2023-06-20', 5.0, 4.8, 'Salmon melts in your mouth, worth the price'), (5, 4, 'Li Meng', '2023-11-12', 4.2, 4.0, 'Beef bourguignon is rich, dessert could be better'), (6, 5, 'Rahul Verma', '2024-03-10', 4.7, 4.5, 'Butter chicken spice level just right'), (7, 2, 'Wang Ting', '2024-06-22', 3.8, 3.5, 'Waited 30 minutes for pasta, taste was fine'), (8, 1, 'Liu Qiang', '2024-08-16', 4.6, 4.4, 'Dandan noodles have the right numbing kick'), (9, 3, 'Wang Ting', '2025-05-21', 4.9, 4.9, 'Uni don is super fresh, will come again'), (10, 6, 'Lin Yue', '2024-09-08', 4.1, 4.3, 'Healthy options, portion slightly small'), (11, 2, 'Qian Jin', '2026-02-14', 4.3, 4.2, 'Carbonara creamy but a bit salty'), (12, 4, 'Sun Qin', '2025-12-26', 4.4, 4.6, 'Great for anniversary dinner, staff prepared a surprise'), (13, 5, 'Kumar Anil', '2025-08-31', 4.5, 4.4, 'Garlic naan is addictive'), (14, 3, 'Xu Yang', '2026-09-13', 4.7, 4.6, 'Omakase quality at counter seats');
