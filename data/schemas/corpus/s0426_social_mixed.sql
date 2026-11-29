-- SQLSparrow schema s0426 · 领域=社交 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "用户表" (
    user_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    gender TEXT NOT NULL,
    city TEXT NOT NULL,
    birth_year INTEGER NOT NULL,
    games_played INTEGER NOT NULL DEFAULT 0,
    register_date TEXT NOT NULL
);
CREATE TABLE "门店表" (
    store_id INTEGER PRIMARY KEY,
    store_name TEXT NOT NULL,
    city TEXT NOT NULL,
    district TEXT NOT NULL,
    room_count INTEGER NOT NULL,
    avg_price REAL NOT NULL
);
CREATE TABLE "剧本表" (
    script_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    genre TEXT NOT NULL,
    players_min INTEGER NOT NULL,
    players_max INTEGER NOT NULL,
    duration_min INTEGER NOT NULL,
    is_city_limited TEXT NOT NULL
);
CREATE TABLE "主持人表" (
    dm_id INTEGER PRIMARY KEY,
    dm_name TEXT NOT NULL,
    store_id INTEGER NOT NULL REFERENCES "门店表"(store_id),
    specialty TEXT NOT NULL,
    shows_count INTEGER NOT NULL,
    rating REAL NOT NULL
);
CREATE TABLE "场次表" (
    session_id INTEGER PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES "门店表"(store_id),
    script_id INTEGER NOT NULL REFERENCES "剧本表"(script_id),
    dm_id INTEGER NOT NULL REFERENCES "主持人表"(dm_id),
    session_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    status TEXT NOT NULL,
    seat_price REAL NOT NULL
);
CREATE TABLE "拼场帖表" (
    post_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES "场次表"(session_id),
    host_user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    need_count INTEGER NOT NULL,
    post_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "报名表" (
    signup_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES "场次表"(session_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    signup_date TEXT NOT NULL,
    queue_no INTEGER NOT NULL DEFAULT 0,
    status TEXT NOT NULL
);
CREATE TABLE "席位订单表" (
    seat_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES "场次表"(session_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    pay_amount REAL NOT NULL,
    pay_date TEXT NOT NULL,
    order_status TEXT NOT NULL
);
CREATE TABLE "评价表" (
    review_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES "场次表"(session_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    script_score REAL NOT NULL,
    dm_score REAL NOT NULL,
    review_text TEXT NOT NULL,
    review_date TEXT NOT NULL
);
CREATE TABLE "黑名单表" (
    blacklist_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    reason TEXT NOT NULL,
    report_count INTEGER NOT NULL,
    created_date TEXT NOT NULL,
    is_active TEXT NOT NULL
);
CREATE TABLE "复玩记录表" (
    history_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    script_id INTEGER NOT NULL REFERENCES "剧本表"(script_id),
    play_date TEXT NOT NULL,
    liked TEXT NOT NULL,
    self_score REAL NOT NULL
);
CREATE TABLE "会员卡表" (
    member_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    store_id INTEGER NOT NULL REFERENCES "门店表"(store_id),
    card_type TEXT NOT NULL,
    balance REAL,
    remain_sessions INTEGER,
    purchase_date TEXT NOT NULL,
    expire_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "退款单表" (
    refund_id INTEGER PRIMARY KEY,
    seat_id INTEGER NOT NULL REFERENCES "席位订单表"(seat_id),
    apply_date TEXT NOT NULL,
    reason TEXT NOT NULL,
    refund_amount REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "成就徽章表" (
    badge_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    badge_name TEXT NOT NULL,
    points INTEGER NOT NULL,
    achieved_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "用户表" VALUES (1,'推理狂人阿泽','男','杭州',1995,87,'2022-06-12'),(2,'剧本收割机','女','上海',1998,64,'2022-09-03'),(3,'情感本眼泪收集器','女','成都',2000,58,'2023-02-15'),(4,'凌晨两点半','男','北京',1993,102,'2022-03-20'),(5,'恐怖本绝缘体','女','广州',2002,31,'2023-07-08'),(6,'戏精本精','男','武汉',1996,45,'2022-11-30'),(7,'拼车小能手','女','杭州',1999,52,'2022-04-18'),(8,'时间管理大师','男','深圳',1994,39,'2022-09-25'),(9,'哭包不适合恐怖本','女','重庆',2001,27,'2023-01-14'),(10,'逻辑鬼才','男','南京',1997,71,'2022-08-06'),(11,'奶茶续命选手','女','苏州',2003,18,'2023-05-21'),(12,'坑队友拯救者','男','成都',1992,66,'2022-05-09');
INSERT INTO "门店表" VALUES (1,'迷雾剧场·西湖店','杭州','西湖区',6,158.00),(2,'暗涌沉浸剧本社·静安店','上海','静安区',8,178.00),(3,'九号密室与剧本·春熙路店','成都','锦江区',5,138.00),(4,'幽灵线剧本杀·珠江新城店','广州','天河区',7,148.00),(5,'推理研究所·国贸店','北京','朝阳区',9,188.00),(6,'光尘剧社·光谷店','武汉','洪山区',4,128.00);
INSERT INTO "剧本表" VALUES (1,'《年轮》','推理',5,7,300,'否'),(2,'《舍离》','情感',6,6,240,'是'),(3,'《山猪精的幸福生活》','欢乐',6,8,210,'否'),(4,'《病娇男孩的精分日记》','恐怖',5,6,240,'否'),(5,'《刀鞘》','阵营',7,8,300,'是'),(6,'《拆迁》','欢乐',7,10,180,'否'),(7,'《窗边的女人》','推理',6,7,270,'否'),(8,'《帝阙》','阵营',6,8,330,'是'),(9,'《养老院大危机》','欢乐',5,7,200,'否'),(10,'《午夜列车》','恐怖',6,7,260,'是');
INSERT INTO "主持人表" VALUES (1,'老K',1,'推理',412,4.9),(2,'小鹿',1,'情感',356,4.8),(3,'阿凯',2,'恐怖',508,4.7),(4,'Cici',2,'情感',389,4.9),(5,'大熊',3,'阵营',294,4.6),(6,'娜娜',4,'恐怖',271,4.5),(7,'泽哥',5,'推理',623,4.9),(8,'圆圆',6,'欢乐',205,4.4);
INSERT INTO "场次表" VALUES (1,1,1,1,'2022-08-13','14:00','已结束',158.00),(2,2,2,4,'2022-11-20','13:30','已结束',178.00),(3,3,3,5,'2023-03-11','15:00','已结束',138.00),(4,4,4,6,'2023-07-22','19:30','已结束',148.00),(5,5,7,7,'2023-10-03','13:00','已结束',188.00),(6,6,6,8,'2024-02-17','14:30','已结束',128.00),(7,1,2,2,'2024-06-08','13:30','已结束',168.00),(8,2,10,3,'2024-09-14','19:00','已取消',198.00),(9,3,5,5,'2025-01-25','14:00','已结束',158.00),(10,5,1,7,'2025-05-16','13:30','已结束',158.00),(11,4,10,6,'2025-08-09','19:30','已结束',188.00),(12,1,3,1,'2025-12-06','14:00','已结束',138.00),(13,2,7,4,'2026-03-21','13:30','已成团',178.00),(14,3,2,5,'2026-11-22','13:30','报名中',178.00),(15,5,9,7,'2026-11-20','13:00','已开场',158.00);
INSERT INTO "拼场帖表" VALUES (1,1,7,3,'2022-08-05','已满员'),(2,2,12,2,'2022-11-12','已满员'),(3,3,2,2,'2023-03-02','已截止'),(4,5,10,2,'2023-09-25','已满员'),(5,9,7,1,'2025-01-12','已满员'),(6,13,1,2,'2026-03-10','已满员'),(7,14,7,3,'2026-11-10','拼车中'),(8,15,10,2,'2026-11-14','拼车中');
INSERT INTO "报名表" VALUES (1,1,7,'2022-08-06',0,'已通过'),(2,1,1,'2022-08-07',0,'已通过'),(3,1,12,'2022-08-08',0,'已通过'),(4,1,9,'2022-08-11',1,'候补'),(5,2,2,'2022-11-13',0,'已通过'),(6,2,6,'2022-11-14',0,'已通过'),(7,5,10,'2023-09-26',0,'已通过'),(8,5,1,'2023-09-27',0,'已通过'),(9,8,4,'2024-09-01',0,'已退出'),(10,7,7,'2024-05-30',0,'已通过'),(11,7,2,'2024-05-31',0,'已通过'),(12,9,7,'2025-01-13',0,'已通过'),(13,9,11,'2025-01-15',0,'已通过'),(14,11,2,'2025-08-02',0,'已通过'),(15,11,9,'2025-08-03',0,'已通过'),(16,12,9,'2025-11-28',0,'已通过'),(17,12,3,'2025-11-29',0,'已通过'),(18,14,3,'2026-11-11',0,'已报名'),(19,14,12,'2026-11-12',2,'候补');
INSERT INTO "席位订单表" VALUES (1,1,7,158.00,'2022-08-12','已核销'),(2,1,1,158.00,'2022-08-12','已核销'),(3,1,12,158.00,'2022-08-13','已核销'),(4,8,4,198.00,'2024-09-02','已退款'),(5,2,2,178.00,'2022-11-19','已核销'),(6,2,6,178.00,'2022-11-19','已核销'),(7,5,10,188.00,'2023-10-01','已核销'),(8,5,1,188.00,'2023-10-01','已核销'),(9,7,7,168.00,'2024-06-01','已核销'),(10,7,2,168.00,'2024-06-01','已核销'),(11,9,7,158.00,'2025-01-20','已核销'),(12,9,11,158.00,'2025-01-20','已核销'),(13,11,2,188.00,'2025-08-05','已核销'),(14,11,9,188.00,'2025-08-05','已核销'),(15,12,9,138.00,'2025-12-01','已核销'),(16,12,3,138.00,'2025-12-01','已核销'),(17,13,1,178.00,'2026-03-15','已支付'),(18,13,10,178.00,'2026-03-15','已支付'),(19,14,3,178.00,'2026-11-12','已支付'),(20,14,12,178.00,'2026-11-13','待支付');
INSERT INTO "评价表" VALUES (1,1,1,4.5,4.8,'逻辑链很扎实，DM控场稳','2022-08-14'),(2,1,7,4.0,4.5,'中期节奏略慢，结局反转不错','2022-08-14'),(3,2,2,4.8,5.0,'Cici带情感本一绝，哭湿两包纸巾','2022-11-21'),(4,5,10,4.2,4.6,'阵营平衡做得好，可惜二轮有人挂机','2023-10-03'),(5,7,7,4.6,4.7,'老K的推理本细节控，值得二刷','2024-06-03'),(6,9,11,3.8,4.9,'本子一般但DM水平在线','2025-01-22'),(7,11,2,4.9,4.5,'午夜列车氛围拉满，恐怖本爱好者必冲','2025-08-11'),(8,12,9,4.3,4.4,'欢乐本开局慢热，后半段渐入佳境','2025-12-08');
INSERT INTO "黑名单表" VALUES (1,8,'爽约',2,'2024-03-15','生效中'),(2,12,'外挂剧透',3,'2023-12-02','已解除'),(3,9,'爽约',1,'2025-02-10','已解除'),(4,6,'恶意退款',2,'2024-11-21','生效中'),(5,5,'辱骂',1,'2025-09-18','生效中');
INSERT INTO "复玩记录表" VALUES (1,1,1,'2022-08-13','是',4.5),(2,7,1,'2022-08-13','是',4.0),(3,2,2,'2022-11-20','是',4.8),(4,1,7,'2023-05-20','是',4.2),(5,10,1,'2023-10-02','是',4.3),(6,10,5,'2025-01-25','是',4.6),(7,7,7,'2024-06-01','是',4.7),(8,9,9,'2025-12-06','是',4.0),(9,2,10,'2025-08-09','是',4.9),(10,7,9,'2024-08-17','否',3.5);
INSERT INTO "会员卡表" VALUES (1,1,1,'储值卡',580.00,NULL,'2022-06-20','2025-06-19','已过期'),(2,7,1,'次卡',NULL,0,'2023-03-15','2026-03-14','已用完'),(3,2,2,'储值卡',1200.00,NULL,'2023-01-10','2026-01-09','已过期'),(4,10,5,'次卡',NULL,8,'2024-11-02','2027-11-01','生效中'),(5,3,3,'次卡',NULL,2,'2023-04-08','2026-04-07','生效中'),(6,5,4,'储值卡',88.00,NULL,'2024-12-25','2025-12-24','已过期');
INSERT INTO "退款单表" VALUES (1,4,'2024-09-03','临时加班',198.00,'已退款'),(2,20,'2026-11-14','剧本重复',178.00,'审核中'),(3,3,'2022-08-16','体验不符',158.00,'已退款'),(4,16,'2025-12-02','身体不适',138.00,'已驳回'),(5,10,'2024-06-02','体验不符',168.00,'已退款');
INSERT INTO "成就徽章表" VALUES (1,1,'百场老玩家',100,'2023-04-12'),(2,1,'推理之光',50,'2022-10-08'),(3,7,'金牌车主',80,'2024-01-15'),(4,10,'推理之光',50,'2023-11-20'),(5,2,'全类型通吃',120,'2024-06-18'),(6,4,'夜猫子',60,'2023-08-30'),(7,2,'百场老玩家',100,'2024-09-05'),(8,12,'全类型通吃',120,'2025-03-22');
