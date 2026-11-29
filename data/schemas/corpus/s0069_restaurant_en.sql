-- SQLSparrow schema s0069 · 领域=餐饮 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE restaurants (
    restaurant_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,                        -- 门店名称
    city TEXT NOT NULL,
    cuisine TEXT NOT NULL,                     -- 菜系
    open_year INTEGER NOT NULL,                -- 开业年份
    rating REAL NOT NULL,                      -- 平台评分 0~5
    seats INTEGER NOT NULL                     -- 堂食座位数
);
CREATE TABLE menu_items (
    item_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    item_name TEXT NOT NULL,                   -- 菜品名称
    category TEXT NOT NULL,                    -- Main Course/Dim Sum/Staple
    price REAL NOT NULL,                       -- 菜单价（元）
    is_vegetarian TEXT NOT NULL,               -- yes/no
    available TEXT NOT NULL                    -- yes/no 是否供应
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    staff_name TEXT NOT NULL,
    role TEXT NOT NULL,                        -- Head Chef/Waiter/Cashier/Store Manager/Cook
    hire_date TEXT NOT NULL,                   -- 入职日期
    monthly_salary REAL NOT NULL               -- 月薪（元）
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id),
    table_no INTEGER NOT NULL,                 -- 桌号
    order_date TEXT NOT NULL,                  -- 用餐日期，跨 2022~2026
    guest_count INTEGER NOT NULL,              -- 用餐人数
    total_amount REAL NOT NULL,                -- 账单总额（元）
    pay_method TEXT NOT NULL                   -- alipay/wechat_pay/credit_card
);
CREATE TABLE order_details (
    detail_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    item_id INTEGER NOT NULL REFERENCES menu_items(item_id),
    quantity INTEGER NOT NULL,                 -- 点单份数
    unit_price REAL NOT NULL,                  -- 成交单价（元）
    subtotal REAL NOT NULL                     -- 小计（元）
);
-- >>> SEEDS
INSERT INTO restaurants VALUES
(1,'Jade Garden','Hangzhou','Cantonese',2005,4.6,120),
(2,'Sichuan Flame','Chengdu','Sichuan',2012,4.7,90),
(3,'Riverside Noodle House','Suzhou','Jiangsu',2018,4.3,60),
(4,'Golden Wok','Shanghai','Shanghainese',2009,4.4,150),
(5,'Lotus Vegetarian','Hangzhou','Vegetarian',2020,4.5,45);
INSERT INTO menu_items VALUES
(1,1,'Steamed Sea Bass','Main Course',88.00,'no','yes'),
(2,1,'Shrimp Dumplings Har Gow','Dim Sum',32.00,'no','yes'),
(3,1,'Char Siu BBQ Pork','Main Course',58.00,'no','yes'),
(4,2,'Mapo Tofu','Main Course',42.00,'yes','yes'),
(5,2,'Kung Pao Chicken','Main Course',48.00,'no','yes'),
(6,2,'Boiled Beef in Chili Oil','Main Course',68.00,'no','yes'),
(7,3,'Braised Noodle with Pork','Main Course',28.00,'no','yes'),
(8,3,'Yangzhou Fried Rice','Staple',25.00,'no','yes'),
(9,4,'Xiaolongbao','Dim Sum',26.00,'no','yes'),
(10,4,'Braised Pork Lions Head','Main Course',62.00,'no','yes'),
(11,5,'Buddhas Delight','Main Course',45.00,'yes','yes'),
(12,5,'Mushroom Hot Pot','Main Course',78.00,'yes','no');
INSERT INTO staff VALUES
(1,1,'Wong Kar Fai','Head Chef','2015-03-10',15000.00),
(2,1,'Li Wei','Waiter','2021-06-15',5200.00),
(3,1,'Chen Mei','Cashier','2022-08-01',5800.00),
(4,2,'Zhang Qiang','Head Chef','2018-05-20',13500.00),
(5,2,'Liu Yang','Waiter','2023-02-14',4800.00),
(6,3,'Wang Fang','Store Manager','2018-09-01',9500.00),
(7,3,'Sun Lei','Cook','2020-04-18',7000.00),
(8,4,'Zhao Min','Head Chef','2016-11-05',14200.00),
(9,4,'Qian Duo','Waiter','2024-03-01',5500.00),
(10,5,'Zhou Qing','Store Manager','2020-01-10',8800.00);
INSERT INTO orders VALUES
(1,1,8,'2022-05-01',4,388.00,'alipay'),
(2,2,3,'2022-09-18',2,96.00,'wechat_pay'),
(3,4,12,'2022-12-31',6,201.00,'credit_card'),
(4,3,5,'2023-03-15',3,100.00,'alipay'),
(5,5,2,'2023-07-08',2,123.00,'wechat_pay'),
(6,2,7,'2023-10-24',5,180.00,'alipay'),
(7,1,6,'2024-06-21',3,120.00,'wechat_pay'),
(8,4,14,'2026-01-25',5,202.00,'credit_card'),
(9,5,4,'2025-04-19',3,168.00,'alipay'),
(10,3,4,'2026-02-14',2,78.00,'wechat_pay');
INSERT INTO order_details VALUES
(1,1,1,2,88.00,176.00),
(2,1,2,3,32.00,96.00),
(3,1,3,2,58.00,116.00),
(4,2,5,2,48.00,96.00),
(5,3,10,2,62.00,124.00),
(6,3,9,2,26.00,52.00),
(7,3,8,1,25.00,25.00),
(8,4,8,4,25.00,100.00),
(9,5,11,1,45.00,45.00),
(10,5,12,1,78.00,78.00),
(11,6,4,2,42.00,84.00),
(12,6,5,2,48.00,96.00),
(13,7,1,1,88.00,88.00),
(14,7,2,1,32.00,32.00),
(15,8,10,2,62.00,124.00),
(16,8,9,3,26.00,78.00),
(17,9,11,2,45.00,90.00),
(18,9,12,1,78.00,78.00),
(19,10,7,1,28.00,28.00),
(20,10,8,2,25.00,50.00);
