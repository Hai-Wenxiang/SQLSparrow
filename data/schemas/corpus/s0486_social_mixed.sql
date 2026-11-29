-- SQLSparrow schema s0486 · 领域=社交 · naming=mixed · comments=no
-- 子域=观鸟社群约伴与记录
-- >>> DDL
CREATE TABLE "会员表" (
    member_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    city TEXT NOT NULL,
    join_date TEXT NOT NULL,
    exp_points INTEGER NOT NULL,
    member_rank TEXT NOT NULL
);
CREATE TABLE "鸟种表" (
    species_id INTEGER PRIMARY KEY,
    cn_name TEXT NOT NULL,
    latin_name TEXT NOT NULL,
    family TEXT NOT NULL,
    local_sightings INTEGER NOT NULL,
    protection_level TEXT NOT NULL
);
CREATE TABLE "观鸟点表" (
    site_id INTEGER PRIMARY KEY,
    site_name TEXT NOT NULL,
    city TEXT NOT NULL,
    habitat TEXT NOT NULL,
    altitude_m INTEGER NOT NULL,
    best_season TEXT NOT NULL
);
CREATE TABLE "观测记录表" (
    obs_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    species_id INTEGER NOT NULL REFERENCES "鸟种表"(species_id),
    site_id INTEGER NOT NULL REFERENCES "观鸟点表"(site_id),
    obs_date TEXT NOT NULL,
    individual_count INTEGER NOT NULL,
    weather TEXT NOT NULL,
    note TEXT NOT NULL
);
CREATE TABLE "鸟况简报表" (
    bulletin_id INTEGER PRIMARY KEY,
    site_id INTEGER NOT NULL REFERENCES "观鸟点表"(site_id),
    author_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    pub_date TEXT NOT NULL,
    condition_level TEXT NOT NULL,
    new_records INTEGER NOT NULL,
    highlight TEXT NOT NULL
);
CREATE TABLE "约伴局表" (
    outing_id INTEGER PRIMARY KEY,
    host_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    site_id INTEGER NOT NULL REFERENCES "观鸟点表"(site_id),
    outing_date TEXT NOT NULL,
    max_members INTEGER NOT NULL,
    fee REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "约伴报名表" (
    signup_id INTEGER PRIMARY KEY,
    outing_id INTEGER NOT NULL REFERENCES "约伴局表"(outing_id),
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    signup_date TEXT NOT NULL,
    queue_no INTEGER NOT NULL,
    signup_status TEXT NOT NULL
);
CREATE TABLE "装备表" (
    gear_id INTEGER PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    gear_name TEXT NOT NULL,
    category TEXT NOT NULL,
    purchase_price REAL NOT NULL
);
CREATE TABLE "装备借用表" (
    loan_id INTEGER PRIMARY KEY,
    gear_id INTEGER NOT NULL REFERENCES "装备表"(gear_id),
    borrower_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    loan_date TEXT NOT NULL,
    return_date TEXT,
    deposit REAL NOT NULL,
    loan_status TEXT NOT NULL
);
CREATE TABLE "帖子表" (
    post_id INTEGER PRIMARY KEY,
    author_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    title TEXT NOT NULL,
    post_type TEXT NOT NULL,
    publish_date TEXT NOT NULL,
    like_count INTEGER NOT NULL
);
CREATE TABLE "评论表" (
    comment_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES "帖子表"(post_id),
    commenter_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    comment_date TEXT NOT NULL,
    like_count INTEGER NOT NULL,
    content TEXT NOT NULL
);
CREATE TABLE "关注表" (
    follow_id INTEGER PRIMARY KEY,
    follower_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    followee_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    follow_date TEXT NOT NULL,
    interaction_count INTEGER NOT NULL
);
CREATE TABLE "活动表" (
    event_id INTEGER PRIMARY KEY,
    event_name TEXT NOT NULL,
    event_date TEXT NOT NULL,
    city TEXT NOT NULL,
    organizer TEXT NOT NULL,
    quota INTEGER NOT NULL,
    visitor_count INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "活动报名表" (
    reg_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES "活动表"(event_id),
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    reg_date TEXT NOT NULL,
    checkin_order INTEGER NOT NULL,
    reg_status TEXT NOT NULL
);
CREATE TABLE "徽章获得表" (
    earn_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES "会员表"(member_id),
    badge_name TEXT NOT NULL,
    points_awarded INTEGER NOT NULL,
    earned_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "会员表" VALUES (1, '鹊栖南山', '杭州', '2022-03-15', 4820, '核心鸟人'), (2, '芦苇哨兵', '杭州', '2022-05-21', 2650, '资深鸟人'), (3, '灰背隼', '宁波', '2022-08-09', 3980, '核心鸟人'), (4, '雾中噪鹛', '杭州', '2023-01-17', 1520, '资深鸟人'), (5, '滩涂拾羽', '宁波', '2023-03-28', 980, '初级鸟人'), (6, '松雀鹰眼', '湖州', '2023-06-02', 2140, '资深鸟人'), (7, '山椒鸟', '杭州', '2023-09-14', 640, '初级鸟人'), (8, '萤窗观羽', '绍兴', '2024-02-11', 430, '初级鸟人'), (9, '鸢尾与鸢', '杭州', '2024-05-06', 3350, '资深鸟人'), (10, '溪畔翠鸟', '金华', '2024-08-23', 720, '初级鸟人'), (11, '候鸟信使', '嘉兴', '2024-11-30', 1870, '资深鸟人'), (12, '苇丛鹪莺', '湖州', '2025-04-19', 260, '雏鸟'), (13, '岩燕归巢', '温州', '2025-07-07', 150, '雏鸟'), (14, '林间鸫鸣', '杭州', '2025-10-12', 540, '初级鸟人'), (15, '雪鸮旅人', '宁波', '2026-01-25', 90, '雏鸟'), (16, '霞浦鹬影', '台州', '2026-04-08', 310, '雏鸟');
INSERT INTO "鸟种表" VALUES (1, '小天鹅', 'Cygnus columbianus', '鸭科', 46, '二级保护'), (2, '白鹭', 'Egretta garzetta', '鹭科', 210, '无危'), (3, '黑脸琵鹭', 'Platalea minor', '鹮科', 18, '一级保护'), (4, '鸳鸯', 'Aix galericulata', '鸭科', 35, '二级保护'), (5, '红嘴鸥', 'Chroicocephalus ridibundus', '鸥科', 320, '三有'), (6, '普通翠鸟', 'Alcedo atthis', '翠鸟科', 150, '三有'), (7, '凤头鸊鷉', 'Podiceps cristatus', '鸊鷉科', 64, '三有'), (8, '东方白鹳', 'Ciconia boyciana', '鹳科', 5, '一级保护'), (9, '斑头鸺鹠', 'Glaucidium cuculoides', '鸱鸮科', 9, '二级保护'), (10, '家燕', 'Hirundo rustica', '燕科', 280, '三有'), (11, '白头鹎', 'Pycnonotus sinensis', '鹎科', 410, '三有'), (12, '戴胜', 'Upupa epops', '戴胜科', 88, '三有'), (13, '北红尾鸲', 'Phoenicurus auroreus', '鹟科', 120, '三有'), (14, '黑翅鸢', 'Elanus caeruleus', '鹰科', 14, '二级保护');
INSERT INTO "观鸟点表" VALUES (1, '西溪湿地观鸟长廊', '杭州', '湿地', 8, '冬季'), (2, '北仑河口滩涂', '宁波', '海岸', 3, '秋季'), (3, '青山湖水上森林', '杭州', '湖泊', 25, '冬季'), (4, '下渚湖湿地公园', '湖州', '湿地', 6, '春季'), (5, '杭州湾湿地核心区', '嘉兴', '海岸', 5, '秋季'), (6, '天目山古树步道', '杭州', '山林', 1100, '夏季'), (7, '镜湖湿地公园', '绍兴', '湿地', 7, '春季'), (8, '江心屿滩涂', '温州', '海岸', 4, '秋季'), (9, '九峰山森林公园', '金华', '山林', 620, '夏季'), (10, '运河城郊绿道', '杭州', '公园', 5, '全年');
INSERT INTO "观测记录表" VALUES (1, 1, 3, 2, '2022-11-13', 7, '晴', '记录到7只黑脸琵鹭'), (2, 3, 1, 3, '2023-01-08', 11, '多云', '小天鹅家族群'), (3, 2, 5, 1, '2023-02-19', 200, '晴', '红嘴鸥大群'), (4, 9, 4, 3, '2023-03-26', 4, '多云', '水上森林树冠层'), (5, 6, 6, 4, '2023-05-14', 3, '小雨', '苇丛边悬停捕鱼'), (6, 4, 14, 6, '2023-07-22', 1, '晴', '悬停捕食蜻蜓'), (7, 5, 2, 2, '2024-01-06', 35, '晴', '退潮后集中觅食'), (8, 11, 8, 5, '2024-11-17', 2, '雾', '东方白鹳过境'), (9, 1, 13, 10, '2025-01-11', 5, '晴', '绿道灌木丛'), (10, 10, 6, 9, '2025-05-18', 2, '多云', '溪流石滩'), (11, 7, 11, 1, '2025-06-29', 12, '晴', '育雏期'), (12, 13, 12, 8, '2025-09-07', 3, '多云', '长喙插土觅食'), (13, 12, 7, 4, '2025-12-20', 6, '晴', '芦苇荡边缘'), (14, 2, 3, 2, '2026-01-17', 9, '晴', '越冬数量创近年新高'), (15, 16, 3, 8, '2026-02-08', 2, '小雨', '首次在温州记录'), (16, 15, 9, 6, '2026-03-21', 1, '雾', '夜行性猛禽'), (17, 14, 10, 10, '2026-04-19', 15, '晴', '绿道柳树群'), (18, 9, 2, 1, '2026-05-24', 28, '多云', '长廊水面对岸'), (19, 3, 4, 3, '2026-06-14', 6, '晴', '繁殖羽鲜艳'), (20, 6, 14, 6, '2026-09-27', 2, '晴', '秋季首见');
INSERT INTO "鸟况简报表" VALUES (1, 2, 2, '2025-12-01', '火热', 14, '黑脸琵鹭越冬群已达9只'), (2, 1, 9, '2026-01-05', '火热', 22, '鸬鹚与红嘴鸥混群'), (3, 3, 1, '2026-01-20', '平稳', 8, '小天鹅数量稳步回升'), (4, 4, 6, '2026-02-10', '冷淡', 3, '春迁未始记录稀少'), (5, 5, 11, '2026-10-18', '火热', 26, '东方白鹳南迁先头部队'), (6, 6, 4, '2026-07-02', '平稳', 11, '林鸟繁殖季'), (7, 8, 16, '2026-02-25', '平稳', 6, '黑脸琵鹭温州首记录'), (8, 9, 10, '2026-05-30', '冷淡', 4, '夏季淡季');
INSERT INTO "约伴局表" VALUES (1, 1, 1, '2023-11-18', 10, 0.00, '已结束'), (2, 3, 2, '2024-01-20', 8, 50.00, '已结束'), (3, 9, 3, '2024-02-17', 12, 0.00, '已结束'), (4, 6, 6, '2024-07-06', 6, 80.00, '已取消'), (5, 2, 4, '2025-04-12', 10, 30.00, '已结束'), (6, 11, 5, '2025-11-15', 12, 40.00, '已结束'), (7, 9, 2, '2026-01-24', 8, 50.00, '已成团'), (8, 14, 10, '2026-04-11', 15, 0.00, '已结束'), (9, 1, 6, '2026-07-18', 6, 60.00, '招募中'), (10, 3, 2, '2026-11-28', 8, 50.00, '招募中');
INSERT INTO "约伴报名表" VALUES (1, 1, 2, '2023-11-02', 1, '已通过'), (2, 1, 3, '2023-11-03', 2, '已通过'), (3, 1, 9, '2023-11-05', 3, '已退出'), (4, 2, 1, '2024-01-04', 1, '已通过'), (5, 2, 5, '2024-01-06', 2, '已通过'), (6, 3, 4, '2024-02-02', 1, '已通过'), (7, 3, 6, '2024-02-03', 2, '已通过'), (8, 3, 13, '2024-02-05', 3, '已退出'), (9, 5, 7, '2025-03-28', 1, '已通过'), (10, 5, 12, '2025-03-30', 2, '已通过'), (11, 6, 8, '2025-10-25', 1, '已通过'), (12, 6, 15, '2025-10-26', 2, '已报名'), (13, 7, 2, '2026-01-08', 1, '已通过'), (14, 7, 16, '2026-01-09', 2, '已报名');
INSERT INTO "装备表" VALUES (1, 1, '施华洛世奇95单筒', '光学', 32000.00), (2, 2, '富士8x42双筒', '光学', 2680.00), (3, 3, '蔡司8x32双筒', '光学', 4500.00), (4, 9, '索尼A7M4加200600镜头', '摄影', 21000.00), (5, 6, '佳能R7加100400镜头', '摄影', 13500.00), (6, 11, '尼康8x30双筒', '光学', 1980.00), (7, 5, '折叠伪装帐篷', '户外', 760.00), (8, 14, '防水观鸟手套', '户外', 180.00), (9, 3, '指向性录音话筒', '摄影', 3200.00), (10, 10, '博冠鸿鹄双筒', '光学', 860.00);
INSERT INTO "装备借用表" VALUES (1, 2, 7, '2024-03-09', '2024-03-16', 200.00, '已归还'), (2, 1, 5, '2024-11-10', '2024-11-17', 500.00, '已归还'), (3, 3, 8, '2025-01-18', '2025-01-25', 300.00, '已归还'), (4, 4, 12, '2025-04-12', '2025-04-19', 400.00, '已归还'), (5, 7, 13, '2025-09-20', NULL, 100.00, '逾期未还'), (6, 6, 14, '2026-02-14', '2026-02-21', 200.00, '已归还'), (7, 9, 10, '2026-03-07', NULL, 300.00, '借用中'), (8, 5, 4, '2026-05-16', '2026-05-23', 300.00, '已归还'), (9, 2, 15, '2026-10-24', NULL, 200.00, '借用中');
INSERT INTO "帖子表" VALUES (1, 1, '北仑河口黑脸琵鹭越冬播报', '鸟讯', '2025-12-02', 86), (2, 3, '单筒选购避坑指南', '器材心得', '2024-03-15', 132), (3, 2, '西溪湿地冬季观鸟路线', '路线攻略', '2024-12-08', 95), (4, 9, '拍鸟入门参数设置', '器材心得', '2025-04-22', 210), (5, 7, '第一次观鸟需要准备什么', '新手提问', '2024-09-01', 38), (6, 6, '天目山夏季林鸟鸟讯', '鸟讯', '2025-07-15', 54), (7, 11, '杭州湾猛禽过境观测点', '路线攻略', '2025-10-20', 118), (8, 5, '新手提问双筒倍率怎么选', '新手提问', '2025-02-14', 26), (9, 10, '九峰山翠鸟巢位观察', '鸟讯', '2026-05-02', 47), (10, 4, '霉雨季镜头防潮心得', '器材心得', '2026-06-11', 89), (11, 13, '温州江心屿滩涂首探', '鸟讯', '2026-02-27', 31), (12, 16, '小白求带台州周边约伴', '新手提问', '2026-04-10', 19), (13, 1, '冬勘下渚湖水位提示', '鸟讯', '2026-01-08', 63), (14, 12, '新手提问记录本怎么记', '新手提问', '2026-03-16', 22);
INSERT INTO "评论表" VALUES (1, 1, 9, '2025-12-02', 12, '周末组队去看，蹲点东堤'), (2, 2, 6, '2024-03-16', 8, '同款口径用了五年'), (3, 3, 7, '2024-12-09', 5, '收藏了，下周就去'), (4, 4, 5, '2025-04-23', 21, '快门优先二千分之一秒起步'), (5, 5, 2, '2024-09-02', 9, '八倍就够了，轻便第一'), (6, 6, 10, '2025-07-16', 6, '上周末在步道见到红头长尾山雀'), (7, 7, 15, '2025-10-21', 4, '求拼车'), (8, 8, 11, '2025-02-15', 7, '口径大一些更亮'), (9, 9, 14, '2026-05-03', 15, '巢位别公开，保护优先'), (10, 10, 3, '2026-06-12', 10, '防潮箱必备'), (11, 11, 13, '2026-02-28', 3, '潮汐表已发你'), (12, 12, 1, '2026-04-11', 5, '四月的下渚湖适合练手'), (13, 13, 12, '2026-01-09', 6, '水位低走南线'), (14, 14, 4, '2026-03-17', 2, '日期地点天气三要素');
INSERT INTO "关注表" VALUES (1, 2, 1, '2022-06-01', 156), (2, 5, 1, '2023-04-10', 88), (3, 5, 3, '2023-04-12', 64), (4, 7, 2, '2023-10-02', 41), (5, 12, 9, '2025-05-01', 33), (6, 13, 3, '2025-08-01', 27), (7, 14, 9, '2025-11-01', 22), (8, 15, 11, '2026-02-01', 18), (9, 16, 1, '2026-04-09', 12), (10, 8, 4, '2024-03-01', 36), (11, 10, 6, '2024-09-01', 29), (12, 4, 1, '2023-02-01', 102);
INSERT INTO "活动表" VALUES (1, '爱鸟周公益导赏', '2023-04-15', '杭州', '西溪湿地管理局', 40, 38, '已举办'), (2, '秋季猛禽观测节', '2023-10-28', '杭州', '观鸟会', 60, 52, '已举办'), (3, '湿地水鸟普查志愿行动', '2024-01-13', '宁波', '市自然资源和规划局', 30, 30, '已举办'), (4, '新鸟友训练营第一期', '2024-05-25', '杭州', '观鸟会', 25, 22, '已举办'), (5, '世界候鸟日主题展', '2025-05-10', '绍兴', '镜湖管委会', 100, 87, '已举办'), (6, '新鸟友训练营第二期', '2025-05-17', '杭州', '观鸟会', 25, 0, '已取消'), (7, '爱鸟周公益导赏', '2026-04-18', '杭州', '西溪湿地管理局', 40, 40, '已满员'), (8, '滩涂清洁与鸟调联合行动', '2026-11-07', '宁波', '观鸟会', 30, 0, '报名中');
INSERT INTO "活动报名表" VALUES (1, 1, 2, '2023-04-01', 1, '已签到'), (2, 1, 9, '2023-04-02', 2, '已签到'), (3, 2, 3, '2023-10-10', 1, '已签到'), (4, 3, 11, '2023-12-28', 1, '已签到'), (5, 4, 7, '2024-05-06', 1, '已签到'), (6, 4, 8, '2024-05-07', 2, '未到场'), (7, 5, 4, '2025-04-20', 1, '已签到'), (8, 6, 14, '2025-04-25', 1, '已取消'), (9, 7, 12, '2026-03-25', 1, '已报名'), (10, 7, 13, '2026-03-26', 2, '已报名'), (11, 7, 15, '2026-03-28', 3, '已报名'), (12, 8, 16, '2026-10-20', 1, '已报名');
INSERT INTO "徽章获得表" VALUES (1, 1, '百种达成', 200, '2023-12-20'), (2, 1, '湿地守护者', 150, '2024-11-30'), (3, 3, '猛禽猎人', 180, '2024-10-18'), (4, 2, '年度记录王', 300, '2024-12-31'), (5, 9, '晨鸟之星', 120, '2025-01-15'), (6, 6, '百种达成', 200, '2025-11-02'), (7, 11, '湿地守护者', 150, '2025-12-19'), (8, 4, '晨鸟之星', 120, '2026-01-12'), (9, 3, '年度记录王', 300, '2025-12-31'), (10, 2, '百种达成', 200, '2026-03-05');
