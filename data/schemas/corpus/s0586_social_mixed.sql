-- SQLSparrow schema s0586 · 领域=社交 · naming=mixed · comments=no
-- 子域：同城兴趣活动平台
-- >>> DDL
CREATE TABLE "用户表" (
    user_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    gender TEXT NOT NULL,
    city TEXT NOT NULL,
    join_date TEXT NOT NULL,
    credit_score INTEGER NOT NULL
);
CREATE TABLE "兴趣圈子表" (
    circle_id INTEGER PRIMARY KEY,
    circle_name TEXT NOT NULL,
    category TEXT NOT NULL,
    member_count INTEGER NOT NULL,
    creator_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    create_date TEXT NOT NULL,
    circle_status TEXT NOT NULL
);
CREATE TABLE "场地表" (
    venue_id INTEGER PRIMARY KEY,
    venue_name TEXT NOT NULL,
    district TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    hourly_price REAL NOT NULL
);
CREATE TABLE "活动表" (
    activity_id INTEGER PRIMARY KEY,
    circle_id INTEGER NOT NULL REFERENCES "兴趣圈子表"(circle_id),
    venue_id INTEGER NOT NULL REFERENCES "场地表"(venue_id),
    title TEXT NOT NULL,
    activity_date TEXT NOT NULL,
    fee REAL NOT NULL,
    quota INTEGER NOT NULL,
    activity_status TEXT NOT NULL
);
CREATE TABLE "报名表" (
    signup_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "活动表"(activity_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    signup_date TEXT NOT NULL,
    pay_status TEXT NOT NULL,
    checkin_status TEXT NOT NULL
);
CREATE TABLE "活动评价表" (
    review_id INTEGER PRIMARY KEY,
    activity_id INTEGER NOT NULL REFERENCES "活动表"(activity_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    rating REAL NOT NULL,
    review_date TEXT NOT NULL,
    review_text TEXT NOT NULL
);
CREATE TABLE "帖子表" (
    post_id INTEGER PRIMARY KEY,
    circle_id INTEGER NOT NULL REFERENCES "兴趣圈子表"(circle_id),
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    title TEXT NOT NULL,
    post_date TEXT NOT NULL,
    like_count INTEGER NOT NULL,
    reply_count INTEGER NOT NULL
);
CREATE TABLE "勋章表" (
    badge_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES "用户表"(user_id),
    badge_name TEXT NOT NULL,
    grant_date TEXT NOT NULL,
    badge_level TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "用户表" VALUES (1, '山顶看日出', '女', '杭州', '2022-03-15', 96), (2, '老金爱徒步', '男', '杭州', '2022-04-22', 88), (3, '胶片少女Kiko', '女', '上海', '2022-08-10', 92), (4, '桌游小魔王', '男', '南京', '2022-11-05', 85), (5, '风一样的阿岚', '女', '杭州', '2023-02-18', 90), (6, '骑行大叔陈', '男', '苏州', '2023-05-30', 82), (7, '读书会常客苏', '女', '杭州', '2023-09-12', 94), (8, '羽毛球菜小琪', '女', '上海', '2024-01-25', 87), (9, '深夜食堂阿福', '男', '杭州', '2024-06-08', 78), (10, '菲菲爱摄影', '女', '宁波', '2024-10-19', 91), (11, '露营新手大鹏', '男', '杭州', '2025-04-02', 80), (12, '薄荷味的猫', '女', '苏州', '2025-09-27', 89);
INSERT INTO "兴趣圈子表" VALUES (1, '周末远足社', '徒步', 156, 2, '2022-05-06', '活跃'), (2, '光影俱乐部', '摄影', 203, 3, '2022-09-18', '活跃'), (3, '六角桌游局', '桌游', 98, 4, '2022-12-01', '活跃'), (4, '钱塘夜跑团', '夜跑', 187, 5, '2023-03-08', '活跃'), (5, '西湖读书会', '读书会', 134, 7, '2023-10-15', '活跃'), (6, '环太湖骑行队', '骑行', 76, 6, '2023-06-20', '沉寂'), (7, '羽毛球场约战群', '羽毛球', 112, 8, '2024-02-14', '活跃'), (8, '星空露营社', '露营', 89, 11, '2025-05-01', '已解散');
INSERT INTO "场地表" VALUES (1, '北山露营地', '西湖区', 120, 60.0), (2, '光影摄影棚滨江店', '滨江区', 35, 180.0), (3, '六角桌游馆武林店', '拱墅区', 40, 25.0), (4, '江畔跑道驿站', '滨江区', 200, 0.0), (5, '曙光路城市书房', '拱墅区', 50, 15.0), (6, '太湖畔骑行驿站', '吴中区', 80, 20.0), (7, '活力羽毛球馆浦东店', '浦东新区', 12, 45.0), (8, '青山湖营地', '临安区', 150, 80.0);
INSERT INTO "活动表" VALUES (1, 1, 1, '径山古道12公里徒步', '2022-10-15', 68.00, 30, '已结束'), (2, 2, 2, '人像布光实操课', '2022-12-03', 128.00, 20, '已结束'), (3, 4, 4, '钱塘江10公里夜跑', '2023-04-22', 0.00, 100, '已结束'), (4, 5, 5, '《百年孤独》共读夜', '2023-11-18', 25.00, 40, '已结束'), (5, 3, 3, '阿瓦隆争霸赛', '2024-03-09', 45.00, 32, '已结束'), (6, 6, 6, '环太湖60公里骑行', '2024-05-25', 88.00, 45, '已取消'), (7, 7, 7, '羽毛球双打积分赛', '2024-08-17', 55.00, 24, '已结束'), (8, 2, 2, '河坊街城市扫街活动', '2025-04-12', 58.00, 18, '已结束'), (9, 8, 8, '星空露营初体验', '2025-06-14', 158.00, 40, '已成团'), (10, 1, 1, '鸬鸟山赏秋徒步', '2025-10-18', 75.00, 35, '已结束'), (11, 4, 4, '跨年灯光跑', '2026-01-01', 0.00, 120, '报名中'), (12, 5, 5, '春日诗歌分享会', '2026-03-21', 30.00, 36, '报名中');
INSERT INTO "报名表" VALUES (1, 1, 1, '2022-09-20', '已支付', '已签到'), (2, 1, 2, '2022-09-21', '已支付', '已签到'), (3, 1, 5, '2022-09-25', '已退款', '缺席'), (4, 2, 3, '2022-11-10', '已支付', '已签到'), (5, 2, 10, '2022-11-15', '已支付', '已签到'), (6, 3, 5, '2023-03-30', '已支付', '已签到'), (7, 3, 1, '2023-04-01', '已支付', '缺席'), (8, 4, 7, '2023-10-20', '已支付', '已签到'), (9, 4, 12, '2023-11-01', '已支付', '已签到'), (10, 5, 4, '2024-02-12', '已支付', '已签到'), (11, 7, 8, '2024-07-20', '已支付', '已签到'), (12, 7, 12, '2024-07-25', '已支付', '缺席'), (13, 8, 3, '2025-03-15', '已支付', '已签到'), (14, 8, 10, '2025-03-20', '待支付', '未签到'), (15, 9, 11, '2025-05-02', '已支付', '已签到'), (16, 11, 1, '2025-12-10', '已支付', '未签到');
INSERT INTO "活动评价表" VALUES (1, 1, 1, 4.8, '2022-10-16', '领队路线规划很专业，补给充足'), (2, 1, 2, 4.5, '2022-10-16', '强度适中，下山稍有拥堵'), (3, 2, 3, 4.9, '2022-12-04', '棚拍设备远超预期'), (4, 3, 5, 4.6, '2023-04-23', '夜跑氛围很燃，值得再来'), (5, 4, 7, 4.2, '2023-11-19', '场地稍显拥挤'), (6, 5, 4, 4.7, '2024-03-10', '桌游组织专业，下次还来'), (7, 8, 3, 4.4, '2025-04-13', '扫街路线经典，讲解略快'), (8, 10, 2, 4.9, '2025-10-19', '秋色绝美，组织有序');
INSERT INTO "帖子表" VALUES (1, 1, 2, '装备清单：轻量化徒步十件套', '2022-06-11', 156, 34), (2, 2, 3, '胶片冲扫店红黑榜', '2022-10-08', 213, 51), (3, 3, 4, '新手入坑桌游推荐TOP10', '2023-01-15', 98, 27), (4, 4, 5, '夜跑配速心得分享', '2023-04-02', 87, 19), (5, 5, 7, '年度书单分享', '2023-12-05', 132, 40), (6, 6, 6, '环太湖骑行攻略（住宿篇）', '2023-07-19', 65, 15), (7, 7, 8, '反手薄弱期怎么练', '2024-03-21', 76, 22), (8, 1, 11, '新人第一次拉练报告', '2025-07-08', 54, 12), (9, 8, 11, '营地装备避坑指南', '2025-05-20', 109, 31), (10, 2, 10, '城市扫街机位地图', '2025-03-02', 141, 38);
INSERT INTO "勋章表" VALUES (1, 1, '活动达人', '2023-01-10', '金'), (2, 2, '五星领队', '2023-03-15', '金'), (3, 3, '活动达人', '2023-06-01', '银'), (4, 4, '签到王', '2024-04-05', '银'), (5, 5, '活动达人', '2024-01-20', '金'), (6, 7, '五星领队', '2024-05-18', '银'), (7, 8, '签到王', '2024-10-02', '铜'), (8, 11, '新人之星', '2025-08-15', '铜');
