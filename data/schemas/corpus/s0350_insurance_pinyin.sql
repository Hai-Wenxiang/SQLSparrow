-- SQLSparrow schema s0350 · 领域=保险 · naming=pinyin · comments=no
-- >>> DDL
CREATE TABLE qdb (
    qd_id INTEGER PRIMARY KEY,
    qdmc TEXT NOT NULL,
    qdlx TEXT NOT NULL,
    cs TEXT,
    ndmb REAL NOT NULL DEFAULT 0
);
CREATE TABLE dlr (
    dlr_id INTEGER PRIMARY KEY,
    xm TEXT NOT NULL,
    qd_id INTEGER NOT NULL REFERENCES qdb(qd_id),
    zc TEXT NOT NULL,
    rzrq TEXT NOT NULL,
    synd INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE yjb (
    yj_id INTEGER PRIMARY KEY,
    dlr_id INTEGER NOT NULL REFERENCES dlr(dlr_id),
    nf INTEGER NOT NULL,
    yf INTEGER NOT NULL,
    xdbf REAL NOT NULL DEFAULT 0,
    xdrs INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE tcb (
    tc_id INTEGER PRIMARY KEY,
    dlr_id INTEGER NOT NULL REFERENCES dlr(dlr_id),
    yf TEXT NOT NULL,
    bdh TEXT NOT NULL,
    tcbl REAL NOT NULL,
    tcje REAL NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO qdb VALUES (1, '城东营销服务部', 'gexian', '杭州', 3800000.00), (2, '城西银保部', 'yinbao', '杭州', 5200000.00), (3, '电销中心', 'dianxiao', '上海', 4500000.00), (4, '互联网事业部', 'hulianwang', '深圳', 6800000.00), (5, '经纪人二部', 'jingjiren', '北京', 2900000.00), (6, '车商渠道部', 'cheshang', '武汉', 3300000.00);
INSERT INTO dlr VALUES (1, '陈立', 1, 'yewuzhuanyuan', '2021-03-15', 5), (2, '王芳', 1, 'yewuzhuanyuan', '2022-08-01', 4), (3, '李建军', 1, 'gaojikehujingli', '2018-05-20', 8), (4, '张敏', 2, 'yewuzhuanyuan', '2023-02-14', 3), (5, '刘洋', 2, 'kehujingli', '2020-11-06', 6), (6, '杨帆', 3, 'dianxiaozuozhang', '2019-07-22', 7), (7, '周婷', 3, 'yewuzhuanyuan', '2024-04-01', 2), (8, '吴迪', 4, 'yunyingzhuanjia', '2022-06-18', 4), (9, '郑海', 5, 'jingjiren', '2021-09-30', 5), (10, '孙丽', 6, 'cheshangguwen', '2023-10-12', 3);
INSERT INTO yjb VALUES (1, 1, 2022, 4, 186000.00, 4), (2, 1, 2022, 10, 242000.00, 5), (3, 3, 2022, 6, 315000.00, 6), (4, 3, 2023, 3, 288000.00, 5), (5, 2, 2023, 9, 96000.00, 3), (6, 5, 2023, 11, 175000.00, 4), (7, 6, 2024, 1, 230000.00, 4), (8, 6, 2024, 7, 268000.00, 5), (9, 4, 2024, 3, 88000.00, 2), (10, 8, 2024, 12, 305000.00, 6), (11, 9, 2025, 2, 154000.00, 3), (12, 9, 2025, 8, 198000.00, 4), (13, 7, 2025, 5, 62000.00, 2), (14, 10, 2025, 11, 121000.00, 3), (15, 1, 2026, 3, 214000.00, 4), (16, 3, 2026, 6, 352000.00, 7), (17, 8, 2026, 9, 268000.00, 5);
INSERT INTO tcb VALUES (1, 1, '2022-04', 'BD2022040012', 0.18, 33480.00), (2, 1, '2022-10', 'BD2022100053', 0.22, 53240.00), (3, 3, '2022-06', 'BD2022060031', 0.25, 78750.00), (4, 3, '2023-03', 'BD2023030008', 0.25, 72000.00), (5, 2, '2023-09', 'BD2023090021', 0.15, 14400.00), (6, 5, '2023-11', 'BD2023110035', 0.20, 35000.00), (7, 6, '2024-01', 'BD2024010002', 0.28, 64400.00), (8, 6, '2024-07', 'BD2024070019', 0.28, 75040.00), (9, 4, '2024-03', 'BD2024030011', 0.15, 13200.00), (10, 8, '2024-12', 'BD2024120009', 0.30, 91500.00), (11, 9, '2025-02', 'BD2025020016', 0.20, 30800.00), (12, 9, '2025-08', 'BD2025080007', 0.20, 39600.00), (13, 7, '2025-05', 'BD2025050002', 0.12, 7440.00), (14, 10, '2025-11', 'BD2025110013', 0.16, 19360.00), (15, 1, '2026-03', 'BD2026030004', 0.22, 47080.00), (16, 3, '2026-06', 'BD2026060001', 0.25, 88000.00);
