-- SQLSparrow schema s0081 · 领域=电商 · naming=en · comments=yes
-- >>> DDL
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,           -- 客户ID，主键
    customer_name TEXT NOT NULL,               -- 客户姓名
    phone TEXT NOT NULL,                       -- 注册手机号
    city TEXT NOT NULL,                        -- 所在城市
    member_level TEXT NOT NULL,                -- 会员等级：普通/银卡/金卡/钻石
    points INTEGER NOT NULL,                   -- 当前积分
    registered_at TEXT NOT NULL                -- 注册日期，跨 2022~2026
);

CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,           -- 分类ID，主键
    category_name TEXT NOT NULL,               -- 分类名称
    parent_id INTEGER,                         -- 父分类ID，顶级分类为 NULL
    sort_order INTEGER NOT NULL                -- 前台展示排序号
);

CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,           -- 供应商ID，主键
    supplier_name TEXT NOT NULL,               -- 供应商名称
    contact_phone TEXT NOT NULL,               -- 联系电话
    city TEXT NOT NULL,                        -- 所在城市
    rating REAL NOT NULL                       -- 供应商综合评分（1~5 分）
);

CREATE TABLE warehouses (
    warehouse_id INTEGER PRIMARY KEY,          -- 仓库ID，主键
    warehouse_name TEXT NOT NULL,              -- 仓库名称
    city TEXT NOT NULL,                        -- 所在城市
    capacity_sqm INTEGER NOT NULL              -- 仓储面积（平方米）
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,            -- 商品ID，主键
    product_name TEXT NOT NULL,                -- 商品名称
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    unit_price REAL NOT NULL,                  -- 销售单价（元）
    stock_qty INTEGER NOT NULL,                -- 当前库存数量
    status TEXT NOT NULL,                      -- 商品状态：在售/下架/预售
    listed_at TEXT NOT NULL                    -- 上架日期
);

CREATE TABLE inventory (
    inventory_id INTEGER PRIMARY KEY,          -- 库存记录ID，主键
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    warehouse_id INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    stock_qty INTEGER NOT NULL,                -- 该仓库存量
    updated_at TEXT NOT NULL                   -- 最近盘点日期
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,              -- 订单ID，主键
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date TEXT NOT NULL,                  -- 下单日期，跨 2022~2026
    order_status TEXT NOT NULL,                -- 订单状态：待付款/已发货/已完成/已取消
    total_amount REAL NOT NULL,                -- 订单总金额（元）
    ship_address TEXT NOT NULL,                -- 收货地址
    express_no TEXT                            -- 快递单号，未发货为 NULL
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,         -- 订单明细ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL,                 -- 购买数量
    unit_price REAL NOT NULL,                  -- 成交单价（元）
    subtotal REAL NOT NULL                     -- 小计金额（元）
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,            -- 支付ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    pay_method TEXT NOT NULL,                  -- 支付方式：微信支付/支付宝/银行卡
    paid_amount REAL NOT NULL,                 -- 实付金额（元）
    paid_at TEXT NOT NULL,                     -- 支付时间
    pay_status TEXT NOT NULL                   -- 支付状态：成功/已退款
);

CREATE TABLE shipments (
    shipment_id INTEGER PRIMARY KEY,           -- 发货单ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    warehouse_id INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    carrier TEXT NOT NULL,                     -- 承运快递公司
    freight REAL NOT NULL,                     -- 运费（元）
    shipped_at TEXT NOT NULL,                  -- 发货日期
    delivered_at TEXT                          -- 签收日期，运输中为 NULL
);

CREATE TABLE reviews (
    review_id INTEGER PRIMARY KEY,             -- 评价ID，主键
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    rating INTEGER NOT NULL,                   -- 评分 1~5 星
    review_text TEXT NOT NULL,                 -- 评价内容
    reviewed_at TEXT NOT NULL                  -- 评价日期
);
-- >>> SEEDS
INSERT INTO customers VALUES
(1, '陈晓萌', '13802124567', '上海', '金卡', 4820, '2022-03-18'),
(2, '刘志强', '13911726845', '北京', '普通', 320, '2023-06-02'),
(3, '王雅婷', '13753899102', '杭州', '钻石', 12650, '2022-01-27'),
(4, '张浩然', '13562741893', '深圳', '银卡', 2150, '2023-11-15'),
(5, '李思颖', '13648720935', '成都', '普通', 760, '2024-04-21'),
(6, '赵文博', '13891653274', '武汉', '金卡', 5390, '2022-09-09'),
(7, '孙梦洁', '13720846351', '南京', '银卡', 1870, '2024-08-30'),
(8, '周子轩', '13935270618', '广州', '普通', 145, '2025-02-14'),
(9, '吴佳琪', '13672859104', '西安', '银卡', 2380, '2023-03-25'),
(10, '郑凯文', '13804769281', '重庆', '普通', 590, '2025-07-08');

INSERT INTO categories VALUES
(1, '数码家电', NULL, 1),
(2, '手机通讯', 1, 2),
(3, '电脑办公', 1, 3),
(4, '图书文娱', NULL, 4),
(5, '家居日用', NULL, 5),
(6, '服饰鞋包', NULL, 6);

INSERT INTO suppliers VALUES
(1, '华讯电子科技有限公司', '021-64281155', '上海', 4.6),
(2, '锦程数码供应链有限公司', '0755-82935417', '深圳', 4.2),
(3, '博阅文化传媒有限公司', '010-58722639', '北京', 4.8),
(4, '洁雅家居用品制造有限公司', '0512-67539028', '苏州', 3.9),
(5, '远洋智造装备有限公司', '0571-88956230', '杭州', 4.1);

INSERT INTO warehouses VALUES
(1, '华东一号仓', '上海', 12000),
(2, '华南前海仓', '深圳', 8500),
(3, '华北空港仓', '北京', 9600),
(4, '西南双流仓', '成都', 7200),
(5, '华中光谷仓', '武汉', 6800);

INSERT INTO products VALUES
(1, '星曜 X9 Pro 手机 12GB+256GB 曜石黑', 2, 1, 3999.00, 156, '在售', '2023-05-12'),
(2, '轻羽 Air 14 笔记本电脑 酷睿版', 3, 2, 5499.00, 88, '在售', '2024-03-20'),
(3, '蓝牙降噪耳机 SoundFree 3', 2, 2, 699.00, 432, '在售', '2022-11-08'),
(4, '机械键盘 87 键 青轴 RGB', 3, 1, 329.00, 260, '在售', '2022-06-30'),
(5, '三体（全三册·精装纪念版）', 4, 3, 128.00, 512, '在售', '2022-04-15'),
(6, '人类简史（平装新版）', 4, 3, 68.00, 345, '在售', '2023-01-19'),
(7, '智能体脂秤 S2 白色', 5, 4, 159.00, 278, '在售', '2024-09-05'),
(8, '加厚珊瑚绒浴巾套装', 5, 4, 89.00, 190, '在售', '2023-08-11'),
(9, '男士轻薄羽绒服 90 白鸭绒', 6, 4, 459.00, 0, '下架', '2022-12-01'),
(10, '全息投影智能音箱 Nova Mini', 2, 5, 1299.00, 60, '预售', '2026-08-25');

INSERT INTO inventory VALUES
(1, 1, 1, 90, '2026-09-30'),
(2, 1, 2, 66, '2026-10-11'),
(3, 2, 1, 52, '2026-10-08'),
(4, 3, 3, 230, '2026-10-15'),
(5, 3, 1, 202, '2026-09-22'),
(6, 4, 3, 150, '2026-08-17'),
(7, 5, 1, 300, '2026-10-02'),
(8, 7, 2, 160, '2026-09-18'),
(9, 8, 5, 120, '2026-07-25'),
(10, 10, 1, 60, '2026-10-20');

INSERT INTO orders VALUES
(1, 3, '2022-05-14', '已完成', 3999.00, '浙江省杭州市西湖区文三路 128 号', 'SF1357246801'),
(2, 1, '2022-11-03', '已完成', 998.00, '上海市徐汇区漕溪北路 88 号', 'SF1357246802'),
(3, 6, '2023-02-19', '已完成', 68.00, '湖北省武汉市洪山区珞瑜路 456 号', 'YT2314098765'),
(4, 2, '2023-07-26', '已完成', 699.00, '北京市海淀区中关村大街 27 号', 'JD3140592781'),
(5, 4, '2024-01-08', '已完成', 5627.00, '广东省深圳市南山区科技园路 12 号', 'SF1357246810'),
(6, 9, '2024-05-30', '已完成', 337.00, '陕西省西安市雁塔区小寨西路 7 号', 'YT2314098712'),
(7, 5, '2024-10-17', '已完成', 159.00, '四川省成都市锦江区红星路 3 段 1 号', 'JD3140592803'),
(8, 3, '2025-03-22', '已完成', 196.00, '浙江省杭州市滨江区江南大道 588 号', 'SF1357246825'),
(9, 7, '2025-08-09', '已完成', 89.00, '江苏省南京市玄武区中山东路 301 号', 'JD3140592847'),
(10, 8, '2025-12-24', '已取消', 5499.00, '广东省广州市天河区体育西路 19 号', NULL),
(11, 1, '2026-01-15', '已完成', 1357.00, '上海市浦东新区世纪大道 100 号', 'SF1357246836'),
(12, 10, '2026-11-08', '已发货', 452.00, '重庆市渝北区新南路 55 号', 'YT2314098733'),
(13, 6, '2026-08-02', '已完成', 699.00, '湖北省武汉市江汉区解放大道 688 号', 'SF1357246841'),
(14, 2, '2026-10-09', '待付款', 1299.00, '北京市朝阳区望京街 10 号', NULL);

INSERT INTO order_items VALUES
(1, 1, 1, 1, 3999.00, 3999.00),
(2, 2, 3, 1, 699.00, 699.00),
(3, 2, 4, 1, 299.00, 299.00),
(4, 3, 6, 1, 68.00, 68.00),
(5, 4, 3, 1, 699.00, 699.00),
(6, 5, 2, 1, 5499.00, 5499.00),
(7, 5, 5, 1, 128.00, 128.00),
(8, 6, 7, 1, 159.00, 159.00),
(9, 6, 8, 2, 89.00, 178.00),
(10, 7, 7, 1, 159.00, 159.00),
(11, 8, 5, 1, 128.00, 128.00),
(12, 8, 6, 1, 68.00, 68.00),
(13, 9, 8, 1, 89.00, 89.00),
(14, 10, 2, 1, 5499.00, 5499.00),
(15, 11, 4, 2, 329.00, 658.00),
(16, 11, 3, 1, 699.00, 699.00),
(17, 12, 5, 3, 128.00, 384.00),
(18, 12, 6, 1, 68.00, 68.00),
(19, 13, 3, 1, 699.00, 699.00),
(20, 14, 10, 1, 1299.00, 1299.00);

INSERT INTO payments VALUES
(1, 1, '微信支付', 3999.00, '2022-05-14 10:23', '成功'),
(2, 2, '支付宝', 998.00, '2022-11-03 21:45', '成功'),
(3, 3, '微信支付', 68.00, '2023-02-19 09:12', '成功'),
(4, 4, '银行卡', 699.00, '2023-07-26 14:38', '成功'),
(5, 5, '支付宝', 5627.00, '2024-01-08 20:05', '成功'),
(6, 6, '微信支付', 337.00, '2024-05-30 11:47', '成功'),
(7, 7, '微信支付', 159.00, '2024-10-17 08:31', '成功'),
(8, 8, '支付宝', 196.00, '2025-03-22 16:22', '成功'),
(9, 9, '微信支付', 89.00, '2025-08-09 12:59', '已退款'),
(10, 11, '银行卡', 1357.00, '2026-01-15 19:08', '成功'),
(11, 12, '支付宝', 452.00, '2026-11-08 22:41', '成功'),
(12, 13, '微信支付', 699.00, '2026-08-02 10:15', '成功');

INSERT INTO shipments VALUES
(1, 1, 1, '顺丰速运', 0.00, '2022-05-15', '2022-05-17'),
(2, 2, 1, '圆通速递', 8.00, '2022-11-04', '2022-11-07'),
(3, 4, 3, '京东物流', 6.00, '2023-07-27', '2023-07-29'),
(4, 5, 2, '顺丰速运', 0.00, '2024-01-09', '2024-01-11'),
(5, 6, 2, '中通快递', 5.00, '2024-05-31', '2024-06-03'),
(6, 7, 2, '韵达快递', 5.00, '2024-10-18', '2024-10-21'),
(7, 8, 1, '顺丰速运', 12.00, '2025-03-23', '2025-03-25'),
(8, 11, 1, '京东物流', 0.00, '2026-01-16', '2026-01-18'),
(9, 12, 3, '圆通速递', 8.00, '2026-11-09', NULL),
(10, 13, 1, '顺丰速运', 12.00, '2026-08-03', '2026-08-05');

INSERT INTO reviews VALUES
(1, 1, 1, 3, 5, '手机手感很好，拍照清晰，续航给力', '2022-05-20'),
(2, 2, 3, 1, 4, '耳机降噪效果不错，佩戴舒适', '2022-11-10'),
(3, 3, 6, 6, 5, '印刷精美，值得一读', '2023-02-25'),
(4, 4, 3, 2, 3, '音质中规中矩，隔音一般', '2023-08-02'),
(5, 5, 2, 4, 5, '轻薄便携，办公够用，风扇声音小', '2024-01-15'),
(6, 6, 7, 9, 4, '测量准确，App 数据同步快', '2024-06-05'),
(7, 7, 7, 5, 2, '第二次购买，比第一次做工差', '2024-10-25'),
(8, 8, 5, 3, 5, '精装收藏版非常值', '2025-03-28'),
(9, 9, 8, 7, 1, '浴巾掉毛严重，失望', '2025-08-15'),
(10, 11, 4, 1, 4, '键盘手感清脆，灯效好看', '2026-01-20'),
(11, 13, 3, 6, 4, '给爸妈买的，操作简单', '2026-08-08'),
(12, 5, 5, 4, 4, '书是好书，就是物流慢了两天', '2024-01-20');
