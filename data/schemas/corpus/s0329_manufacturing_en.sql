-- SQLSparrow schema s0329 · 领域=制造 · naming=en · comments=no
-- >>> DDL
CREATE TABLE equipment (
    equipment_id INTEGER PRIMARY KEY,
    asset_no TEXT NOT NULL,
    equipment_name TEXT NOT NULL,
    model TEXT NOT NULL,
    workshop TEXT NOT NULL,
    purchase_date TEXT NOT NULL,
    purchase_price REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE checkpoints (
    check_id INTEGER PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipment(equipment_id),
    check_name TEXT NOT NULL,
    check_method TEXT NOT NULL,
    standard_value REAL NOT NULL,
    frequency TEXT NOT NULL
);
CREATE TABLE inspection_records (
    record_id INTEGER PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipment(equipment_id),
    check_id INTEGER NOT NULL REFERENCES checkpoints(check_id),
    record_date TEXT NOT NULL,
    inspector TEXT NOT NULL,
    measured_value REAL NOT NULL,
    is_normal TEXT NOT NULL
);
CREATE TABLE status_log (
    log_id INTEGER PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipment(equipment_id),
    change_date TEXT NOT NULL,
    previous_status TEXT NOT NULL,
    new_status TEXT NOT NULL,
    operator TEXT NOT NULL,
    downtime_hours REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO equipment VALUES (1, 'SB-0201', '五轴加工中心', 'DMG DMU50', '机加一车间', '2022-05-12', 1680000.00, '运行中'), (2, 'SB-0202', '数控车床', 'CK6150', '机加一车间', '2022-05-12', 460000.00, '运行中'), (3, 'SB-0203', '立式加工中心', 'VMC850', '机加一车间', '2022-11-03', 620000.00, '运行中'), (4, 'SB-0301', '数控磨床', 'MK1320', '机加二车间', '2023-03-27', 580000.00, '运行中'), (5, 'SB-0302', '线切割机床', 'DK7740', '机加二车间', '2023-03-27', 215000.00, '停机待修'), (6, 'SB-0401', '龙门加工中心', 'GMC-2312', '重型车间', '2023-09-15', 3260000.00, '运行中'), (7, 'SB-0402', '摇臂钻床', 'Z3050', '重型车间', '2024-04-08', 96000.00, '运行中'), (8, 'SB-0204', '慢走丝线切割', 'Sodick AQ550', '机加一车间', '2024-10-22', 1180000.00, '运行中'), (9, 'SB-0501', '三坐标测量机', 'Croma686', '质检车间', '2025-06-18', 890000.00, '运行中'), (10, 'SB-0303', '平面磨床', 'KGS618', '机加二车间', '2026-03-30', 158000.00, '运行中');
INSERT INTO checkpoints VALUES (1, 1, '主轴径向跳动(mm)', '千分表测量', 0.003, '每日'), (2, 1, 'X轴定位精度(μm)', '激光干涉仪', 8.0, '每季'), (3, 2, '主轴轴向窜动(mm)', '千分表测量', 0.010, '每日'), (4, 2, '尾座顶尖跳动(mm)', '千分表测量', 0.015, '每周'), (5, 3, '换刀重复定位(mm)', '对刀仪检测', 0.008, '每周'), (6, 4, '砂轮主轴振动(mm/s)', '测振仪', 2.8, '每日'), (7, 4, '两顶尖同轴度(mm)', '千分表测量', 0.012, '每周'), (8, 5, '钼丝张力(N)', '张力计', 8.5, '每班'), (9, 6, '横梁水平度(mm/m)', '水平仪', 0.02, '每月'), (10, 7, '主轴锥孔跳动(mm)', '试棒检测', 0.020, '每周'), (11, 8, '导轨直线度(μm)', '平尺千分表', 5.0, '每月'), (12, 9, '测量不确定度(μm)', '标准球校验', 1.8, '每月');
INSERT INTO inspection_records VALUES (1, 1, 1, '2023-01-10', '陈立冬', 0.002, '正常'), (2, 2, 3, '2023-02-15', '陈立冬', 0.008, '正常'), (3, 3, 5, '2023-06-08', '刘胜男', 0.006, '正常'), (4, 4, 6, '2023-09-21', '陈立冬', 2.5, '正常'), (5, 5, 8, '2023-11-02', '王剑锋', 8.2, '异常'), (6, 1, 2, '2024-03-19', '刘胜男', 6.5, '正常'), (7, 6, 9, '2024-07-08', '陈立冬', 0.018, '正常'), (8, 2, 4, '2024-09-12', '王剑锋', 0.011, '正常'), (9, 5, 8, '2024-11-25', '陈立冬', 8.1, '异常'), (10, 7, 10, '2025-02-17', '刘胜男', 0.015, '正常'), (11, 8, 11, '2025-05-06', '王剑锋', 4.2, '正常'), (12, 9, 12, '2025-08-14', '刘胜男', 1.6, '正常'), (13, 3, 5, '2025-11-20', '陈立冬', 0.009, '正常'), (14, 4, 7, '2026-02-09', '王剑锋', 0.014, '正常'), (15, 1, 1, '2026-04-20', '陈立冬', 0.004, '正常'), (16, 5, 8, '2026-07-15', '王剑锋', 9.6, '异常');
INSERT INTO status_log VALUES (1, 5, '2023-11-02', '运行中', '停机待修', '张国强', 6.0), (2, 5, '2024-01-15', '停机待修', '限用运行', '张国强', 88.0), (3, 4, '2024-12-01', '运行中', '停机保养', '赵铁民', 12.0), (4, 4, '2024-12-03', '停机保养', '运行中', '赵铁民', 0.0), (5, 8, '2025-01-20', '调试中', '运行中', '李文瑞', 0.0), (6, 9, '2025-06-18', '待验收', '运行中', '刘胜利', 0.0), (7, 10, '2026-03-30', '待验收', '运行中', '刘胜利', 0.0), (8, 5, '2026-07-16', '限用运行', '停机待修', '张国强', 9.0), (9, 3, '2026-10-08', '运行中', '停机保养', '赵铁民', 8.0);
