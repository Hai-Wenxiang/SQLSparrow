-- SQLSparrow schema s0185 · 领域=财务 · naming=pinyin · comments=yes
-- >>> DDL
CREATE TABLE bmb (
    bm_id INTEGER PRIMARY KEY,          -- 部门ID（bumen_id）
    bmmc TEXT NOT NULL,                 -- 部门名称（bumen mingcheng）
    bmfzr TEXT NOT NULL,                -- 部门负责人（bumen fuzeren）
    bmdh TEXT                           -- 部门电话（bumen dianhua），内线分机
);
CREATE TABLE ygb (
    yg_id INTEGER PRIMARY KEY,          -- 员工ID（yuangong_id）
    ygxm TEXT NOT NULL,                 -- 员工姓名（yuangong xingming）
    bm_id INTEGER NOT NULL REFERENCES bmb(bm_id), -- 所属部门ID
    zw TEXT NOT NULL,                   -- 职位（zhiwei）
    rzrq TEXT NOT NULL,                 -- 入职日期（ruzhi riqi）YYYY-MM-DD
    gz REAL NOT NULL                    -- 月工资（gongzi），元
);
CREATE TABLE zjb (
    zh_id INTEGER PRIMARY KEY,          -- 账户ID（zhanghu_id）
    zhmc TEXT NOT NULL,                 -- 账户名称（zhanghu mingcheng）
    zhlx TEXT NOT NULL,                 -- 账户类型（zhanghu leixing）：银行/现金/第三方支付
    khh TEXT,                           -- 开户行（kaihu hang）
    zhh TEXT,                           -- 账号（zhanghao）
    ye REAL NOT NULL DEFAULT 0          -- 当前余额（yue），元
);
CREATE TABLE kmb (
    km_id INTEGER PRIMARY KEY,          -- 科目ID（kemu_id）
    kmdm TEXT NOT NULL,                 -- 科目代码（kemu daima）
    kmmc TEXT NOT NULL,                 -- 科目名称（kemu mingcheng）
    jdfx TEXT NOT NULL                  -- 借贷方向（jiedai fangxiang）：借/贷
);
CREATE TABLE gysb (
    gys_id INTEGER PRIMARY KEY,         -- 供应商ID（gongyingshang_id）
    gysmc TEXT NOT NULL,                -- 供应商名称（gongyingshang mingcheng）
    sh TEXT NOT NULL,                   -- 税号（shuihao）
    lxr TEXT NOT NULL,                  -- 联系人（lianxiren）
    lxdh TEXT NOT NULL,                 -- 联系电话（lianxi dianhua）
    szcs TEXT NOT NULL                  -- 所在城市（suozai chengshi）
);
CREATE TABLE khb (
    kh_id INTEGER PRIMARY KEY,          -- 客户ID（kehu_id）
    khmc TEXT NOT NULL,                 -- 客户名称（kehu mingcheng）
    xyjb TEXT NOT NULL,                 -- 信用级别（xinyong jibie）：A/B/C
    lxr TEXT NOT NULL,                  -- 联系人（lianxiren）
    lxdh TEXT NOT NULL                  -- 联系电话（lianxi dianhua）
);
CREATE TABLE htb (
    ht_id INTEGER PRIMARY KEY,          -- 合同ID（hetong_id）
    htbh TEXT NOT NULL,                 -- 合同编号（hetong bianhao）
    htmc TEXT NOT NULL,                 -- 合同名称（hetong mingcheng）
    htlx TEXT NOT NULL,                 -- 合同类型（hetong leixing）：采购/销售
    gys_id INTEGER REFERENCES gysb(gys_id), -- 供应商ID，销售合同为空
    kh_id INTEGER REFERENCES khb(kh_id), -- 客户ID，采购合同为空
    htje REAL NOT NULL,                 -- 合同金额（hetong jine），元
    qdrq TEXT NOT NULL,                 -- 签订日期（qianding riqi）YYYY-MM-DD
    jzrq TEXT NOT NULL,                 -- 截止日期（jiezhi riqi）YYYY-MM-DD
    htzt TEXT NOT NULL                  -- 合同状态（hetong zhuangtai）：履行中/已履行
);
CREATE TABLE fkb (
    fk_id INTEGER PRIMARY KEY,          -- 付款单ID（fukuan_id）
    ht_id INTEGER NOT NULL REFERENCES htb(ht_id), -- 关联合同ID
    zh_id INTEGER NOT NULL REFERENCES zjb(zh_id), -- 付款账户ID
    fkje REAL NOT NULL,                 -- 付款金额（fukuan jine），元
    fkrq TEXT NOT NULL,                 -- 付款日期（fukuan riqi）YYYY-MM-DD
    fkzt TEXT NOT NULL                  -- 付款状态（fukuan zhuangtai）：已支付/审批中
);
CREATE TABLE skb (
    sk_id INTEGER PRIMARY KEY,          -- 收款单ID（shoukuan_id）
    ht_id INTEGER NOT NULL REFERENCES htb(ht_id), -- 关联合同ID
    zh_id INTEGER NOT NULL REFERENCES zjb(zh_id), -- 收款账户ID
    skje REAL NOT NULL,                 -- 收款金额（shoukuan jine），元
    skrq TEXT NOT NULL,                 -- 收款日期（shoukuan riqi）YYYY-MM-DD
    skzt TEXT NOT NULL                  -- 收款状态（shoukuan zhuangtai）：已到账/在途
);
CREATE TABLE pzb (
    pz_id INTEGER PRIMARY KEY,          -- 凭证ID（pingzheng_id）
    pzbh TEXT NOT NULL,                 -- 凭证编号（pingzheng bianhao）
    fzrq TEXT NOT NULL,                 -- 制证日期（fuzheng riqi）YYYY-MM-DD
    fjzs INTEGER NOT NULL DEFAULT 0,    -- 附件张数（fujian zhanshu）
    zzyg_id INTEGER NOT NULL REFERENCES ygb(yg_id), -- 制证员工ID
    pzzt TEXT NOT NULL                  -- 凭证状态（pingzheng zhuangtai）：已复核/待复核
);
CREATE TABLE pzmx (
    pzmx_id INTEGER PRIMARY KEY,        -- 凭证明细ID（pingzheng xiangqing）
    pz_id INTEGER NOT NULL REFERENCES pzb(pz_id), -- 凭证ID
    km_id INTEGER NOT NULL REFERENCES kmb(km_id), -- 科目ID
    jfje REAL NOT NULL DEFAULT 0,       -- 借方金额（jiefang jine），元
    dfje REAL NOT NULL DEFAULT 0,       -- 贷方金额（daifang jine），元
    zy TEXT NOT NULL                    -- 摘要（zhaiyao）
);
-- >>> SEEDS
INSERT INTO bmb VALUES (1, '财务部', '钱敏', '8001'), (2, '采购部', '郑海涛', '8002'), (3, '销售部', '吴静怡', '8003'), (4, '仓储物流部', '孙立军', '8004'), (5, '行政人事部', '马晓东', '8005'), (6, '技术研发部', '林之桦', '8006');
INSERT INTO ygb VALUES (1, '钱敏', 1, '财务经理', '2018-03-12', 18500.00), (2, '何俊才', 1, '会计主管', '2020-06-01', 12800.00), (3, '苏映雪', 1, '出纳', '2022-02-14', 7600.00), (4, '郑海涛', 2, '采购总监', '2019-05-20', 16800.00), (5, '田雨萌', 2, '采购专员', '2023-04-03', 8200.00), (6, '吴静怡', 3, '销售总监', '2017-09-15', 17500.00), (7, '罗俊杰', 3, '大区销售经理', '2021-07-08', 11800.00), (8, '孙立军', 4, '仓储主管', '2020-11-23', 9600.00), (9, '马晓东', 5, '人事主管', '2019-01-07', 11200.00), (10, '林之桦', 6, '研发经理', '2022-08-30', 15800.00);
INSERT INTO zjb VALUES (1, '基本户-工行杭州分行', '银行', '工商银行杭州高新支行', '1202001119900556678', 2865000.00), (2, '一般户-建行杭州分行', '银行', '建设银行杭州滨江支行', '3301002233008877665', 758200.00), (3, '现金备用金', '现金', NULL, NULL, 50000.00), (4, '微信商户账户', '第三方支付', '微信支付平台', '8888000011112222', 156800.00), (5, '支付宝企业账户', '第三方支付', '支付宝平台', '6666000033334444', 98400.00);
INSERT INTO kmb VALUES (1, '1001', '库存现金', '借'), (2, '1002', '银行存款', '借'), (3, '1122', '应收账款', '借'), (4, '1123', '预付账款', '借'), (5, '1403', '原材料', '借'), (6, '1601', '固定资产', '借'), (7, '2202', '应付账款', '贷'), (8, '2203', '预收账款', '贷'), (9, '6001', '主营业务收入', '贷'), (10, '6401', '主营业务成本', '借'), (11, '6601', '销售费用', '借'), (12, '6602', '管理费用', '借');
INSERT INTO gysb VALUES (1, '杭州华信金属材料有限公司', '91330106MA27XXAB01', '赵国平', '0571-88332211', '杭州'), (2, '宁波东海电子科技有限公司', '91330206MA33YYCD02', '钱进', '0574-66778899', '宁波'), (3, '苏州丰茂包装制品厂', '91320505MA44ZZEF03', '孙梅', '0512-55667788', '苏州'), (4, '上海迅达物流有限公司', '91310115MA55AAFG04', '李强', '021-55886677', '上海'), (5, '广州天河办公设备商行', '91440106MA66BBGH05', '周天乐', '020-88776655', '广州'), (6, '浙江恒信物业管理有限公司', '91330100MA77CCHJ06', '吴桂芳', '0571-85123456', '杭州');
INSERT INTO khb VALUES (1, '南京新百商贸有限公司', 'A', '王经理', '025-86665544'), (2, '上海佰联超市股份有限公司', 'A', '刘经理', '021-54321100'), (3, '杭州智选电子商务有限公司', 'B', '陈经理', '0571-88990077'), (4, '苏州优生活百货', 'B', '徐经理', '0512-66554433'), (5, '合肥汇金商贸有限公司', 'C', '黄经理', '0551-65432100'), (6, '无锡恒源贸易有限公司', 'B', '高经理', '0510-88776633');
INSERT INTO htb VALUES (1, 'HT2022-001', '铝型材年度采购框架合同', '采购', 1, NULL, 1280000.00, '2022-01-10', '2022-12-31', '已履行'), (2, 'HT2022-002', '电子元器件采购合同', '采购', 2, NULL, 280000.00, '2022-05-18', '2023-05-17', '已履行'), (3, 'HT2022-003', '年度物流运输服务合同', '采购', 4, NULL, 320000.00, '2022-12-01', '2023-11-30', '履行中'), (4, 'HT2023-001', '超市供货年度合同', '销售', NULL, 2, 2180000.00, '2023-02-14', '2024-02-13', '已履行'), (5, 'HT2023-002', '办公设备采购合同', '采购', 5, NULL, 185000.00, '2023-08-20', '2023-12-31', '已履行'), (6, 'HT2024-001', '钢材批次采购合同', '采购', 1, NULL, 370000.00, '2024-03-06', '2024-10-31', '已履行'), (7, 'HT2024-002', '百货供货合同', '销售', NULL, 4, 950000.00, '2024-09-01', '2025-08-31', '已履行'), (8, 'HT2025-001', '物料采购及包装合同', '采购', 3, NULL, 216000.00, '2025-04-15', '2026-04-14', '履行中'), (9, 'HT2025-002', '电商渠道供货合同', '销售', NULL, 3, 1560000.00, '2025-10-22', '2026-10-21', '履行中'), (10, 'HT2026-001', '智能设备采购合同', '采购', 2, NULL, 980000.00, '2026-03-11', '2026-12-31', '履行中');
INSERT INTO fkb VALUES (1, 1, 1, 640000.00, '2022-02-15', '已支付'), (2, 2, 1, 280000.00, '2022-06-10', '已支付'), (3, 1, 1, 640000.00, '2022-08-20', '已支付'), (4, 5, 2, 185000.00, '2023-09-28', '已支付'), (5, 6, 1, 370000.00, '2024-04-12', '已支付'), (6, 8, 1, 108000.00, '2025-05-16', '已支付'), (7, 10, 1, 490000.00, '2026-04-02', '已支付'), (8, 3, 1, 160000.00, '2023-06-25', '已支付');
INSERT INTO skb VALUES (1, 4, 1, 1090000.00, '2023-04-10', '已到账'), (2, 4, 1, 1090000.00, '2023-10-15', '已到账'), (3, 7, 1, 475000.00, '2024-10-09', '已到账'), (4, 7, 4, 475000.00, '2025-03-18', '已到账'), (5, 9, 4, 780000.00, '2025-11-25', '已到账'), (6, 9, 1, 780000.00, '2026-05-30', '已到账');
INSERT INTO pzb VALUES (1, 'JZ-2022-0215-01', '2022-02-15', 3, 1, '已复核'), (2, 'JZ-2022-0610-01', '2022-06-10', 2, 2, '已复核'), (3, 'JZ-2022-0820-01', '2022-08-20', 3, 2, '已复核'), (4, 'JZ-2023-0410-01', '2023-04-10', 2, 3, '已复核'), (5, 'JZ-2023-0625-01', '2023-06-25', 2, 3, '已复核'), (6, 'JZ-2023-0928-01', '2023-09-28', 2, 3, '已复核'), (7, 'JZ-2024-0412-01', '2024-04-12', 3, 2, '已复核'), (8, 'JZ-2024-1009-01', '2024-10-09', 2, 3, '已复核'), (9, 'JZ-2025-1125-01', '2025-11-25', 3, 3, '已复核'), (10, 'JZ-2026-0402-01', '2026-04-02', 2, 3, '已复核');
INSERT INTO pzmx VALUES (1, 1, 7, 640000.00, 0.00, '支付铝型材采购首期货款'), (2, 1, 2, 0.00, 640000.00, '基本户转账付款'), (3, 2, 7, 280000.00, 0.00, '支付电子元器件货款'), (4, 2, 2, 0.00, 280000.00, '基本户转账付款'), (5, 3, 7, 640000.00, 0.00, '支付铝型材尾期货款'), (6, 3, 2, 0.00, 640000.00, '基本户转账付款'), (7, 4, 2, 1090000.00, 0.00, '收到新百商贸货款'), (8, 4, 3, 0.00, 1090000.00, '冲减应收账款'), (9, 5, 7, 160000.00, 0.00, '支付物流运输服务费'), (10, 5, 2, 0.00, 160000.00, '基本户转账付款'), (11, 6, 7, 185000.00, 0.00, '支付办公设备采购款'), (12, 6, 2, 0.00, 185000.00, '建行一般户付款'), (13, 7, 7, 370000.00, 0.00, '支付钢材采购款'), (14, 7, 2, 0.00, 370000.00, '基本户转账付款'), (15, 8, 2, 475000.00, 0.00, '收到优生活百货货款'), (16, 8, 3, 0.00, 475000.00, '冲减应收账款'), (17, 9, 2, 780000.00, 0.00, '收到智选电商货款'), (18, 9, 3, 0.00, 780000.00, '冲减应收账款'), (19, 10, 7, 490000.00, 0.00, '支付智能设备采购款'), (20, 10, 2, 0.00, 490000.00, '基本户转账付款');
