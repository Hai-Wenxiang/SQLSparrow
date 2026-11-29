-- SQLSparrow schema s0436 · 领域=社交 · naming=mixed · comments=no
-- 子域=游戏公会运营
-- >>> DDL
CREATE TABLE "公会表" (
    guild_id INTEGER PRIMARY KEY,
    guild_name TEXT NOT NULL,
    server_name TEXT NOT NULL,
    faction TEXT NOT NULL,
    founded_date TEXT NOT NULL,
    member_cap INTEGER NOT NULL,
    guild_level INTEGER NOT NULL
);
CREATE TABLE "玩家表" (
    player_id INTEGER PRIMARY KEY,
    player_name TEXT NOT NULL,
    class_prof TEXT NOT NULL,
    main_server TEXT NOT NULL,
    player_level INTEGER NOT NULL,
    gear_score INTEGER NOT NULL,
    join_game_date TEXT NOT NULL
);
CREATE TABLE "公会成员表" (
    member_id INTEGER PRIMARY KEY,
    guild_id INTEGER NOT NULL REFERENCES "公会表"(guild_id),
    player_id INTEGER NOT NULL REFERENCES "玩家表"(player_id),
    join_guild_date TEXT NOT NULL,
    rank_title TEXT NOT NULL,
    weekly_activity INTEGER NOT NULL,
    exit_date TEXT
);
CREATE TABLE "副本活动表" (
    event_id INTEGER PRIMARY KEY,
    guild_id INTEGER NOT NULL REFERENCES "公会表"(guild_id),
    dungeon_name TEXT NOT NULL,
    event_date TEXT NOT NULL,
    difficulty TEXT NOT NULL,
    duration_min INTEGER NOT NULL,
    loot_slots INTEGER NOT NULL
);
CREATE TABLE "活动报名表" (
    signup_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES "副本活动表"(event_id),
    member_id INTEGER NOT NULL REFERENCES "公会成员表"(member_id),
    signup_time TEXT NOT NULL,
    spec_role TEXT NOT NULL,
    signup_status TEXT NOT NULL
);
CREATE TABLE "DKP流水表" (
    ledger_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES "公会成员表"(member_id),
    change_type TEXT NOT NULL,
    points_change INTEGER NOT NULL,
    record_date TEXT NOT NULL,
    remark TEXT NOT NULL
);
CREATE TABLE "装备掉落表" (
    drop_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES "副本活动表"(event_id),
    item_name TEXT NOT NULL,
    item_quality TEXT NOT NULL,
    drop_time TEXT NOT NULL,
    is_reserved INTEGER NOT NULL
);
CREATE TABLE "装备分配表" (
    assign_id INTEGER PRIMARY KEY,
    drop_id INTEGER NOT NULL REFERENCES "装备掉落表"(drop_id),
    member_id INTEGER NOT NULL REFERENCES "公会成员表"(member_id),
    assign_method TEXT NOT NULL,
    dkp_cost INTEGER NOT NULL,
    assign_status TEXT NOT NULL
);
CREATE TABLE "公会仓库表" (
    bank_id INTEGER PRIMARY KEY,
    guild_id INTEGER NOT NULL REFERENCES "公会表"(guild_id),
    item_name TEXT NOT NULL,
    item_type TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unit_value REAL NOT NULL
);
CREATE TABLE "仓库领用表" (
    withdraw_id INTEGER PRIMARY KEY,
    bank_id INTEGER NOT NULL REFERENCES "公会仓库表"(bank_id),
    member_id INTEGER NOT NULL REFERENCES "公会成员表"(member_id),
    quantity INTEGER NOT NULL,
    request_date TEXT NOT NULL,
    approval_status TEXT NOT NULL
);
CREATE TABLE "公会赛事表" (
    tournament_id INTEGER PRIMARY KEY,
    guild_id INTEGER NOT NULL REFERENCES "公会表"(guild_id),
    tournament_name TEXT NOT NULL,
    arena_type TEXT NOT NULL,
    start_date TEXT NOT NULL,
    final_rank INTEGER NOT NULL,
    prize_pool REAL NOT NULL
);
CREATE TABLE "赛事奖励表" (
    reward_id INTEGER PRIMARY KEY,
    tournament_id INTEGER NOT NULL REFERENCES "公会赛事表"(tournament_id),
    member_id INTEGER NOT NULL REFERENCES "公会成员表"(member_id),
    reward_type TEXT NOT NULL,
    reward_value REAL NOT NULL,
    grant_status TEXT NOT NULL,
    reward_remark TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "公会表" VALUES (1, '暮光之刃', '艾泽拉斯-雷霆之矛', '部落', '2022-01-15', 200, 25), (2, '星辉远征军', '艾泽拉斯-雷霆之矛', '联盟', '2022-03-22', 180, 23), (3, '暗影议会在行动', '艾泽拉斯-风行者', '部落', '2022-06-30', 150, 21), (4, '银松森林猎人协会', '艾泽拉斯-风行者', '联盟', '2023-02-14', 120, 19), (5, '龙眠神殿守夜人', '艾泽拉斯-雷霆之矛', '部落', '2023-08-08', 200, 24), (6, '深海歌姬后援会', '艾泽拉斯-风行者', '部落', '2024-05-19', 100, 17);
INSERT INTO "玩家表" VALUES (1, '血色残阳', '战士', '雷霆之矛', 80, 612, '2021-03-05'), (2, '月下独酌猫', '法师', '雷霆之矛', 80, 598, '2021-05-17'), (3, '风语者岚', '圣骑士', '风行者', 80, 605, '2021-07-22'), (4, '一箭穿云魂', '猎人', '雷霆之矛', 80, 587, '2021-09-30'), (5, '深水潜行鲨', '盗贼', '风行者', 80, 570, '2022-01-12'), (6, '圣光WR萌新', '圣骑士', '雷霆之矛', 80, 556, '2022-04-25'), (7, '咸鱼不翻萨满', '萨满', '风行者', 80, 543, '2022-08-08'), (8, '暗影之拥法', '法师', '雷霆之矛', 80, 594, '2022-11-19'), (9, '铁壁铜墙坦', '死亡骑士', '风行者', 80, 561, '2023-02-03'), (10, '治愈之泉德', '德鲁伊', '雷霆之矛', 80, 579, '2023-05-27'), (11, '火法不当人', '法师', '风行者', 80, 588, '2023-10-14'), (12, '狂暴战魂斩', '战士', '雷霆之矛', 80, 601, '2024-03-08'), (13, '灵能唱诗班', '牧师', '风行者', 80, 565, '2024-09-21'), (14, '影月游侠火', '猎人', '雷霆之矛', 80, 572, '2025-04-02');
INSERT INTO "公会成员表" VALUES (1, 1, 1, '2022-01-15', '会长', 95, NULL), (2, 1, 2, '2022-01-20', '副会长', 90, NULL), (3, 1, 4, '2022-02-06', '官员', 82, NULL), (4, 1, 8, '2022-11-25', '精英', 76, NULL), (5, 1, 12, '2024-03-15', '普通成员', 65, NULL), (6, 1, 14, '2025-04-10', '普通成员', 58, NULL), (7, 2, 3, '2022-03-25', '会长', 92, NULL), (8, 2, 5, '2022-04-18', '官员', 71, NULL), (9, 2, 11, '2023-10-20', '精英', 68, NULL), (10, 3, 7, '2022-07-02', '会长', 88, NULL), (11, 3, 9, '2023-02-10', '官员', 74, NULL), (12, 3, 13, '2024-09-28', '普通成员', 55, NULL), (13, 4, 6, '2023-02-20', '会长', 80, NULL), (14, 5, 10, '2023-08-12', '副会长', 85, NULL), (15, 2, 6, '2022-05-10', '普通成员', 45, '2023-01-12'), (16, 3, 10, '2023-06-30', '试炼成员', 40, '2023-08-05');
INSERT INTO "副本活动表" VALUES (1, 1, '永茂林海', '2022-05-14', '史诗', 210, 5), (2, 1, '黑翼血环', '2022-07-23', '英雄', 180, 4), (3, 2, '风暴要塞', '2022-08-20', '史诗', 195, 5), (4, 1, '奥金顿墓穴', '2023-01-14', '普通', 120, 3), (5, 3, '毒蛇神殿', '2023-04-15', '史诗', 225, 5), (6, 5, '黑曜石圣殿', '2023-11-11', '英雄', 165, 4), (7, 2, '太阳之井高地', '2024-02-03', '史诗', 240, 6), (8, 1, '永茂林海', '2024-06-15', '史诗', 200, 5), (9, 3, '冰冠堡垒', '2025-01-18', '英雄', 230, 6), (10, 5, '巨龙之魂', '2025-08-23', '英雄', 175, 4), (11, 1, '尼奥罗萨觉醒之城', '2026-03-21', '史诗', 235, 6);
INSERT INTO "活动报名表" VALUES (1, 1, 1, '2022-05-10 19:12', '坦克', '出席'), (2, 1, 2, '2022-05-10 19:30', '治疗', '出席'), (3, 1, 3, '2022-05-11 20:05', '输出', '缺席'), (4, 1, 4, '2022-05-12 08:40', '输出', '出席'), (5, 2, 1, '2022-07-20 18:02', '坦克', '出席'), (6, 2, 2, '2022-07-21 21:15', '治疗', '出席'), (7, 2, 4, '2022-07-22 12:30', '输出', '候补'), (8, 3, 7, '2022-08-17 17:48', '治疗', '出席'), (9, 3, 8, '2022-08-18 10:22', '输出', '出席'), (10, 3, 9, '2022-08-18 15:36', '输出', '缺席'), (11, 5, 10, '2023-04-12 09:10', '坦克', '出席'), (12, 5, 11, '2023-04-13 14:25', '治疗', '出席'), (13, 5, 12, '2023-04-14 20:18', '输出', '候补'), (14, 6, 14, '2023-11-08 19:44', '治疗', '出席'), (15, 7, 7, '2024-01-30 08:35', '治疗', '出席'), (16, 7, 8, '2024-01-31 11:50', '输出', '出席'), (17, 9, 10, '2025-01-15 16:08', '坦克', '出席'), (18, 9, 12, '2025-01-16 09:26', '输出', '报名中'), (19, 11, 1, '2026-03-18 19:05', '坦克', '出席'), (20, 11, 2, '2026-03-18 20:12', '治疗', '出席');
INSERT INTO "DKP流水表" VALUES (1, 1, '出席奖励', 20, '2022-05-14', '永茂林海全勤'), (2, 2, '出席奖励', 20, '2022-05-14', '永茂林海全勤'), (3, 3, '缺席扣除', -5, '2022-05-14', '未请假缺席'), (4, 1, '击杀奖励', 15, '2022-07-23', '黑翼血环首杀'), (5, 1, '装备扣除', -40, '2022-07-23', '竞得黑龙统帅战盔'), (6, 7, '出席奖励', 18, '2022-08-20', '风暴要塞出席'), (7, 8, '装备扣除', -35, '2022-08-20', '竞得凤凰之翼法杖'), (8, 10, '击杀奖励', 12, '2023-04-15', '毒蛇神殿推进'), (9, 11, '出席奖励', 20, '2023-04-15', '毒蛇神殿全勤'), (10, 1, '惩罚扣除', -10, '2024-06-15', '开怪失误团队通报'), (11, 12, '出席奖励', 20, '2024-06-15', '永茂林海全勤'), (12, 5, '击杀奖励', 15, '2024-02-03', '基尔加丹首杀'), (13, 8, '装备扣除', -45, '2024-02-03', '竞得日炙法杖'), (14, 10, '出席奖励', 20, '2025-01-18', '冰冠堡垒全勤'), (15, 14, '奖励调整', 10, '2023-11-11', '黑曜石圣殿救场补位'), (16, 2, '惩罚扣除', -8, '2025-03-01', '活动迟到'), (17, 1, '出席奖励', 20, '2026-03-21', '尼奥罗萨全勤'), (18, 2, '出席奖励', 20, '2026-03-21', '尼奥罗萨全勤');
INSERT INTO "装备掉落表" VALUES (1, 1, '荒野追猎者胸甲', '史诗', '2022-05-14 20:15', 0), (2, 2, '黑龙统帅战盔', '传说', '2022-07-23 21:40', 1), (3, 3, '凤凰之翼法杖', '传说', '2022-08-20 22:05', 1), (4, 5, '深渊滑翔者之靴', '史诗', '2023-04-15 21:20', 0), (5, 5, '毒蛇守卫护腕', '精良', '2023-04-15 19:50', 0), (6, 7, '日炙法杖', '传说', '2024-02-03 23:10', 1), (7, 7, '太阳尘胸甲', '史诗', '2024-02-03 22:00', 0), (8, 9, '冷冽寒冬号角', '史诗', '2025-01-18 21:35', 0), (9, 8, '林海守望者手套', '精良', '2024-06-15 20:25', 0), (10, 10, '巨龙之魂碎片', '精良', '2025-08-23 21:10', 0), (11, 11, '虚空吞噬者护腿', '史诗', '2026-03-21 21:55', 0);
INSERT INTO "装备分配表" VALUES (1, 1, 4, '需求ROLL', 0, '已分配'), (2, 2, 1, 'DKP竞价', 40, '已分配'), (3, 3, 8, 'DKP竞价', 35, '已分配'), (4, 4, 11, '需求ROLL', 0, '已分配'), (5, 5, 9, '会长指定', 0, '已分配'), (6, 6, 8, 'DKP竞价', 45, '已分配'), (7, 7, 9, '需求ROLL', 0, '已分配'), (8, 8, 10, 'DKP竞价', 30, '已分配'), (9, 9, 3, '需求ROLL', 0, '待领取'), (10, 10, 14, '会长指定', 0, '已流拍'), (11, 11, 2, 'DKP竞价', 25, '已分配');
INSERT INTO "公会仓库表" VALUES (1, 1, '泰坦合剂', '消耗品', 86, 120.00), (2, 1, '龙鳞制皮材料', '材料', 220, 15.00), (3, 1, '公会金币', '金币', 128000, 1.00), (4, 2, '星辉徽记装备箱', '装备', 6, 800.00), (5, 2, '附魔尘材料包', '材料', 340, 8.00), (6, 3, '暗影抗性药水', '消耗品', 65, 45.00), (7, 5, '龙肉盛宴食材', '消耗品', 120, 18.00), (8, 5, '熔铸护甲片', '材料', 150, 22.00);
INSERT INTO "仓库领用表" VALUES (1, 1, 2, 10, '2022-06-01', '已发放'), (2, 2, 3, 30, '2022-07-10', '已发放'), (3, 3, 1, 5000, '2022-08-15', '已发放'), (4, 6, 11, 5, '2023-05-01', '已拒绝'), (5, 1, 5, 8, '2024-06-20', '待审批'), (6, 7, 14, 12, '2023-12-05', '已发放'), (7, 2, 4, 20, '2024-03-08', '已发放'), (8, 4, 8, 2, '2024-02-10', '待审批');
INSERT INTO "公会赛事表" VALUES (1, 1, '暮色竞技场3V3联赛', '3V3', '2023-04-08', 3, 5000.00), (2, 2, '跨服公会战场PVP周赛', '团队竞技', '2023-09-16', 5, 3000.00), (3, 3, '暗影狩猎限时挑战赛', 'PVE竞速', '2024-05-11', 2, 8000.00), (4, 1, '全服公会夺旗邀请赛', '夺旗战场', '2024-10-19', 1, 12000.00), (5, 5, '龙魂团队竞速赛', 'PVE竞速', '2025-06-14', 4, 6000.00), (6, 2, '星海竞技场大师赛', '3V3', '2025-11-08', 2, 9000.00), (7, 1, '雷霆之矛春季公会邀请赛', '3V3', '2026-04-11', 2, 7000.00);
INSERT INTO "赛事奖励表" VALUES (1, 1, 1, '金币', 1200.00, '已发放', '季军奖金'), (2, 1, 2, '金币', 1200.00, '已发放', '季军奖金'), (3, 1, 3, '金币', 800.00, '已发放', '参赛津贴'), (4, 4, 4, '装备箱', 1.00, '已发放', '冠军奖励'), (5, 4, 1, '称号', 1.00, '已发放', '称号：夺旗王者'), (6, 3, 11, '坐骑', 1.00, '已发放', '坐骑：暗影豹'), (7, 6, 7, '装备箱', 1.00, '待发放', '亚军奖励'), (8, 6, 8, '金币', 1500.00, '待发放', '亚军奖金'), (9, 5, 14, '金币', 900.00, '已发放', '第四名奖金'), (10, 2, 9, '金币', 600.00, '已折算', '金币折算公会仓库'), (11, 7, 1, '金币', 2000.00, '已发放', '亚军奖金'), (12, 7, 2, '金币', 1500.00, '已发放', '参赛津贴');
