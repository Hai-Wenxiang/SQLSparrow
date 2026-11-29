-- SQLSparrow schema s0223 · 领域=医院 · naming=pinyin · comments=yes
-- 业务子域：职业病防治院（用人单位/接害因素/职业健康检查/职业病诊断/治疗随访/赔偿）
-- >>> DDL
CREATE TABLE qyb (
    qy_id INTEGER PRIMARY KEY,          -- 企业ID（qiye id）
    qymc TEXT NOT NULL,                 -- 企业名称（qiye mingcheng）
    ssdq TEXT NOT NULL,                 -- 所在地区（suozai diqu）
    hyfl TEXT NOT NULL,                 -- 行业分类（hangye fenlei）：化工/矿山/机械/建材/冶金/电子
    cyrs INTEGER NOT NULL,              -- 从业人数（congye renshu）
    whdj TEXT NOT NULL                  -- 危害等级（weihai dengji）：高/中/低
);
CREATE TABLE whysb (
    whys_id INTEGER PRIMARY KEY,        -- 危害因素ID（weihai yinsu id）
    ysmc TEXT NOT NULL,                 -- 因素名称（yinsu mingcheng）
    yslb TEXT NOT NULL,                 -- 因素类别（yinsu leibie）：粉尘类/化学毒物/物理因素
    jxzd REAL NOT NULL,                 -- 接触限值（jiechu xianzhi），粉尘/毒物按 mg/m3，噪声按 dB(A)，高温按 ℃
    jcpl INTEGER NOT NULL               -- 监测周期（jiance zhouqi），月
);
CREATE TABLE gzb (
    gz_id INTEGER PRIMARY KEY,          -- 工人ID（gongren id）
    qy_id INTEGER NOT NULL REFERENCES qyb(qy_id), -- 所属企业ID
    gzxm TEXT NOT NULL,                 -- 工人姓名（gongren xingming）
    xb TEXT NOT NULL,                   -- 性别（xingbie）
    gw TEXT NOT NULL,                   -- 岗位（gangwei）
    rzrq TEXT NOT NULL,                 -- 入职日期（ruzhi riqi）YYYY-MM-DD
    gl REAL NOT NULL                    -- 工龄（gongling），年
);
CREATE TABLE gwjhb (
    gwjh_id INTEGER PRIMARY KEY,        -- 岗位接害ID（gangwei jiehai id）
    gz_id INTEGER NOT NULL REFERENCES gzb(gz_id), -- 工人ID
    whys_id INTEGER NOT NULL REFERENCES whysb(whys_id), -- 危害因素ID
    ksjcrq TEXT NOT NULL,               -- 开始接触日期（kaishi jiechu riqi）YYYY-MM-DD
    jcl REAL NOT NULL,                  -- 接触强度（jiechu qiangdu），按因素限值单位
    ffdj TEXT NOT NULL                  -- 防护等级（fanghu dengji）：全防护/半防护/无防护
);
CREATE TABLE zljcb (
    jc_id INTEGER PRIMARY KEY,          -- 检查ID（jiancha id）
    gz_id INTEGER NOT NULL REFERENCES gzb(gz_id), -- 工人ID
    jcrq TEXT NOT NULL,                 -- 检查日期（jiancha riqi）YYYY-MM-DD
    jclx TEXT NOT NULL,                 -- 检查类型（jiancha leixing）：上岗前/在岗期间/离岗时
    jcjg TEXT NOT NULL,                 -- 检查结论（jiancha jieguo）：未见异常/复查/疑似/职业禁忌
    jcfy REAL NOT NULL                  -- 检查费用（jiancha feiyong），元
);
CREATE TABLE zdb (
    zd_id INTEGER PRIMARY KEY,          -- 诊断ID（zhenduan id）
    gz_id INTEGER NOT NULL REFERENCES gzb(gz_id), -- 工人ID
    zdbm TEXT NOT NULL,                 -- 职业病病名（zhiyebing bingming）
    zdjb TEXT NOT NULL,                 -- 病情分期（bingqing fenqi），如 轻度/中度/贰期/急性/观察对象
    zdjg TEXT NOT NULL,                 -- 诊断结论（zhenduan jieguo）：确诊/疑似/排除
    zdrq TEXT NOT NULL,                 -- 诊断日期（zhenduan riqi）YYYY-MM-DD
    ldnl INTEGER NOT NULL DEFAULT 0     -- 劳动能力鉴定等级（laodong nengli jianding），0=未鉴定，1最重~10最轻
);
CREATE TABLE bgdb (
    bg_id INTEGER PRIMARY KEY,          -- 报告卡ID（baogao ka id）
    zd_id INTEGER NOT NULL REFERENCES zdb(zd_id), -- 诊断ID
    bgrq TEXT NOT NULL,                 -- 报告日期（baogao riqi）YYYY-MM-DD
    bgdw TEXT NOT NULL,                 -- 报告单位（baogao danwei）
    bgzt TEXT NOT NULL,                 -- 报告状态（baogao zhuangtai）：已网报/已审核/已订正
    dzcs INTEGER NOT NULL DEFAULT 0     -- 订正次数（dingzheng cishu）
);
CREATE TABLE gsrdb (
    gs_id INTEGER PRIMARY KEY,          -- 工伤ID（gongshang id）
    gz_id INTEGER NOT NULL REFERENCES gzb(gz_id), -- 工人ID
    sgrq TEXT NOT NULL,                 -- 事故日期（shigu riqi）YYYY-MM-DD
    sglx TEXT NOT NULL,                 -- 伤害类型（shanghai leixing）
    rdjg TEXT NOT NULL,                 -- 认定结论（rending jieguo）：已认定工伤/不予认定/撤回申请
    rdje REAL NOT NULL DEFAULT 0        -- 认定涉及金额（rending jine），元
);
CREATE TABLE zljl (
    zl_id INTEGER PRIMARY KEY,          -- 治疗ID（zhiliao id）
    zd_id INTEGER NOT NULL REFERENCES zdb(zd_id), -- 诊断ID
    zlfs TEXT NOT NULL,                 -- 治疗方式（zhiliao fangshi）
    ksrq TEXT NOT NULL,                 -- 开始日期（kaishi riqi）YYYY-MM-DD
    jsrq TEXT,                          -- 结束日期（jieshu riqi），在治/中断时为空
    zlfy REAL NOT NULL,                 -- 治疗费用（zhiliao feiyong），元
    zlzt TEXT NOT NULL                  -- 治疗状态（zhiliao zhuangtai）：在治/已完成/中断
);
CREATE TABLE sfjl (
    sf_id INTEGER PRIMARY KEY,          -- 随访ID（suifang id）
    zd_id INTEGER NOT NULL REFERENCES zdb(zd_id), -- 诊断ID
    sfrq TEXT NOT NULL,                 -- 随访日期（suifang riqi）YYYY-MM-DD
    sfjg TEXT NOT NULL,                 -- 随访结果（suifang jieguo）：稳定/好转/进展/失访
    fcyj TEXT NOT NULL,                 -- 复查意见（fucha yijian）
    sfpf INTEGER NOT NULL,              -- 健康评分（jiankang pingfen），0~100
    xyjcrq TEXT NOT NULL                -- 下次复查日期（xia ci fucha riqi）YYYY-MM-DD
);
CREATE TABLE pzb (
    pz_id INTEGER PRIMARY KEY,          -- 赔偿ID（peichang id）
    gz_id INTEGER NOT NULL REFERENCES gzb(gz_id), -- 工人ID
    pzlx TEXT NOT NULL,                 -- 赔偿类型（peichang leixing）：工伤保险基金/企业赔付/民政救助
    pje REAL NOT NULL,                  -- 赔偿金额（peichang jine），元
    pfrq TEXT,                          -- 赔付日期（peifu riqi），未拨付时为空
    pzzt TEXT NOT NULL                  -- 赔偿状态（peichang zhuangtai）：待核算/已拨付/异议中/已结案
);
CREATE TABLE dgb (
    dg_id INTEGER PRIMARY KEY,          -- 调岗ID（diaogang id）
    gz_id INTEGER NOT NULL REFERENCES gzb(gz_id), -- 工人ID
    ygw TEXT NOT NULL,                  -- 原岗位（yuan gangwei）
    xgw TEXT NOT NULL,                  -- 新岗位（xin gangwei）
    dgrq TEXT NOT NULL,                 -- 调岗日期（diaogang riqi）YYYY-MM-DD
    dgyy TEXT NOT NULL,                 -- 调岗原因（diaogang yuanyin）：职业禁忌/确诊调离/疑似调离/本人申请
    jtce REAL NOT NULL                  -- 岗位津贴差额（jintie chae），新岗位-原岗位，元/月
);
CREATE TABLE pxjl (
    px_id INTEGER PRIMARY KEY,          -- 培训ID（peixun id）
    qy_id INTEGER NOT NULL REFERENCES qyb(qy_id), -- 企业ID
    pxrq TEXT NOT NULL,                 -- 培训日期（peixun riqi）YYYY-MM-DD
    pxnr TEXT NOT NULL,                 -- 培训内容（peixun neirong）
    cjrs INTEGER NOT NULL,              -- 参加人数（canjia renshu）
    khdf REAL NOT NULL                  -- 考核平均分（kaohe pingjun fen），0~100
);
-- >>> SEEDS
INSERT INTO qyb VALUES (1,'华峰化工股份有限公司','绍兴','化工',1860,'高'),(2,'青龙矿业集团','攀枝花','矿山',3200,'高'),(3,'宏远机械制造厂','无锡','机械',950,'中'),(4,'晶磊建材有限公司','佛山','建材',1200,'中'),(5,'新冶特种钢厂','马鞍山','冶金',2400,'高'),(6,'蓝湾电子科技园','苏州','电子',4100,'低');
INSERT INTO whysb VALUES (1,'矽尘（游离二氧化硅）','粉尘类',1.0,6),(2,'电焊烟尘','粉尘类',4.0,12),(3,'苯系物（苯、甲苯、二甲苯）','化学毒物',6.0,3),(4,'铅烟','化学毒物',0.03,6),(5,'噪声','物理因素',85.0,12),(6,'高温','物理因素',35.0,6),(7,'氯气','化学毒物',1.0,3),(8,'紫外辐射','物理因素',5.0,12);
INSERT INTO gzb VALUES (1,1,'唐建坤','男','反应釜操作工','2018-03-12',8.0),(2,1,'吴桂芳','女','调漆工','2020-06-25',6.0),(3,2,'冉光辉','男','井下采掘工','2015-09-02',11.0),(4,2,'田茂才','男','爆破辅助工','2019-04-18',7.0),(5,3,'许建军','男','电焊工','2021-02-08',5.0),(6,3,'沈丽华','女','喷漆工','2022-10-15',4.0),(7,4,'廖成林','男','窑炉巡检工','2017-07-30',9.0),(8,4,'邓春燕','女','包装工','2023-05-22',3.0),(9,5,'贾守业','男','轧钢操作工','2016-11-11',10.0),(10,5,'范文娟','女','天车工','2021-08-03',5.0),(11,6,'蒋一帆','男','SMT 贴片工','2024-03-14',2.0),(12,6,'穆彤彤','女','无尘车间质检员','2025-06-09',1.0);
INSERT INTO gwjhb VALUES (1,1,3,'2018-04-01',5.2,'半防护'),(2,2,3,'2020-07-05',6.8,'无防护'),(3,3,1,'2015-10-01',9.5,'半防护'),(4,4,1,'2019-05-10',7.8,'半防护'),(5,5,2,'2021-03-01',5.5,'半防护'),(6,5,8,'2021-03-01',6.0,'无防护'),(7,6,3,'2022-11-01',7.4,'无防护'),(8,7,6,'2017-08-15',38.0,'半防护'),(9,8,2,'2023-06-01',4.2,'半防护'),(10,9,5,'2016-12-01',91.0,'无防护'),(11,10,5,'2021-09-01',88.0,'半防护'),(12,11,4,'2024-04-01',0.02,'全防护');
INSERT INTO zljcb VALUES (1,1,'2023-04-11','在岗期间','未见异常',380.00),(2,2,'2024-05-16','在岗期间','复查',420.00),(3,3,'2024-03-22','在岗期间','疑似',560.00),(4,4,'2023-09-14','在岗期间','未见异常',380.00),(5,5,'2024-06-09','在岗期间','职业禁忌',510.00),(6,6,'2025-01-12','在岗期间','疑似',540.00),(7,7,'2024-08-20','在岗期间','未见异常',350.00),(8,8,'2025-07-01','上岗前','未见异常',260.00),(9,9,'2024-11-05','在岗期间','疑似',580.00),(10,10,'2025-11-20','在岗期间','未见异常',360.00),(11,11,'2025-09-30','上岗前','未见异常',250.00),(12,3,'2025-04-25','离岗时','复查',620.00);
INSERT INTO zdb VALUES (1,3,'职业性尘肺病','贰期','确诊','2024-05-20',4),(2,6,'职业性慢性苯中毒','轻度','确诊','2025-02-14',8),(3,9,'职业性噪声聋','中度','确诊','2025-01-08',6),(4,5,'电光性眼炎','急性','确诊','2024-08-02',10),(5,2,'职业性慢性苯中毒','观察对象','疑似','2024-12-18',0),(6,10,'职业性噪声聋','轻度','疑似','2026-01-22',0),(7,1,'职业性慢性苯中毒','轻度','排除','2023-10-09',0),(8,7,'职业性中暑','轻度','确诊','2024-07-21',10);
INSERT INTO bgdb VALUES (1,1,'2024-05-22','绍兴市职业病防治院','已审核',0),(2,2,'2025-02-16','无锡市职业病防治院','已审核',0),(3,3,'2025-01-10','攀枝花市疾病预防控制中心','已审核',0),(4,4,'2024-08-04','无锡市职业病防治院','已审核',0),(5,5,'2024-12-20','绍兴市职业病防治院','已订正',1),(6,6,'2026-01-24','马鞍山市职业病防治院','已网报',0);
INSERT INTO gsrdb VALUES (1,4,'2023-11-06','巷道冒顶砸伤','已认定工伤',86000.00),(2,9,'2024-02-17','高温灼烫','不予认定',0),(3,3,'2022-08-25','井下运输事故挫伤','已认定工伤',54000.00),(4,7,'2024-07-21','职业性中暑','已认定工伤',12000.00),(5,12,'2025-05-30','车间叉车碰撞','撤回申请',0),(6,10,'2025-09-12','天车吊物撞击','已认定工伤',32000.00);
INSERT INTO zljl VALUES (1,1,'大容量肺灌洗','2024-06-05','2024-07-02',68000.00,'已完成'),(2,2,'护肝解毒药物治疗','2025-03-02','2025-05-18',24000.00,'已完成'),(3,3,'助听器验配','2025-02-11','2025-03-20',15600.00,'已完成'),(4,4,'抗生素滴眼+包扎','2024-08-02','2024-08-16',1800.00,'已完成'),(5,2,'调离接触+定期护肝治疗','2025-03-10',NULL,32000.00,'在治'),(6,6,'听力康复训练','2026-02-09',NULL,22000.00,'在治'),(7,8,'补液降温监护','2024-07-21','2024-07-26',4200.00,'已完成'),(8,1,'氧疗+止咳平喘','2026-03-15',NULL,18500.00,'中断');
INSERT INTO sfjl VALUES (1,1,'2025-06-20','进展','建议年度复查肺功能与血气分析',46,'2026-06-18'),(2,1,'2026-06-18','稳定','继续观察，避免呼吸道感染',52,'2026-12-15'),(3,2,'2025-08-15','好转','血象指标回升，维持护肝治疗',70,'2026-02-15'),(4,2,'2026-02-16','稳定','维持调离状态',72,'2026-08-16'),(5,3,'2025-04-10','稳定','助听器定期调试',66,'2025-10-10'),(6,4,'2024-09-01','好转','眼部症状消失',88,'2025-03-01'),(7,7,'2024-08-10','稳定','中暑后血压监测',82,'2025-02-10'),(8,6,'2026-03-12','进展','白细胞持续偏低，建议住院',40,'2026-06-12');
INSERT INTO pzb VALUES (1,3,'工伤保险基金',186000.00,'2024-07-02','已拨付'),(2,4,'工伤保险基金',86000.00,'2024-01-15','已拨付'),(3,9,'企业赔付',58000.00,'2025-03-22','已拨付'),(4,7,'企业赔付',12000.00,'2024-09-05','已拨付'),(5,6,'民政救助',8000.00,'2025-05-11','异议中'),(6,10,'工伤保险基金',32000.00,'2025-11-28','待核算'),(7,2,'企业赔付',15000.00,'2026-04-20','待核算'),(8,3,'企业赔付',45000.00,'2026-05-15','已结案');
INSERT INTO dgb VALUES (1,5,'电焊工','仓储管理员','2024-09-01','职业禁忌',-300.00),(2,6,'喷漆工','仓库收发员','2025-03-01','确诊调离',-450.00),(3,9,'轧钢操作工','门卫值班','2025-02-20','确诊调离',-600.00),(4,10,'天车工','车间台账员','2026-03-01','疑似调离',-200.00),(5,2,'调漆工','调漆工艺员','2024-12-01','本人申请',150.00),(6,3,'井下采掘工','井口材料保管员','2024-06-10','确诊调离',-500.00);
INSERT INTO pxjl VALUES (1,1,'2024-03-15','有机溶剂防护与面罩气密性检查',86,91.5),(2,2,'2023-06-20','尘肺防治与湿式作业规范',120,88.0),(3,3,'2024-09-10','化学品泄漏应急处置',60,85.2),(4,4,'2025-05-18','高温作业与中暑急救',95,92.0),(5,5,'2025-11-06','噪声防护与耳塞正确佩戴',110,87.6),(6,6,'2026-04-22','电子行业焊锡烟尘防护',75,90.4);
