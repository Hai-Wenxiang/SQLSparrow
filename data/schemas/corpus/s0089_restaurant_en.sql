-- SQLSparrow schema s0089 · 领域=餐饮 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE branches (
    branch_id INTEGER PRIMARY KEY,             -- 门店ID，主键
    branch_name TEXT NOT NULL,                 -- 门店名称
    city TEXT NOT NULL,                        -- 所在城市
    address TEXT NOT NULL,                     -- 门店地址
    open_date TEXT NOT NULL,                   -- 开业日期，跨 2022~2026
    seats INTEGER NOT NULL,                    -- 堂食座位数
    branch_phone TEXT NOT NULL                 -- 门店电话
);

CREATE TABLE employees (
    emp_id INTEGER PRIMARY KEY,                -- 员工ID，主键
    emp_name TEXT NOT NULL,                    -- 员工姓名
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    role TEXT NOT NULL,                        -- 岗位：店长/厨师长/厨师/服务员/收银员
    hire_date TEXT NOT NULL,                   -- 入职日期
    monthly_salary REAL NOT NULL               -- 月薪（元）
);

CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,           -- 供应商ID，主键
    supplier_name TEXT NOT NULL,               -- 供应商名称
    contact_phone TEXT NOT NULL,               -- 联系电话
    city TEXT NOT NULL,                        -- 所在城市
    supply_category TEXT NOT NULL,             -- 供货品类：蔬菜/肉类/水产/粮油/酒水饮料
    cooperation_years INTEGER NOT NULL         -- 已合作年数
);

CREATE TABLE ingredients (
    ingredient_id INTEGER PRIMARY KEY,         -- 食材ID，主键
    ingredient_name TEXT NOT NULL,             -- 食材名称
    category TEXT NOT NULL,                    -- 食材类别
    unit TEXT NOT NULL,                        -- 计量单位：kg/L/个
    unit_cost REAL NOT NULL,                   -- 采购单价（元）
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    shelf_life_days INTEGER NOT NULL           -- 保质期（天）
);

CREATE TABLE menu_categories (
    menu_cat_id INTEGER PRIMARY KEY,           -- 菜单分类ID，主键
    menu_cat_name TEXT NOT NULL,               -- 分类名称：招牌菜/热菜/凉菜/汤品/主食/饮品
    sort_order INTEGER NOT NULL                -- 菜单排序号
);

CREATE TABLE dishes (
    dish_id INTEGER PRIMARY KEY,               -- 菜品ID，主键
    dish_name TEXT NOT NULL,                   -- 菜品名称
    menu_cat_id INTEGER NOT NULL REFERENCES menu_categories(menu_cat_id),
    price REAL NOT NULL,                       -- 售价（元）
    cost REAL NOT NULL,                        -- 单份成本（元）
    spiciness INTEGER NOT NULL,                -- 辣度 0~3，0 为不辣
    status TEXT NOT NULL                       -- 在售/停售
);

CREATE TABLE recipe_details (
    recipe_id INTEGER PRIMARY KEY,             -- 配方明细ID，主键
    dish_id INTEGER NOT NULL REFERENCES dishes(dish_id),
    ingredient_id INTEGER NOT NULL REFERENCES ingredients(ingredient_id),
    qty_needed REAL NOT NULL                   -- 单份用量
);

CREATE TABLE dining_tables (
    table_id INTEGER PRIMARY KEY,              -- 餐桌ID，主键
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    table_no TEXT NOT NULL,                    -- 桌号，如 A01
    seats INTEGER NOT NULL,                    -- 餐桌位数
    area_type TEXT NOT NULL                    -- 区域：大厅/包间
);

CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,        -- 预订ID，主键
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    table_id INTEGER REFERENCES dining_tables(table_id),
    customer_name TEXT NOT NULL,               -- 预订人姓名
    customer_phone TEXT NOT NULL,              -- 预订人电话
    reserve_date TEXT NOT NULL,                -- 预订日期
    reserve_time TEXT NOT NULL,                -- 预订时段
    party_size INTEGER NOT NULL,               -- 用餐人数
    status TEXT NOT NULL                       -- 状态：已确认/已到店/已取消/未到店
);

CREATE TABLE members (
    member_id INTEGER PRIMARY KEY,             -- 会员ID，主键
    member_name TEXT NOT NULL,                 -- 会员姓名
    phone TEXT NOT NULL,                       -- 会员手机号
    register_date TEXT NOT NULL,               -- 注册日期
    member_level TEXT NOT NULL,                -- 等级：普通/银卡/金卡
    points INTEGER NOT NULL                    -- 当前积分
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,              -- 订单ID，主键
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    table_id INTEGER NOT NULL REFERENCES dining_tables(table_id),
    emp_id INTEGER NOT NULL REFERENCES employees(emp_id),
    member_id INTEGER REFERENCES members(member_id),
    order_date TEXT NOT NULL,                  -- 就餐日期，跨 2022~2026
    meal_type TEXT NOT NULL,                   -- 午市/晚市
    guests_count INTEGER NOT NULL,             -- 用餐人数
    status TEXT NOT NULL                       -- 已结账/已取消
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,         -- 点菜明细ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    dish_id INTEGER NOT NULL REFERENCES dishes(dish_id),
    quantity INTEGER NOT NULL,                 -- 数量
    unit_price REAL NOT NULL,                  -- 成交单价（元）
    subtotal REAL NOT NULL,                    -- 小计（元）
    note TEXT                                  -- 备注如 少辣/免葱，可为 NULL
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,            -- 结账ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    pay_method TEXT NOT NULL,                  -- 支付方式：微信/支付宝/银行卡/现金
    paid_amount REAL NOT NULL,                 -- 实收金额（元）
    discount_amount REAL NOT NULL,             -- 优惠金额（元）
    paid_at TEXT NOT NULL                      -- 结账时间
);

CREATE TABLE purchase_orders (
    po_id INTEGER PRIMARY KEY,                 -- 采购单ID，主键
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    po_date TEXT NOT NULL,                     -- 采购日期
    ingredient_id INTEGER NOT NULL REFERENCES ingredients(ingredient_id),
    qty REAL NOT NULL,                         -- 采购数量
    total_amount REAL NOT NULL,                -- 采购金额（元）
    status TEXT NOT NULL                       -- 已入库/待验收/已取消
);

CREATE TABLE feedback (
    feedback_id INTEGER PRIMARY KEY,           -- 评价ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    rating INTEGER NOT NULL,                   -- 评分 1~5 星
    comment_text TEXT NOT NULL,                -- 评价内容
    created_at TEXT NOT NULL,                  -- 评价时间
    reply_status TEXT NOT NULL                 -- 回复状态：已回复/未回复
);
-- >>> SEEDS
INSERT INTO branches VALUES
(1, '江南宴·西湖店', '杭州', '杭州市西湖区龙井路 58 号', '2022-01-10', 180, '0571-87996621'),
(2, '江南宴·钱江新城店', '杭州', '杭州市上城区五星路 22 号', '2022-09-16', 220, '0571-87998435'),
(3, '江南宴·苏州观前店', '苏州', '苏州市姑苏区碧凤坊 81 号', '2023-11-08', 150, '0512-65771234'),
(4, '江南宴·南京新街口店', '南京', '南京市秦淮区中山南路 49 号', '2024-04-26', 200, '025-84459012'),
(5, '江南宴·上海虹桥店', '上海', '上海市闵行区申长路 988 号', '2025-12-18', 160, '021-64218590');

INSERT INTO employees VALUES
(1, '陈国斌', 1, '店长', '2022-01-12', 12000),
(2, '王建生', 1, '厨师长', '2022-01-15', 11000),
(3, '李水芹', 1, '厨师', '2022-02-01', 7800),
(4, '周雅琴', 1, '服务员', '2022-02-05', 5200),
(5, '吴俊杰', 1, '收银员', '2022-03-14', 5800),
(6, '郑丽芳', 2, '店长', '2022-09-01', 11500),
(7, '马长顺', 2, '厨师长', '2022-09-10', 10500),
(8, '孙晓梅', 2, '服务员', '2022-10-20', 5300),
(9, '朱伟东', 2, '厨师', '2023-04-11', 7600),
(10, '胡玉婷', 2, '收银员', '2024-01-08', 5600),
(11, '林友发', 3, '店长', '2023-11-01', 10800),
(12, '徐春华', 3, '厨师长', '2023-11-05', 10200),
(13, '高婷婷', 3, '服务员', '2024-08-25', 5100),
(14, '沈建峰', 4, '店长', '2024-04-15', 11200),
(15, '曹志刚', 4, '厨师长', '2024-04-15', 10400),
(16, '卢晓芸', 4, '服务员', '2025-05-06', 5400),
(17, '裘东林', 5, '店长', '2025-11-20', 11000),
(18, '霍云香', 5, '服务员', '2025-12-01', 5300);

INSERT INTO suppliers VALUES
(1, '杭州绿源蔬菜配送中心', '0571-86985521', '杭州', '蔬菜', 6),
(2, '嘉兴三江鲜肉批发有限公司', '0573-83215476', '嘉兴', '肉类', 5),
(3, '舟山远洋水产贸易有限公司', '0580-2698431', '舟山', '水产', 4),
(4, '江苏金穗粮油集团有限公司', '0512-67529843', '苏州', '粮油', 7),
(5, '杭州醇香酒水饮料批发部', '0571-88123907', '杭州', '酒水饮料', 3),
(6, '湖州鲜达农产品有限公司', '0572-2159876', '湖州', '蔬菜', 2);

INSERT INTO ingredients VALUES
(1, '五花肉', '肉类', 'kg', 26.80, 2, 3),
(2, '牛腩', '肉类', 'kg', 45.00, 2, 3),
(3, '鲈鱼', '水产', 'kg', 38.50, 3, 2),
(4, '基围虾', '水产', 'kg', 62.00, 3, 2),
(5, '有机青菜', '蔬菜', 'kg', 6.80, 1, 2),
(6, '杭州小葱', '蔬菜', 'kg', 5.20, 1, 3),
(7, '莲藕', '蔬菜', 'kg', 8.60, 6, 5),
(8, '东北大米', '粮油', 'kg', 5.80, 4, 180),
(9, '大豆油', '粮油', 'L', 12.50, 4, 365),
(10, '花雕酒', '酒水饮料', 'L', 18.00, 5, 720),
(11, '鲜笋', '蔬菜', 'kg', 14.00, 1, 4),
(12, '嫩豆腐', '豆制品', 'kg', 4.50, 1, 3);

INSERT INTO menu_categories VALUES
(1, '招牌菜', 1),
(2, '热菜', 2),
(3, '凉菜', 3),
(4, '汤品', 4),
(5, '主食', 5),
(6, '甜品饮品', 6);

INSERT INTO dishes VALUES
(1, '金牌东坡肉', 1, 68.00, 24.50, 0, '在售'),
(2, '龙井虾仁', 1, 98.00, 42.00, 0, '在售'),
(3, '宋嫂鱼羹', 4, 38.00, 14.00, 0, '在售'),
(4, '西湖醋鱼', 1, 88.00, 36.00, 0, '在售'),
(5, '油焖春笋', 2, 42.00, 13.50, 0, '在售'),
(6, '钱塘泡椒牛腩', 2, 78.00, 30.00, 2, '在售'),
(7, '香辣基围虾', 2, 118.00, 52.00, 3, '在售'),
(8, '糯米藕片', 3, 28.00, 9.00, 0, '在售'),
(9, '小葱拌豆腐', 3, 12.00, 3.50, 0, '在售'),
(10, '腌笃鲜', 4, 58.00, 22.00, 0, '在售'),
(11, '荷叶粉蒸肉', 2, 48.00, 17.00, 0, '在售'),
(12, '猫耳朵炒面', 5, 32.00, 10.00, 0, '在售'),
(13, '桂花酒酿圆子', 6, 18.00, 5.00, 0, '在售'),
(14, '竹笋老鸭煲', 4, 66.00, 25.00, 0, '停售');

INSERT INTO recipe_details VALUES
(1, 1, 1, 0.35),
(2, 1, 10, 0.05),
(3, 2, 4, 0.20),
(4, 2, 6, 0.02),
(5, 3, 3, 0.15),
(6, 4, 3, 0.30),
(7, 5, 11, 0.30),
(8, 6, 2, 0.25),
(9, 7, 4, 0.35),
(10, 8, 7, 0.20),
(11, 9, 12, 0.20),
(12, 9, 6, 0.05),
(13, 10, 1, 0.20),
(14, 10, 11, 0.20),
(15, 10, 12, 0.10),
(16, 11, 1, 0.28);

INSERT INTO dining_tables VALUES
(1, 1, 'A01', 4, '大厅'),
(2, 1, 'A02', 4, '大厅'),
(3, 1, 'A03', 6, '大厅'),
(4, 1, 'A08', 10, '包间'),
(5, 2, 'B01', 4, '大厅'),
(6, 2, 'B02', 4, '大厅'),
(7, 2, 'B05', 8, '大厅'),
(8, 2, 'B09', 12, '包间'),
(9, 3, 'C01', 4, '大厅'),
(10, 3, 'C06', 8, '包间'),
(11, 4, 'D01', 4, '大厅'),
(12, 4, 'D05', 10, '包间'),
(13, 5, 'E01', 4, '大厅'),
(14, 5, 'E02', 6, '大厅');

INSERT INTO reservations VALUES
(1, 1, 4, '许建国', '13805710563', '2022-02-10', '18:00', 8, '已到店'),
(2, 1, 2, '方雅芝', '13905713489', '2022-12-30', '18:30', 4, '已到店'),
(3, 2, 8, '许建国', '13805710563', '2023-07-08', '18:00', 10, '已到店'),
(4, 1, 3, '柯美玲', '13705719286', '2023-11-11', '18:00', 5, '已到店'),
(5, 3, 9, '应雪华', '13605716847', '2024-05-02', '17:30', 8, '已到店'),
(6, 2, 7, '裘立成', '13505715392', '2025-02-14', '18:00', 6, '已取消'),
(7, 4, 11, '项丽萍', '13405718639', '2025-10-01', '18:00', 4, '已到店'),
(8, 2, 7, '裘立成', '13505715392', '2026-05-01', '17:30', 6, '已到店'),
(9, 1, 4, '许建国', '13805710563', '2026-10-24', '18:00', 6, '已到店'),
(10, 3, 9, '茅海燕', '13305719742', '2026-11-20', '18:30', 4, '已确认');

INSERT INTO members VALUES
(1, '黄志成', '13805712648', '2022-01-15', '金卡', 4860),
(2, '许美玲', '13905717683', '2022-05-20', '银卡', 2140),
(3, '何俊辉', '13705719542', '2022-11-08', '普通', 620),
(4, '秦晓峰', '13605718375', '2023-03-12', '银卡', 1980),
(5, '罗春燕', '13505716298', '2023-08-25', '普通', 380),
(6, '唐明浩', '13405715763', '2024-02-14', '金卡', 5240),
(7, '薛静怡', '13305718946', '2024-09-30', '银卡', 2560),
(8, '冯雪松', '13205717351', '2025-04-18', '普通', 810),
(9, '曹慧兰', '13105716829', '2025-10-22', '普通', 450),
(10, '彭思远', '13005719587', '2026-03-06', '银卡', 1730);

INSERT INTO orders VALUES
(1, 1, 4, 4, 1, '2022-02-10', '晚市', 8, '已结账'),
(2, 1, 1, 4, NULL, '2022-06-18', '午市', 3, '已结账'),
(3, 1, 2, 4, 2, '2022-12-30', '晚市', 4, '已结账'),
(4, 2, 5, 8, NULL, '2023-03-25', '午市', 2, '已结账'),
(5, 2, 8, 8, 1, '2023-07-08', '晚市', 10, '已结账'),
(6, 1, 3, 5, 3, '2023-11-11', '晚市', 5, '已结账'),
(7, 3, 9, 13, NULL, '2024-05-02', '晚市', 8, '已结账'),
(8, 4, 11, 16, NULL, '2025-10-01', '晚市', 4, '已结账'),
(9, 2, 7, 8, 6, '2026-05-01', '晚市', 10, '已结账'),
(10, 1, 4, 4, 1, '2026-10-24', '晚市', 6, '已结账');

INSERT INTO order_items VALUES
(1, 1, 1, 2, 68.00, 136.00, NULL),
(2, 1, 2, 1, 98.00, 98.00, NULL),
(3, 1, 3, 1, 38.00, 38.00, NULL),
(4, 2, 9, 1, 12.00, 12.00, NULL),
(5, 2, 5, 1, 42.00, 42.00, '少油'),
(6, 2, 12, 1, 32.00, 32.00, NULL),
(7, 3, 1, 1, 68.00, 68.00, NULL),
(8, 3, 4, 1, 88.00, 88.00, NULL),
(9, 3, 10, 1, 58.00, 58.00, NULL),
(10, 4, 6, 1, 78.00, 78.00, NULL),
(11, 4, 9, 1, 12.00, 12.00, NULL),
(12, 5, 1, 2, 68.00, 136.00, NULL),
(13, 5, 7, 2, 118.00, 236.00, '少辣'),
(14, 5, 3, 2, 38.00, 76.00, NULL),
(15, 6, 2, 1, 98.00, 98.00, NULL),
(16, 6, 11, 1, 48.00, 48.00, NULL),
(17, 7, 7, 1, 118.00, 118.00, NULL),
(18, 8, 1, 1, 68.00, 68.00, NULL),
(19, 9, 7, 2, 118.00, 236.00, NULL),
(20, 10, 2, 2, 98.00, 196.00, NULL);

INSERT INTO payments VALUES
(1, 1, '微信', 244.80, 27.20, '2022-02-10 20:35'),
(2, 2, '支付宝', 86.00, 0.00, '2022-06-18 13:02'),
(3, 3, '银行卡', 203.30, 10.70, '2022-12-30 20:48'),
(4, 4, '微信', 90.00, 0.00, '2023-03-25 12:58'),
(5, 5, '支付宝', 403.20, 44.80, '2023-07-08 21:15'),
(6, 6, '现金', 146.00, 0.00, '2023-11-11 20:22'),
(7, 7, '微信', 118.00, 0.00, '2024-05-02 20:40'),
(8, 8, '支付宝', 68.00, 0.00, '2025-10-01 20:31'),
(9, 9, '微信', 212.40, 23.60, '2026-05-01 20:56'),
(10, 10, '支付宝', 176.40, 19.60, '2026-10-24 20:44');

INSERT INTO purchase_orders VALUES
(1, 1, 2, '2022-02-08', 1, 12.0, 321.60, '已入库'),
(2, 1, 3, '2022-06-16', 4, 8.0, 496.00, '已入库'),
(3, 2, 1, '2023-03-23', 5, 20.0, 136.00, '已入库'),
(4, 2, 2, '2023-07-06', 2, 10.0, 450.00, '已入库'),
(5, 3, 3, '2024-04-30', 3, 6.0, 231.00, '已入库'),
(6, 1, 4, '2024-08-15', 8, 50.0, 290.00, '已入库'),
(7, 2, 5, '2025-01-26', 10, 12.0, 216.00, '已入库'),
(8, 4, 1, '2025-09-28', 5, 15.0, 102.00, '已入库'),
(9, 1, 6, '2026-04-20', 7, 10.0, 86.00, '已取消'),
(10, 1, 3, '2026-10-22', 4, 10.0, 620.00, '待验收');

INSERT INTO feedback VALUES
(1, 1, 5, '包间环境好，东坡肉入口即化', '2022-02-11 10:15', '已回复'),
(2, 2, 4, '油焖春笋很嫩，就是上菜稍慢', '2022-06-19 12:40', '已回复'),
(3, 3, 5, '年夜饭体验满分，服务贴心', '2022-12-31 11:05', '已回复'),
(4, 5, 4, '菜量足，香辣虾有点咸', '2023-07-09 14:22', '已回复'),
(5, 6, 3, '龙井虾仁值得推荐', '2023-11-12 13:10', '未回复'),
(6, 7, 5, '包间聚会首选，装修雅致', '2024-05-03 12:35', '已回复'),
(7, 8, 4, '新店开业期间人气很旺', '2025-10-02 12:50', '已回复'),
(8, 9, 5, '家宴体验很好，孩子爱吃虾', '2026-05-02 13:18', '未回复'),
(9, 10, 4, '虾很新鲜，醋鱼偏酸', '2026-10-25 11:42', '未回复');
