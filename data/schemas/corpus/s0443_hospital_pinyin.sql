-- SQLSparrow schema s0443 · 领域=医院 · naming=pinyin · comments=yes
-- 子域=中药饮片调剂与代煎配送
-- >>> DDL
CREATE TABLE hzb (
    hz_id INTEGER PRIMARY KEY,          -- 患者ID
    xm TEXT NOT NULL,                   -- 姓名
    xb TEXT NOT NULL,                   -- 性别 男/女
    nl INTEGER NOT NULL,                -- 年龄
    sjhm TEXT NOT NULL,                 -- 手机号
    jzkh TEXT NOT NULL                  -- 就诊卡号
);
CREATE TABLE ypb (
    yp_id INTEGER PRIMARY KEY,          -- 饮片ID
    ypmc TEXT NOT NULL,                 -- 饮片名称
    lb TEXT NOT NULL,                   -- 类别 根茎类/花叶类/果实类/菌藻类
    xw TEXT NOT NULL,                   -- 性味
    dx TEXT NOT NULL,                   -- 毒性 无毒/小毒/有毒
    kc INTEGER NOT NULL,                -- 库存克数
    dj REAL NOT NULL                    -- 单价（元/克）
);
CREATE TABLE cf (
    cf_id INTEGER PRIMARY KEY,          -- 处方ID
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id),   -- 患者ID
    kfys TEXT NOT NULL,                 -- 开方医生
    kfrq TEXT NOT NULL,                 -- 开方日期 YYYY-MM-DD
    js INTEGER NOT NULL,                -- 剂数
    jf TEXT NOT NULL,                   -- 煎法 自煎/代煎
    yz TEXT NOT NULL                    -- 医嘱
);
CREATE TABLE cfmx (
    mx_id INTEGER PRIMARY KEY,          -- 处方明细ID
    cf_id INTEGER NOT NULL REFERENCES cf(cf_id),   -- 处方ID
    yp_id INTEGER NOT NULL REFERENCES ypb(yp_id),   -- 饮片ID
    djks REAL NOT NULL,                 -- 单剂克数
    tsjf TEXT NOT NULL                  -- 特殊煎法 常规/先煎/后下/包煎/烊化/冲服
);
CREATE TABLE jyjb (
    jyj_id INTEGER PRIMARY KEY,         -- 煎药机ID
    xh TEXT NOT NULL,                   -- 设备型号
    gr INTEGER NOT NULL,                -- 锅容（升）
    zt TEXT NOT NULL,                   -- 设备状态 正常/维修中/停用
    zhxdrq TEXT NOT NULL                -- 最后消毒日期 YYYY-MM-DD
);
CREATE TABLE djphb (
    pc_id INTEGER PRIMARY KEY,          -- 代煎批次ID
    cf_id INTEGER NOT NULL REFERENCES cf(cf_id),   -- 处方ID
    jyj_id INTEGER NOT NULL REFERENCES jyjb(jyj_id),   -- 煎药机ID
    kssj TEXT NOT NULL,                 -- 开始时间 YYYY-MM-DD HH:MM
    wcsj TEXT,                          -- 完成时间 未完成为NULL
    jzzt TEXT NOT NULL                  -- 煎煮状态 待煎/煎煮中/已煎成/已配送
);
CREATE TABLE psdb (
    ps_id INTEGER PRIMARY KEY,          -- 配送单ID
    pc_id INTEGER NOT NULL REFERENCES djphb(pc_id),   -- 代煎批次ID
    psfs TEXT NOT NULL,                 -- 配送方式 骑手配送/医院自提
    shr TEXT NOT NULL,                  -- 收货人
    shdz TEXT NOT NULL,                 -- 收货地址
    psrq TEXT NOT NULL,                 -- 配送日期 YYYY-MM-DD
    qszk TEXT NOT NULL                  -- 签收状态 已签收/待配送/拒收回炉
);
CREATE TABLE pdjlb (
    pd_id INTEGER PRIMARY KEY,          -- 盘点记录ID
    yp_id INTEGER NOT NULL REFERENCES ypb(yp_id),   -- 饮片ID
    pdrq TEXT NOT NULL,                 -- 盘点日期 YYYY-MM-DD
    zmks INTEGER NOT NULL,              -- 账面克数
    spks INTEGER NOT NULL,              -- 实盘克数
    cyyy TEXT NOT NULL                  -- 差异原因 正常损耗/称量误差/受潮损耗/虫蛀报废/结块报废
);
-- >>> SEEDS
INSERT INTO hzb VALUES (1, '华之棠', '女', 34, '13758290134', 'JZ20220156'), (2, '龙劲松', '男', 52, '13906712458', 'JZ20220342'), (3, '闻人静姝', '女', 28, '18657892130', 'JZ20230318'), (4, '逯冠廷', '男', 61, '13587964210', 'JZ20220519'), (5, '阮馨月', '女', 45, '18867102394', 'JZ20240321'), (6, '糜文君', '女', 39, '15868109432', 'JZ20220816'), (7, '储正阳', '男', 47, '13957158802', 'JZ20230702'), (8, '宣柳依', '女', 33, '17706812345', 'JZ20240915');
INSERT INTO ypb VALUES (1, '黄芪', '根茎类', '甘 微温', '无毒', 42000, 0.12), (2, '当归', '根茎类', '甘辛 温', '无毒', 18500, 0.18), (3, '金银花', '花叶类', '甘 寒', '无毒', 9600, 0.35), (4, '陈皮', '果实类', '辛苦 温', '无毒', 12800, 0.06), (5, '茯苓', '菌藻类', '甘淡 平', '无毒', 21000, 0.09), (6, '制半夏', '根茎类', '辛 温', '小毒', 6400, 0.21), (7, '川芎', '根茎类', '辛 温', '无毒', 8800, 0.16), (8, '炒白术', '根茎类', '苦甘 温', '无毒', 11500, 0.14), (9, '炙甘草', '根茎类', '甘 平', '无毒', 15200, 0.08), (10, '川乌(制)', '根茎类', '辛苦 温', '有毒', 1500, 0.25), (11, '北沙参', '根茎类', '甘 微寒', '无毒', 7300, 0.22), (12, '广藿香', '花叶类', '辛 微温', '无毒', 5900, 0.11);
INSERT INTO cf VALUES (1, 1, '何砚秋', '2022-03-15', 7, '代煎', '补气养血 经期停服忌生冷'), (2, 2, '潘芷若', '2022-09-18', 14, '代煎', '宣肺化痰 第一周每日一剂 第二周续煎'), (3, 4, '潘芷若', '2023-02-14', 7, '代煎', '祛风除湿 川乌先煎一小时 餐后服'), (4, 5, '何砚秋', '2024-04-11', 7, '自煎', '芳香化浊 忌辛辣油腻'), (5, 3, '潘芷若', '2025-05-26', 7, '自煎', '健脾益气 饭后半小时温服'), (6, 6, '何砚秋', '2026-03-17', 14, '代煎', '气血双补 如腹泻减量复诊'), (7, 7, '潘芷若', '2026-08-05', 7, '代煎', '解表化湿 代煎冷存三日内服完');
INSERT INTO cfmx VALUES (1, 1, 1, 30.0, '常规'), (2, 1, 2, 12.0, '常规'), (3, 1, 7, 9.0, '常规'), (4, 1, 9, 6.0, '常规'), (5, 2, 11, 15.0, '常规'), (6, 2, 6, 9.0, '包煎'), (7, 2, 4, 9.0, '常规'), (8, 3, 10, 6.0, '先煎'), (9, 3, 1, 18.0, '常规'), (10, 3, 2, 9.0, '常规'), (11, 3, 8, 12.0, '常规'), (12, 4, 12, 10.0, '后下'), (13, 4, 5, 15.0, '常规'), (14, 5, 8, 12.0, '常规'), (15, 5, 9, 6.0, '常规'), (16, 6, 2, 12.0, '常规'), (17, 6, 1, 24.0, '常规'), (18, 6, 5, 12.0, '常规'), (19, 7, 12, 9.0, '后下'), (20, 7, 4, 6.0, '常规');
INSERT INTO jyjb VALUES (1, 'YJ-200型全自动煎药机', 20, '正常', '2026-08-01'), (2, 'YJ-200型全自动煎药机', 20, '正常', '2026-07-25'), (3, 'YJ-130型密闭煎药机', 13, '正常', '2026-08-03'), (4, 'YJ-130型密闭煎药机', 13, '维修中', '2026-07-10'), (5, 'YJ-200型全自动煎药机', 20, '停用', '2025-11-20');
INSERT INTO djphb VALUES (1, 1, 1, '2022-03-16 09:30', '2022-03-16 14:10', '已配送'), (2, 2, 2, '2022-09-19 08:50', '2022-09-19 13:30', '已配送'), (3, 2, 2, '2022-09-26 08:50', '2022-09-26 13:40', '已配送'), (4, 3, 1, '2023-02-15 10:05', '2023-02-15 15:20', '已配送'), (5, 6, 3, '2026-03-18 08:40', '2026-03-18 13:05', '已煎成'), (6, 6, 3, '2026-03-25 08:40', NULL, '待煎'), (7, 7, 1, '2026-08-06 09:10', NULL, '煎煮中');
INSERT INTO psdb VALUES (1, 1, '骑手配送', '华之棠', '西湖区文一西路桂花园12幢', '2022-03-16', '已签收'), (2, 2, '骑手配送', '龙劲松', '拱墅区丰潭路亲人家园5栋', '2022-09-19', '已签收'), (3, 3, '骑手配送', '龙劲松', '拱墅区丰潭路亲人家园5栋', '2022-09-26', '已签收'), (4, 4, '医院自提', '逯冠廷', '门诊楼2层中药房窗口', '2023-02-16', '拒收回炉'), (5, 5, '骑手配送', '糜文君', '拱墅区湖墅南路锦绣新村7幢', '2026-03-18', '待配送');
INSERT INTO pdjlb VALUES (1, 1, '2022-06-30', 42000, 41350, '正常损耗'), (2, 2, '2022-12-31', 18500, 18420, '称量误差'), (3, 3, '2023-06-30', 9600, 9210, '受潮损耗'), (4, 4, '2023-12-31', 12800, 12780, '称量误差'), (5, 5, '2024-06-30', 21000, 20600, '虫蛀报废'), (6, 6, '2024-12-31', 6400, 6350, '正常损耗'), (7, 10, '2025-06-30', 1500, 1380, '结块报废'), (8, 11, '2026-06-30', 7300, 7160, '正常损耗');
