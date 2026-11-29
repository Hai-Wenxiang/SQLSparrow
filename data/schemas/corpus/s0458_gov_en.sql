-- SQLSparrow schema s0458 · 领域=政务 · naming=en · comments=no
-- 子域=电动自行车登记上牌
-- >>> DDL
CREATE TABLE service_points (
    point_id INTEGER PRIMARY KEY,
    point_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT NOT NULL,
    capacity_daily INTEGER NOT NULL,
    phone TEXT NOT NULL
);
CREATE TABLE applicants (
    applicant_id INTEGER PRIMARY KEY,
    applicant_name TEXT NOT NULL,
    id_number TEXT NOT NULL,
    phone TEXT NOT NULL,
    district TEXT NOT NULL,
    applications_made INTEGER NOT NULL
);
CREATE TABLE vehicles (
    vehicle_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    frame_no TEXT NOT NULL,
    brand TEXT NOT NULL,
    purchase_date TEXT NOT NULL,
    vehicle_class TEXT NOT NULL,
    battery_type TEXT NOT NULL,
    purchase_price REAL NOT NULL
);
CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL REFERENCES applicants(applicant_id),
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id),
    point_id INTEGER NOT NULL REFERENCES service_points(point_id),
    appointment_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    queue_no INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE plate_issues (
    issue_id INTEGER PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id),
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),
    plate_no TEXT NOT NULL,
    issue_date TEXT NOT NULL,
    result TEXT NOT NULL,
    fee REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO service_points VALUES (1, '城东交警大队登记点', '城东区', '城东大道218号', 60, '0571-86432210'), (2, '城西政务分中心登记窗口', '城西区', '云栖路58号大厅B区', 45, '0571-88253467'), (3, '江北车管服务站', '江北区', '人民北路330号', 50, '0571-87694523'), (4, '滨江移动登记车', '滨江区', '江南大道89号临时点位', 30, '0571-86647281'), (5, '余杭便民登记点', '余杭区', '文一西路969号', 55, '0571-89286534'), (6, '拱墅非机动车登记处', '拱墅区', '湖墅南路129号', 40, '0571-88391472');
INSERT INTO applicants VALUES (1, '谢东临', '330103199205181632', '13858102465', '城东区', 1), (2, '蔡语彤', '330106199903094527', '13616520893', '城西区', 2), (3, '阮浩宇', '330105199607233158', '15868139427', '江北区', 1), (4, '席婉宁', '330108199805260741', '18577430925', '滨江区', 1), (5, '冉嘉禾', '330110200003120869', '13735648910', '余杭区', 2), (6, '逄俊熙', '330105199411062973', '13968041725', '江北区', 1), (7, '米乐瑶', '330106200107184362', '15268432097', '城西区', 0), (8, '邝子谦', '330103198909252541', '13657891402', '城东区', 1), (9, '岑悦然', '330110199704180659', '15821347086', '余杭区', 1), (10, '纪沐阳', '330108200208253467', '18652983074', '滨江区', 1), (11, '石清悦', '330105199205312874', '13777890465', '江北区', 2), (12, '麦安琪', '330106199612090184', '15068792153', '城西区', 1);
INSERT INTO vehicles VALUES (1, 1, 'LZBW20221A0231', '雅迪', '2022-06-10', '合标车', '铅酸', 2499.00), (2, 2, 'LZBW20232B1187', '爱玛', '2023-08-02', '合标车', '锂电', 3299.00), (3, 3, 'LZBW20225C0462', '新日', '2022-11-21', '合标车', '铅酸', 2199.00), (4, 4, 'LZBW20243D0771', '九号', '2024-03-15', '合标车', '锂电', 4299.00), (5, 5, 'LZBW20255E0193', '台铃', '2025-05-28', '合标车', '锂电', 3699.00), (6, 6, 'LZBW20227F0914', '绿源', '2022-09-14', '合标车', '铅酸', 2599.00), (7, 2, 'LZBW20266G0852', '雅迪', '2026-01-19', '合标车', '锂电', 3899.00), (8, 8, 'LZBW20218H0643', '小牛', '2021-12-08', '非标过渡车', '锂电', 5999.00), (9, 9, 'LZBW20244J0356', '爱玛', '2024-06-30', '合标车', '铅酸', 2899.00), (10, 10, 'LZBW20266K1128', '九号', '2026-04-22', '合标车', '锂电', 4999.00), (11, 11, 'LZBW20235L0509', '五星钻豹', '2023-04-11', '合标车', '铅酸', 2099.00), (12, 12, 'LZBW20256M0817', '立马', '2025-07-05', '合标车', '钠电', 3199.00);
INSERT INTO appointments VALUES (1, 1, 1, 1, '2022-07-04', '上午', 12, '已完成'), (2, 2, 2, 2, '2023-08-15', '下午', 8, '已完成'), (3, 3, 3, 3, '2022-12-06', '上午', 21, '已完成'), (4, 4, 4, 4, '2024-04-10', '下午', 5, '已完成'), (5, 5, 5, 5, '2025-06-18', '上午', 17, '未到'), (6, 6, 6, 3, '2022-10-09', '下午', 13, '未到'), (7, 2, 7, 2, '2026-02-11', '上午', 3, '已完成'), (8, 8, 8, 1, '2022-01-15', '上午', 26, '未到'), (9, 9, 9, 5, '2024-07-08', '下午', 9, '已完成'), (10, 10, 10, 4, '2026-05-06', '上午', 2, '已完成'), (11, 11, 11, 3, '2023-05-16', '下午', 18, '已取消'), (12, 12, 12, 2, '2025-08-14', '上午', 6, '已完成'), (13, 5, 5, 5, '2025-06-25', '下午', 4, '已完成'), (14, 11, 11, 1, '2023-05-23', '上午', 10, '已完成');
INSERT INTO plate_issues VALUES (1, 1, 1, '杭A218320', '2022-07-04', '现场核发', 10.00), (2, 2, 2, '杭A226457', '2023-08-15', '现场核发', 10.00), (3, 3, 3, '杭B011564', '2022-12-06', '现场核发', 10.00), (4, 4, 4, '杭A233108', '2024-04-10', '现场核发', 10.00), (5, 5, 13, '杭A241702', '2025-06-25', '复验后核发', 10.00), (6, 7, 7, '杭A250093', '2026-02-11', '现场核发', 10.00), (7, 9, 9, '杭B020467', '2024-07-08', '现场核发', 10.00), (8, 10, 10, '杭A248551', '2026-05-06', '现场核发', 10.00), (9, 11, 14, '杭A229915', '2023-05-23', '现场核发', 10.00), (10, 12, 12, '杭C033876', '2025-08-14', '补办牌证', 25.00);
