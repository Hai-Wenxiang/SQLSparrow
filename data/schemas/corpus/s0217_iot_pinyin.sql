-- SQLSparrow schema s0217 · 领域=IoT · naming=pinyin · comments=yes
-- 业务子域：分布式光伏电站运维监控
-- >>> DDL
CREATE TABLE dzb (
    dz_id INTEGER PRIMARY KEY,          -- 电站ID（dianzhan id）
    dzmc TEXT NOT NULL,                 -- 电站名称（dianzhan mingcheng）
    szd TEXT NOT NULL,                  -- 所在地市（suozai di）
    zjrl REAL NOT NULL,                 -- 装机容量（zhuangji rongliang），kW
    wgrq TEXT NOT NULL,                 -- 并网日期（bingwang riqi）YYYY-MM-DD
    yydw TEXT NOT NULL,                 -- 运营单位（yunying danwei）
    zt TEXT NOT NULL                    -- 电站状态（zhuangtai）：并网运行/限功率运行/检修停运
);
CREATE TABLE nbqb (
    nbq_id INTEGER PRIMARY KEY,         -- 逆变器ID（nibianqi id）
    dz_id INTEGER NOT NULL REFERENCES dzb(dz_id), -- 电站ID
    xh TEXT NOT NULL,                   -- 型号（xinghao）
    sccj TEXT NOT NULL,                 -- 生产厂商（changshang）
    edgl REAL NOT NULL,                 -- 额定功率（eding gonglv），kW
    azrq TEXT NOT NULL,                 -- 安装日期（anzhuang riqi）YYYY-MM-DD
    zt TEXT NOT NULL                    -- 设备状态（zhuangtai）：在线/离线/故障
);
CREATE TABLE zcb (
    zc_id INTEGER PRIMARY KEY,          -- 组串ID（zuchuan id）
    nbq_id INTEGER NOT NULL REFERENCES nbqb(nbq_id), -- 逆变器ID
    zcbh TEXT NOT NULL,                 -- 组串编号（zuchuan bianhao）
    zjsl INTEGER NOT NULL,              -- 组件数量（zujian shuliang），块
    cx TEXT NOT NULL,                   -- 朝向（chaoxiang）：正南/南偏西15/南偏西20/南偏东10
    qj REAL NOT NULL                    -- 倾角（qingjiao），度
);
CREATE TABLE fdjlb (
    fd_id INTEGER PRIMARY KEY,          -- 发电记录ID（fadian jilu id）
    zc_id INTEGER NOT NULL REFERENCES zcb(zc_id), -- 组串ID
    jlrq TEXT NOT NULL,                 -- 记录日期（jilu riqi）YYYY-MM-DD
    fdsl REAL NOT NULL,                 -- 发电量（fadian liang），kWh
    dxs REAL NOT NULL                   -- 等效利用小时（dengxiao xiaoshi），h
);
CREATE TABLE jcwb (
    jcw_id INTEGER PRIMARY KEY,         -- 监测点位ID（jiance wei id）
    dz_id INTEGER NOT NULL REFERENCES dzb(dz_id), -- 电站ID
    jcwmc TEXT NOT NULL,                -- 点位名称（wei mingcheng）
    jcwlx TEXT NOT NULL,                -- 点位类型（leixing）：辐照度/环境温度/组件温度/风速
    dw TEXT NOT NULL,                   -- 单位（danwei）：W/m2/℃/m/s
    bjyz REAL NOT NULL                  -- 报警阈值（baojing yuzhi）
);
CREATE TABLE cjzb (
    cj_id INTEGER PRIMARY KEY,          -- 采集ID（caiji id）
    jcw_id INTEGER NOT NULL REFERENCES jcwb(jcw_id), -- 监测点位ID
    cjsj TEXT NOT NULL,                 -- 采集时间（caiji shijian）YYYY-MM-DD HH:MM
    cjz REAL NOT NULL                   -- 采集值（caiji zhi）
);
CREATE TABLE yjb (
    yj_id INTEGER PRIMARY KEY,          -- 告警ID（gaojing id）
    nbq_id INTEGER NOT NULL REFERENCES nbqb(nbq_id), -- 逆变器ID
    yjlx TEXT NOT NULL,                 -- 告警类型（leixing）：逆变器过温/组串开路/绝缘阻抗低/通讯中断/电网电压异常/组串失效
    yjsj TEXT NOT NULL,                 -- 告警时间（gaojing shijian）YYYY-MM-DD HH:MM
    yjdj TEXT NOT NULL,                 -- 告警等级（dengji）：提示/一般/严重/紧急
    clzt TEXT NOT NULL,                 -- 处理状态（chuli zhuangtai）：未处理/处理中/已消除/误报
    clscc INTEGER                       -- 处理时长（chuli shichang），分钟，未消除为空
);
CREATE TABLE gdb (
    gd_id INTEGER PRIMARY KEY,          -- 工单ID（gongdan id）
    yj_id INTEGER NOT NULL REFERENCES yjb(yj_id), -- 告警ID
    gdbh TEXT NOT NULL,                 -- 工单编号（gongdan bianhao）
    gdms TEXT NOT NULL,                 -- 工单描述（gongdan miaoshu）
    ry_id INTEGER NOT NULL REFERENCES whryb(ry_id), -- 运维人员ID
    kgrq TEXT,                          -- 开工日期（kaigong riqi），未开工为空
    wgrq TEXT,                          -- 完工日期（wangong riqi），未完成为空
    gdzt TEXT NOT NULL,                 -- 工单状态（zhuangtai）：待接单/处理中/已完成/已回访/已关闭
    wxfy REAL NOT NULL DEFAULT 0        -- 维修费用（weixiu feiyong），元
);
CREATE TABLE whryb (
    ry_id INTEGER PRIMARY KEY,          -- 人员ID（renyuan id）
    xm TEXT NOT NULL,                   -- 姓名（xingming）
    gh TEXT NOT NULL,                   -- 工号（gonghao）
    ssdw TEXT NOT NULL,                 -- 所属单位（suoshu danwei）
    zz TEXT NOT NULL,                   -- 资质证书（zizhi）：高压电工证/低压电工证/光伏运维高级
    rzrq TEXT NOT NULL,                 -- 入职日期（ruzhi riqi）YYYY-MM-DD
    yx REAL NOT NULL                    -- 月薪（yuexin），元
);
-- >>> SEEDS
INSERT INTO dzb VALUES (1,'余杭仓前工业园分布式电站','杭州',3200.50,'2022-05-18','杭州新耀能源科技有限公司','并网运行'),(2,'湖州织里纺织园区屋顶电站','湖州',2850.00,'2022-11-30','湖州绿电能源管理有限公司','并网运行'),(3,'嘉兴海宁皮革城光伏项目','嘉兴',4100.00,'2023-06-12','浙能光伏运营分公司','限功率运行'),(4,'绍兴上虞化工园区电站','绍兴',5600.00,'2024-03-25','绍兴舜光新能源有限公司','并网运行'),(5,'宁波北仑港城光伏电站','宁波',6800.00,'2024-12-09','宁波甬电新能源有限公司','检修停运'),(6,'金华婺城农光互补电站','金华',3500.00,'2025-08-21','金华金光农业光伏合作社','并网运行');
INSERT INTO nbqb VALUES (1,1,'华为SUN2000-215KTL','华为数字能源',215.00,'2022-05-18','在线'),(2,1,'华为SUN2000-215KTL','华为数字能源',215.00,'2022-05-18','在线'),(3,2,'阳光电源SG110CX','阳光电源',110.00,'2022-11-30','在线'),(4,2,'阳光电源SG110CX','阳光电源',110.00,'2022-11-30','离线'),(5,3,'锦浪GCI-215KTH','锦浪科技',215.00,'2023-06-12','在线'),(6,4,'阳光电源SG320HX','阳光电源',320.00,'2024-03-25','在线'),(7,4,'阳光电源SG320HX','阳光电源',320.00,'2024-03-25','在线'),(8,5,'华为SUN2000-215KTL','华为数字能源',215.00,'2024-12-09','离线'),(9,6,'上能SP-250KTM6','上能电气',250.00,'2025-08-21','在线');
INSERT INTO zcb VALUES (1,1,'ZC-A01',36,'正南',20.0),(2,1,'ZC-A02',36,'正南',20.0),(3,1,'ZC-B01',36,'南偏西15',15.0),(4,3,'ZC-C01',40,'正南',18.0),(5,3,'ZC-C02',40,'南偏东10',18.0),(6,4,'ZC-D01',44,'正南',22.0),(7,4,'ZC-D02',44,'南偏西20',15.0),(8,6,'ZC-E01',40,'正南',20.0),(9,6,'ZC-E02',40,'正南',20.0),(10,9,'ZC-F01',48,'正南',25.0);
INSERT INTO fdjlb VALUES (1,1,'2026-10-08',118.6,3.4),(2,2,'2026-10-08',115.2,3.3),(3,3,'2026-10-08',96.8,3.1),(4,4,'2026-10-08',142.5,3.9),(5,6,'2026-10-08',155.3,3.6),(6,8,'2026-10-08',101.4,3.2),(7,1,'2026-10-09',130.2,3.8),(8,4,'2026-10-09',158.9,4.0),(9,5,'2026-10-09',149.7,3.9),(10,9,'2026-10-09',172.4,3.8),(11,1,'2025-07-14',152.8,4.6),(12,4,'2025-07-14',188.5,4.8),(13,9,'2025-07-14',201.3,4.7),(14,1,'2024-08-20',148.9,4.4),(15,3,'2024-08-20',121.6,3.6),(16,6,'2022-09-12',132.4,4.1);
INSERT INTO jcwb VALUES (1,1,'A区辐照仪','辐照度','W/m2',1200),(2,1,'仓前园区气象站','环境温度','℃',45),(3,3,'屋顶辐照仪','辐照度','W/m2',1200),(4,4,'园区气象站','风速','m/s',12),(5,4,'组件背板温度','组件温度','℃',60),(6,5,'港城气象站','风速','m/s',12),(7,6,'农光互补区辐照仪','辐照度','W/m2',1200),(8,2,'织里园区气象站','环境温度','℃',45);
INSERT INTO cjzb VALUES (1,1,'2026-10-09 11:00',812.5),(2,1,'2026-10-09 12:00',935.2),(3,2,'2026-10-09 12:00',31.6),(4,3,'2026-10-09 12:00',887.4),(5,4,'2026-10-09 12:00',4.2),(6,5,'2026-10-09 12:00',47.8),(7,6,'2026-10-09 12:00',6.8),(8,7,'2026-10-09 12:00',905.1),(9,8,'2026-10-09 12:00',842.6),(10,1,'2026-10-09 13:00',901.7),(11,5,'2025-07-14 13:00',55.2),(12,4,'2024-08-20 13:00',3.1);
INSERT INTO yjb VALUES (1,4,'通讯中断','2026-09-28 07:35','严重','处理中',NULL),(2,1,'逆变器过温','2026-08-12 14:20','一般','已消除',65),(3,5,'组串开路','2026-07-30 09:10','严重','已消除',130),(4,6,'绝缘阻抗低','2026-06-18 16:45','紧急','已消除',95),(5,8,'电网电压异常','2026-05-25 11:30','一般','误报',40),(6,3,'组串失效','2026-04-02 10:05','一般','已消除',120),(7,2,'逆变器过温','2025-08-03 13:50','提示','已消除',55),(8,7,'通讯中断','2025-05-19 08:20','严重','已消除',200),(9,5,'组串开路','2024-11-08 15:40','严重','已消除',180),(10,6,'逆变器过温','2023-07-22 12:15','一般','误报',30);
INSERT INTO gdb VALUES (1,1,'GD2026-0914','4号逆变器通讯板卡更换',3,'2026-09-29','2026-10-03','已完成',4600.00),(2,2,'GD2026-0835','1号逆变器散热风道清理',2,'2026-08-13','2026-08-13','已完成',800.00),(3,3,'GD2026-0752','C01组串MC4接头更换',4,'2026-07-31','2026-08-02','已完成',1250.00),(4,4,'GD2026-0621','直流侧绝缘故障排查',4,'2026-06-19','2026-06-23','已完成',5800.00),(5,6,'GD2026-0408','3号组串二极管更换',4,'2026-04-03','2026-04-05','已回访',950.00),(6,8,'GD2025-0527','网侧电压波动复核',4,'2025-05-26','2025-05-26','已完成',300.00),(7,9,'GD2024-1113','D组串开路巡检',4,'2024-11-09','2024-11-12','已完成',3200.00),(8,10,'GD2023-0733','逆变器温度告警现场核查',4,'2023-07-23','2023-07-23','已关闭',200.00);
INSERT INTO whryb VALUES (1,'方国强','GY-1024','杭州新耀能源科技有限公司','高压电工证','2022-03-01',8200.00),(2,'佟安琪','GY-1031','杭州新耀能源科技有限公司','低压电工证','2022-08-15',7600.00),(3,'蔺成璧','GY-2018','湖州绿电能源管理有限公司','光伏运维高级','2023-04-10',9800.00),(4,'祁明月','GY-2044','浙能光伏运营分公司','高压电工证','2024-06-20',8800.00),(5,'司空景明','GY-3012','金华金光农业光伏合作社','低压电工证','2025-09-05',6900.00);
