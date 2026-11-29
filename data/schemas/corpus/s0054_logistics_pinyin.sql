-- SQLSparrow schema s0054 · 领域=物流 · naming=pinyin · comments=no
-- >>> DDL
CREATE TABLE khxx (
    khid INTEGER PRIMARY KEY,
    khmc TEXT NOT NULL,
    lxr TEXT NOT NULL,
    lxdh TEXT NOT NULL,
    cs TEXT NOT NULL,
    ljye REAL NOT NULL
);
CREATE TABLE hwxx (
    hwid INTEGER PRIMARY KEY,
    hwmc TEXT NOT NULL,
    zl REAL NOT NULL,
    dj REAL NOT NULL,
    bzfs TEXT NOT NULL
);
CREATE TABLE clxx (
    clid INTEGER PRIMARY KEY,
    cph TEXT NOT NULL,
    cx TEXT NOT NULL,
    zz REAL NOT NULL,
    synd INTEGER NOT NULL
);
CREATE TABLE ydxx (
    ydid INTEGER PRIMARY KEY,
    khid INTEGER NOT NULL REFERENCES khxx(khid),
    hwid INTEGER NOT NULL REFERENCES hwxx(hwid),
    clid INTEGER NOT NULL REFERENCES clxx(clid),
    qyd TEXT NOT NULL,
    mdd TEXT NOT NULL,
    ydrq TEXT NOT NULL,
    sl INTEGER NOT NULL,
    yf REAL NOT NULL,
    zt TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO khxx VALUES
(1,'宏远电子厂','陈立群','0512-66880011','苏州',186500.00),
(2,'天润食品集团','赵曼丽','021-55667788','上海',243200.00),
(3,'恒信建材公司','王铁柱','0571-88990022','杭州',98700.00),
(4,'悦达服装进出口','刘思颖','020-87654321','广州',152800.00),
(5,'蓝天机械设备','周建波','025-86421100','南京',76400.00),
(6,'惠民医药流通','孙晓芸','0311-85223344','石家庄',132600.00);
INSERT INTO hwxx VALUES
(1,'液晶显示屏',8.5,12.00,'木架'),
(2,'冷冻水饺',10.0,9.00,'冷冻箱'),
(3,'钢筋捆扎件',1200.0,480.00,'散装'),
(4,'全棉T恤',0.6,3.50,'纸箱'),
(5,'数控机床',3500.0,2600.00,'木架'),
(6,'医用口罩',0.2,1.80,'纸箱'),
(7,'陶瓷卫浴套装',45.0,65.00,'泡沫木箱');
INSERT INTO clxx VALUES
(1,'苏E51206','4米厢式货车',2.5,3),
(2,'沪D82371','冷藏车',5.0,2),
(3,'浙A66309','重型半挂',35.0,5),
(4,'粤B91234','高栏货车',8.0,4),
(5,'皖K51688','厢式货车',1.8,6),
(6,'苏A20931','冷藏车',3.5,1);
INSERT INTO ydxx VALUES
(1,1,1,1,'苏州','南京','2022-05-16',40,480.00,'已签收'),
(2,2,2,2,'上海','济南','2022-08-03',150,1350.00,'已签收'),
(3,3,3,3,'杭州','西安','2023-03-11',12,5760.00,'已签收'),
(4,4,4,4,'广州','武汉','2023-07-25',300,1050.00,'已签收'),
(5,5,5,3,'南京','徐州','2023-11-09',2,5200.00,'已签收'),
(6,6,6,5,'石家庄','郑州','2024-04-18',200,360.00,'已签收'),
(7,1,1,1,'苏州','合肥','2024-09-26',25,300.00,'已签收'),
(8,2,2,2,'上海','北京','2024-12-30',90,810.00,'已签收'),
(9,4,4,4,'广州','长沙','2025-05-14',180,630.00,'运输中'),
(10,6,6,6,'石家庄','太原','2025-08-22',120,216.00,'已签收'),
(11,3,3,3,'杭州','成都','2025-12-08',8,3840.00,'已签收'),
(12,5,5,5,'南京','济南','2026-03-19',1,2600.00,'运输中'),
(13,2,2,2,'上海','青岛','2026-07-07',60,540.00,'已签收'),
(14,1,1,1,'苏州','上海','2026-10-25',30,360.00,'待提货');
