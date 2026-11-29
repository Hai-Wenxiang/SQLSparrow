-- SQLSparrow schema s0227 · 领域=IoT · naming=pinyin · comments=yes
-- 业务子域：电梯物联网（小区电梯/传感器/运行监测/困人告警/维保工单）
-- >>> DDL
CREATE TABLE xqb (
    xq_id INTEGER PRIMARY KEY,          -- 小区ID（xiaoqu id）
    xqmc TEXT NOT NULL,                 -- 小区名称（xiaoqu mingcheng）
    cs TEXT NOT NULL,                   -- 城市（chengshi）
    ldsl INTEGER NOT NULL,              -- 楼栋数（loudong shuliang）
    jfrq TEXT NOT NULL                  -- 交付日期（jiaofu riqi）YYYY-MM-DD
);
CREATE TABLE wbgsb (
    wbgs_id INTEGER PRIMARY KEY,        -- 维保公司ID（weibao gongsi id）
    gsmc TEXT NOT NULL,                 -- 公司名称（gongsi mingcheng）
    fzqy TEXT NOT NULL,                 -- 负责区域（fuze quyu）
    jsrs INTEGER NOT NULL,              -- 技术人员数（jishu renshu）
    htpf REAL NOT NULL,                 -- 合同评分（hetong pingfen），1~5
    hzzt TEXT NOT NULL                  -- 合作状态（hezuo zhuangtai）：合同期内/已到期/已终止
);
CREATE TABLE dtb (
    dt_id INTEGER PRIMARY KEY,          -- 电梯ID（dianti id）
    xq_id INTEGER NOT NULL REFERENCES xqb(xq_id), -- 所在小区ID
    wbgs_id INTEGER NOT NULL REFERENCES wbgsb(wbgs_id), -- 维保公司ID
    ldbh TEXT NOT NULL,                 -- 楼栋号（loudong hao）
    pps TEXT NOT NULL,                  -- 品牌（paipai shebei）：三菱/西子/广日/康力/富士达/通用
    azrq TEXT NOT NULL,                 -- 安装日期（anzhuang riqi）YYYY-MM-DD
    xzzl INTEGER NOT NULL,              -- 限重（xianzhong zaizhong），kg
    css INTEGER NOT NULL,               -- 层数（cengshu）
    yxzt TEXT NOT NULL                  -- 运行状态（yunxing zhuangtai）：正常运行/带病运行/维保中/停用
);
CREATE TABLE cgqb (
    cgq_id INTEGER PRIMARY KEY,         -- 传感器ID（chuanganqi id）
    dt_id INTEGER NOT NULL REFERENCES dtb(dt_id), -- 所属电梯ID
    cglx TEXT NOT NULL,                 -- 传感类型（chuangan leixing）：门磁/加速度/平层/称重/困人按键/机房温度
    azwz TEXT NOT NULL,                 -- 安装位置（anzhuang weizhi）
    azrq TEXT NOT NULL,                 -- 安装日期（anzhuang riqi）YYYY-MM-DD
    cngl INTEGER NOT NULL,              -- 采样频率（caineng pinlv），次/分钟
    cgqzt TEXT NOT NULL                 -- 传感器状态（zhuangtai）：在线/离线/故障
);
CREATE TABLE yxjlb (
    yx_id INTEGER PRIMARY KEY,          -- 运行记录ID（yunxing jilu id）
    dt_id INTEGER NOT NULL REFERENCES dtb(dt_id), -- 电梯ID
    yxrq TEXT NOT NULL,                 -- 运行日期（yunxing riqi）YYYY-MM-DD
    kcsj REAL NOT NULL,                 -- 开机时长（kaichi shijian），小时
    yxcs INTEGER NOT NULL,              -- 运行次数（yunxing cishu）
    gzcs INTEGER NOT NULL,              -- 故障次数（guzhang cishu）
    nh REAL NOT NULL                    -- 能耗（nenghao），kWh
);
CREATE TABLE krgjb (
    gj_id INTEGER PRIMARY KEY,          -- 告警ID（gaojing id）
    dt_id INTEGER NOT NULL REFERENCES dtb(dt_id), -- 电梯ID
    gjrq TEXT NOT NULL,                 -- 告警日期（gaojing riqi）YYYY-MM-DD
    krrs INTEGER NOT NULL,              -- 困人人数（kunren renshu）
    jyys INTEGER NOT NULL,              -- 救援用时（jiuyuan yongshi），分钟
    gjjb TEXT NOT NULL,                 -- 告警级别（gaojing jibie）：一般/严重/紧急
    cljg TEXT NOT NULL                  -- 处理结果（chuli jieguo）：已解救/误报/自救脱困
);
CREATE TABLE wbgdb (
    gd_id INTEGER PRIMARY KEY,          -- 工单ID（gongdan id）
    dt_id INTEGER NOT NULL REFERENCES dtb(dt_id), -- 电梯ID
    wbgs_id INTEGER NOT NULL REFERENCES wbgsb(wbgs_id), -- 维保公司ID
    wbrq TEXT NOT NULL,                 -- 维保日期（weibao riqi）YYYY-MM-DD
    wblx TEXT NOT NULL,                 -- 维保类型（weibao leixing）：半月检/季度检/半年检/年度检
    wbr TEXT NOT NULL,                  -- 维保人员（weibao renyuan）
    wbfy REAL NOT NULL,                 -- 维保费用（weibao feiyong），元
    gdzt TEXT NOT NULL                  -- 工单状态（gongdan zhuangtai）：待派单/已完成/复检中/已超时
);
-- >>> SEEDS
INSERT INTO xqb VALUES (1,'翡翠湾一期','杭州',12,'2022-06-30'),(2,'云栖玫瑰园','杭州',8,'2023-09-28'),(3,'锦绣江城','武汉',16,'2022-12-20'),(4,'天悦府','成都',10,'2024-05-18'),(5,'玲珑湾花园','苏州',14,'2025-03-26');
INSERT INTO wbgsb VALUES (1,'迅达电梯维保服务有限公司','杭州片区',18,4.6,'合同期内'),(2,'广日电梯工程有限公司','武汉片区',12,4.2,'合同期内'),(3,'康力维保服务中心','成都片区',9,3.8,'已到期'),(4,'西子电梯科技有限公司','杭州片区',15,4.8,'合同期内'),(5,'通用电梯维保有限公司','苏州片区',7,3.5,'已终止'),(6,'富士达维保服务站','成都片区',6,4.0,'合同期内');
INSERT INTO dtb VALUES (1,1,1,'1栋','三菱','2022-06-15',1000,11,'正常运行'),(2,1,4,'2栋','西子','2022-06-15',1000,11,'正常运行'),(3,1,1,'3栋','三菱','2022-06-15',800,11,'带病运行'),(4,2,4,'5栋','西子','2023-09-20',1000,18,'正常运行'),(5,2,1,'8栋','三菱','2023-09-20',1000,18,'维保中'),(6,3,2,'A座','广日','2022-12-12',1000,26,'正常运行'),(7,3,2,'B座','广日','2022-12-12',800,26,'带病运行'),(8,4,3,'1栋','康力','2024-05-10',1000,22,'停用'),(9,4,6,'2栋','富士达','2024-05-10',1000,22,'正常运行'),(10,5,5,'3栋','通用','2025-03-20',630,9,'带病运行');
INSERT INTO cgqb VALUES (1,1,'门磁','轿厢门','2022-06-16',5,'在线'),(2,1,'平层','井道顶部','2022-06-16',2,'在线'),(3,3,'加速度','轿厢底梁','2022-06-16',10,'故障'),(4,3,'门磁','轿厢门','2022-06-16',5,'在线'),(5,6,'称重','轿厢底','2022-12-14',2,'在线'),(6,6,'机房温度','机房','2022-12-14',1,'在线'),(7,9,'困人按键','轿厢操纵箱','2024-05-12',1,'在线'),(8,9,'加速度','轿厢底梁','2024-05-12',10,'在线'),(9,5,'称重','轿厢底','2023-09-22',2,'离线'),(10,7,'平层','井道中部','2022-12-14',2,'在线'),(11,2,'门磁','轿厢门','2022-06-16',5,'在线'),(12,10,'加速度','轿厢底梁','2025-03-22',10,'故障');
INSERT INTO yxjlb VALUES (1,1,'2026-09-01',14.5,320,0,28.6),(2,1,'2026-09-02',15.2,335,1,29.4),(3,3,'2026-09-01',13.0,300,2,26.1),(4,3,'2026-09-02',13.8,310,3,27.8),(5,6,'2026-09-01',18.6,540,1,35.2),(6,6,'2026-09-02',19.1,556,0,36.0),(7,9,'2026-09-01',16.4,420,0,31.5),(8,5,'2025-12-10',12.2,280,4,24.3),(9,7,'2025-11-18',15.0,470,2,29.9),(10,4,'2026-08-30',17.2,380,1,33.1),(11,2,'2024-07-15',11.5,260,0,22.7),(12,10,'2026-06-21',9.8,180,5,18.4);
INSERT INTO krgjb VALUES (1,3,'2025-04-12',3,26,'严重','已解救'),(2,6,'2024-08-30',1,12,'一般','已解救'),(3,9,'2026-02-14',5,41,'紧急','已解救'),(4,5,'2025-09-05',2,18,'一般','自救脱困'),(5,7,'2026-06-30',4,33,'严重','已解救'),(6,1,'2024-03-21',1,10,'一般','误报'),(7,10,'2026-07-18',2,22,'一般','已解救'),(8,8,'2025-06-08',6,58,'紧急','已解救');
INSERT INTO wbgdb VALUES (1,1,1,'2026-09-10','半月检','王铁柱',320.00,'已完成'),(2,1,1,'2026-08-25','半月检','王铁柱',320.00,'已完成'),(3,3,1,'2026-09-05','半月检','李云飞',360.00,'复检中'),(4,6,2,'2026-08-18','季度检','张成林',880.00,'已完成'),(5,7,2,'2026-09-01','季度检','张成林',880.00,'已完成'),(6,9,6,'2026-08-30','半年检','刘志强',1500.00,'已完成'),(7,4,3,'2026-07-12','年度检','陈国栋',2600.00,'已完成'),(8,5,1,'2026-09-12','季度检','李云飞',760.00,'待派单'),(9,2,4,'2026-09-08','半月检','赵文革',300.00,'已完成'),(10,10,5,'2026-08-05','季度检','孙德海',700.00,'已超时'),(11,8,3,'2026-06-20','年度检','陈国栋',2600.00,'已完成'),(12,5,1,'2026-05-15','季度检','王铁柱',760.00,'已完成');
