-- SQLSparrow schema s0191 · 领域=电商 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE yhb (
    yh_id INTEGER PRIMARY KEY,          -- 用户ID（yonghu_id）
    yhm TEXT NOT NULL,                  -- 用户名（yonghuming）
    xb TEXT NOT NULL,                   -- 性别（xingbie）
    cs TEXT NOT NULL,                   -- 所在城市（chengshi）
    zcsj TEXT NOT NULL,                 -- 注册时间（zhuce shijian）YYYY-MM-DD
    dj INTEGER NOT NULL DEFAULT 0,      -- 消费等级（dengji）：0普通 1白银 2黄金 3铂金
    jf INTEGER NOT NULL DEFAULT 0       -- 可用积分（jifen）
);
CREATE TABLE ptb (
    pt_id INTEGER PRIMARY KEY,          -- 平台ID（pingtai_id）
    ptmc TEXT NOT NULL,                 -- 平台名称（pingtai mingcheng）
    ptlx TEXT NOT NULL,                 -- 平台类型（pingtai leixing）
    fcb REAL NOT NULL,                  -- 平台分成比例（fencheng bi）
    hzrq TEXT NOT NULL                  -- 合作日期（hezuo riqi）YYYY-MM-DD
);
CREATE TABLE zbt (
    zb_id INTEGER PRIMARY KEY,          -- 主播ID（zhubo_id）
    zbnmc TEXT NOT NULL,                -- 主播昵称（zhubo nicheng）
    zsxm TEXT NOT NULL,                 -- 真实姓名（zhenshi xingming）
    jgmc TEXT NOT NULL,                 -- 所属机构名称（jigou mingcheng）
    zylm TEXT NOT NULL,                 -- 主营类目（zhuying leimu）
    fss INTEGER NOT NULL DEFAULT 0,     -- 粉丝数（fensi shu）
    qyrq TEXT NOT NULL                  -- 签约日期（qianyue riqi）YYYY-MM-DD
);
CREATE TABLE dpb (
    dp_id INTEGER PRIMARY KEY,          -- 店铺ID（dianpu_id）
    dpmc TEXT NOT NULL,                 -- 店铺名称（dianpu mingcheng）
    zb_id INTEGER NOT NULL REFERENCES zbt(zb_id), -- 主播ID
    pt_id INTEGER NOT NULL REFERENCES ptb(pt_id), -- 所属平台ID
    kdrq TEXT NOT NULL,                 -- 开店日期（kaidian riqi）YYYY-MM-DD
    dpxj REAL NOT NULL                  -- 店铺星级（dianpu xingji），0~5
);
CREATE TABLE zbjlb (
    zbj_id INTEGER PRIMARY KEY,         -- 直播间ID（zhibojian_id）
    dp_id INTEGER NOT NULL REFERENCES dpb(dp_id), -- 关联店铺ID
    zb_id INTEGER NOT NULL REFERENCES zbt(zb_id), -- 常驻主播ID
    zbjmc TEXT NOT NULL,                -- 直播间名称（zhibojian mingcheng）
    gzrs INTEGER NOT NULL DEFAULT 0     -- 关注人数（guanzhu rensu）
);
CREATE TABLE zbccb (
    cc_id INTEGER PRIMARY KEY,          -- 场次ID（changci_id）
    zbj_id INTEGER NOT NULL REFERENCES zbjlb(zbj_id), -- 直播间ID
    kbsj TEXT NOT NULL,                 -- 开播时间（kaibo shijian）YYYY-MM-DD HH:MM
    jbsj TEXT NOT NULL,                 -- 结播时间（jiebo shijian）YYYY-MM-DD HH:MM
    sczf INTEGER NOT NULL,              -- 直播时长（shichang），分钟
    rgck INTEGER NOT NULL,              -- 人次观看（renci guankan）
    zt TEXT NOT NULL                    -- 场次状态（zhuangtai）：已结束/已取消
);
CREATE TABLE spb (
    sp_id INTEGER PRIMARY KEY,          -- 商品ID（shangpin_id）
    dp_id INTEGER NOT NULL REFERENCES dpb(dp_id), -- 所属店铺ID
    spmc TEXT NOT NULL,                 -- 商品名称（shangpin mingcheng）
    pp TEXT NOT NULL,                   -- 品牌（pinpai）
    spj REAL NOT NULL,                  -- 商品售价（shangpin jiage），元
    kc INTEGER NOT NULL DEFAULT 0,      -- 库存量（kucun liang）
    lb TEXT NOT NULL                    -- 商品类目（leibie）
);
CREATE TABLE zbspb (
    zbsp_id INTEGER PRIMARY KEY,        -- 直播上架ID（zhibo shangpin_id）
    cc_id INTEGER NOT NULL REFERENCES zbccb(cc_id), -- 场次ID
    sp_id INTEGER NOT NULL REFERENCES spb(sp_id), -- 商品ID
    kxj REAL NOT NULL,                  -- 开播价（kaibo jia），元
    cgl INTEGER NOT NULL DEFAULT 0      -- 本场成交量（chengjiao liang）
);
CREATE TABLE ddb (
    dd_id INTEGER PRIMARY KEY,          -- 订单ID（dingdan_id）
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 下单用户ID
    cc_id INTEGER NOT NULL REFERENCES zbccb(cc_id), -- 下单场次ID
    ddrq TEXT NOT NULL,                 -- 下单日期（dingdan riqi）YYYY-MM-DD
    zje REAL NOT NULL,                  -- 订单总金额（zong jine），元
    zt TEXT NOT NULL                    -- 订单状态（zhuangtai）：已完成/待发货/已退款
);
CREATE TABLE ddmxb (
    ddxq_id INTEGER PRIMARY KEY,        -- 订单明细ID（dingdan xiangqing_id）
    dd_id INTEGER NOT NULL REFERENCES ddb(dd_id), -- 所属订单ID
    sp_id INTEGER NOT NULL REFERENCES spb(sp_id), -- 商品ID
    sl INTEGER NOT NULL,                -- 购买数量（shuliang）
    cjjj REAL NOT NULL                  -- 成交单价（chengjiao danjia），元
);
CREATE TABLE gkjlb (
    gk_id INTEGER PRIMARY KEY,          -- 观看记录ID（guankan jilu_id）
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 观看用户ID
    cc_id INTEGER NOT NULL REFERENCES zbccb(cc_id), -- 观看场次ID
    kssj TEXT NOT NULL,                 -- 进入时间（kaishi shijian）YYYY-MM-DD HH:MM
    gzsc INTEGER NOT NULL,              -- 观看时长（guankan shichang），分钟
    sfgm INTEGER NOT NULL DEFAULT 0     -- 是否下单（shifou goumai）：0否 1是
);
CREATE TABLE hflb (
    hf_id INTEGER PRIMARY KEY,          -- 福利发放ID（fuli fafang_id）
    cc_id INTEGER NOT NULL REFERENCES zbccb(cc_id), -- 发放场次ID
    yh_id INTEGER NOT NULL REFERENCES yhb(yh_id), -- 领取用户ID
    fllx TEXT NOT NULL,                 -- 福利类型（fuli leixing）：红包/福袋/优惠券
    flje REAL NOT NULL,                 -- 福利金额（fuli jine），元
    hdsj TEXT NOT NULL                  -- 发放时间（huodong shijian）YYYY-MM-DD HH:MM
);
CREATE TABLE shdb (
    shd_id INTEGER PRIMARY KEY,         -- 售后单ID（shouhou dan_id）
    dd_id INTEGER NOT NULL REFERENCES ddb(dd_id), -- 关联订单ID
    shyy TEXT NOT NULL,                 -- 售后原因（shouhou yuanyin）
    shje REAL NOT NULL,                 -- 售后金额（shouhou jine），元
    sqrq TEXT NOT NULL,                 -- 申请日期（shenqing riqi）YYYY-MM-DD
    clzt TEXT NOT NULL                  -- 处理状态（chuli zhuangtai）：已退款/协商中/已拒绝
);
CREATE TABLE yjjsb (
    yj_id INTEGER PRIMARY KEY,          -- 佣金结算ID（yongjin jiesuan_id）
    zb_id INTEGER NOT NULL REFERENCES zbt(zb_id), -- 主播ID
    cc_id INTEGER NOT NULL REFERENCES zbccb(cc_id), -- 结算场次ID
    jslx TEXT NOT NULL,                 -- 结算类型（jiesuan leixing）：坑位费/销售佣金
    jsje REAL NOT NULL,                 -- 结算金额（jiesuan jine），元
    jsrq TEXT NOT NULL                  -- 结算日期（jiesuan riqi）YYYY-MM-DD
);
-- >>> SEEDS
INSERT INTO yhb VALUES (1, '顾晓棠', '女', '杭州', '2022-02-18', 2, 5600), (2, '韩沐阳', '男', '上海', '2022-05-06', 1, 1800), (3, '苏念安', '女', '成都', '2022-10-09', 2, 3100), (4, '陆嘉树', '男', '北京', '2023-01-27', 0, 420), (5, '唐芷若', '女', '广州', '2023-06-11', 1, 990), (6, '沈砚秋', '男', '武汉', '2023-12-25', 2, 2400), (7, '林霁月', '女', '深圳', '2024-04-19', 3, 6800), (8, '程一鸣', '男', '南京', '2024-09-30', 1, 1500), (9, '孟星晚', '女', '重庆', '2025-03-22', 0, 260), (10, '齐乐然', '男', '西安', '2025-08-14', 1, 860), (11, '温言溪', '女', '苏州', '2026-01-08', 2, 1900), (12, '邵亦风', '男', '长沙', '2026-06-21', 0, 80);
INSERT INTO ptb VALUES (1, '抖音电商', '综合电商平台', 0.055, '2022-03-10'), (2, '快手小店', '短视频电商平台', 0.05, '2022-06-18'), (3, '淘宝直播', '传统电商平台', 0.06, '2022-01-20'), (4, '视频号小店', '社交电商平台', 0.045, '2023-05-06'), (5, '小红书店铺', '种草社区平台', 0.052, '2024-02-14');
INSERT INTO zbt VALUES (1, '阿糖姐姐', '糖糖', '甜心传媒', '美妆护肤', 8560000, '2022-04-15'), (2, '老周说数码', '周建国', '极客文化', '数码家电', 3120000, '2022-09-01'), (3, '苗苗爱穿搭', '林晓苗', '优品文化', '服饰鞋包', 4580000, '2023-01-10'), (4, '山货老张', '张卫东', '乡土优选', '食品生鲜', 1980000, '2023-04-22'), (5, '楠楠居家选', '陈雅楠', '悦家文化', '家居日用', 2740000, '2023-08-16'), (6, '大鱼水产哥', '赵鱼跃', '渔港直供', '食品生鲜', 890000, '2024-03-08'), (7, '桃桃美妆间', '陶思甜', '甜心传媒', '美妆护肤', 1520000, '2024-11-25'), (8, '老白聊表', '白景舟', '时计工坊', '腕表配饰', 620000, '2025-06-30');
INSERT INTO dpb VALUES (1, '甜心美妆官方店', 1, 1, '2022-05-01', 4.9), (2, '极客数码专营店', 2, 1, '2022-10-12', 4.7), (3, '苗苗穿搭严选', 3, 2, '2023-02-08', 4.8), (4, '乡土生鲜直供', 4, 3, '2023-05-20', 4.6), (5, '悦家好物百货', 5, 4, '2023-09-15', 4.5), (6, '时计工坊名表', 8, 5, '2025-07-18', 4.9);
INSERT INTO zbjlb VALUES (1, 1, 1, '甜心美妆官方直播间', 3250000), (2, 2, 2, '极客数码直播间', 1180000), (3, 3, 3, '苗苗穿搭间', 1660000), (4, 4, 4, '山货集市', 720000), (5, 5, 5, '悦家生活馆', 940000), (6, 1, 7, '桃桃的美妆小屋', 610000), (7, 6, 8, '名表鉴赏间', 250000);
INSERT INTO zbccb VALUES (1, 1, '2022-05-20 19:00', '2022-05-20 23:30', 270, 580000, '已结束'), (2, 2, '2022-11-11 18:30', '2022-11-12 01:00', 390, 866000, '已结束'), (3, 3, '2023-03-08 19:30', '2023-03-08 23:00', 210, 342000, '已结束'), (4, 4, '2023-09-15 10:00', '2023-09-15 14:00', 240, 128000, '已结束'), (5, 5, '2024-01-15 20:00', '2024-01-15 23:00', 180, 156000, '已结束'), (6, 1, '2024-06-18 19:00', '2024-06-19 00:30', 330, 745000, '已结束'), (7, 6, '2024-11-11 18:00', '2024-11-11 23:59', 359, 512000, '已结束'), (8, 3, '2025-04-20 19:30', '2025-04-20 23:30', 240, 388000, '已结束'), (9, 7, '2025-09-10 20:00', '2025-09-10 23:00', 180, 63000, '已结束'), (10, 5, '2025-12-12 19:00', '2025-12-13 00:00', 300, 265000, '已结束'), (11, 1, '2026-02-14 19:00', '2026-02-14 23:30', 270, 692000, '已结束'), (12, 2, '2026-05-01 15:00', '2026-05-01 21:00', 360, 430000, '已结束'), (13, 4, '2026-08-18 09:30', '2026-08-18 13:30', 240, 96000, '已结束'), (14, 3, '2026-10-20 19:30', '2026-10-20 23:30', 240, 305000, '已结束');
INSERT INTO spb VALUES (1, 1, '水润焕彩精华液30ml', '澄肌', 269.00, 520, '美妆护肤'), (2, 1, '柔雾哑光口红套盒', '甜心彩妆', 199.00, 800, '美妆护肤'), (3, 1, '烟酰胺身体乳250ml', '澄肌', 89.00, 1200, '美妆护肤'), (4, 2, '全景运动相机4K', '星图', 1699.00, 300, '数码配件'), (5, 2, '降噪耳机Pro', '星图', 599.00, 450, '数码配件'), (6, 3, '法式碎花连衣裙', '苗苗家', 259.00, 620, '服饰鞋包'), (7, 3, '加绒直筒牛仔裤', '苗苗家', 189.00, 540, '服饰鞋包'), (8, 3, '羊绒围巾礼盒', '暖织', 329.00, 260, '服饰鞋包'), (9, 4, '香辣牛肉干250g', '牧原香', 39.90, 2000, '食品生鲜'), (10, 4, '洛川红富士苹果5kg装', '黄土坡', 59.90, 1500, '食品生鲜'), (11, 5, '静音加湿器5L', '悦家', 129.00, 700, '家居日用'), (12, 5, '免手洗平板拖把', '悦家', 79.00, 900, '家居日用'), (13, 6, '机械腕表入门款', '时计工坊', 2990.00, 80, '腕表配饰'), (14, 6, '真皮表带通用款', '时计工坊', 199.00, 150, '腕表配饰');
INSERT INTO zbspb VALUES (1, 1, 1, 239.00, 860), (2, 1, 3, 79.00, 1500), (3, 2, 4, 1499.00, 320), (4, 2, 5, 499.00, 780), (5, 3, 6, 219.00, 560), (6, 3, 7, 159.00, 480), (7, 4, 9, 35.90, 2600), (8, 5, 11, 109.00, 620), (9, 6, 1, 219.00, 1020), (10, 6, 2, 149.00, 720), (11, 7, 3, 75.00, 960), (12, 7, 2, 159.00, 530), (13, 8, 6, 199.00, 690), (14, 9, 14, 169.00, 260), (15, 10, 11, 99.00, 540), (16, 11, 1, 229.00, 1180), (17, 11, 2, 179.00, 880), (18, 12, 5, 549.00, 410), (19, 13, 9, 33.90, 2400), (20, 14, 6, 239.00, 520);
INSERT INTO ddb VALUES (1, 1, 1, '2022-05-20', 318.00, '已完成'), (2, 2, 2, '2022-11-11', 1998.00, '已完成'), (3, 3, 3, '2023-03-08', 378.00, '已完成'), (4, 5, 5, '2024-01-15', 109.00, '已完成'), (5, 1, 6, '2024-06-18', 368.00, '已完成'), (6, 6, 7, '2024-11-11', 75.00, '已退款'), (7, 7, 7, '2024-11-11', 309.00, '已完成'), (8, 8, 8, '2025-04-20', 199.00, '已完成'), (9, 10, 10, '2025-12-12', 99.00, '已完成'), (10, 1, 11, '2026-02-14', 408.00, '已完成'), (11, 3, 12, '2026-05-01', 549.00, '已完成'), (12, 6, 13, '2026-08-18', 33.90, '已完成'), (13, 11, 11, '2026-02-14', 179.00, '已完成'), (14, 3, 14, '2026-10-20', 239.00, '已完成');
INSERT INTO ddmxb VALUES (1, 1, 1, 1, 239.00), (2, 1, 3, 1, 79.00), (3, 2, 4, 1, 1499.00), (4, 2, 5, 1, 499.00), (5, 3, 6, 1, 219.00), (6, 3, 7, 1, 159.00), (7, 4, 11, 1, 109.00), (8, 5, 1, 1, 219.00), (9, 5, 2, 1, 149.00), (10, 6, 3, 1, 75.00), (11, 7, 3, 2, 75.00), (12, 7, 2, 1, 159.00), (13, 8, 6, 1, 199.00), (14, 9, 11, 1, 99.00), (15, 10, 1, 1, 229.00), (16, 10, 2, 1, 179.00), (17, 11, 5, 1, 549.00), (18, 12, 9, 1, 33.90), (19, 13, 2, 1, 179.00), (20, 14, 6, 1, 239.00);
INSERT INTO gkjlb VALUES (1, 1, 1, '2022-05-20 19:12', 65, 1), (2, 2, 2, '2022-11-11 20:05', 120, 1), (3, 3, 3, '2023-03-08 19:45', 88, 1), (4, 4, 4, '2023-09-15 10:22', 40, 0), (5, 5, 5, '2024-01-15 20:10', 55, 1), (6, 1, 6, '2024-06-18 19:08', 150, 1), (7, 6, 7, '2024-11-11 19:30', 95, 1), (8, 7, 7, '2024-11-11 21:12', 210, 1), (9, 8, 8, '2025-04-20 20:00', 70, 1), (10, 9, 9, '2025-09-10 20:20', 30, 0), (11, 10, 10, '2025-12-12 19:40', 85, 1), (12, 1, 11, '2026-02-14 19:15', 160, 1), (13, 3, 12, '2026-05-01 15:30', 95, 1), (14, 5, 12, '2026-05-01 17:05', 60, 0), (15, 6, 13, '2026-08-18 09:55', 75, 1), (16, 11, 11, '2026-02-14 19:40', 110, 1), (17, 12, 14, '2026-10-20 21:00', 45, 0), (18, 2, 13, '2026-08-18 10:30', 50, 0);
INSERT INTO hflb VALUES (1, 1, 1, '红包', 5.00, '2022-05-20 20:00'), (2, 2, 2, '福袋', 12.00, '2022-11-11 20:30'), (3, 3, 3, '优惠券', 10.00, '2023-03-08 20:00'), (4, 5, 5, '红包', 3.00, '2024-01-15 21:00'), (5, 6, 1, '红包', 6.60, '2024-06-18 20:15'), (6, 7, 6, '优惠券', 15.00, '2024-11-11 20:00'), (7, 7, 7, '福袋', 10.00, '2024-11-11 22:00'), (8, 8, 8, '红包', 5.50, '2025-04-20 20:40'), (9, 11, 1, '红包', 8.80, '2026-02-14 20:30'), (10, 12, 3, '优惠券', 20.00, '2026-05-01 16:00'), (11, 14, 12, '福袋', 5.00, '2026-10-20 21:30');
INSERT INTO shdb VALUES (1, 2, '数码配件与描述不符', 499.00, '2022-11-15', '已退款'), (2, 3, '连衣裙尺码偏大', 159.00, '2023-03-12', '已退款'), (3, 5, '口红运输破损', 149.00, '2024-06-21', '协商中'), (4, 6, '误拍错色号', 75.00, '2024-11-13', '已退款'), (5, 8, '连衣裙线头瑕疵', 199.00, '2025-04-24', '已拒绝'), (6, 9, '加湿器配件漏发', 99.00, '2025-12-16', '已退款'), (7, 11, '降噪耳机单侧无声', 549.00, '2026-05-04', '已退款'), (8, 12, '牛肉干包装胀袋', 33.90, '2026-08-21', '已退款'), (9, 13, '口红套盒包装破损', 179.00, '2026-02-18', '协商中');
INSERT INTO yjjsb VALUES (1, 1, 1, '坑位费', 30000.00, '2022-05-25'), (2, 2, 2, '销售佣金', 18600.00, '2022-11-20'), (3, 3, 3, '销售佣金', 9400.00, '2023-03-15'), (4, 4, 4, '坑位费', 12000.00, '2023-09-20'), (5, 5, 5, '销售佣金', 6200.00, '2024-01-20'), (6, 1, 6, '销售佣金', 15800.00, '2024-06-25'), (7, 7, 7, '销售佣金', 8300.00, '2024-11-18'), (8, 3, 8, '销售佣金', 11200.00, '2025-04-25'), (9, 8, 9, '坑位费', 8000.00, '2025-09-15'), (10, 5, 10, '销售佣金', 9700.00, '2025-12-18'), (11, 1, 11, '坑位费', 35000.00, '2026-02-20'), (12, 2, 12, '销售佣金', 22400.00, '2026-05-06'), (13, 4, 13, '坑位费', 15000.00, '2026-08-23'), (14, 3, 14, '销售佣金', 17300.00, '2026-10-25');
