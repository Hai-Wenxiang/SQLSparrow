-- SQLSparrow schema s0365 · 领域=教培 · naming=pinyin · comments=no
-- >>> DDL
CREATE TABLE xqb (
    xq_id INTEGER PRIMARY KEY,
    xqm TEXT NOT NULL,
    cs TEXT NOT NULL,
    jys INTEGER NOT NULL DEFAULT 0,
    kyrq TEXT NOT NULL
);
CREATE TABLE jsb (
    js_id INTEGER PRIMARY KEY,
    jsm TEXT NOT NULL,
    yyz TEXT NOT NULL,
    zz TEXT NOT NULL,
    xsf REAL NOT NULL,
    rcrq TEXT NOT NULL,
    xq_id INTEGER NOT NULL REFERENCES xqb(xq_id)
);
CREATE TABLE xkb (
    xk_id INTEGER PRIMARY KEY,
    xkm TEXT NOT NULL,
    yyz TEXT NOT NULL,
    zxs REAL NOT NULL,
    rmb REAL NOT NULL
);
CREATE TABLE xsb (
    xs_id INTEGER PRIMARY KEY,
    xsm TEXT NOT NULL,
    xb TEXT NOT NULL,
    nl INTEGER NOT NULL,
    mdd TEXT NOT NULL,
    xq_id INTEGER NOT NULL REFERENCES xqb(xq_id),
    bm TEXT NOT NULL,
    ye REAL NOT NULL DEFAULT 0
);
CREATE TABLE bj (
    bj_id INTEGER PRIMARY KEY,
    bjm TEXT NOT NULL,
    xk_id INTEGER NOT NULL REFERENCES xkb(xk_id),
    js_id INTEGER NOT NULL REFERENCES jsb(js_id),
    xq_id INTEGER NOT NULL REFERENCES xqb(xq_id),
    kbrq TEXT NOT NULL,
    zrs INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE gdb (
    gd_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xsb(xs_id),
    xk_id INTEGER NOT NULL REFERENCES xkb(xk_id),
    gdrq TEXT NOT NULL,
    je REAL NOT NULL,
    zk REAL NOT NULL DEFAULT 1.0,
    zffs TEXT NOT NULL
);
CREATE TABLE skjl (
    sk_id INTEGER PRIMARY KEY,
    bj_id INTEGER NOT NULL REFERENCES bj(bj_id),
    skrq TEXT NOT NULL,
    kss REAL NOT NULL,
    zt TEXT NOT NULL
);
CREATE TABLE bsjl (
    bc_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xsb(xs_id),
    sk_id INTEGER NOT NULL REFERENCES skjl(sk_id),
    bcrq TEXT NOT NULL,
    bcsc REAL NOT NULL
);
CREATE TABLE kybg (
    ky_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xsb(xs_id),
    cprq TEXT NOT NULL,
    kycj REAL NOT NULL,
    rx TEXT NOT NULL,
    jb TEXT NOT NULL
);
CREATE TABLE xxdk (
    dk_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xsb(xs_id),
    dkrq TEXT NOT NULL,
    dksc INTEGER NOT NULL,
    ljts INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE tf (
    tf_id INTEGER PRIMARY KEY,
    gd_id INTEGER NOT NULL REFERENCES gdb(gd_id),
    tfrq TEXT NOT NULL,
    tfje REAL NOT NULL,
    tfyy TEXT NOT NULL,
    clr TEXT NOT NULL
);
CREATE TABLE xfjl (
    xf_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xsb(xs_id),
    xk_id INTEGER NOT NULL REFERENCES xkb(xk_id),
    xfrq TEXT NOT NULL,
    xfje REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO xqb VALUES (1, '环球雅思·武林校区', '杭州', 8, '2022-01-10'), (2, '环球多语·陆家嘴校区', '上海', 7, '2022-07-18'), (3, '环球多语·新街口校区', '南京', 6, '2023-04-22'), (4, '环球雅思·天河校区', '广州', 6, '2024-08-25'), (5, '环球多语·春熙校区', '成都', 5, '2025-12-06');
INSERT INTO jsb VALUES (1, '艾琳', '英语', 'TESOL高级', 320.00, '2022-02-01', 1), (2, '顾北辰', '英语', '雅思8.5分', 300.00, '2022-05-20', 1), (3, '松岛惠', '日语', 'JLPT N1满分', 280.00, '2022-11-08', 2), (4, '金敏俊', '韩语', 'TOPIK 6级', 260.00, '2023-03-15', 2), (5, '罗曼丽', '法语', 'DELF B2', 250.00, '2023-09-26', 3), (6, '沈若英', '英语', '托福118分', 310.00, '2024-04-18', 3), (7, '雷震宇', '英语', '雅思8.0分', 290.00, '2024-10-10', 4), (8, '朴恩惠', '韩语', 'TOPIK 6级', 255.00, '2025-05-06', 4), (9, '稻垣志乃', '日语', 'JLPT N1', 275.00, '2025-11-17', 5), (10, '安晨曦', '法语', 'DALF C1', 265.00, '2026-04-08', 5);
INSERT INTO xkb VALUES (1, '雅思强化冲刺班', '英语', 60, 15800.00), (2, '雅思小白直通班', '英语', 90, 19800.00), (3, '托福100分冲刺班', '英语', 72, 18800.00), (4, '商务英语口语进阶班', '英语', 48, 9800.00), (5, '日语N2直达班', '日语', 80, 12800.00), (6, '日语N1冲刺班', '日语', 64, 14800.00), (7, '韩语TOPIK中级班', '韩语', 72, 11800.00), (8, '法语DELF B2备考班', '法语', 76, 13800.00);
INSERT INTO xsb VALUES (1, '宣亦然', '女', 19, '出国留学', 1, '2022-02-14', 3200.00), (2, '洪天佑', '男', 20, '出国留学', 1, '2022-08-09', 1500.00), (3, '官芷晴', '女', 22, '出国留学', 2, '2022-12-18', 2800.00), (4, '管彤', '女', 26, '职场提升', 2, '2023-05-06', 900.00), (5, '雷倩文', '女', 24, '出国留学', 3, '2023-10-15', 2100.00), (6, '傅明轩', '男', 18, '出国留学', 3, '2024-03-22', 3600.00), (7, '米语汐', '女', 21, '兴趣', 4, '2024-09-08', 1200.00), (8, '魏蓝', '女', 27, '职场提升', 4, '2025-02-16', 800.00), (9, '乐辉', '男', 23, '移民', 5, '2025-08-30', 1900.00), (10, '喻南嘉', '女', 20, '出国留学', 5, '2026-01-12', 2400.00), (11, '逄佳琪', '女', 25, '职场提升', 1, '2026-05-24', 1100.00), (12, '房浩宇', '男', 19, '出国留学', 2, '2026-09-06', 1700.00);
INSERT INTO bj VALUES (1, '雅思强化-2503A班', 1, 1, 1, '2025-03-08', 12), (2, '雅思小白-2409班', 2, 2, 1, '2024-09-07', 15), (3, '托福冲刺-2509班', 3, 6, 3, '2025-09-06', 10), (4, '商务口语-2505晚班', 4, 7, 4, '2025-05-12', 8), (5, '日语N2-2503班', 5, 3, 2, '2025-03-15', 14), (6, '日语N1-2603班', 6, 9, 5, '2026-03-07', 9), (7, 'TOPIK中级-2506班', 7, 4, 2, '2025-06-14', 11), (8, 'DELF B2-2603班', 8, 10, 5, '2026-03-14', 8);
INSERT INTO gdb VALUES (1, 1, 2, '2022-02-14', 19800.00, 1.00, '微信'), (2, 1, 1, '2022-04-10', 15800.00, 0.92, '支付宝'), (3, 2, 1, '2022-08-09', 15800.00, 1.00, '刷卡'), (4, 3, 2, '2022-12-18', 19800.00, 0.95, '支付宝'), (5, 4, 4, '2023-05-06', 9800.00, 1.00, '微信'), (6, 5, 1, '2023-10-15', 15800.00, 0.94, '刷卡'), (7, 6, 5, '2024-03-22', 12800.00, 1.00, '支付宝'), (8, 7, 7, '2024-09-08', 11800.00, 0.96, '微信'), (9, 8, 4, '2025-02-16', 9800.00, 1.00, '微信'), (10, 9, 5, '2025-08-30', 12800.00, 0.93, '支付宝'), (11, 10, 6, '2026-01-12', 14800.00, 1.00, '刷卡'), (12, 11, 4, '2026-05-24', 9800.00, 0.95, '微信'), (13, 12, 2, '2026-09-06', 19800.00, 0.98, '支付宝'), (14, 2, 3, '2023-03-02', 18800.00, 0.95, '刷卡'), (15, 5, 6, '2025-12-20', 14800.00, 0.96, '微信'), (16, 8, 8, '2025-06-14', 13800.00, 0.97, '支付宝');
INSERT INTO skjl VALUES (1, 1, '2025-03-08', 3.0, '已完成'), (2, 1, '2025-03-15', 3.0, '已完成'), (3, 1, '2025-03-22', 3.0, '已完成'), (4, 2, '2024-09-07', 3.0, '已完成'), (5, 2, '2024-09-14', 3.0, '已完成'), (6, 3, '2025-09-06', 3.5, '已完成'), (7, 3, '2025-09-13', 3.5, '已完成'), (8, 4, '2025-05-12', 2.5, '已完成'), (9, 4, '2025-05-19', 2.5, '已取消'), (10, 5, '2025-03-15', 3.0, '已完成'), (11, 5, '2025-03-22', 3.0, '已完成'), (12, 7, '2025-06-14', 3.0, '已完成'), (13, 7, '2025-06-21', 3.0, '已完成'), (14, 8, '2026-03-14', 3.0, '已完成');
INSERT INTO bsjl VALUES (1, 1, 4, '2025-05-26', 2.5), (2, 3, 6, '2025-09-20', 3.5), (3, 5, 10, '2025-03-29', 3.0), (4, 7, 13, '2025-06-28', 3.0), (5, 2, 5, '2024-09-21', 3.0);
INSERT INTO kybg VALUES (1, 1, '2022-05-20', 5.5, '流利度', 'B1'), (2, 1, '2023-01-15', 6.0, '发音', 'B2'), (3, 2, '2022-11-12', 5.0, '词汇', 'B1'), (4, 2, '2023-06-18', 6.5, '语法', 'B2'), (5, 5, '2023-12-10', 6.0, '发音', 'B2'), (6, 5, '2024-08-22', 6.5, '流利度', 'B2'), (7, 6, '2024-06-15', 5.5, '词汇', 'B1'), (8, 9, '2025-11-05', 7.0, '语法', 'C1'), (9, 10, '2026-04-18', 6.5, '发音', 'B2'), (10, 3, '2023-08-16', 6.0, '语法', 'B2');
INSERT INTO xxdk VALUES (1, 1, '2025-03-08', 45, 3), (2, 1, '2025-03-09', 30, 4), (3, 1, '2025-03-10', 60, 5), (4, 2, '2024-09-07', 40, 1), (5, 2, '2024-09-08', 35, 2), (6, 5, '2025-03-15', 50, 2), (7, 5, '2025-03-16', 45, 3), (8, 6, '2024-03-22', 55, 1), (9, 7, '2024-09-08', 30, 1), (10, 9, '2025-08-30', 60, 2), (11, 10, '2026-01-12', 40, 1), (12, 12, '2026-09-06', 45, 2);
INSERT INTO tf VALUES (1, 3, '2023-02-10', 15800.00, '出国计划取消', '侯雪莉'), (2, 8, '2024-10-20', 5664.00, '课时冲突', '车慧敏'), (3, 12, '2026-08-15', 4900.00, '工作调动外地', '侯雪莉'), (4, 5, '2024-01-08', 2100.00, '个人原因', '庄静怡'), (5, 14, '2023-05-12', 17860.00, '转线下其他机构', '车慧敏');
INSERT INTO xfjl VALUES (1, 1, 1, '2023-01-06', 14536.00), (2, 2, 3, '2023-03-02', 17860.00), (3, 5, 6, '2025-12-20', 14208.00), (4, 8, 8, '2025-06-14', 13386.00), (5, 1, 1, '2024-02-18', 14536.00), (6, 2, 1, '2024-09-10', 14536.00);
