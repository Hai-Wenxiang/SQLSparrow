-- SQLSparrow schema s0183 · 领域=医院 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE ksb (
    ks_id INTEGER PRIMARY KEY,          -- 科室ID（keshi_id）
    ksmc TEXT NOT NULL,                 -- 科室名称（keshi mingcheng）
    ksfzr TEXT NOT NULL,                -- 科室负责人（keshi fuzeren）
    lc TEXT NOT NULL,                   -- 所在楼层（louceng）
    ksdh TEXT                           -- 科室电话（keshi dianhua）
);
CREATE TABLE ysb (
    ys_id INTEGER PRIMARY KEY,          -- 医生ID（yisheng_id）
    ysxm TEXT NOT NULL,                 -- 医生姓名（yisheng xingming）
    ks_id INTEGER NOT NULL REFERENCES ksb(ks_id), -- 所属科室ID
    zc TEXT NOT NULL,                   -- 职称（zhicheng）：主任医师/副主任医师/主治医师/主管技师
    ghf REAL NOT NULL,                  -- 挂号费（guahaofei），元
    rzrq TEXT NOT NULL                  -- 入职日期（ruzhi riqi）YYYY-MM-DD
);
CREATE TABLE brb (
    br_id INTEGER PRIMARY KEY,          -- 病人ID（bingren_id）
    brxm TEXT NOT NULL,                 -- 病人姓名（bingren xingming）
    xb TEXT NOT NULL,                   -- 性别（xingbie）
    nl INTEGER NOT NULL,                -- 年龄（nianling）
    sjh TEXT NOT NULL,                  -- 手机号（shoujihao）
    yblx TEXT NOT NULL                  -- 医保类型（yibao leixing）：城镇职工/城乡居民/自费
);
CREATE TABLE ghb (
    gh_id INTEGER PRIMARY KEY,          -- 挂号ID（guahao_id）
    br_id INTEGER NOT NULL REFERENCES brb(br_id), -- 病人ID
    ys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 挂号医生ID
    ghrq TEXT NOT NULL,                 -- 挂号日期（guahao riqi）YYYY-MM-DD
    ghlx TEXT NOT NULL,                 -- 挂号类型（guahao leixing）：普通/专家
    ghzt TEXT NOT NULL                  -- 挂号状态（guahao zhuangtai）：待就诊/已就诊/退号
);
CREATE TABLE zyb (
    zy_id INTEGER PRIMARY KEY,          -- 住院ID（zhuyuan_id）
    br_id INTEGER NOT NULL REFERENCES brb(br_id), -- 病人ID
    ys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 主治医生ID
    ryrq TEXT NOT NULL,                 -- 入院日期（ruyuan riqi）YYYY-MM-DD
    cyrq TEXT,                          -- 出院日期（chuyuan riqi），在院为空
    zyzt TEXT NOT NULL,                 -- 住院状态（zhuyuan zhuangtai）：在院/已出院
    cwfy REAL NOT NULL                  -- 床位费（chuangwei fei），元
);
CREATE TABLE ssb (
    ss_id INTEGER PRIMARY KEY,          -- 手术ID（shoushu_id）
    br_id INTEGER NOT NULL REFERENCES brb(br_id), -- 病人ID
    zsys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 主刀医生ID（zhudaoyisheng）
    ssmc TEXT NOT NULL,                 -- 手术名称（shoushu mingcheng）
    ssrq TEXT NOT NULL,                 -- 手术日期（shoushu riqi）YYYY-MM-DD
    sssf REAL NOT NULL                  -- 手术费用（shoushu feiyong），元
);
CREATE TABLE ypb (
    yp_id INTEGER PRIMARY KEY,          -- 药品ID（yaopin_id）
    ypmc TEXT NOT NULL,                 -- 药品名称（yaopin mingcheng）
    ypgg TEXT NOT NULL,                 -- 药品规格（yaopin guige）
    dw TEXT NOT NULL,                   -- 单位（danwei）：盒/瓶/支
    dj REAL NOT NULL,                   -- 单价（danjia），元
    kc INTEGER NOT NULL DEFAULT 0,      -- 库存数量（kucun）
    yplx TEXT NOT NULL                  -- 药品类型（yaopin leixing）：处方药/OTC
);
CREATE TABLE cfb (
    cf_id INTEGER PRIMARY KEY,          -- 处方ID（chufang_id）
    br_id INTEGER NOT NULL REFERENCES brb(br_id), -- 病人ID
    ys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 开方医生ID
    kfrq TEXT NOT NULL,                 -- 开方日期（kaifang riqi）YYYY-MM-DD
    zje REAL NOT NULL                   -- 处方总金额（zong jine），元
);
CREATE TABLE cfmx (
    cfxq_id INTEGER PRIMARY KEY,        -- 处方明细ID（chufang xiangqing）
    cf_id INTEGER NOT NULL REFERENCES cfb(cf_id), -- 处方ID
    yp_id INTEGER NOT NULL REFERENCES ypb(yp_id), -- 药品ID
    sl INTEGER NOT NULL,                -- 数量（shuliang）
    jsjg REAL NOT NULL                  -- 结算价格（jiesuan jiage），元
);
CREATE TABLE jyjl (
    jy_id INTEGER PRIMARY KEY,          -- 检验记录ID（jianyan jilu）
    br_id INTEGER NOT NULL REFERENCES brb(br_id), -- 病人ID
    jyys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 检验医师ID
    xmmc TEXT NOT NULL,                 -- 检验项目名称（xiangmu mingcheng）
    jyrq TEXT NOT NULL,                 -- 检验日期（jianyan riqi）YYYY-MM-DD
    jyjg REAL NOT NULL,                 -- 检验结果数值（jianyan jiegou）
    ckfw TEXT NOT NULL,                 -- 参考范围（cankao fanwei）
    pd TEXT NOT NULL                    -- 判定（panding）：正常/偏高/偏低
);
-- >>> SEEDS
INSERT INTO ksb VALUES (1, '心血管内科', '周明远', '3楼', '029-88021101'), (2, '呼吸内科', '林巧英', '3楼', '029-88021102'), (3, '消化内科', '白若冰', '3楼', '029-88021103'), (4, '骨科', '马驰', '5楼', '029-88021104'), (5, '神经外科', '谢雨薇', '6楼', '029-88021105'), (6, '妇产科', '郑雅琴', '4楼', '029-88021106'), (7, '儿科', '韩东旭', '2楼', '029-88021107'), (8, '检验科', '方明礼', '1楼', '029-88021108');
INSERT INTO ysb VALUES (1, '周明远', 1, '主任医师', 50.00, '2008-03-11'), (2, '高原', 1, '主治医师', 30.00, '2015-09-01'), (3, '秦晓岚', 1, '副主任医师', 40.00, '2012-05-20'), (4, '林巧英', 2, '主任医师', 50.00, '2010-07-15'), (5, '何志伟', 2, '主治医师', 30.00, '2018-11-23'), (6, '白若冰', 3, '副主任医师', 40.00, '2014-04-08'), (7, '马驰', 4, '主任医师', 55.00, '2009-01-19'), (8, '罗春生', 4, '主治医师', 30.00, '2017-06-12'), (9, '郑雅琴', 6, '主任医师', 52.00, '2011-10-02'), (10, '韩东旭', 7, '主治医师', 30.00, '2019-08-30'), (11, '谢雨薇', 5, '副主任医师', 40.00, '2016-03-14'), (12, '方明礼', 8, '主管技师', 20.00, '2013-12-05');
INSERT INTO brb VALUES (1, '刘建国', '男', 58, '13809112345', '城镇职工'), (2, '王淑芬', '女', 62, '13909283456', '城镇职工'), (3, '张伟杰', '男', 34, '13688372211', '城乡居民'), (4, '李雅婷', '女', 28, '15877449900', '自费'), (5, '陈大山', '男', 45, '13566884477', '城镇职工'), (6, '赵小燕', '女', 31, '18722001133', '城乡居民'), (7, '孙桂英', '女', 70, '15099887766', '城镇职工'), (8, '周子昂', '男', 12, '13655669911', '城乡居民'), (9, '吴丽华', '女', 39, '15988776655', '城镇职工'), (10, '郑志强', '男', 51, '13777554433', '自费'), (11, '冯春梅', '女', 47, '15800224466', '城镇职工'), (12, '蒋文博', '男', 26, '18644332211', '城乡居民'), (13, '韩梅', '女', 33, '13899112255', '城镇职工'), (14, '曹立新', '男', 60, '13511223344', '城乡居民');
INSERT INTO ghb VALUES (1, 1, 1, '2022-03-14', '专家', '已就诊'), (2, 2, 4, '2022-06-02', '普通', '已就诊'), (3, 3, 2, '2022-09-18', '普通', '已就诊'), (4, 5, 7, '2023-01-25', '专家', '已就诊'), (5, 4, 9, '2023-05-11', '普通', '已就诊'), (6, 7, 3, '2023-08-29', '专家', '已就诊'), (7, 6, 10, '2023-12-07', '普通', '已就诊'), (8, 9, 2, '2024-04-16', '普通', '已就诊'), (9, 10, 11, '2024-07-23', '专家', '已就诊'), (10, 8, 10, '2024-11-05', '普通', '已就诊'), (11, 11, 6, '2025-02-13', '普通', '已就诊'), (12, 12, 2, '2025-06-21', '普通', '已就诊'), (13, 13, 1, '2025-09-09', '专家', '已就诊'), (14, 14, 8, '2026-01-06', '普通', '已就诊'), (15, 2, 4, '2025-04-07', '普通', '已就诊'), (16, 5, 4, '2026-07-28', '专家', '已就诊'), (17, 3, 5, '2026-10-12', '普通', '待就诊'), (18, 9, 2, '2026-11-10', '普通', '待就诊');
INSERT INTO zyb VALUES (1, 1, 1, '2022-03-16', '2022-03-29', '已出院', 780.00), (2, 5, 7, '2023-01-27', '2023-02-10', '已出院', 910.00), (3, 7, 3, '2023-09-02', '2023-09-18', '已出院', 700.00), (4, 10, 11, '2024-07-25', '2024-08-06', '已出院', 840.00), (5, 2, 4, '2025-04-08', '2025-04-30', '已出院', 1140.00), (6, 13, 1, '2025-10-15', NULL, '在院', 420.00), (7, 14, 8, '2026-02-20', '2026-03-05', '已出院', 560.00), (8, 6, 9, '2026-09-08', '2026-09-15', '已出院', 490.00);
INSERT INTO ssb VALUES (1, 1, 1, '冠脉支架植入术', '2022-03-18', 38500.00), (2, 5, 7, '腰椎间盘切除术', '2023-02-01', 29800.00), (3, 7, 3, '腹腔镜胆囊切除术', '2023-09-05', 21600.00), (4, 10, 11, '开颅血肿清除术', '2024-07-27', 56200.00), (5, 2, 4, '髋关节置换术', '2025-04-12', 46800.00), (6, 13, 1, '心脏搭桥手术', '2025-10-18', 75300.00), (7, 6, 9, '剖宫产术', '2026-09-10', 9800.00);
INSERT INTO ypb VALUES (1, '阿托伐他汀钙片', '20mg*7片', '盒', 28.60, 420, '处方药'), (2, '硝苯地平缓释片', '30mg*7片', '盒', 22.50, 380, '处方药'), (3, '阿莫西林胶囊', '0.25g*24粒', '盒', 15.80, 260, '处方药'), (4, '布地奈德吸入剂', '160μg*60吸', '支', 138.00, 95, '处方药'), (5, '奥美拉唑肠溶胶囊', '20mg*14粒', '盒', 19.90, 300, '处方药'), (6, '硫酸氨基葡萄糖胶囊', '0.314g*30粒', '盒', 46.20, 180, 'OTC'), (7, '布洛芬缓释胶囊', '0.3g*20粒', '盒', 16.50, 350, 'OTC'), (8, '二甲双胍片', '0.5g*20片', '盒', 12.40, 410, '处方药'), (9, '重组人生长激素', '30IU', '支', 326.00, 42, '处方药'), (10, '叶酸片', '0.4mg*31片', '盒', 8.90, 500, 'OTC'), (11, '头孢克肟颗粒', '50mg*6袋', '盒', 23.40, 210, '处方药'), (12, '氨氯地平片', '5mg*14片', '盒', 17.60, 320, '处方药');
INSERT INTO cfb VALUES (1, 1, 1, '2022-03-20', 51.10), (2, 2, 4, '2022-06-03', 138.00), (3, 3, 2, '2022-09-19', 48.10), (4, 5, 7, '2023-02-08', 62.70), (5, 7, 3, '2023-09-06', 63.20), (6, 9, 2, '2024-04-17', 46.20), (7, 10, 11, '2024-07-24', 33.00), (8, 11, 6, '2025-02-14', 16.50), (9, 13, 1, '2025-09-11', 22.50), (10, 8, 10, '2024-11-06', 46.80);
INSERT INTO cfmx VALUES (1, 1, 1, 1, 28.60), (2, 1, 2, 1, 22.50), (3, 2, 4, 1, 138.00), (4, 3, 3, 2, 15.80), (5, 3, 7, 1, 16.50), (6, 4, 6, 1, 46.20), (7, 4, 7, 1, 16.50), (8, 5, 5, 2, 19.90), (9, 5, 11, 1, 23.40), (10, 6, 12, 1, 17.60), (11, 6, 1, 1, 28.60), (12, 7, 7, 2, 16.50), (13, 8, 7, 1, 16.50), (14, 9, 2, 1, 22.50), (15, 10, 11, 2, 23.40);
INSERT INTO jyjl VALUES (1, 1, 12, '甘油三酯', '2022-03-17', 2.85, '0.45~1.69 mmol/L', '偏高'), (2, 1, 12, '低密度脂蛋白胆固醇', '2022-03-17', 3.94, '0~3.36 mmol/L', '偏高'), (3, 2, 12, '肺功能FEV1', '2022-06-04', 2.31, '2.80~4.20 L', '偏低'), (4, 5, 12, '血沉', '2023-01-26', 34.0, '0~20 mm/h', '偏高'), (5, 7, 12, '白细胞计数', '2023-09-03', 12.6, '3.5~9.5 10^9/L', '偏高'), (6, 9, 12, '空腹血糖', '2024-04-17', 5.6, '3.9~6.1 mmol/L', '正常'), (7, 10, 12, '血红蛋白', '2024-07-25', 108.0, '115~150 g/L', '偏低'), (8, 11, 12, 'C反应蛋白', '2025-02-14', 18.7, '0~10 mg/L', '偏高'), (9, 14, 12, '尿酸', '2026-02-21', 466.0, '208~428 μmol/L', '偏高'), (10, 13, 12, '肌钙蛋白I', '2025-09-10', 0.02, '0~0.04 ng/mL', '正常');
