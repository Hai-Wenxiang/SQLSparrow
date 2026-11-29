-- SQLSparrow BENCH schema s0310 · 领域=图书馆 · naming=en · comments=no
-- 业务子域：座位预约与使用信用管理（研修间/自习区预约签到爽约违约扣分），与训练库读者活动、B 批古籍修复错开
-- >>> DDL
CREATE TABLE patrons (
    patron_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    patron_type TEXT NOT NULL,
    department TEXT,
    card_status TEXT NOT NULL
);
CREATE TABLE reading_rooms (
    room_id INTEGER PRIMARY KEY,
    room_name TEXT NOT NULL,
    campus TEXT NOT NULL,
    room_type TEXT NOT NULL,
    seat_count INTEGER NOT NULL,
    open_hours TEXT NOT NULL
);
CREATE TABLE seats (
    seat_id INTEGER PRIMARY KEY,
    room_id INTEGER NOT NULL REFERENCES reading_rooms(room_id),
    seat_code TEXT NOT NULL,
    has_power INTEGER NOT NULL,
    near_window INTEGER NOT NULL,
    seat_status TEXT NOT NULL
);
CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,
    patron_id INTEGER NOT NULL REFERENCES patrons(patron_id),
    seat_id INTEGER NOT NULL REFERENCES seats(seat_id),
    res_date TEXT NOT NULL,
    start_slot TEXT NOT NULL,
    end_slot TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE usage_records (
    usage_id INTEGER PRIMARY KEY,
    reservation_id INTEGER NOT NULL REFERENCES reservations(reservation_id),
    actual_start TEXT NOT NULL,
    actual_end TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    rating INTEGER
);
CREATE TABLE violation_records (
    violation_id INTEGER PRIMARY KEY,
    patron_id INTEGER NOT NULL REFERENCES patrons(patron_id),
    violation_type TEXT NOT NULL,
    violation_date TEXT NOT NULL,
    points_deducted INTEGER NOT NULL,
    current_points INTEGER NOT NULL,
    resolved INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO patrons VALUES (1, '陈书航', '本科生', '计算机学院', 'normal'), (2, '林晚意', '研究生', '文学院', 'normal'), (3, '周牧遥', '研究生', '经济学院', 'normal'), (4, '苏念安', '本科生', '外国语学院', 'normal'), (5, '郑秋白', '教职工', '物理学院', 'normal'), (6, '许星阑', '本科生', '计算机学院', 'frozen'), (7, '沈知许', '研究生', '法学院', 'normal'), (8, '韩疏影', '本科生', '新闻学院', 'normal'), (9, '顾清弦', '教职工', '数学学院', 'normal'), (10, '方叙温', '研究生', '医学院', 'normal'), (11, '崔浅予', '本科生', '化学学院', 'normal'), (12, '唐望舒', '研究生', '计算机学院', 'normal'), (13, '陆听寒', '社会读者', NULL, 'normal'), (14, '白亦周', '本科生', '机械学院', 'expired');
INSERT INTO reading_rooms VALUES (1, '紫金港基础图书馆一楼阅览区', '紫金港校区', '普通阅览区', 180, '07:00-22:30'), (2, '紫金港基础图书馆二楼研修间', '紫金港校区', '研修间', 36, '08:00-22:00'), (3, '紫金港基础图书馆电子阅览室', '紫金港校区', '电子阅览室', 60, '08:00-21:30'), (4, '玉泉分馆三楼自习区', '玉泉校区', '24小时自习区', 120, '全天开放'), (5, '玉泉分馆一楼阅览区', '玉泉校区', '普通阅览区', 150, '07:30-22:00'), (6, '西溪分馆二楼研修间', '西溪校区', '研修间', 24, '08:30-21:30'), (7, '华家池分馆阅览区', '华家池校区', '普通阅览区', 80, '08:00-21:00'), (8, '海宁国际校区图书馆研讨间', '海宁校区', '研修间', 30, '09:00-22:00');
INSERT INTO seats VALUES (1, 1, 'A-01', 1, 1, 'available'), (2, 1, 'A-02', 1, 1, 'available'), (3, 1, 'A-03', 0, 0, 'available'), (4, 1, 'A-04', 0, 0, 'maintenance'), (5, 2, 'Y-01', 1, 0, 'available'), (6, 2, 'Y-02', 1, 0, 'available'), (7, 2, 'Y-03', 1, 1, 'available'), (8, 3, 'E-01', 1, 0, 'available'), (9, 3, 'E-02', 1, 0, 'available'), (10, 4, '24-01', 1, 0, 'available'), (11, 4, '24-02', 1, 0, 'available'), (12, 4, '24-03', 0, 0, 'available'), (13, 5, 'B-01', 1, 1, 'available'), (14, 5, 'B-02', 1, 1, 'available'), (15, 6, 'X-01', 1, 0, 'available'), (16, 6, 'X-02', 1, 0, 'available'), (17, 8, 'H-01', 1, 1, 'available'), (18, 8, 'H-02', 1, 1, 'available');
INSERT INTO reservations VALUES (1, 1, 1, '2023-03-09', '08:00', '12:00', 'completed'), (2, 2, 5, '2023-03-09', '13:00', '17:00', 'completed'), (3, 4, 10, '2023-03-09', '18:00', '22:00', 'completed'), (4, 1, 2, '2026-03-10', '08:00', '11:30', 'completed'), (5, 6, 3, '2026-03-10', '09:00', '12:00', 'no_show'), (6, 8, 13, '2026-03-10', '14:00', '18:00', 'completed'), (7, 3, 6, '2026-03-11', '08:30', '12:30', 'completed'), (8, 11, 8, '2026-03-11', '10:00', '14:00', 'cancelled'), (9, 10, 15, '2026-03-11', '13:00', '17:00', 'completed'), (10, 2, 7, '2026-03-12', '08:00', '12:00', 'completed'), (11, 12, 10, '2026-03-12', '19:00', '23:00', 'completed'), (12, 9, 14, '2026-03-12', '08:00', '12:00', 'completed'), (13, 4, 17, '2026-03-13', '09:00', '13:00', 'completed'), (14, 7, 16, '2026-03-13', '14:00', '18:00', 'completed'), (15, 5, 11, '2026-03-13', '08:00', '11:00', 'completed'), (16, 6, 1, '2026-03-14', '08:00', '12:00', 'reserved'), (17, 13, 9, '2026-03-14', '10:00', '14:00', 'reserved'), (18, 3, 12, '2026-03-14', '18:00', '22:00', 'reserved'), (19, 8, 18, '2026-03-14', '13:00', '17:00', 'reserved'), (20, 14, 2, '2026-03-14', '08:00', '12:00', 'cancelled');
INSERT INTO usage_records VALUES (1, 1, '2023-03-09 08:05', '2023-03-09 11:40', 215, 4), (2, 2, '2023-03-09 13:00', '2023-03-09 16:50', 230, 5), (3, 3, '2023-03-09 18:10', '2023-03-09 21:55', 225, NULL), (4, 4, '2026-03-10 08:00', '2026-03-10 11:25', 205, 3), (5, 6, '2026-03-10 14:05', '2026-03-10 18:00', 235, 4), (6, 7, '2026-03-11 08:35', '2026-03-11 12:30', 235, 4), (7, 9, '2026-03-11 13:00', '2026-03-11 16:30', 210, 2), (8, 10, '2026-03-12 08:00', '2026-03-12 12:00', 240, 5), (9, 11, '2026-03-12 19:05', '2026-03-12 22:40', 215, 4), (10, 12, '2026-03-12 08:03', '2026-03-12 11:58', 235, 4), (11, 13, '2026-03-13 09:00', '2026-03-13 12:50', 230, 3), (12, 14, '2026-03-13 14:10', '2026-03-13 17:35', 205, 4), (13, 15, '2026-03-13 08:00', '2026-03-13 10:45', 165, 5);
INSERT INTO violation_records VALUES (1, 6, '爽约', '2026-02-24', 2, 5, 1), (2, 6, '爽约', '2026-03-10', 2, 3, 1), (3, 8, '饮食', '2026-02-18', 1, 6, 1), (4, 10, '占座', '2026-01-12', 2, 8, 1), (5, 3, '喧哗', '2025-12-20', 1, 9, 1), (6, 14, '爽约', '2026-03-12', 2, 0, 0), (7, 11, '占座', '2025-11-08', 2, 7, 1), (8, 4, '饮食', '2025-10-15', 1, 9, 1), (9, 9, '占座', '2023-11-20', 2, 10, 1), (10, 2, '喧哗', '2022-12-05', 1, 9, 1);
