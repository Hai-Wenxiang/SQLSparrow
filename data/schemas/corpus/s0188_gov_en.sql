-- SQLSparrow schema s0188 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    address TEXT NOT NULL,
    hotline TEXT NOT NULL
);
CREATE TABLE service_halls (
    hall_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    district TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    phone TEXT NOT NULL
);
CREATE TABLE service_items (
    item_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    processing_days INTEGER NOT NULL,
    fee REAL NOT NULL
);
CREATE TABLE citizens (
    citizen_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    id_card TEXT NOT NULL,
    phone TEXT NOT NULL,
    district TEXT NOT NULL
);
CREATE TABLE appointments (
    appt_id INTEGER PRIMARY KEY,
    citizen_id INTEGER NOT NULL REFERENCES citizens(citizen_id),
    item_id INTEGER NOT NULL REFERENCES service_items(item_id),
    hall_id INTEGER NOT NULL REFERENCES service_halls(hall_id),
    appt_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE handling_records (
    record_id INTEGER PRIMARY KEY,
    appt_id INTEGER NOT NULL REFERENCES appointments(appt_id),
    officer_name TEXT NOT NULL,
    handled_date TEXT NOT NULL,
    result TEXT NOT NULL,
    satisfaction INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '市公安局出入境管理处', '东城区安定门东大街2号', '010-84020101'), (2, '市人力资源和社会保障局', '西城区西直门南小街186号', '010-63081600'), (3, '市住房和城乡建设委员会', '丰台区文体路12号', '010-83556688'), (4, '市市场监督管理局', '海淀区万泉河路甲12号', '010-82691166'), (5, '市医疗保障局', '丰台区西三环南路1号', '010-63335678'), (6, '市税务局', '朝阳区霄云路霄云里1号', '010-85286500');
INSERT INTO service_halls VALUES (1, '市政务服务中心东厅', '东城区', 120, '010-65123456'), (2, '市政务服务中心西厅', '西城区', 95, '010-65123789'), (3, '朝阳区分中心', '朝阳区', 80, '010-85991234'), (4, '海淀区分中心', '海淀区', 88, '010-82512266'), (5, '丰台区分中心', '丰台区', 76, '010-63895566');
INSERT INTO service_items VALUES (1, 1, '普通护照签发', '出入境管理', 7, 120.00), (2, 1, '港澳通行证签发', '出入境管理', 7, 80.00), (3, 2, '社保参保登记', '社会保障', 1, 0.00), (4, 2, '灵活就业人员社保补贴申领', '社会保障', 15, 0.00), (5, 3, '商品房预售许可证核发', '房产管理', 10, 0.00), (6, 3, '公租房资格审核', '房产管理', 20, 0.00), (7, 4, '营业执照办理', '市场准入', 3, 0.00), (8, 4, '食品经营许可证核发', '市场准入', 12, 0.00), (9, 5, '医保异地就医备案', '医疗保障', 1, 0.00), (10, 6, '增值税一般纳税人登记', '税务服务', 1, 0.00);
INSERT INTO citizens VALUES (1, '陈立群', '110101198503142519', '13811002233', '东城区'), (2, '王雅静', '110101199006262528', '13911226655', '东城区'), (3, '刘志强', '110102198712091632', '13655998877', '西城区'), (4, '张慧敏', '110105199204183340', '15811227799', '朝阳区'), (5, '李国栋', '110108198109223356', '13522996644', '海淀区'), (6, '赵婷婷', '110108199511074429', '18611883377', '海淀区'), (7, '孙建军', '110106198308151245', '13701228855', '丰台区'), (8, '周美玲', '110106199309282246', '15901335566', '丰台区'), (9, '吴海洋', '110105198610103381', '13811994400', '朝阳区'), (10, '郑晓兰', '110101199702143364', '13126778899', '东城区'), (11, '冯天宇', '110102199110092577', '13552779988', '西城区'), (12, '蒋丽娟', '110108198403273390', '13488665500', '海淀区');
INSERT INTO appointments VALUES (1, 1, 1, 1, '2022-03-15', '上午', '已办结'), (2, 3, 3, 2, '2022-07-06', '上午', '已办结'), (3, 2, 1, 1, '2022-10-18', '下午', '已办结'), (4, 5, 7, 4, '2023-01-09', '上午', '已办结'), (5, 4, 9, 3, '2023-05-22', '下午', '已办结'), (6, 7, 8, 5, '2023-09-13', '上午', '已办结'), (7, 6, 6, 4, '2023-12-05', '下午', '已办结'), (8, 9, 2, 1, '2024-03-27', '上午', '已办结'), (9, 8, 5, 5, '2024-08-14', '下午', '已办结'), (10, 10, 3, 1, '2024-11-20', '上午', '已办结'), (11, 11, 7, 2, '2025-04-08', '上午', '已办结'), (12, 12, 9, 4, '2025-07-30', '下午', '已办结'), (13, 1, 2, 1, '2025-10-15', '上午', '已办结'), (14, 4, 10, 3, '2026-02-24', '上午', '已办结'), (15, 6, 1, 1, '2026-06-10', '下午', '待办理'), (16, 9, 4, 3, '2026-09-02', '上午', '待办理');
INSERT INTO handling_records VALUES (1, 1, '马爱民', '2022-03-15', '正常办结', 5), (2, 2, '李文静', '2022-07-06', '正常办结', 4), (3, 3, '马爱民', '2022-10-18', '正常办结', 5), (4, 4, '赵永刚', '2023-01-09', '正常办结', 4), (5, 5, '孙晓峰', '2023-05-22', '材料补齐后办结', 3), (6, 6, '李文静', '2023-09-13', '正常办结', 5), (7, 7, '赵永刚', '2023-12-05', '正常办结', 4), (8, 8, '马爱民', '2024-03-27', '正常办结', 5), (9, 9, '孙晓峰', '2024-08-14', '正常办结', 4), (10, 10, '李文静', '2024-11-20', '正常办结', 5), (11, 11, '孙晓峰', '2025-04-08', '材料补齐后办结', 3), (12, 12, '赵永刚', '2025-07-30', '正常办结', 4), (13, 13, '马爱民', '2025-10-15', '正常办结', 5), (14, 14, '李文静', '2026-02-24', '正常办结', 4);
