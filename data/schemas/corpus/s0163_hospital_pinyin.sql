-- SQLSparrow schema s0163 · 领域=医院 · naming=pinyin · comments=yes
-- >>> DDL
-- ksb = 科室表
CREATE TABLE ksb (
    ksid INTEGER PRIMARY KEY,          -- ksid=科室ID
    ksmc TEXT NOT NULL,                -- ksmc=科室名称
    kszr TEXT NOT NULL,                -- kszr=科主任
    cws INTEGER NOT NULL               -- cws=床位数
);
-- ysxxb = 医生信息表
CREATE TABLE ysxxb (
    ysid INTEGER PRIMARY KEY,          -- ysid=医生ID
    ysxm TEXT NOT NULL,                -- ysxm=医生姓名
    xb TEXT NOT NULL,                  -- xb=性别(男/女)
    nl INTEGER NOT NULL,               -- nl=年龄
    zc TEXT NOT NULL,                  -- zc=职称(主任医师/副主任医师/主治医师/住院医师)
    ksid INTEGER NOT NULL REFERENCES ksb(ksid),     -- ksid=科室ID
    ryrsj TEXT NOT NULL                -- ryrsj=入职时间(YYYY-MM-DD)
);
-- hsb = 护士表
CREATE TABLE hsb (
    hsid INTEGER PRIMARY KEY,          -- hsid=护士ID
    hsxm TEXT NOT NULL,                -- hsxm=护士姓名
    xb TEXT NOT NULL,                  -- xb=性别(男/女)
    zc TEXT NOT NULL,                  -- zc=职称(护士长/主管护师/护师/护士)
    ksid INTEGER NOT NULL REFERENCES ksb(ksid),     -- ksid=科室ID
    gznx INTEGER NOT NULL              -- gznx=工作年限(年)
);
-- hzxxb = 患者信息表
CREATE TABLE hzxxb (
    hzid INTEGER PRIMARY KEY,          -- hzid=患者ID
    xm TEXT NOT NULL,                  -- xm=姓名
    xb TEXT NOT NULL,                  -- xb=性别(男/女)
    nl INTEGER NOT NULL,               -- nl=年龄
    sjhm TEXT NOT NULL,                -- sjhm=手机号码
    ybh TEXT NOT NULL,                 -- ybh=医保号
    jjrxm TEXT NOT NULL                -- jjrxm=紧急联系人姓名
);
-- ghb = 挂号表
CREATE TABLE ghb (
    ghid INTEGER PRIMARY KEY,          -- ghid=挂号ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    ksid INTEGER NOT NULL REFERENCES ksb(ksid),     -- ksid=科室ID
    ysid INTEGER NOT NULL REFERENCES ysxxb(ysid),   -- ysid=医生ID
    ghrq TEXT NOT NULL,                -- ghrq=挂号日期(YYYY-MM-DD)
    ghle TEXT NOT NULL,                -- ghle=挂号类别(普通/专家)
    fy REAL NOT NULL                   -- fy=挂号费用(元)
);
-- mzjlcb = 门诊就诊表
CREATE TABLE mzjlcb (
    mzid INTEGER PRIMARY KEY,          -- mzid=门诊ID
    ghid INTEGER NOT NULL REFERENCES ghb(ghid),     -- ghid=挂号ID
    ysid INTEGER NOT NULL REFERENCES ysxxb(ysid),   -- ysid=医生ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    jzrq TEXT NOT NULL,                -- jzrq=就诊日期(YYYY-MM-DD)
    zzms TEXT NOT NULL,                -- zzms=症状描述
    zdjg TEXT NOT NULL,                -- zdjg=诊断结果
    fzbs INTEGER NOT NULL              -- fzbs=复诊标志(0/1)
);
-- zyb = 住院表
CREATE TABLE zyb (
    zyid INTEGER PRIMARY KEY,          -- zyid=住院ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    ysid INTEGER NOT NULL REFERENCES ysxxb(ysid),   -- ysid=医生ID
    rytsj TEXT NOT NULL,               -- rytsj=入院时间(YYYY-MM-DD)
    cysj TEXT,                         -- cysj=出院时间(YYYY-MM-DD，未出院为空)
    zdjg TEXT NOT NULL,                -- zdjg=诊断结果
    zfy REAL NOT NULL                  -- zfy=总费用(元)
);
-- ypb = 药品表
CREATE TABLE ypb (
    ypid INTEGER PRIMARY KEY,          -- ypid=药品ID
    ypmc TEXT NOT NULL,                -- ypmc=药品名称
    gg TEXT NOT NULL,                  -- gg=规格
    cj TEXT NOT NULL,                  -- cj=厂家
    dj REAL NOT NULL,                  -- dj=单价(元)
    kc INTEGER NOT NULL                -- kc=库存(盒)
);
-- cfb = 处方表
CREATE TABLE cfb (
    cfid INTEGER PRIMARY KEY,          -- cfid=处方ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    ysid INTEGER NOT NULL REFERENCES ysxxb(ysid),   -- ysid=医生ID
    kfrq TEXT NOT NULL,                -- kfrq=开方日期(YYYY-MM-DD)
    cflx TEXT NOT NULL,                -- cflx=处方类型(门诊/住院)
    cfje REAL NOT NULL                 -- cfje=处方金额(元)
);
-- cfmxcb = 处方明细表
CREATE TABLE cfmxcb (
    cfmxid INTEGER PRIMARY KEY,        -- cfmxid=处方明细ID
    cfid INTEGER NOT NULL REFERENCES cfb(cfid),     -- cfid=处方ID
    ypid INTEGER NOT NULL REFERENCES ypb(ypid),     -- ypid=药品ID
    sl INTEGER NOT NULL,               -- sl=数量(盒)
    yf TEXT NOT NULL                   -- yf=用法
);
-- sfmxcb = 收费明细表
CREATE TABLE sfmxcb (
    sfid INTEGER PRIMARY KEY,          -- sfid=收费ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    sfxm TEXT NOT NULL,                -- sfxm=收费项目
    sflb TEXT NOT NULL,                -- sflb=收费类别(药品费/检查费/检验费/治疗费/手术费/住院费)
    je REAL NOT NULL,                  -- je=金额(元)
    sfrq TEXT NOT NULL                 -- sfrq=收费日期(YYYY-MM-DD)
);
-- jybgd = 检验报告单
CREATE TABLE jybgd (
    bgid INTEGER PRIMARY KEY,          -- bgid=报告ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    ysid INTEGER NOT NULL REFERENCES ysxxb(ysid),   -- ysid=医生ID
    xmmc TEXT NOT NULL,                -- xmmc=检验项目名称
    jyjg TEXT NOT NULL,                -- jyjg=检验结果
    zkbz TEXT NOT NULL,                -- zkbz=指标标志(正常/异常)
    jyje REAL NOT NULL,                -- jyje=检验费用(元)
    bgrq TEXT NOT NULL                 -- bgrq=报告日期(YYYY-MM-DD)
);
-- jcb = 检查表
CREATE TABLE jcb (
    jcid INTEGER PRIMARY KEY,          -- jcid=检查ID
    hzid INTEGER NOT NULL REFERENCES hzxxb(hzid),   -- hzid=患者ID
    ysid INTEGER NOT NULL REFERENCES ysxxb(ysid),   -- ysid=医生ID
    jclx TEXT NOT NULL,                -- jclx=检查类型(CT/核磁共振/胃镜/冠脉CTA/眼科B超)
    jcbd TEXT NOT NULL,                -- jcbd=检查部位
    jcjg TEXT NOT NULL,                -- jcjg=检查结果
    jcfy REAL NOT NULL,                -- jcfy=检查费用(元)
    jcrq TEXT NOT NULL                 -- jcrq=检查日期(YYYY-MM-DD)
);
-- >>> SEEDS
INSERT INTO ksb VALUES (1, '心血管内科', '周建平', 60), (2, '呼吸内科', '孙桂芳', 55), (3, '消化内科', '吴春梅', 48), (4, '骨科', '郑大力', 70), (5, '神经外科', '冯国安', 40), (6, '儿科', '陈小雨', 65), (7, '急诊科', '马向东', 30), (8, '眼科', '许文静', 35);
INSERT INTO ysxxb VALUES (1, '李文博', '男', 52, '主任医师', 1, '2010-05-10'), (2, '王雅琴', '女', 48, '副主任医师', 1, '2014-09-01'), (3, '张启明', '男', 41, '主治医师', 2, '2018-03-20'), (4, '刘慧敏', '女', 55, '主任医师', 3, '2009-07-15'), (5, '赵国庆', '男', 50, '副主任医师', 4, '2012-11-05'), (6, '孙丽华', '女', 38, '主治医师', 4, '2019-06-01'), (7, '周德海', '男', 57, '主任医师', 5, '2008-09-10'), (8, '吴婷婷', '女', 30, '住院医师', 6, '2021-08-30'), (9, '郑一鸣', '男', 43, '主治医师', 7, '2016-04-18'), (10, '冯雪梅', '女', 46, '副主任医师', 8, '2015-10-26');
INSERT INTO hsb VALUES (1, '钱慧芳', '女', '护士长', 1, 12), (2, '高志刚', '男', '护师', 4, 8), (3, '梁秀英', '女', '护士', 6, 3), (4, '宋建军', '男', '主管护师', 7, 15), (5, '唐婉如', '女', '护师', 2, 6), (6, '许海燕', '女', '护士', 8, 2);
INSERT INTO hzxxb VALUES (1, '张伟民', '男', 58, '13901234567', 'YB1101050021', '张丽丽'), (2, '王秀兰', '女', 63, '13722334455', 'YB1101080034', '王大勇'), (3, '李建国', '男', 45, '13655667788', 'YB3201020047', '李红梅'), (4, '赵春花', '女', 35, '13512349876', 'YB3301060052', '赵国庆'), (5, '陈志强', '男', 52, '18811223344', 'YB4403050063', '陈小明'), (6, '刘婷婷', '女', 28, '15966778899', 'YB5101070075', '刘建国'), (7, '孙浩然', '男', 7, '13188990011', 'YB3401040088', '孙卫东'), (8, '周美玲', '女', 41, '15045678901', 'YB4301050099', '周建国'), (9, '吴国强', '男', 66, '18677889900', 'YB3205000102', '吴秀英'), (10, '郑晓丽', '女', 33, '15233445566', 'YB3303000115', '郑天明'), (11, '冯建军', '男', 49, '13366778811', 'YB2101020128', '冯雪'), (12, '韩雨欣', '女', 25, '18900112233', 'YB6101030133', '韩志刚');
INSERT INTO ghb VALUES (1, 1, 1, 1, '2022-04-12', '专家', 50.00), (2, 2, 1, 2, '2022-09-08', '普通', 20.00), (3, 3, 3, 4, '2023-01-17', '专家', 50.00), (4, 4, 6, 8, '2023-05-22', '普通', 15.00), (5, 5, 4, 5, '2023-10-11', '专家', 50.00), (6, 6, 3, 4, '2024-02-06', '普通', 20.00), (7, 7, 6, 8, '2024-06-14', '普通', 15.00), (8, 8, 2, 3, '2024-09-27', '普通', 20.00), (9, 9, 1, 1, '2024-12-03', '专家', 50.00), (10, 10, 8, 10, '2025-03-19', '普通', 20.00), (11, 11, 5, 7, '2025-07-25', '专家', 60.00), (12, 12, 6, 8, '2025-11-09', '普通', 15.00), (13, 3, 4, 6, '2026-01-21', '普通', 20.00), (14, 5, 1, 2, '2026-03-02', '专家', 50.00), (15, 8, 7, 9, '2026-03-28', '普通', 20.00);
INSERT INTO mzjlcb VALUES (1, 1, 1, 1, '2022-04-12', '胸闷气短，活动后加重', '冠心病', 0), (2, 2, 2, 2, '2022-09-08', '头晕头痛两天', '高血压2级', 0), (3, 3, 4, 3, '2023-01-17', '上腹痛伴反酸', '慢性胃炎', 0), (4, 4, 8, 4, '2023-05-22', '孩子咳嗽发热三天', '急性支气管炎', 0), (5, 5, 5, 5, '2023-10-11', '右膝疼痛，下楼加重', '膝关节退行性病变', 0), (6, 6, 4, 6, '2024-02-06', '腹胀消化不良', '功能性消化不良', 0), (7, 7, 8, 7, '2024-06-14', '发烧流涕两天', '上呼吸道感染', 0), (8, 8, 3, 8, '2024-09-27', '咳嗽咳痰一周', '慢性咽炎', 0), (9, 9, 1, 9, '2024-12-03', '心悸伴乏力', '心律失常', 0), (10, 10, 10, 10, '2025-03-19', '眼干眼涩视力下降', '干眼症', 0), (11, 11, 7, 11, '2025-07-25', '外伤后头痛', '轻型颅脑损伤', 0), (12, 12, 8, 12, '2025-11-09', '胃部不适食欲差', '急性胃肠炎', 0), (13, 13, 6, 3, '2026-01-21', '腰痛伴右下肢麻木', '腰椎间盘突出', 0), (14, 14, 2, 5, '2026-03-02', '复查血压控制情况', '高血压2级', 1);
INSERT INTO zyb VALUES (1, 1, 1, '2022-04-13', '2022-04-26', '冠心病', 18650.00), (2, 9, 1, '2024-12-04', '2024-12-15', '心律失常', 12400.00), (3, 11, 7, '2025-07-26', '2025-08-08', '轻型颅脑损伤', 9800.00), (4, 3, 4, '2023-01-18', '2023-01-24', '慢性胃炎', 5600.00), (5, 5, 5, '2024-03-10', '2024-03-28', '膝关节镜手术后', 32500.00), (6, 6, 4, '2025-04-02', '2025-04-09', '急性胰腺炎', 15800.00), (7, 7, 8, '2025-02-15', '2025-02-22', '肺炎', 7300.00), (8, 2, 2, '2026-02-20', NULL, '高血压3级', 8200.00);
INSERT INTO ypb VALUES (1, '阿莫西林胶囊', '0.25g*24粒', '华北制药', 15.80, 3200), (2, '布洛芬缓释胶囊', '0.3g*20粒', '中美史克', 22.50, 1800), (3, '氨氯地平片', '5mg*28片', '辉瑞制药', 39.90, 950), (4, '二甲双胍片', '0.5g*30片', '中美华东', 18.60, 2600), (5, '阿托伐他汀钙片', '20mg*7片', '辉瑞制药', 45.00, 1200), (6, '头孢克肟颗粒', '50mg*6袋', '广药集团', 26.80, 1400), (7, '奥美拉唑肠溶胶囊', '20mg*14粒', '阿斯利康', 58.00, 800), (8, '甘精胰岛素注射液', '300IU/支', '赛诺菲', 268.00, 260), (9, '硫酸氨基葡萄糖胶囊', '0.314g*60粒', '三普药业', 88.00, 430), (10, '左氧氟沙星滴眼液', '5ml/支', '参天制药', 42.00, 560), (11, '复方甘草片', '100片/瓶', '太极集团', 12.50, 2200), (12, '连花清瘟胶囊', '0.35g*24粒', '以岭药业', 13.60, 3500);
INSERT INTO cfb VALUES (1, 1, 1, '2022-04-12', '门诊', 62.40), (2, 3, 4, '2023-01-17', '门诊', 111.60), (3, 4, 8, '2023-05-22', '门诊', 35.00), (4, 5, 5, '2024-03-10', '住院', 155.90), (5, 8, 3, '2024-09-27', '门诊', 80.50), (6, 9, 1, '2024-12-04', '住院', 77.10), (7, 10, 10, '2025-03-19', '门诊', 42.00), (8, 12, 8, '2025-11-09', '门诊', 66.10), (9, 3, 6, '2026-01-21', '门诊', 266.00), (10, 5, 2, '2026-03-02', '门诊', 39.90);
INSERT INTO cfmxcb VALUES (1, 1, 3, 1, '口服 每日一次'), (2, 1, 2, 1, '口服 每日两次'), (3, 2, 7, 1, '口服 每日两次'), (4, 2, 6, 2, '口服 每日三次'), (5, 3, 12, 1, '口服 每日三次'), (6, 3, 2, 1, '口服 每日两次'), (7, 4, 8, 2, '静脉滴注 每日一次'), (8, 4, 3, 1, '口服 每日一次'), (9, 5, 8, 1, '口服 每日两次'), (10, 5, 2, 1, '口服 每日两次'), (11, 6, 4, 2, '口服 每日三次'), (12, 6, 3, 1, '口服 每日一次'), (13, 7, 10, 1, '滴眼 每日四次'), (14, 8, 6, 2, '口服 每日三次'), (15, 8, 11, 1, '口服 每日三次'), (16, 9, 5, 2, '口服 每日两次'), (17, 9, 9, 2, '口服 每日两次'), (18, 10, 3, 1, '口服 每日一次');
INSERT INTO sfmxcb VALUES (1, 1, '动态心电图监测', '检查费', 360.00, '2022-04-13'), (2, 1, '冠心病护理费', '住院费', 2400.00, '2022-04-26'), (3, 3, '胃镜检查', '检查费', 880.00, '2023-01-17'), (4, 4, '血常规+CRP', '检验费', 86.00, '2023-05-22'), (5, 5, '膝关节核磁共振', '检查费', 1350.00, '2024-03-11'), (6, 9, '24小时动态心电监测', '检查费', 360.00, '2024-12-05'), (7, 11, '头颅CT平扫', '检查费', 720.00, '2025-07-26'), (8, 12, '静脉输液治疗', '治疗费', 156.00, '2025-11-09'), (9, 10, '干眼症熏蒸治疗', '治疗费', 300.00, '2025-03-20'), (10, 5, '关节镜手术费', '手术费', 16800.00, '2024-03-12'), (11, 2, '阿司匹林肠溶片', '药品费', 28.00, '2022-09-08'), (12, 8, '胸部CT平扫', '检查费', 650.00, '2024-09-28'), (13, 3, '腰椎核磁共振', '检查费', 1280.00, '2026-01-21'), (14, 6, '腹部彩超', '检查费', 420.00, '2025-04-03'), (15, 7, '雾化吸入治疗', '治疗费', 120.00, '2025-02-16');
INSERT INTO jybgd VALUES (1, 1, 1, '血脂四项', '总胆固醇6.8mmol/L 偏高', '异常', 120.00, '2022-04-13'), (2, 2, 2, '糖化血红蛋白', '6.9% 偏高', '异常', 95.00, '2022-09-08'), (3, 4, 8, '血常规', '白细胞计数11.2*10^9/L 偏高', '异常', 35.00, '2023-05-22'), (4, 6, 4, '肝功能', '各项指标正常', '正常', 88.00, '2024-02-07'), (5, 9, 1, '心肌酶谱', '肌钙蛋白0.02ng/ml 正常', '正常', 150.00, '2024-12-04'), (6, 12, 8, '粪便常规', '白细胞2-4/HP', '正常', 20.00, '2025-11-09'), (7, 10, 10, '泪液分泌试验', 'Schirmer试验4mm/5min 偏低', '异常', 60.00, '2025-03-19'), (8, 3, 4, '幽门螺杆菌呼气试验', '阳性', '异常', 140.00, '2023-01-18');
INSERT INTO jcb VALUES (1, 1, 1, '冠脉CTA', '心脏', '左前降支狭窄约40%', 1680.00, '2022-04-14'), (2, 5, 5, '核磁共振', '右膝关节', '半月板Ⅱ度损伤', 1350.00, '2024-03-11'), (3, 11, 7, 'CT平扫', '头部', '未见明显出血灶', 720.00, '2025-07-26'), (4, 3, 4, '胃镜', '胃窦部', '浅表性胃炎伴糜烂', 880.00, '2023-01-17'), (5, 8, 3, '胸部CT', '双肺', '双肺纹理增粗', 650.00, '2024-09-28'), (6, 10, 10, '眼科B超', '双眼', '玻璃体轻度混浊', 260.00, '2025-03-20'), (7, 3, 6, '核磁共振', '腰椎', 'L4/5椎间盘突出', 1280.00, '2026-01-21');
