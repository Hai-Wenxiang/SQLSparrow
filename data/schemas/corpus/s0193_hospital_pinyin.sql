-- SQLSparrow schema s0193 · 领域=医院 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE ksb (
    ks_id INTEGER PRIMARY KEY,          -- 科室ID（keshi_id）
    ksmc TEXT NOT NULL,                 -- 科室名称（keshi mingcheng）
    lc INTEGER NOT NULL,                -- 所在楼层（louceng）
    kzrs INTEGER NOT NULL DEFAULT 0     -- 可同时接待人数（kezhi jiedai rensu）
);
CREATE TABLE ysb (
    ys_id INTEGER PRIMARY KEY,          -- 医生ID（yisheng_id）
    ysxm TEXT NOT NULL,                 -- 医生姓名（yisheng xingming）
    ks_id INTEGER NOT NULL REFERENCES ksb(ks_id), -- 所属科室ID
    zc TEXT NOT NULL,                   -- 职称（zhicheng）
    cxnl INTEGER NOT NULL               -- 从业年限（congye nianxian）
);
CREATE TABLE tjryb (
    tjr_id INTEGER PRIMARY KEY,         -- 体检人员ID（tijian renyuan_id）
    xm TEXT NOT NULL,                   -- 姓名（xingming）
    xb TEXT NOT NULL,                   -- 性别（xingbie）
    nl INTEGER NOT NULL,                -- 年龄（nianling）
    sjh TEXT NOT NULL,                  -- 手机号（shoujihao）
    dw TEXT NOT NULL,                   -- 工作单位（danwei）
    lkrq TEXT NOT NULL                  -- 录入日期（luru riqi）YYYY-MM-DD
);
CREATE TABLE tjxmb (
    xm_id INTEGER PRIMARY KEY,          -- 项目ID（xiangmu_id）
    xmmc TEXT NOT NULL,                 -- 项目名称（xiangmu mingcheng）
    xmfl TEXT NOT NULL,                 -- 项目分类（xiangmu fenlei）：临床检验/影像检查/功能检查/临床检查
    dw TEXT NOT NULL,                   -- 结果单位（danwei）
    cjjg REAL NOT NULL                  -- 常规价格（changgui jiage），元
);
CREATE TABLE tjtcb (
    tc_id INTEGER PRIMARY KEY,          -- 套餐ID（taocan_id）
    tcmc TEXT NOT NULL,                 -- 套餐名称（taocan mingcheng）
    tcms TEXT NOT NULL,                 -- 套餐描述（taocan miaoshu）
    tjdx TEXT NOT NULL,                 -- 适用人群（tijian duixiang）
    jg REAL NOT NULL                    -- 套餐价格（jiage），元
);
CREATE TABLE tcbmxb (
    tcxm_id INTEGER PRIMARY KEY,        -- 套餐明细ID（taocan mingxi_id）
    tc_id INTEGER NOT NULL REFERENCES tjtcb(tc_id), -- 套餐ID
    xm_id INTEGER NOT NULL REFERENCES tjxmb(xm_id), -- 项目ID
    pxh INTEGER NOT NULL                -- 排序号（paixu hao）
);
CREATE TABLE ckfwb (
    ck_id INTEGER PRIMARY KEY,          -- 参考范围ID（cankao fanwei_id）
    xm_id INTEGER NOT NULL REFERENCES tjxmb(xm_id), -- 项目ID
    syxb TEXT NOT NULL,                 -- 适用性别（shiyong xingbie）：男/女/不限
    czxz REAL NOT NULL,                 -- 参考下限（cankao xiazhi）
    czsx REAL NOT NULL                  -- 参考上限（cankao shangzhi）
);
CREATE TABLE yyb (
    yy_id INTEGER PRIMARY KEY,          -- 预约ID（yuyue_id）
    tjr_id INTEGER NOT NULL REFERENCES tjryb(tjr_id), -- 体检人员ID
    tc_id INTEGER NOT NULL REFERENCES tjtcb(tc_id), -- 体检套餐ID
    yyrq TEXT NOT NULL,                 -- 预约日期（yuyue riqi）YYYY-MM-DD
    tjrq TEXT NOT NULL,                 -- 体检日期（tijian riqi）YYYY-MM-DD
    yyzt TEXT NOT NULL                  -- 预约状态（yuyue zhuangtai）：待体检/已完成/已取消
);
CREATE TABLE tjjlb (
    tj_id INTEGER PRIMARY KEY,          -- 体检记录ID（tijian jilu_id）
    yy_id INTEGER NOT NULL REFERENCES yyb(yy_id), -- 预约ID
    tjrq TEXT NOT NULL,                 -- 体检日期（tijian riqi）YYYY-MM-DD
    sg REAL NOT NULL,                   -- 身高（shengao），cm
    tz REAL NOT NULL,                   -- 体重（tizhong），kg
    mb INTEGER NOT NULL                 -- 脉搏（maibo），次/分钟
);
CREATE TABLE jgmx (
    jg_id INTEGER PRIMARY KEY,          -- 结果明细ID（jieguo mingxi_id）
    tj_id INTEGER NOT NULL REFERENCES tjjlb(tj_id), -- 体检记录ID
    xm_id INTEGER NOT NULL REFERENCES tjxmb(xm_id), -- 项目ID
    jcz REAL NOT NULL,                  -- 检测值（jiance zhi）
    dw TEXT NOT NULL,                   -- 单位（danwei）
    jcjg TEXT NOT NULL                  -- 检测结论（jiance jiuguo）：正常/偏高/偏低
);
CREATE TABLE fzb (
    fz_id INTEGER PRIMARY KEY,          -- 复查ID（fucha_id）
    tj_id INTEGER NOT NULL REFERENCES tjjlb(tj_id), -- 体检记录ID
    xm_id INTEGER NOT NULL REFERENCES tjxmb(xm_id), -- 复查项目ID
    fzyy TEXT NOT NULL,                 -- 复查原因（fucha yuanyin）
    fzrq TEXT NOT NULL,                 -- 复查日期（fucha riqi）YYYY-MM-DD
    fy REAL NOT NULL                    -- 复查费用（fucha feiyong），元
);
CREATE TABLE bgb (
    bg_id INTEGER PRIMARY KEY,          -- 报告ID（baogao_id）
    tj_id INTEGER NOT NULL REFERENCES tjjlb(tj_id), -- 体检记录ID
    ys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 审核医生ID
    bgrq TEXT NOT NULL,                 -- 报告日期（baogao riqi）YYYY-MM-DD
    jkdf INTEGER NOT NULL,              -- 健康得分（jiankang defen），0~100
    bgzt TEXT NOT NULL                  -- 报告状态（baogao zhuangtai）：待审核/已发放
);
CREATE TABLE sfb (
    sf_id INTEGER PRIMARY KEY,          -- 收费ID（shoufei_id）
    yy_id INTEGER NOT NULL REFERENCES yyb(yy_id), -- 预约ID
    sfrq TEXT NOT NULL,                 -- 收费日期（shoufei riqi）YYYY-MM-DD
    zfje REAL NOT NULL,                 -- 支付金额（zhifu jine），元
    zffs TEXT NOT NULL,                 -- 支付方式（zhifu fangshi）
    fpzt TEXT NOT NULL                  -- 发票状态（fapiao zhuangtai）：已开具/未开具
);
CREATE TABLE tckb (
    tk_id INTEGER PRIMARY KEY,          -- 体检卡ID（tijian ka_id）
    kh TEXT NOT NULL,                   -- 卡号（kahao）
    tjr_id INTEGER NOT NULL REFERENCES tjryb(tjr_id), -- 持卡人ID
    tc_id INTEGER NOT NULL REFERENCES tjtcb(tc_id), -- 绑定套餐ID
    qfrq TEXT NOT NULL,                 -- 签发日期（qianfa riqi）YYYY-MM-DD
    yxrq TEXT NOT NULL,                 -- 有效期至（youxiaoqi zhi）YYYY-MM-DD
    ye REAL NOT NULL DEFAULT 0,         -- 余额（yue），元
    tkzt TEXT NOT NULL                  -- 卡片状态（ka zhuangtai）：未使用/已使用/已过期
);
CREATE TABLE mydpjb (
    pj_id INTEGER PRIMARY KEY,          -- 评价ID（pingjia_id）
    tj_id INTEGER NOT NULL REFERENCES tjjlb(tj_id), -- 体检记录ID
    ys_id INTEGER NOT NULL REFERENCES ysb(ys_id), -- 被评医生ID
    mxd INTEGER NOT NULL,               -- 满意度（manyidu），1~5分
    pjnr TEXT NOT NULL,                 -- 评价内容（pingjia neirong）
    pjrq TEXT NOT NULL                  -- 评价日期（pingjia riqi）YYYY-MM-DD
);
-- >>> SEEDS
INSERT INTO ksb VALUES (1, '检验科', 3, 12), (2, '影像科', 2, 8), (3, '功能检查科', 2, 6), (4, '内科', 4, 5), (5, '外科', 4, 5), (6, '眼科', 5, 4);
INSERT INTO ysb VALUES (1, '吴慧敏', 1, '主任技师', 18), (2, '郑志强', 2, '主任医师', 22), (3, '高丽娟', 3, '副主任医师', 15), (4, '孙立恒', 4, '主任医师', 25), (5, '马晓芸', 5, '主治医师', 10), (6, '冯建华', 6, '副主任医师', 17), (7, '邵美琪', 1, '主管技师', 9), (8, '谭少华', 2, '主治医师', 11), (9, '蒋文博', 4, '主治医师', 8), (10, '沈慧兰', 3, '主任医师', 20);
INSERT INTO tjryb VALUES (1, '程志远', '男', 34, '13805711234', '华宇科技有限公司', '2022-03-10'), (2, '林小满', '女', 28, '13968022546', '华宇科技有限公司', '2022-03-10'), (3, '顾承宇', '男', 45, '13755669871', '城建集团第三分公司', '2022-05-16'), (4, '苏婉宁', '女', 39, '13699028813', '市第一中学', '2022-09-08'), (5, '陆天佑', '男', 52, '13588019952', '城建集团第三分公司', '2023-04-21'), (6, '姜雨薇', '女', 26, '15869012287', '启明软件', '2023-06-30'), (7, '白俊凯', '男', 31, '13655664718', '启明软件', '2023-06-30'), (8, '傅思齐', '女', 47, '13899330165', '市第一中学', '2024-03-18'), (9, '阎浩然', '男', 58, '13966772904', '退休人员', '2024-10-25'), (10, '龚雪梅', '女', 61, '13788103672', '退休人员', '2025-05-12'), (11, '简宏毅', '男', 36, '13699884520', '华宇科技有限公司', '2025-09-02'), (12, '温若彤', '女', 24, '15822449016', '启明软件', '2026-02-26'), (13, '岑志邦', '男', 43, '13755336808', '城建集团第三分公司', '2026-07-15'), (14, '阮清嘉', '女', 33, '13900216647', '市第一中学', '2026-09-10');
INSERT INTO tjxmb VALUES (1, '空腹血糖', '临床检验', 'mmol/L', 25.00), (2, '总胆固醇', '临床检验', 'mmol/L', 30.00), (3, '白细胞计数', '临床检验', '10^9/L', 20.00), (4, '谷丙转氨酶', '临床检验', 'U/L', 28.00), (5, '血肌酐', '临床检验', 'μmol/L', 26.00), (6, '甘油三酯', '临床检验', 'mmol/L', 22.00), (7, '胸部DR拍片', '影像检查', '次', 120.00), (8, '腹部彩超', '影像检查', '次', 150.00), (9, '心电图', '功能检查', '次', 60.00), (10, '内科检查', '临床检查', '次', 40.00), (11, '外科检查', '临床检查', '次', 40.00), (12, '骨密度检测', '影像检查', '次', 180.00), (13, '甲状腺功能五项', '临床检验', '项', 160.00), (14, '眼底照相', '影像检查', '次', 90.00);
INSERT INTO tjtcb VALUES (1, '青年基础体检套餐', '基础检验与内外科检查组合', '成人（18~40岁）', 398.00), (2, '中年尊享体检套餐', '增加心脑血管与腹部彩超筛查', '中年（41~60岁）', 868.00), (3, '关爱女性体检套餐', '针对女性常见指标的筛查组合', '女性', 758.00), (4, '银发孝心体检套餐', '含骨密度检测的老年组合', '老年（60岁以上）', 1080.00), (5, '入职标准体检套餐', '企业入职通用基础项目', '企业员工', 298.00), (6, '高管深度体检套餐', '重点项目深度筛查', '高管客户', 2380.00);
INSERT INTO tcbmxb VALUES (1, 1, 1, 1), (2, 1, 3, 2), (3, 1, 10, 3), (4, 2, 1, 1), (5, 2, 2, 2), (6, 2, 4, 3), (7, 2, 8, 4), (8, 3, 1, 1), (9, 3, 6, 2), (10, 3, 8, 3), (11, 3, 14, 4), (12, 4, 2, 1), (13, 4, 5, 2), (14, 4, 12, 3), (15, 5, 1, 1), (16, 5, 3, 2), (17, 5, 9, 3), (18, 5, 11, 4), (19, 6, 1, 1), (20, 6, 13, 2);
INSERT INTO ckfwb VALUES (1, 1, '不限', 3.9, 6.1), (2, 2, '不限', 2.8, 5.7), (3, 3, '不限', 3.5, 9.5), (4, 4, '不限', 9.0, 50.0), (5, 5, '男', 57.0, 111.0), (6, 5, '女', 41.0, 81.0), (7, 6, '不限', 0.4, 1.7), (8, 13, '不限', 0.35, 4.94);
INSERT INTO yyb VALUES (1, 1, 5, '2022-03-05', '2022-03-12', '已完成'), (2, 2, 1, '2022-03-05', '2022-03-19', '已完成'), (3, 3, 2, '2022-05-10', '2022-05-16', '已完成'), (4, 4, 3, '2022-09-02', '2022-09-08', '已完成'), (5, 5, 4, '2023-04-15', '2023-04-21', '已完成'), (6, 6, 1, '2023-06-25', '2023-06-30', '已完成'), (7, 7, 5, '2023-06-25', '2023-07-01', '已完成'), (8, 8, 3, '2024-03-12', '2024-03-18', '已完成'), (9, 9, 4, '2024-10-20', '2024-10-25', '已完成'), (10, 10, 4, '2025-05-06', '2025-05-12', '已完成'), (11, 11, 2, '2025-08-28', '2025-09-02', '已完成'), (12, 12, 5, '2026-02-20', '2026-02-26', '已完成'), (13, 13, 2, '2026-07-10', '2026-07-15', '待体检'), (14, 14, 1, '2026-09-05', '2026-09-10', '待体检');
INSERT INTO tjjlb VALUES (1, 1, '2022-03-12', 176.5, 74.2, 76), (2, 2, '2022-03-19', 162.0, 55.8, 72), (3, 3, '2022-05-16', 178.2, 88.5, 78), (4, 4, '2022-09-08', 165.4, 61.3, 70), (5, 5, '2023-04-21', 172.8, 82.6, 82), (6, 6, '2023-06-30', 158.6, 49.5, 68), (7, 7, '2023-07-01', 180.0, 77.9, 75), (8, 8, '2024-03-18', 166.2, 70.4, 74), (9, 9, '2024-10-25', 174.5, 85.1, 88), (10, 10, '2025-05-12', 158.2, 63.7, 79), (11, 11, '2025-09-02', 181.3, 79.8, 71), (12, 12, '2026-02-26', 160.8, 52.6, 66);
INSERT INTO jgmx VALUES (1, 1, 1, 5.4, 'mmol/L', '正常'), (2, 1, 3, 6.2, '10^9/L', '正常'), (3, 2, 1, 5.1, 'mmol/L', '正常'), (4, 2, 3, 5.8, '10^9/L', '正常'), (5, 3, 1, 6.5, 'mmol/L', '偏高'), (6, 3, 2, 6.1, 'mmol/L', '偏高'), (7, 3, 4, 56.0, 'U/L', '偏高'), (8, 4, 1, 5.0, 'mmol/L', '正常'), (9, 4, 6, 0.9, 'mmol/L', '正常'), (10, 5, 2, 5.4, 'mmol/L', '正常'), (11, 5, 5, 102.0, 'μmol/L', '正常'), (12, 6, 1, 4.8, 'mmol/L', '正常'), (13, 7, 1, 5.6, 'mmol/L', '正常'), (14, 7, 3, 7.4, '10^9/L', '正常'), (15, 8, 1, 5.2, 'mmol/L', '正常'), (16, 8, 6, 1.9, 'mmol/L', '偏高'), (17, 9, 2, 6.3, 'mmol/L', '偏高'), (18, 9, 5, 118.0, 'μmol/L', '偏高'), (19, 11, 1, 6.2, 'mmol/L', '偏高'), (20, 11, 4, 52.0, 'U/L', '偏高');
INSERT INTO fzb VALUES (1, 3, 4, '转氨酶持续偏高需复查', '2022-06-02', 45.00), (2, 3, 2, '血脂偏高建议饮食干预后复查', '2022-06-02', 30.00), (3, 8, 6, '甘油三酯偏高', '2024-04-01', 22.00), (4, 9, 2, '总胆固醇偏高', '2024-11-10', 30.00), (5, 9, 5, '肌酐轻度升高', '2024-11-10', 26.00), (6, 11, 1, '空腹血糖偏高', '2025-09-20', 25.00);
INSERT INTO bgb VALUES (1, 1, 4, '2022-03-16', 92, '已发放'), (2, 2, 1, '2022-03-23', 88, '已发放'), (3, 3, 2, '2022-05-20', 76, '已发放'), (4, 4, 4, '2022-09-12', 94, '已发放'), (5, 5, 2, '2023-04-25', 81, '已发放'), (6, 6, 9, '2023-07-05', 96, '已发放'), (7, 7, 9, '2023-07-05', 89, '已发放'), (8, 8, 4, '2024-03-22', 84, '已发放'), (9, 9, 2, '2024-10-28', 72, '已发放'), (10, 10, 2, '2025-05-15', 78, '已发放'), (11, 11, 10, '2025-09-06', 80, '已发放'), (12, 12, 3, '2026-03-02', 91, '待审核');
INSERT INTO sfb VALUES (1, 1, '2022-03-12', 298.00, '单位月结', '已开具'), (2, 2, '2022-03-19', 398.00, '微信', '已开具'), (3, 3, '2022-05-16', 868.00, '单位月结', '已开具'), (4, 4, '2022-09-08', 758.00, '支付宝', '已开具'), (5, 5, '2023-04-21', 1080.00, '银行卡', '已开具'), (6, 6, '2023-06-30', 398.00, '微信', '已开具'), (7, 7, '2023-07-01', 298.00, '单位月结', '已开具'), (8, 8, '2024-03-18', 758.00, '支付宝', '已开具'), (9, 9, '2024-10-25', 1080.00, '现金', '已开具'), (10, 10, '2025-05-12', 1080.00, '银行卡', '已开具'), (11, 11, '2025-09-02', 868.00, '微信', '未开具'), (12, 12, '2026-02-26', 298.00, '支付宝', '已开具');
INSERT INTO tckb VALUES (1, 'KTHY2023001', 6, 1, '2023-05-01', '2024-04-30', 0.00, '已使用'), (2, 'KTHY2023002', 7, 1, '2023-05-01', '2024-04-30', 0.00, '已使用'), (3, 'KTHY2024001', 8, 3, '2024-02-01', '2025-01-31', 0.00, '已使用'), (4, 'KTHY2024002', 9, 4, '2024-09-01', '2025-08-31', 0.00, '已使用'), (5, 'KTHY2025001', 10, 4, '2025-04-01', '2026-03-31', 0.00, '已使用'), (6, 'KTHY2025002', 11, 2, '2025-08-01', '2026-07-31', 0.00, '已使用'), (7, 'KTHY2026001', 12, 5, '2026-01-15', '2026-12-31', 0.00, '已使用'), (8, 'KTHY2026002', 14, 1, '2026-08-01', '2026-12-31', 398.00, '未使用');
INSERT INTO mydpjb VALUES (1, 1, 4, 5, '检查细致，讲解耐心', '2022-03-16'), (2, 3, 2, 4, '报告出具很快', '2022-05-20'), (3, 4, 4, 5, '非常专业', '2022-09-12'), (4, 5, 2, 3, '等候时间较长', '2023-04-25'), (5, 6, 9, 5, '服务态度好', '2023-07-05'), (6, 8, 4, 4, '整体满意', '2024-03-22'), (7, 9, 2, 4, '医生建议详细', '2024-10-28'), (8, 10, 2, 3, '排队人多', '2025-05-15'), (9, 11, 10, 5, '设备先进', '2025-09-06'), (10, 12, 3, 5, '环境干净整洁', '2026-03-02');
