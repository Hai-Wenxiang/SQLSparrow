-- SQLSparrow schema s0029 · 领域=餐饮 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE restaurants (
    restaurant_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,                        -- 门店名称
    city TEXT NOT NULL,
    address TEXT NOT NULL,
    open_date TEXT NOT NULL,                   -- 开业日期
    seats_total INTEGER NOT NULL               -- 餐位总数
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    name TEXT NOT NULL,
    position TEXT NOT NULL,                    -- 店长/厨师长/厨师/服务员/收银员
    hire_date TEXT NOT NULL,                   -- 入职日期
    base_salary REAL NOT NULL                  -- 月基本工资（元）
);
CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,                        -- 供应商名称
    category TEXT NOT NULL,                    -- 供货品类
    contact TEXT NOT NULL,
    phone TEXT NOT NULL,
    settlement_days INTEGER NOT NULL           -- 结算账期（天）
);
CREATE TABLE ingredients (
    ingredient_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,                        -- 食材名称
    category TEXT NOT NULL,
    unit TEXT NOT NULL,                        -- 计量单位
    unit_price REAL NOT NULL,                  -- 采购单价（元）
    stock_qty REAL NOT NULL,                   -- 当前库存量
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id)
);
CREATE TABLE menu_items (
    dish_id INTEGER PRIMARY KEY,
    dish_name TEXT NOT NULL,                   -- 菜品名称
    category TEXT NOT NULL,                    -- 冷菜/热菜/汤羹/主食/甜点
    price REAL NOT NULL,                       -- 菜品售价（元）
    status TEXT NOT NULL                       -- 在售/停售
);
CREATE TABLE recipe_items (
    recipe_id INTEGER PRIMARY KEY,
    dish_id INTEGER NOT NULL REFERENCES menu_items(dish_id),
    ingredient_id INTEGER NOT NULL REFERENCES ingredients(ingredient_id),
    qty_per_dish REAL NOT NULL                 -- 单份用量（克）
);
CREATE TABLE members (
    member_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    register_date TEXT NOT NULL,               -- 注册日期
    points INTEGER NOT NULL,                   -- 当前积分
    stored_balance REAL NOT NULL               -- 储值卡余额（元）
);
CREATE TABLE dining_tables (
    table_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    table_no TEXT NOT NULL,                    -- 桌号
    capacity INTEGER NOT NULL,                 -- 可坐人数
    area TEXT NOT NULL                         -- 大堂/包厢
);
CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    member_id INTEGER NOT NULL REFERENCES members(member_id),
    table_id INTEGER NOT NULL REFERENCES dining_tables(table_id),
    reserve_date TEXT NOT NULL,                -- 预定用餐日期
    reserve_time TEXT NOT NULL,                -- 预定用餐时间
    guests INTEGER NOT NULL,                   -- 用餐人数
    status TEXT NOT NULL                       -- 已到店/已取消/未到店
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    member_id INTEGER REFERENCES members(member_id), -- 散客为NULL
    table_id INTEGER NOT NULL REFERENCES dining_tables(table_id),
    staff_id INTEGER NOT NULL REFERENCES staff(staff_id), -- 收银员工号
    order_date TEXT NOT NULL,                  -- 消费日期
    total_amount REAL NOT NULL,                -- 账单总额（元）
    pay_method TEXT NOT NULL                   -- 微信支付/支付宝/银行卡/现金/储值卡
);
CREATE TABLE order_details (
    detail_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    dish_id INTEGER NOT NULL REFERENCES menu_items(dish_id),
    quantity INTEGER NOT NULL,                 -- 点单份数
    unit_price REAL NOT NULL                   -- 成交单价（元）
);
-- >>> SEEDS
INSERT INTO restaurants VALUES (1, '苏堤小馆（湖滨店）', '杭州', '湖滨路步行街28号', '2018-05-20', 180), (2, '苏堤小馆（滨江店）', '杭州', '滨江天街3楼', '2020-09-12', 150), (3, '苏堤小馆（城西银泰店）', '杭州', '城西银泰城5楼', '2022-03-18', 160), (4, '苏堤小馆（上海静安店）', '上海', '静安大悦城7楼', '2023-06-25', 200), (5, '苏堤小馆（南京新街口店）', '南京', '新街口金鹰国际8楼', '2024-10-16', 170);
INSERT INTO staff VALUES (1, 1, '王建国', '店长', '2018-05-01', 8500.0), (2, 1, '李德发', '厨师长', '2018-05-20', 9200.0), (3, 1, '张慧', '服务员', '2021-03-15', 4800.0), (4, 1, '陈晓露', '收银员', '2022-06-01', 5000.0), (5, 2, '马俊', '店长', '2020-08-10', 8000.0), (6, 2, '吴亚芹', '厨师长', '2020-08-15', 8800.0), (7, 2, '徐海涛', '服务员', '2023-02-20', 4600.0), (8, 3, '郑丽萍', '店长', '2022-03-01', 7800.0), (9, 3, '韩磊', '厨师', '2022-04-10', 6500.0), (10, 4, '方志成', '店长', '2023-06-01', 9500.0), (11, 4, '杨丽', '厨师长', '2023-06-05', 10500.0), (12, 4, '刘子豪', '服务员', '2024-01-15', 5200.0), (13, 5, '唐雪梅', '店长', '2024-10-01', 8600.0), (14, 5, '秦玉川', '厨师长', '2024-10-10', 9800.0);
INSERT INTO suppliers VALUES (1, '绿源蔬菜配送', '蔬菜', '许国富', '13705714826', 30), (2, '恒鲜冷链', '水产', '茅雪芹', '13906815472', 15), (3, '金华两头乌直销', '肉类', '应宏斌', '15858903147', 30), (4, '姚记粮油', '粮油', '姚立诚', '13735682044', 45), (5, '川香调味品厂', '调味品', '邓丽娜', '13606785192', 30), (6, '舟山海汇水产', '水产', '贺志远', '15905847613', 15);
INSERT INTO ingredients VALUES (1, '鲜活河虾', '水产', '斤', 68.00, 40.0, 2), (2, '东海小黄鱼', '水产', '斤', 32.00, 60.0, 6), (3, '猪五花肉', '肉类', '斤', 22.00, 80.0, 3), (4, '土鸡腿', '肉类', '斤', 18.00, 55.0, 3), (5, '杭白菜', '蔬菜', '斤', 4.50, 90.0, 1), (6, '香菇', '蔬菜', '斤', 9.80, 70.0, 1), (7, '嫩豆腐', '豆制品', '盒', 2.80, 120.0, 1), (8, '东北珍珠米', '粮油', '袋', 65.00, 40.0, 4), (9, '菜籽油', '粮油', '桶', 72.00, 30.0, 4), (10, '生抽', '调味品', '瓶', 8.50, 90.0, 5), (11, '老抽', '调味品', '瓶', 9.00, 80.0, 5), (12, '料酒', '调味品', '瓶', 6.50, 75.0, 5), (13, '鳝丝', '水产', '斤', 45.00, 30.0, 2), (14, '冬笋', '蔬菜', '斤', 15.00, 35.0, 1);
INSERT INTO menu_items VALUES (1, '龙井虾仁', '热菜', 68.00, '在售'), (2, '东坡肉', '热菜', 48.00, '在售'), (3, '西湖醋鱼', '热菜', 58.00, '在售'), (4, '宋嫂鱼羹', '汤羹', 32.00, '在售'), (5, '虾爆鳝面', '主食', 28.00, '在售'), (6, '定胜糕', '甜点', 12.00, '在售'), (7, '蜜汁火方', '热菜', 58.00, '停售'), (8, '干炸响铃', '热菜', 26.00, '在售'), (9, '清炒杭白菜', '热菜', 18.00, '在售'), (10, '香菇菜心', '热菜', 16.00, '在售'), (11, '油焖春笋', '热菜', 22.00, '在售'), (12, '片儿川', '主食', 18.00, '在售'), (13, '桂花糯米藕', '甜点', 14.00, '停售'), (14, '花雕醉鸡', '冷菜', 38.00, '在售');
INSERT INTO recipe_items VALUES (1, 1, 1, 150.0), (2, 1, 10, 10.0), (3, 2, 3, 300.0), (4, 2, 11, 15.0), (5, 3, 2, 400.0), (6, 3, 10, 15.0), (7, 4, 2, 150.0), (8, 4, 6, 30.0), (9, 5, 13, 100.0), (10, 9, 5, 250.0), (11, 10, 6, 80.0), (12, 11, 14, 300.0), (13, 14, 4, 250.0), (14, 14, 12, 30.0), (15, 2, 12, 20.0), (16, 5, 10, 10.0);
INSERT INTO members VALUES (1, '沈丽华', '13706531288', '2022-01-18', 4250, 860.50), (2, '许文波', '13958127604', '2022-04-06', 2180, 320.00), (3, '顾雅琴', '13606531827', '2022-08-22', 5640, 1210.80), (4, '邵一鸣', '15868241736', '2022-12-11', 1090, 0.00), (5, '华春晓', '13738291047', '2023-03-15', 3480, 560.00), (6, '龚志强', '13906712853', '2023-07-02', 2760, 450.00), (7, '裴晓芸', '15821593473', '2023-11-20', 1820, 180.50), (8, '阮立群', '13615872904', '2024-02-14', 4930, 980.00), (9, '殷悦', '15924183676', '2024-06-08', 760, 0.00), (10, '柳成荫', '13735089463', '2024-10-25', 2340, 410.00), (11, '童欣然', '13868125740', '2025-03-30', 1520, 260.00), (12, '简宁', '15700083642', '2025-07-16', 980, 100.00), (13, '蒙嘉懿', '13608952714', '2025-12-05', 560, 0.00), (14, '欧阳晨曦', '13957306825', '2026-02-19', 340, 0.00), (15, '温书豪', '15868193402', '2026-06-27', 120, 0.00);
INSERT INTO dining_tables VALUES (1, 1, 'A1', 4, '大堂'), (2, 1, 'A2', 4, '大堂'), (3, 1, 'A3', 6, '大堂'), (4, 1, 'B1', 10, '包厢'), (5, 2, 'A1', 4, '大堂'), (6, 2, 'B1', 8, '包厢'), (7, 3, 'A1', 4, '大堂'), (8, 3, 'A2', 6, '大堂'), (9, 4, 'A1', 4, '大堂'), (10, 4, 'B1', 12, '包厢'), (11, 5, 'A1', 4, '大堂'), (12, 5, 'A2', 8, '大堂'), (13, 5, 'B1', 10, '包厢');
INSERT INTO reservations VALUES (1, 1, 1, 1, '2022-03-12', '11:30', 3, '已到店'), (2, 1, 2, 4, '2022-07-20', '18:00', 6, '已到店'), (3, 2, 3, 5, '2022-11-08', '12:00', 2, '已到店'), (4, 3, 4, 7, '2023-02-14', '18:30', 4, '已到店'), (5, 4, 5, 10, '2023-09-15', '19:00', 5, '已到店'), (6, 4, 6, 10, '2023-12-31', '17:30', 6, '已到店'), (7, 1, 7, 2, '2024-04-18', '12:00', 3, '已到店'), (8, 2, 8, 5, '2024-08-09', '18:30', 3, '已到店'), (9, 5, 9, 13, '2025-01-28', '17:00', 8, '已到店'), (10, 4, 10, 9, '2025-06-20', '12:30', 2, '已到店'), (11, 5, 11, 11, '2026-05-01', '12:00', 4, '已到店'), (12, 1, 12, 3, '2026-09-19', '18:00', 6, '已取消');
INSERT INTO orders VALUES (1, 1, 1, 1, 4, '2022-03-12', 116.00, '微信支付'), (2, 1, 2, 4, 3, '2022-07-20', 58.00, '支付宝'), (3, 2, 3, 5, 7, '2022-11-08', 96.00, '储值卡'), (4, 3, 4, 7, 8, '2023-02-14', 168.00, '微信支付'), (5, 3, NULL, 8, 9, '2023-06-02', 56.00, '现金'), (6, 4, 5, 10, 12, '2023-09-15', 64.00, '支付宝'), (7, 4, 6, 10, 10, '2023-12-31', 112.00, '银行卡'), (8, 1, 7, 2, 4, '2024-04-18', 40.00, '储值卡'), (9, 2, 8, 5, 7, '2024-08-09', 68.00, '微信支付'), (10, 5, 9, 13, 13, '2025-01-28', 138.00, '银行卡'), (11, 4, 10, 9, 12, '2025-06-20', 42.00, '微信支付'), (12, 5, 11, 11, 14, '2026-05-01', 52.00, '支付宝');
INSERT INTO order_details VALUES (1, 1, 1, 1, 68.00), (2, 1, 2, 1, 48.00), (3, 2, 3, 1, 58.00), (4, 3, 2, 2, 48.00), (5, 4, 1, 2, 68.00), (6, 4, 4, 1, 32.00), (7, 5, 5, 2, 28.00), (8, 6, 8, 1, 26.00), (9, 6, 14, 1, 38.00), (10, 7, 2, 1, 48.00), (11, 7, 4, 2, 32.00), (12, 8, 11, 1, 22.00), (13, 8, 9, 1, 18.00), (14, 9, 1, 1, 68.00), (15, 10, 3, 1, 58.00), (16, 10, 2, 1, 48.00), (17, 10, 4, 1, 32.00), (18, 11, 12, 1, 18.00), (19, 11, 6, 2, 12.00), (20, 12, 8, 2, 26.00);
