-- SQLSparrow schema s0213 · 领域=医院 · naming=pinyin · comments=yes
-- 业务子域：血液透析中心管理
-- >>> DDL
CREATE TABLE hzb (
    hz_id INTEGER PRIMARY KEY,          -- 患者ID（huanzhe id）
    xm TEXT NOT NULL,                   -- 姓名（xingming）
    xb TEXT NOT NULL,                   -- 性别（xingbie）
    csrq TEXT NOT NULL,                 -- 出生日期（chusheng riqi）YYYY-MM-DD
    zzbm TEXT NOT NULL,                 -- 就诊编号（jiuzhen bianhao）
    dxzd TEXT NOT NULL,                 -- 典型诊断（dianxing zhenduan）
    rzrq TEXT NOT NULL,                 -- 入中心日期（ru zhongxin riqi）YYYY-MM-DD
    zt TEXT NOT NULL,                   -- 患者状态（zhuangtai）：在透/转院/肾移植/暂停透析/终止治疗
    tz REAL NOT NULL                    -- 体重（tizhong），kg
);
CREATE TABLE txjb (
    txj_id INTEGER PRIMARY KEY,         -- 透析机ID（touxi ji id）
    xh TEXT NOT NULL,                   -- 型号（xinghao）
    sccj TEXT NOT NULL,                 -- 生产厂商（shengchang changjia）
    azrq TEXT NOT NULL,                 -- 安装日期（anzhuang riqi）YYYY-MM-DD
    edxl INTEGER NOT NULL,              -- 额定血流量（eding xueliuliang），ml/min
    zt TEXT NOT NULL                    -- 设备状态（zhuangtai）：正常运行/维修中/停用
);
CREATE TABLE tlglb (
    tl_id INTEGER PRIMARY KEY,          -- 通路ID（tonglu id）
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    tlxs TEXT NOT NULL,                 -- 通路形式（tonglu xingshi）：自体动静脉内瘘/人造血管内瘘/中心静脉导管
    jlrq TEXT NOT NULL,                 -- 建立日期（jianli riqi）YYYY-MM-DD
    sjwz TEXT NOT NULL,                 -- 位置（shiti weizhi）
    zt TEXT NOT NULL,                   -- 通路状态（zhuangtai）：使用中/已闭塞/待评估/已废弃
    czzs INTEGER NOT NULL DEFAULT 0     -- 穿刺次数（chuanci cishu）
);
CREATE TABLE txjhb (
    jh_id INTEGER PRIMARY KEY,          -- 计划ID（jihua id）
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    txfs TEXT NOT NULL,                 -- 透析方式（touxi fangshi）：HD/HDF/HP+HD
    zq TEXT NOT NULL,                   -- 频次（pinlv）：每周3次/每周2次
    sc REAL NOT NULL,                   -- 单次时长（shichang），小时
    ksrq TEXT NOT NULL,                 -- 开始日期（kaishi riqi）YYYY-MM-DD
    jzrq TEXT,                          -- 截止日期（jiezhi riqi），执行中为空
    zt TEXT NOT NULL                    -- 计划状态（zhuangtai）：执行中/暂停/已结束
);
CREATE TABLE txjlb (
    jl_id INTEGER PRIMARY KEY,          -- 记录ID（jilu id）
    jh_id INTEGER NOT NULL REFERENCES txjhb(jh_id), -- 计划ID
    txj_id INTEGER NOT NULL REFERENCES txjb(txj_id), -- 透析机ID
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    txrq TEXT NOT NULL,                 -- 透析日期（touxi riqi）YYYY-MM-DD
    clzl INTEGER NOT NULL,              -- 超滤量（chaolv liang），ml
    gzt REAL NOT NULL,                  -- 干体重（ganti zhong），kg
    qy INTEGER NOT NULL,                -- 透析前收缩压（qian shousuoya），mmHg
    hy INTEGER NOT NULL,                -- 透析后收缩压（hou shousuoya），mmHg
    wcb TEXT NOT NULL                   -- 完成情况（wancheng qingkuang）：顺利完成/提前下机/终止
);
CREATE TABLE hyjcb (
    jc_id INTEGER PRIMARY KEY,          -- 检查ID（jiancha id）
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    jcrq TEXT NOT NULL,                 -- 检查日期（jiancha riqi）YYYY-MM-DD
    jg REAL NOT NULL,                   -- 肌酐（jigan），μmol/L
    xj REAL NOT NULL,                   -- 血钾（xuejia），mmol/L
    xxdb REAL NOT NULL,                 -- 血红蛋白（xuehong danbai），g/L
    xgai REAL NOT NULL,                 -- 血钙（xuegai），mmol/L
    xl REAL NOT NULL,                   -- 血磷（xuelin），mmol/L
    ktv REAL NOT NULL                   -- KT/V 透析充分性指数
);
CREATE TABLE yzb (
    yz_id INTEGER PRIMARY KEY,          -- 医嘱ID（yizhu id）
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    ypmc TEXT NOT NULL,                 -- 药品名称（yaopin mingcheng）
    yl REAL NOT NULL,                   -- 单次用量（yongliang）
    dw TEXT NOT NULL,                   -- 单位（danwei）：万单位/mg/g/ml/μg
    pf TEXT NOT NULL,                   -- 频次（pinci）：每周3次/每周2次/每周一次/每日一次/每日两次/每日三次
    qs TEXT NOT NULL,                   -- 途径（qushu）：皮下/静脉/口服
    qyrq TEXT NOT NULL,                 -- 起用日期（qiyong riqi）YYYY-MM-DD
    zt TEXT NOT NULL                    -- 医嘱状态（zhuangtai）：使用中/已停用
);
CREATE TABLE hsb (
    hs_id INTEGER PRIMARY KEY,          -- 护士ID（hushi id）
    xm TEXT NOT NULL,                   -- 姓名（xingming）
    zw TEXT NOT NULL,                   -- 职务（zhiwu）：护士长/责任护士/透析技师
    rzrq TEXT NOT NULL,                 -- 入职日期（ruzhi riqi）YYYY-MM-DD
    gzh INTEGER NOT NULL                -- 工号（gonghao）
);
CREATE TABLE hljlb (
    hl_id INTEGER PRIMARY KEY,          -- 护理记录ID（huli jilu id）
    jl_id INTEGER NOT NULL REFERENCES txjlb(jl_id), -- 透析记录ID
    hs_id INTEGER NOT NULL REFERENCES hsb(hs_id), -- 护士ID
    hlsj TEXT NOT NULL,                 -- 护理时间（huli shijian）YYYY-MM-DD
    tw REAL NOT NULL,                   -- 体温（tiwen），℃
    bz TEXT NOT NULL                    -- 护理要点备注（beizhu）
);
CREATE TABLE hcb (
    bc_id INTEGER PRIMARY KEY,          -- 耗材ID（haocai id）
    bcmc TEXT NOT NULL,                 -- 耗材名称（haocai mingcheng）
    gg TEXT NOT NULL,                   -- 规格（guige）
    dw TEXT NOT NULL,                   -- 单位（danwei）：支/套/袋/桶
    kc INTEGER NOT NULL DEFAULT 0,      -- 库存量（kucun liang）
    dj REAL NOT NULL                    -- 单价（danjia），元
);
CREATE TABLE lyjlb (
    ly_id INTEGER PRIMARY KEY,          -- 领用ID（lingyong id）
    jl_id INTEGER NOT NULL REFERENCES txjlb(jl_id), -- 透析记录ID
    bc_id INTEGER NOT NULL REFERENCES hcb(bc_id), -- 耗材ID
    hs_id INTEGER NOT NULL REFERENCES hsb(hs_id), -- 领用护士ID
    lysl INTEGER NOT NULL,              -- 领用数量（lingyong shuliang）
    lysj TEXT NOT NULL                  -- 领用日期（lingyong riqi）YYYY-MM-DD
);
CREATE TABLE bfzjlb (
    bfz_id INTEGER PRIMARY KEY,         -- 并发症记录ID（bingfazheng jilu id）
    jl_id INTEGER NOT NULL REFERENCES txjlb(jl_id), -- 透析记录ID
    bflx TEXT NOT NULL,                 -- 并发症类型（bingfa leixing）：低血压/肌肉痉挛/心律失常/失衡综合征
    fssj TEXT NOT NULL,                 -- 发生时间（fasheng shijian）YYYY-MM-DD HH:MM
    zddb INTEGER NOT NULL,              -- 最低收缩压（zuidi shousuoya），mmHg
    clfs TEXT NOT NULL,                 -- 处理方式（chuli fangshi）
    zt TEXT NOT NULL                    -- 转归（zhuangui）：缓解/提前下机/终止透析
);
CREATE TABLE pbb (
    pb_id INTEGER PRIMARY KEY,          -- 排班ID（paiban id）
    hs_id INTEGER NOT NULL REFERENCES hsb(hs_id), -- 护士ID
    bcrq TEXT NOT NULL,                 -- 排班日期（paiban riqi）YYYY-MM-DD
    bc TEXT NOT NULL,                   -- 班次（banci）：早班/中班/晚班
    jws INTEGER NOT NULL                -- 负责机位数（jiwei shu）
);
CREATE TABLE pgjlb (
    pg_id INTEGER PRIMARY KEY,          -- 评估ID（pinggu id）
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    pgrq TEXT NOT NULL,                 -- 评估日期（pinggu riqi）YYYY-MM-DD
    yypf INTEGER NOT NULL,              -- 营养评分（yingyang pingfen），SGA 7~35 分越低越好
    zsqk INTEGER NOT NULL,              -- 生存质量评分（shengcun zhiliang），0~100
    ysjy TEXT NOT NULL                  -- 医生建议（yisheng jianyi）
);
CREATE TABLE fyjlb (
    fy_id INTEGER PRIMARY KEY,          -- 费用ID（feiyong id）
    hz_id INTEGER NOT NULL REFERENCES hzb(hz_id), -- 患者ID
    fyxrq TEXT NOT NULL,                -- 费用日期（feiyong riqi）YYYY-MM-DD
    fxm TEXT NOT NULL,                  -- 费用项目（feiyong xiangmu）
    je REAL NOT NULL,                   -- 金额（jine），元
    zffs TEXT NOT NULL                  -- 支付方式（zhifu fangshi）：职工医保/居民医保/自费/商业保险
);
-- >>> SEEDS
INSERT INTO hzb VALUES (1,'蒋文柏','男','1968-04-12','ZJ2022-0031','慢性肾脏病5期','2022-03-08','在透',65.4),(2,'池晚晴','女','1975-09-30','ZJ2022-0107','糖尿病肾病CKD5期','2022-06-15','在透',58.2),(3,'卫子安','男','1959-01-22','ZJ2022-0489','高血压肾病CKD5期','2022-10-11','转院',70.1),(4,'桑雅芝','女','1983-07-08','ZJ2023-0215','狼疮性肾炎CKD5期','2023-02-27','在透',52.6),(5,'闻人浩','男','1990-11-05','ZJ2023-0688','IgA肾病CKD5期','2023-08-19','在透',72.3),(6,'尹初瑶','女','1966-03-17','ZJ2023-0912','多囊肾CKD5期','2023-12-02','在透',55.8),(7,'逄志远','男','1971-06-25','ZJ2024-0043','慢性肾小球肾炎CKD5期','2024-01-26','在透',68.9),(8,'米雪松','男','1955-12-09','ZJ2024-0577','肾淀粉样变','2024-05-14','肾移植',75.0),(9,'蔚蓝','女','1978-02-28','ZJ2024-0832','糖尿病肾病CKD5期','2024-09-09','在透',60.5),(10,'宦明轩','男','1987-08-16','ZJ2025-0126','梗阻性肾病CKD5期','2025-03-21','暂停透析',66.7),(11,'荣秋玥','女','1994-05-11','ZJ2025-0648','反流性肾病CKD5期','2025-07-08','在透',54.3),(12,'匡俊哲','男','1963-10-19','ZJ2026-0085','高血压肾病CKD5期','2026-01-13','暂停透析',62.8);
INSERT INTO txjb VALUES (1,'费森尤斯4008S','费森尤斯医疗','2022-01-20',500,'正常运行'),(2,'费森尤斯4008S','费森尤斯医疗','2022-01-20',500,'正常运行'),(3,'尼普洛SURDIAL-55Plus','尼普洛','2022-08-16',500,'正常运行'),(4,'贝朗Dialog+iQ','贝朗医疗','2023-03-30',500,'维修中'),(5,'山外山SWS-4000A','山外山科技','2023-09-08',450,'正常运行'),(6,'威高DBB-27C','日机装','2024-04-18',500,'正常运行'),(7,'费森尤斯5008S','费森尤斯医疗','2025-02-25',500,'正常运行'),(8,'健帆JF-800A','健帆生物','2025-10-11',350,'停用');
INSERT INTO tlglb VALUES (1,1,'自体动静脉内瘘','2022-02-20','左前臂','使用中',186),(2,2,'中心静脉导管','2022-06-10','右颈内静脉','使用中',0),(3,3,'自体动静脉内瘘','2022-09-15','右前臂','已闭塞',203),(4,3,'人造血管内瘘','2024-11-05','左前臂','使用中',88),(5,4,'自体动静脉内瘘','2023-03-10','左前臂','使用中',155),(6,4,'中心静脉导管','2022-12-28','右股静脉','已废弃',0),(7,5,'自体动静脉内瘘','2023-07-30','左前臂','使用中',132),(8,6,'自体动静脉内瘘','2023-11-20','右前臂','使用中',120),(9,7,'自体动静脉内瘘','2024-02-05','左前臂','使用中',145),(10,9,'人造血管内瘘','2024-10-16','右前臂','使用中',95),(11,10,'自体动静脉内瘘','2025-04-22','左前臂','待评估',60),(12,11,'中心静脉导管','2025-07-12','右颈内静脉','使用中',0);
INSERT INTO txjhb VALUES (1,1,'HD','每周3次',4.0,'2022-03-10',NULL,'执行中'),(2,2,'HDF','每周3次',4.0,'2022-06-20',NULL,'执行中'),(3,3,'HD','每周3次',4.5,'2022-10-15','2024-10-10','已结束'),(4,4,'HDF','每周3次',4.0,'2023-03-01',NULL,'执行中'),(5,5,'HD','每周3次',4.0,'2023-08-25',NULL,'执行中'),(6,6,'HD','每周2次',3.5,'2023-12-08',NULL,'执行中'),(7,7,'HP+HD','每周3次',4.0,'2024-02-01',NULL,'执行中'),(8,8,'HD','每周3次',4.0,'2024-05-20','2024-12-15','已结束'),(9,9,'HDF','每周3次',4.0,'2024-09-15',NULL,'执行中'),(10,10,'HD','每周3次',4.0,'2025-03-26',NULL,'暂停'),(11,11,'HD','每周3次',3.5,'2025-07-15',NULL,'执行中'),(12,12,'HD','每周3次',4.0,'2026-01-18',NULL,'暂停');
INSERT INTO txjlb VALUES (1,1,1,1,'2026-10-06',2800,65.2,148,132,'顺利完成'),(2,1,2,1,'2026-10-09',2600,65.0,142,128,'顺利完成'),(3,1,1,1,'2026-10-13',3000,64.8,156,134,'提前下机'),(4,2,3,2,'2026-10-07',2500,58.0,138,126,'顺利完成'),(5,2,3,2,'2026-10-10',2400,57.6,144,130,'顺利完成'),(6,4,6,4,'2026-10-08',2200,52.4,132,118,'顺利完成'),(7,4,6,4,'2026-10-11',2400,52.1,128,116,'顺利完成'),(8,5,5,5,'2026-10-06',2900,72.0,150,138,'顺利完成'),(9,5,7,5,'2026-10-09',3100,71.8,158,140,'顺利完成'),(10,6,2,6,'2026-10-08',1900,55.6,136,122,'顺利完成'),(11,7,5,7,'2026-10-07',2600,68.7,146,130,'顺利完成'),(12,7,6,7,'2026-10-10',2800,68.5,152,134,'顺利完成'),(13,9,7,9,'2026-10-06',2300,60.3,134,122,'顺利完成'),(14,9,1,9,'2026-10-09',2500,60.1,140,128,'顺利完成'),(15,11,3,11,'2026-10-08',1800,54.1,130,120,'顺利完成'),(16,10,1,10,'2025-04-02',2700,66.5,144,126,'提前下机'),(17,10,2,10,'2025-04-05',2800,66.2,150,132,'顺利完成'),(18,11,3,11,'2025-08-15',2000,54.0,128,118,'终止'),(19,5,5,5,'2025-11-20',3000,71.9,154,136,'顺利完成'),(20,9,7,9,'2024-12-11',2400,60.0,138,124,'顺利完成');
INSERT INTO hyjcb VALUES (1,1,'2026-09-28',862.4,5.1,108,2.28,1.85,1.42),(2,1,'2026-06-25',845.1,4.8,112,2.31,1.62,1.51),(3,2,'2026-09-30',618.3,5.4,95,2.18,2.24,1.28),(4,2,'2026-05-12',655.7,5.0,99,2.05,1.98,1.35),(5,4,'2026-10-02',542.6,4.6,118,2.36,1.45,1.58),(6,5,'2026-09-25',798.2,5.2,124,2.40,2.02,1.46),(7,5,'2026-03-18',812.5,4.9,120,2.33,1.87,1.39),(8,6,'2026-08-20',571.9,4.4,102,2.15,1.58,1.22),(9,7,'2026-10-03',689.4,5.6,116,2.26,2.15,1.33),(10,9,'2026-09-22',486.2,4.3,104,2.12,1.71,1.61),(11,10,'2026-04-15',731.8,5.3,110,2.21,1.93,1.30),(12,11,'2026-10-05',398.5,4.1,121,2.30,1.38,1.65),(13,1,'2025-12-14',889.3,5.5,98,2.26,2.31,1.24),(14,7,'2025-06-08',702.6,5.2,113,2.29,1.76,1.37),(15,9,'2025-02-11',512.7,4.7,100,2.08,1.66,1.48);
INSERT INTO yzb VALUES (1,1,'促红素注射液',1.0,'万单位','每周3次','皮下','2022-04-01','使用中'),(2,1,'骨化三醇胶丸',0.25,'μg','每日一次','口服','2022-05-15','使用中'),(3,1,'蔗糖铁注射液',100.0,'mg','每周一次','静脉','2026-09-01','已停用'),(4,2,'甘精胰岛素',12.0,'单位','每日一次','皮下','2022-07-01','使用中'),(5,2,'司维拉姆',800.0,'mg','每日三次','口服','2023-01-10','使用中'),(6,4,'碳酸钙D3',600.0,'mg','每日两次','口服','2023-04-01','使用中'),(7,5,'左卡尼汀',1.0,'g','每周3次','静脉','2023-09-01','使用中'),(8,6,'促红素注射液',0.8,'万单位','每周2次','皮下','2024-01-05','使用中'),(9,7,'骨化三醇胶丸',0.5,'μg','每日一次','口服','2024-03-01','使用中'),(10,9,'阿法骨化醇',0.5,'μg','每日一次','口服','2024-10-01','使用中'),(11,10,'促红素注射液',1.2,'万单位','每周3次','皮下','2025-04-01','已停用'),(12,11,'蔗糖铁注射液',100.0,'mg','每周一次','静脉','2025-08-01','使用中');
INSERT INTO hsb VALUES (1,'孟繁露','护士长','2022-01-10',1024),(2,'时越','责任护士','2022-05-16',1025),(3,'阮清嘉','责任护士','2023-03-20',1031),(4,'鲁向阳','透析技师','2022-11-02',1036),(5,'尤佳音','责任护士','2024-07-18',1042),(6,'车明宇','透析技师','2025-09-01',1047);
INSERT INTO hljlb VALUES (1,1,2,'2026-10-06',36.5,'内瘘穿刺一次成功，血流量250ml/min'),(2,3,5,'2026-10-13',36.2,'透析1小时血压降至102/60，减慢血流量'),(3,4,2,'2026-10-07',36.8,'导管换药，敷料干燥'),(4,6,3,'2026-10-08',36.4,'患者诉小腿痉挛，予按摩缓解'),(5,8,5,'2026-10-06',36.7,'低血糖风险，透析中进食饼干'),(6,9,2,'2026-10-09',36.3,'穿刺处轻微渗血，压迫止血'),(7,11,3,'2026-10-08',36.6,'新患者宣教完成'),(8,12,2,'2026-10-10',36.5,'静脉壶凝血风险，追加生理盐水冲洗'),(9,14,6,'2026-10-09',36.4,'患者无特殊不适'),(10,19,5,'2025-11-20',36.9,'透析结束时血压偏低，观察30分钟离院');
INSERT INTO hcb VALUES (1,'透析器FX80','高通量1.4㎡','支',120,218.00),(2,'透析器F16','低通量1.6㎡','支',80,165.00),(3,'血液管路A15','标准','套',95,68.00),(4,'内瘘穿刺针16G','不锈钢','支',200,8.50),(5,'中心静脉导管包','12Fr','套',12,480.00),(6,'生理盐水500ml','软袋','袋',300,4.20),(7,'一次性置换液袋','5L','袋',45,156.00),(8,'碳酸氢盐干粉筒','B干粉','桶',30,92.00);
INSERT INTO lyjlb VALUES (1,1,1,2,1,'2026-10-06'),(2,1,3,2,1,'2026-10-06'),(3,1,4,2,2,'2026-10-06'),(4,4,5,2,1,'2026-10-07'),(5,6,1,3,1,'2026-10-08'),(6,6,6,3,2,'2026-10-08'),(7,8,7,5,2,'2026-10-06'),(8,8,1,5,1,'2026-10-06'),(9,13,1,2,1,'2026-10-06'),(10,15,2,3,1,'2026-10-08'),(11,18,6,2,1,'2025-08-15'),(12,20,3,6,1,'2024-12-11');
INSERT INTO bfzjlb VALUES (1,3,'低血压','2026-10-13 10:25',98,'减慢血流量并输注生理盐水','缓解'),(2,4,'肌肉痉挛','2026-10-07 11:40',112,'按摩下肢并降低超滤速度','缓解'),(3,8,'低血压','2026-10-06 10:05',92,'停止超滤观察','缓解'),(4,11,'心律失常','2026-10-07 12:10',86,'减慢血流量并吸氧','提前下机'),(5,16,'失衡综合征','2025-04-02 11:20',108,'静脉滴注50%葡萄糖','缓解'),(6,18,'低血压','2025-08-15 10:40',85,'立即回血终止透析','终止透析'),(7,2,'肌肉痉挛','2024-09-26 10:15',118,'按摩并降低超滤速度','缓解'),(8,19,'低血压','2025-11-20 11:05',90,'输注生理盐水','缓解');
INSERT INTO pbb VALUES (1,1,'2026-10-06','早班',8),(2,2,'2026-10-06','早班',4),(3,3,'2026-10-06','中班',6),(4,4,'2026-10-07','早班',5),(5,5,'2026-10-06','中班',5),(6,6,'2026-10-08','晚班',6),(7,2,'2026-10-09','早班',4),(8,5,'2025-11-20','晚班',5),(9,1,'2026-10-13','早班',8),(10,3,'2026-10-10','中班',6);
INSERT INTO pgjlb VALUES (1,1,'2026-09-15',18,72,'建议增加优质蛋白摄入，控制磷摄入'),(2,2,'2026-09-18',21,65,'血糖控制欠佳，建议内分泌联合随访'),(3,4,'2026-10-08',12,81,'总体平稳，继续当前方案'),(4,5,'2026-09-20',15,78,'心肺耐力较好，鼓励规律有氧运动'),(5,6,'2026-08-25',19,60,'食欲下降，已约营养科会诊'),(6,7,'2026-10-10',16,75,'血磷偏高，强化磷结合剂使用教育'),(7,9,'2026-09-22',13,83,'各项指标达标，依从性良好'),(8,11,'2026-10-05',20,68,'导管使用已超期，建议尽快建立内瘘');
INSERT INTO fyjlb VALUES (1,1,'2026-10-13','透析治疗费',480.00,'职工医保'),(2,1,'2026-10-13','透析耗材费',312.00,'职工医保'),(3,2,'2026-10-10','透析治疗费',520.00,'居民医保'),(4,2,'2026-10-10','血液透析滤过费',680.00,'居民医保'),(5,4,'2026-10-11','透析治疗费',480.00,'职工医保'),(6,5,'2026-10-09','透析治疗费',480.00,'职工医保'),(7,5,'2026-10-09','药品费',156.40,'职工医保'),(8,6,'2026-10-08','透析治疗费',520.00,'居民医保'),(9,7,'2026-10-10','化验费',268.00,'职工医保'),(10,9,'2026-10-09','透析治疗费',480.00,'职工医保'),(11,11,'2026-10-08','中心静脉导管护理费',95.00,'居民医保'),(12,11,'2026-10-08','透析治疗费',520.00,'居民医保'),(13,1,'2022-04-18','血管通路手术费',3800.00,'商业保险'),(14,3,'2023-05-12','血管通路手术费',12600.00,'自费'),(15,10,'2025-04-05','透析治疗费',480.00,'职工医保');
