-- SQLSparrow schema s0408 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE districts (
    district_id INTEGER PRIMARY KEY,
    district_name TEXT NOT NULL,
    city TEXT NOT NULL,
    office_address TEXT NOT NULL,
    staff_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE sales_stations (
    station_id INTEGER PRIMARY KEY,
    station_code TEXT NOT NULL,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    station_name TEXT NOT NULL,
    address TEXT NOT NULL,
    authorized_date TEXT NOT NULL,
    monthly_sales INTEGER NOT NULL DEFAULT 0,
    status TEXT NOT NULL
);
CREATE TABLE prize_tiers (
    tier_id INTEGER PRIMARY KEY,
    tier_name TEXT NOT NULL,
    match_rule TEXT NOT NULL,
    prize_amount REAL,
    tax_rate REAL NOT NULL
);
CREATE TABLE draw_issues (
    issue_id INTEGER PRIMARY KEY,
    issue_no TEXT NOT NULL,
    draw_date TEXT NOT NULL,
    sales_amount REAL NOT NULL,
    prize_pool REAL NOT NULL
);
CREATE TABLE draw_results (
    result_id INTEGER PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES draw_issues(issue_id),
    red_1 INTEGER NOT NULL,
    red_2 INTEGER NOT NULL,
    red_3 INTEGER NOT NULL,
    red_4 INTEGER NOT NULL,
    red_5 INTEGER NOT NULL,
    red_6 INTEGER NOT NULL,
    blue_ball INTEGER NOT NULL
);
CREATE TABLE tickets (
    ticket_id INTEGER PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES draw_issues(issue_id),
    station_id INTEGER NOT NULL REFERENCES sales_stations(station_id),
    ticket_code TEXT NOT NULL,
    sale_date TEXT NOT NULL,
    bet_count INTEGER NOT NULL,
    total_amount REAL NOT NULL
);
CREATE TABLE bets (
    bet_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    red_numbers TEXT NOT NULL,
    blue_number INTEGER NOT NULL,
    multiple INTEGER NOT NULL DEFAULT 1,
    is_self_pick INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE winning_checks (
    check_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    check_datetime TEXT NOT NULL,
    red_match INTEGER NOT NULL DEFAULT 0,
    matched_tier_id INTEGER REFERENCES prize_tiers(tier_id),
    is_winner INTEGER NOT NULL DEFAULT 0,
    operator TEXT NOT NULL
);
CREATE TABLE claims (
    claim_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    tier_id INTEGER NOT NULL REFERENCES prize_tiers(tier_id),
    claim_date TEXT NOT NULL,
    claimant_name TEXT NOT NULL,
    cert_no_masked TEXT NOT NULL,
    claim_office_id INTEGER NOT NULL REFERENCES districts(district_id),
    claim_amount REAL NOT NULL,
    claim_status TEXT NOT NULL
);
CREATE TABLE claim_documents (
    document_id INTEGER PRIMARY KEY,
    claim_id INTEGER NOT NULL REFERENCES claims(claim_id),
    doc_type TEXT NOT NULL,
    copies INTEGER NOT NULL DEFAULT 1,
    submit_date TEXT NOT NULL,
    verify_status TEXT NOT NULL
);
CREATE TABLE tax_withholdings (
    tax_id INTEGER PRIMARY KEY,
    claim_id INTEGER NOT NULL REFERENCES claims(claim_id),
    taxable_amount REAL NOT NULL,
    tax_amount REAL NOT NULL,
    tax_date TEXT,
    tax_office TEXT NOT NULL
);
CREATE TABLE prize_payments (
    payment_id INTEGER PRIMARY KEY,
    claim_id INTEGER NOT NULL REFERENCES claims(claim_id),
    pay_method TEXT NOT NULL,
    pay_amount REAL NOT NULL,
    pay_date TEXT,
    pay_status TEXT NOT NULL
);
CREATE TABLE fraud_reports (
    fraud_id INTEGER PRIMARY KEY,
    ticket_id INTEGER REFERENCES tickets(ticket_id),
    report_date TEXT NOT NULL,
    fraud_type TEXT NOT NULL,
    involved_amount REAL NOT NULL,
    handle_result TEXT NOT NULL,
    handled_by TEXT NOT NULL
);
CREATE TABLE announcements (
    announcement_id INTEGER PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES draw_issues(issue_id),
    publish_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    content_summary TEXT NOT NULL,
    view_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE station_audits (
    audit_id INTEGER PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES sales_stations(station_id),
    audit_date TEXT NOT NULL,
    auditor TEXT NOT NULL,
    audit_result TEXT NOT NULL,
    deduction_amount REAL NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO districts VALUES (1, '上城区福利彩票中心', '杭州', '解放东路58号', 22), (2, '拱墅区福利彩票中心', '杭州', '莫干山路102号', 18), (3, '浦东新区福利彩票中心', '上海', '世纪大道2000号', 35), (4, '静安区福利彩票中心', '上海', '天目中路728号', 20), (5, '鄞州区福利彩票中心', '宁波', '中山东路199号', 16), (6, '鼓楼区福利彩票中心', '南京', '中山北路88号', 19);
INSERT INTO sales_stations VALUES (1, 'ZJ0001', 1, '秋涛路第一投注站', '秋涛路248号', '2022-01-12', 4200, '正常营业'), (2, 'ZJ0002', 1, '凤起东路口投注站', '凤起东路89号', '2022-03-04', 3100, '正常营业'), (3, 'ZJ0003', 2, '大关路投注站', '大关路155号', '2022-06-20', 1200, '暂停销售'), (4, 'SH0011', 3, '张杨路投注站', '张杨路571号', '2022-09-15', 6800, '正常营业'), (5, 'SH0012', 4, '常德路投注站', '常德路310号', '2023-02-28', 5400, '正常营业'), (6, 'ZJ0004', 5, '联丰路投注站', '联丰中路66号', '2023-05-16', 0, '已注销'), (7, 'JS0021', 6, '湖南路投注站', '湖南路77号', '2023-08-09', 4900, '正常营业');
INSERT INTO prize_tiers VALUES (1, '一等奖', '6红+1蓝 浮动奖池', NULL, 0.20), (2, '二等奖', '6红+0蓝 浮动奖池', NULL, 0.20), (3, '三等奖', '5红+1蓝', 3000.00, 0.20), (4, '四等奖', '5红+0蓝 或 4红+1蓝', 200.00, 0.20), (5, '五等奖', '4红+0蓝 或 3红+1蓝', 10.00, 0.00), (6, '六等奖', '2红+1蓝 或 1红+1蓝 或 0红+1蓝', 5.00, 0.00);
INSERT INTO draw_issues VALUES (1, '2022015', '2022-02-10', 386000000.00, 1025000000.00), (2, '2023084', '2023-07-18', 402000000.00, 1880000000.00), (3, '2024026', '2024-03-07', 415000000.00, 2210000000.00), (4, '2025061', '2025-05-27', 438000000.00, 1990000000.00), (5, '2026012', '2026-02-05', 451000000.00, 2450000000.00), (6, '2026038', '2026-05-19', 466000000.00, 2180000000.00);
INSERT INTO draw_results VALUES (1, 1, 3, 9, 14, 21, 27, 32, 6), (2, 2, 5, 11, 17, 22, 28, 31, 12), (3, 3, 1, 8, 15, 19, 25, 33, 9), (4, 4, 2, 10, 16, 23, 26, 30, 14), (5, 5, 4, 7, 13, 18, 24, 29, 3), (6, 6, 6, 12, 20, 21, 28, 32, 5);
INSERT INTO tickets VALUES (1, 1, 1, '330105-2022015-A017', '2022-02-08', 2, 4.00), (2, 1, 2, '330106-2022015-B204', '2022-02-09', 10, 20.00), (3, 2, 4, '310115-2023084-C116', '2023-07-15', 5, 10.00), (4, 2, 5, '310106-2023084-D073', '2023-07-16', 1, 2.00), (5, 3, 4, '310115-2024026-E322', '2024-03-05', 16, 32.00), (6, 3, 1, '330105-2024026-F548', '2024-03-06', 8, 16.00), (7, 4, 7, '320106-2025061-G209', '2025-05-25', 4, 8.00), (8, 4, 2, '330106-2025061-H517', '2025-05-26', 1, 2.00), (9, 5, 1, '330105-2026012-I610', '2026-02-03', 5, 10.00), (10, 6, 4, '310115-2026038-J488', '2026-05-17', 8, 16.00);
INSERT INTO bets VALUES (1, 1, '03,09,14,21,27,32', 6, 1, 1), (2, 1, '03,09,14,21,27,30', 6, 1, 0), (3, 2, '03,09,21,27,31,32', 6, 10, 0), (4, 3, '05,11,17,22,28,31', 12, 1, 1), (5, 3, '05,11,17,22,28,04', 12, 2, 1), (6, 4, '01,08,15,19,25,33', 9, 1, 0), (7, 5, '01,08,15,19,25,33', 9, 8, 1), (8, 5, '01,08,15,19,25,30', 9, 8, 1), (9, 6, '02,10,16,23,26,30', 14, 1, 0), (10, 7, '02,10,16,23,26,30', 14, 4, 1), (11, 8, '04,07,13,18,24,29', 3, 1, 1), (12, 9, '04,07,13,18,24,29', 3, 2, 0), (13, 9, '02,06,13,20,28,31', 3, 2, 1), (14, 10, '06,12,20,21,28,32', 5, 1, 1);
INSERT INTO winning_checks VALUES (1, 1, '2022-02-10 21:35:00', 6, 1, 1, '站点终端'), (2, 2, '2022-02-10 22:02:00', 5, 3, 1, '站点终端'), (3, 3, '2023-07-18 21:20:00', 6, 1, 1, '站点终端'), (4, 4, '2023-07-18 21:41:00', 5, 3, 1, '站点终端'), (5, 5, '2024-03-07 20:58:00', 6, 1, 1, '站点终端'), (6, 6, '2024-03-07 21:12:00', 0, NULL, 0, '站点终端'), (7, 7, '2025-05-27 21:05:00', 6, 1, 1, '站点终端'), (8, 8, '2025-05-27 21:19:00', 0, NULL, 0, '站点终端'), (9, 9, '2026-02-05 21:26:00', 6, 1, 1, '站点终端'), (10, 10, '2026-05-19 21:33:00', 6, 1, 1, '站点终端');
INSERT INTO claims VALUES (1, 1, 1, '2022-02-12', '郑金宝', '3301**********0511', 1, 6820000.00, '已兑付'), (2, 1, 3, '2022-02-13', '郑金宝', '3301**********0511', 1, 3000.00, '已兑付'), (3, 2, 3, '2022-02-14', '王月娥', '3301**********0628', 1, 30000.00, '已兑付'), (4, 3, 1, '2023-07-20', '陆晓峰', '3101**********0933', 3, 7450000.00, '已兑付'), (5, 4, 3, '2023-07-22', '谭雅琴', '3101**********1045', 3, 6000.00, '已兑付'), (6, 5, 1, '2024-03-09', '沈国平', '3301**********2077', 1, 66640000.00, '已兑付'), (7, 7, 1, '2025-05-29', '何俊楠', '3201**********0522', 6, 23920000.00, '已兑付'), (8, 9, 1, '2026-02-07', '金雪莉', '3301**********3069', 1, 13040000.00, '待兑付'), (9, 9, 6, '2026-02-07', '金雪莉', '3301**********3069', 1, 10.00, '已兑付'), (10, 10, 1, '2026-05-21', '尹志豪', '3101**********4055', 3, 5210000.00, '受理中');
INSERT INTO claim_documents VALUES (1, 1, '身份证原件', 1, '2022-02-12', '通过'), (2, 1, '兑奖回执', 1, '2022-02-12', '通过'), (3, 1, '银行卡开户证明', 2, '2022-02-12', '通过'), (4, 2, '身份证原件', 1, '2022-02-13', '通过'), (5, 3, '身份证原件', 1, '2023-07-20', '通过'), (6, 3, '大奖兑奖申请书', 2, '2023-07-20', '通过'), (7, 5, '身份证原件', 1, '2024-03-09', '通过'), (8, 5, '大奖兑奖申请书', 2, '2024-03-09', '通过'), (9, 5, '完税证明回执', 1, '2024-03-11', '通过'), (10, 7, '身份证原件', 1, '2025-05-29', '通过'), (11, 7, '大奖兑奖申请书', 2, '2025-05-29', '通过'), (12, 8, '身份证原件', 1, '2026-02-07', '通过'), (13, 8, '大奖兑奖申请书', 2, '2026-02-07', '待审核'), (14, 10, '身份证原件', 1, '2026-05-21', '通过'), (15, 10, '大奖兑奖申请书', 2, '2026-05-21', '待审核'), (16, 10, '银行卡开户证明', 2, '2026-05-22', '不合规');
INSERT INTO tax_withholdings VALUES (1, 1, 6820000.00, 1364000.00, '2022-02-14', '上城区税务代征点'), (2, 4, 7450000.00, 1490000.00, '2023-07-21', '浦东新区税务代征点'), (3, 6, 66640000.00, 13328000.00, '2024-03-12', '上城区税务代征点'), (4, 7, 23920000.00, 4784000.00, '2025-05-30', '鼓楼区税务代征点'), (5, 8, 13040000.00, 2608000.00, NULL, '上城区税务代征点'), (6, 10, 5210000.00, 1042000.00, NULL, '浦东新区税务代征点');
INSERT INTO prize_payments VALUES (1, 1, '银行转账', 5456000.00, '2022-02-15', '已发放'), (2, 2, '现金支票', 3000.00, '2022-02-13', '已发放'), (3, 3, '现金支票', 30000.00, '2022-02-14', '已发放'), (4, 4, '银行转账', 5960000.00, '2023-07-22', '已发放'), (5, 5, '现金支票', 6000.00, '2023-07-22', '已发放'), (6, 6, '银行转账', 53312000.00, '2024-03-12', '已发放'), (7, 7, '银行转账', 19136000.00, '2025-05-31', '已发放'), (8, 9, '现金支票', 10.00, '2026-02-08', '已发放'), (9, 8, '银行转账', 10432000.00, NULL, '待发放'), (10, 10, '银行转账', 4168000.00, NULL, '待发放');
INSERT INTO fraud_reports VALUES (1, NULL, '2022-04-18', '伪造彩票', 5200000.00, '移交公安处理', '上城区福彩中心'), (2, 6, '2024-03-10', '涂改票面', 3000.00, '票面作废并登记', '上城区福彩中心'), (3, NULL, '2023-09-02', '冒用他人身份兑奖', 7450000.00, '核实后驳回申请', '浦东新区福彩中心'), (4, NULL, '2025-07-15', '无效票要求兑付', 5.00, '现场解释劝离', '鼓楼区福彩中心'), (5, 8, '2025-06-01', '票据污损无法识别', 5210000.00, '协助送省中心鉴定', '鼓楼区福彩中心'), (6, NULL, '2026-03-25', '伪造中奖短信诈骗', 2000.00, '转反诈中心登记', '上城区福彩中心');
INSERT INTO announcements VALUES (1, 1, '2022-02-11', '官网', '2022015期开奖公告：奖池滚存10.25亿元', 158000), (2, 2, '2023-07-19', '官网', '2023084期开奖公告：头奖7注745万元', 203000), (3, 2, '2023-07-19', '公众号', '双色球2023084期开奖号码速览', 96000), (4, 3, '2024-03-08', '公众号', '杭州购彩者8倍倍投斩获6664万元头奖', 512000), (5, 4, '2025-05-28', '营业厅公告', '2025061期开奖及兑奖期限提示', 34000), (6, 5, '2026-02-06', '官网', '2026012期开奖公告：奖池升至24.5亿元', 268000), (7, 6, '2026-05-20', '公众号', '2026038期开奖号码及下期奖池预告', 121000);
INSERT INTO station_audits VALUES (1, 1, '2022-11-08', '省中心稽查组', '合格', 0.00), (2, 2, '2022-11-09', '省中心稽查组', '合格', 0.00), (3, 3, '2023-04-12', '市中心稽查组', '限期整改', 500.00), (4, 4, '2023-04-13', '市中心稽查组', '合格', 0.00), (5, 5, '2024-05-21', '市中心稽查组', '合格', 0.00), (6, 6, '2024-05-22', '市中心稽查组', '停业整顿', 2000.00), (7, 7, '2025-06-17', '省中心稽查组', '合格', 0.00), (8, 1, '2025-11-05', '省中心稽查组', '合格', 0.00), (9, 2, '2026-03-19', '市中心稽查组', '限期整改', 800.00);
