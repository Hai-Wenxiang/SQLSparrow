-- SQLSparrow schema s0276 · 领域=社交 · naming=mixed · comments=no
-- 业务子域：剧本杀组局拼场（剧本库/门店/组局发起/玩家报名与候补）
-- >>> DDL
CREATE TABLE "玩家表" (
    player_id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    city TEXT NOT NULL,
    level TEXT NOT NULL,
    join_date TEXT NOT NULL,
    total_games INTEGER NOT NULL
);
CREATE TABLE "剧本表" (
    script_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    theme TEXT NOT NULL,
    players_min INTEGER NOT NULL,
    players_max INTEGER NOT NULL,
    duration_minutes INTEGER NOT NULL,
    difficulty INTEGER NOT NULL
);
CREATE TABLE "门店表" (
    store_id INTEGER PRIMARY KEY,
    store_name TEXT NOT NULL,
    city TEXT NOT NULL,
    room_count INTEGER NOT NULL,
    avg_rating REAL NOT NULL
);
CREATE TABLE "组局表" (
    game_id INTEGER PRIMARY KEY,
    script_id INTEGER NOT NULL REFERENCES "剧本表"(script_id),
    store_id INTEGER NOT NULL REFERENCES "门店表"(store_id),
    host_id INTEGER NOT NULL REFERENCES "玩家表"(player_id),
    game_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    need_players INTEGER NOT NULL,
    joined_players INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "报名表" (
    signup_id INTEGER PRIMARY KEY,
    game_id INTEGER NOT NULL REFERENCES "组局表"(game_id),
    player_id INTEGER NOT NULL REFERENCES "玩家表"(player_id),
    signup_seq INTEGER NOT NULL,
    signup_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "玩家表" VALUES (1, '夜航西飞', '上海', '资深', '2022-04-15', 28), (2, '推理控小鹿', '上海', '资深', '2022-06-20', 35), (3, '阿柴很忙', '杭州', '进阶', '2022-08-11', 17), (4, '月亮邮递员', '杭州', '进阶', '2022-11-03', 22), (5, '糖霜饼干', '上海', '入门', '2023-01-26', 9), (6, '一本正经', '南京', '进阶', '2023-03-18', 14), (7, '深海不打烊', '上海', '资深', '2023-05-29', 26), (8, '柚见柠檬', '杭州', '入门', '2023-07-14', 6), (9, 'Cryptic', '南京', '进阶', '2023-10-08', 13), (10, '不柑示弱', '杭州', '进阶', '2024-01-19', 11), (11, '莉莉安', '上海', '入门', '2024-04-27', 4), (12, '临江仙客', '南京', '进阶', '2024-08-16', 15);
INSERT INTO "剧本表" VALUES (1, '年轮', '情感', 4, 6, 240, 2), (2, '雾起南京', '推理', 5, 7, 300, 4), (3, '回廊亭谜案', '推理', 6, 6, 300, 4), (4, '宝莲灯', '欢乐', 4, 6, 210, 1), (5, '银河铁道之夜', '机制', 5, 7, 270, 3), (6, '舍离', '恐怖', 5, 6, 240, 3), (7, '像雾像雨又像风', '情感', 5, 7, 260, 2), (8, '山猪精的幸福生活', '欢乐', 4, 7, 200, 1), (9, '消失的乘客', '推理', 5, 8, 280, 4), (10, '末日图书馆', '机制', 4, 6, 250, 3);
INSERT INTO "门店表" VALUES (1, '谜雾侦探社·人民广场店', '上海', 6, 4.8), (2, '第七现象·武林店', '杭州', 5, 4.6), (3, '惊悚盒子·湖滨店', '杭州', 4, 4.3), (4, '百味拼图剧场', '南京', 7, 4.5), (5, '橙子剧本社·仙林店', '南京', 5, 4.2), (6, '纸月坞·静安店', '上海', 6, 4.7);
INSERT INTO "组局表" VALUES (1, 2, 1, 1, '2023-09-16', '19:30', 6, 5, '已结束'), (2, 3, 3, 3, '2023-12-24', '19:00', 6, 1, '已取消'), (3, 4, 1, 4, '2024-03-08', '18:30', 5, 4, '已结束'), (4, 5, 4, 5, '2024-06-22', '14:00', 7, 5, '已结束'), (5, 7, 2, 7, '2025-02-14', '19:00', 6, 4, '已结束'), (6, 10, 4, 10, '2026-01-17', '18:30', 6, 3, '组局中');
INSERT INTO "报名表" VALUES (1, 1, 2, 1, '2023-09-01', '已通过'), (2, 1, 3, 2, '2023-09-03', '已通过'), (3, 1, 4, 3, '2023-09-05', '已通过'), (4, 1, 5, 4, '2023-09-08', '已通过'), (5, 2, 10, 1, '2023-12-05', '已退出'), (6, 2, 11, 2, '2023-12-08', '已退出'), (7, 3, 1, 1, '2024-02-25', '已通过'), (8, 3, 5, 2, '2024-02-28', '已通过'), (9, 3, 9, 3, '2024-03-03', '已通过'), (10, 4, 2, 1, '2024-06-10', '已通过'), (11, 4, 6, 2, '2024-06-12', '已通过'), (12, 4, 8, 3, '2024-06-15', '已通过'), (13, 4, 10, 4, '2024-06-18', '已通过'), (14, 5, 5, 1, '2025-01-20', '已通过'), (15, 5, 8, 2, '2025-01-25', '已通过'), (16, 5, 12, 3, '2025-02-01', '已通过'), (17, 6, 3, 1, '2026-01-02', '已通过'), (18, 6, 7, 2, '2026-01-05', '已通过'), (19, 6, 6, 3, '2026-01-08', '候补'), (20, 6, 9, 4, '2026-01-10', '候补');
