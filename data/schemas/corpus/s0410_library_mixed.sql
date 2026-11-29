-- SQLSparrow schema s0410 · 领域=图书馆 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "读者表" (
    reader_id INTEGER PRIMARY KEY,
    reader_name TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    card_no TEXT NOT NULL,
    phone TEXT,
    points INTEGER NOT NULL DEFAULT 0,
    register_date TEXT NOT NULL
);
CREATE TABLE "设备表" (
    printer_id INTEGER PRIMARY KEY,
    printer_name TEXT NOT NULL,
    model TEXT NOT NULL,
    technology TEXT NOT NULL,
    build_volume TEXT NOT NULL,
    service_hours INTEGER NOT NULL DEFAULT 0,
    purchase_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE "耗材表" (
    material_id INTEGER PRIMARY KEY,
    material_name TEXT NOT NULL,
    color TEXT NOT NULL,
    unit_price REAL NOT NULL,
    stock_g INTEGER NOT NULL,
    supplier TEXT NOT NULL
);
CREATE TABLE "培训课程表" (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    course_date TEXT NOT NULL,
    instructor TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    duration_hours REAL NOT NULL
);
CREATE TABLE "培训认证表" (
    cert_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    course_id INTEGER NOT NULL REFERENCES "培训课程表"(course_id),
    cert_date TEXT NOT NULL,
    score INTEGER,
    cert_status TEXT NOT NULL
);
CREATE TABLE "模型文件表" (
    file_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    file_name TEXT NOT NULL,
    file_format TEXT NOT NULL,
    volume_cm3 REAL NOT NULL,
    upload_date TEXT NOT NULL,
    check_status TEXT NOT NULL
);
CREATE TABLE "打印任务表" (
    job_id INTEGER PRIMARY KEY,
    file_id INTEGER NOT NULL REFERENCES "模型文件表"(file_id),
    printer_id INTEGER NOT NULL REFERENCES "设备表"(printer_id),
    material_id INTEGER NOT NULL REFERENCES "耗材表"(material_id),
    submit_date TEXT,
    finish_date TEXT,
    weight_g REAL,
    print_hours REAL,
    job_status TEXT NOT NULL
);
CREATE TABLE "预约时段表" (
    reservation_id INTEGER PRIMARY KEY,
    printer_id INTEGER NOT NULL REFERENCES "设备表"(printer_id),
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    slot_date TEXT NOT NULL,
    time_start TEXT NOT NULL,
    time_end TEXT NOT NULL,
    duration_hours REAL NOT NULL,
    usage_status TEXT NOT NULL
);
CREATE TABLE "计费记录表" (
    billing_id INTEGER PRIMARY KEY,
    job_id INTEGER NOT NULL REFERENCES "打印任务表"(job_id),
    material_fee REAL NOT NULL,
    machine_fee REAL NOT NULL,
    total_fee REAL NOT NULL,
    pay_status TEXT NOT NULL,
    pay_date TEXT
);
CREATE TABLE "故障工单表" (
    ticket_id INTEGER PRIMARY KEY,
    printer_id INTEGER NOT NULL REFERENCES "设备表"(printer_id),
    report_date TEXT NOT NULL,
    fault_type TEXT NOT NULL,
    fault_desc TEXT NOT NULL,
    repair_status TEXT NOT NULL,
    repair_cost REAL NOT NULL DEFAULT 0
);
CREATE TABLE "作品展示表" (
    showcase_id INTEGER PRIMARY KEY,
    job_id INTEGER NOT NULL REFERENCES "打印任务表"(job_id),
    work_name TEXT NOT NULL,
    display_area TEXT NOT NULL,
    display_start TEXT NOT NULL,
    display_end TEXT NOT NULL,
    like_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE "志愿值班表" (
    shift_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者表"(reader_id),
    shift_date TEXT NOT NULL,
    time_period TEXT NOT NULL,
    duty_role TEXT NOT NULL,
    service_hours REAL NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO "读者表" VALUES (1, '何静姝', '学生', 'C20220015', '13868011223', 320, '2022-03-05'), (2, '罗俊杰', '学生', 'C20220188', '15968124567', 180, '2022-10-12'), (3, '沈亦舟', '教职工', 'T20220031', '13735578901', 950, '2022-01-15'), (4, '顾清晏', '学生', 'C20230442', '13605703456', 60, '2023-04-18'), (5, '唐唯真', '社会读者', 'S2023009', '15068907788', 150, '2023-11-26'), (6, '柏文灏', '学生', 'C20240135', '18657180912', 420, '2024-03-29'), (7, '郁书瑶', '学生', 'C20240512', '17767246509', 90, '2024-11-14'), (8, '卫慕鸿', '教职工', 'T20220046', '13588056734', 680, '2022-02-20'), (9, '蒲初雪', '社会读者', 'S2025011', '18857409123', 110, '2025-02-08'), (10, '阚泽宇', '学生', 'C20250231', '13738256471', 260, '2025-09-30'), (11, '缪思颖', '学生', 'C20260120', '18267289340', 140, '2026-03-16'), (12, '仇浩然', '社会读者', 'S2026018', '13486025768', 40, '2026-08-27');
INSERT INTO "设备表" VALUES (1, '创客空间一号机', '创想CR-10 Smart', 'FDM', '300×300×400mm', 2140, '2022-03-20', '正常'), (2, '创客空间二号机', '创想Ender-5 Plus', 'FDM', '220×220×280mm', 1890, '2022-03-20', '正常'), (3, '光固化工作室机', '纵维立方Photon Mono X', 'SLA', '192×120×245mm', 980, '2022-11-08', '维护中'), (4, '大尺寸三号机', '拓竹X1 Carbon', 'FDM', '256×256×256mm', 1120, '2024-04-15', '正常'), (5, '双喷头四号机', '闪铸Adventurer 4', 'FDM', '220×220×250mm', 660, '2024-10-22', '正常'), (6, '尼龙打印专机', '闪铸Guider IIS', 'FDM', '280×250×300mm', 1750, '2022-06-30', '报废');
INSERT INTO "耗材表" VALUES (1, 'PLA耗材 1.75mm', '玄武黑', 0.09, 12500, '苏州动感科技'), (2, 'PLA耗材 1.75mm', '牛奶白', 0.09, 9800, '苏州动感科技'), (3, 'PETG耗材 1.75mm', '透明', 0.12, 6400, '东莞远航新材料'), (4, 'ABS耗材 1.75mm', '灰色', 0.11, 4200, '东莞远航新材料'), (5, '水洗树脂', '湖绿', 0.85, 3600, '杭州光速模型'), (6, '碳纤增强尼龙', '哑黑', 1.60, 800, '上海聚复高分子');
INSERT INTO "培训课程表" VALUES (1, 'FDM打印机安全操作入门', '2022-04-10', '裘明轩', 20, 2.5), (2, '三维建模基础：从草图到STL', '2022-10-15', '裘明轩', 25, 3.0), (3, '光固化打印与树脂后处理', '2023-03-18', '岑砚安', 15, 3.5), (4, '3D扫描与逆向建模实战', '2024-05-12', '裘明轩', 18, 4.0), (5, '多材料打印进阶：支撑与参数调优', '2025-04-19', '岑砚安', 16, 3.0), (6, '结构件强度设计与材料选型', '2026-03-22', '阮曼青', 20, 3.5);
INSERT INTO "培训认证表" VALUES (1, 1, 1, '2022-04-10', 92, '通过'), (2, 2, 1, '2022-04-10', 78, '通过'), (3, 3, 2, '2022-10-15', 88, '通过'), (4, 4, 1, '2023-04-09', 55, '未通过'), (5, 4, 1, '2023-05-07', 81, '通过'), (6, 6, 1, '2024-05-19', 90, '通过'), (7, 6, 2, '2024-06-02', 85, '通过'), (8, 7, 3, '2024-12-01', 47, '未通过'), (9, 8, 5, '2025-04-19', 89, '通过'), (10, 10, 1, '2025-10-12', 76, '通过'), (11, 11, 6, '2026-03-22', 94, '通过'), (12, 12, 1, '2026-09-13', NULL, '补考中');
INSERT INTO "模型文件表" VALUES (1, 1, '手机支架-镂空花纹.stl', 'STL', 48.5, '2022-05-08', '可打印'), (2, 3, '流体力学演示叶轮.3mf', '3MF', 126.0, '2022-11-20', '可打印'), (3, 2, '齿轮箱外壳v2.stl', 'STL', 210.3, '2023-03-14', '可打印'), (4, 4, '校徽浮雕笔筒.stl', 'STL', 95.7, '2023-06-21', '可打印'), (5, 5, '紫砂壶修复补件.stl', 'STL', 34.2, '2024-01-15', '需修改'), (6, 6, '机械臂夹爪总成.3mf', '3MF', 388.0, '2024-07-03', '可打印'), (7, 7, '首饰蜡模-缠枝纹.stl', 'STL', 12.8, '2024-12-09', '可打印'), (8, 8, '传感器防水外壳.obj', 'OBJ', 156.4, '2025-05-26', '可打印'), (9, 10, '航模机翼蒙皮.stl', 'STL', 74.9, '2025-11-16', '可打印'), (10, 11, '便携药品分装盒.stl', 'STL', 58.2, '2026-04-05', '可打印'), (11, 12, '复古收音机旋钮.stl', 'STL', 22.6, '2026-09-18', '待检查'), (12, 11, '药品分装盒v2铰链.stl', 'STL', 63.5, '2026-04-19', '需修改');
INSERT INTO "打印任务表" VALUES (1, 1, 1, 1, '2022-05-09', '2022-05-10', 52.4, 4.5, '已完成'), (2, 2, 3, 5, '2022-11-21', '2022-11-23', 118.0, 9.2, '已完成'), (3, 3, 2, 1, '2023-03-15', '2023-03-17', 196.8, 11.5, '已完成'), (4, 4, 1, 2, '2023-06-22', '2023-06-23', 88.6, 7.0, '已完成'), (5, 6, 6, 6, '2024-07-04', NULL, NULL, NULL, '已取消'), (6, 6, 4, 1, '2024-07-06', '2024-07-09', 352.7, 16.8, '已完成'), (7, 7, 3, 5, '2024-12-10', '2024-12-11', 9.6, 3.8, '已完成'), (8, 8, 5, 4, '2025-05-27', '2025-05-29', 142.5, 10.4, '打印失败'), (9, 8, 4, 4, '2025-06-01', '2025-06-03', 148.9, 10.2, '已完成'), (10, 9, 2, 2, '2025-11-17', '2025-11-19', 66.3, 8.6, '已完成'), (11, 10, 4, 1, '2026-04-06', NULL, NULL, NULL, '打印中'), (12, 12, 1, 1, '2026-04-20', '2026-04-21', 60.1, 5.5, '已完成'), (13, 8, 2, 1, '2026-10-12', NULL, NULL, NULL, '排队中');
INSERT INTO "预约时段表" VALUES (1, 1, 1, '2022-05-09', '14:00', '16:00', 2.0, '已使用'), (2, 3, 3, '2022-11-21', '09:00', '12:00', 3.0, '已使用'), (3, 2, 2, '2023-03-15', '13:00', '16:00', 3.0, '已使用'), (4, 1, 4, '2023-06-22', '10:00', '12:00', 2.0, '已使用'), (5, 6, 6, '2024-07-04', '14:00', '17:00', 3.0, '已过期'), (6, 4, 6, '2024-07-06', '09:00', '12:00', 3.0, '已使用'), (7, 3, 7, '2024-12-10', '14:00', '16:00', 2.0, '已使用'), (8, 5, 8, '2025-05-27', '09:00', '11:00', 2.0, '已使用'), (9, 4, 8, '2025-06-01', '13:00', '16:00', 3.0, '已使用'), (10, 2, 10, '2025-11-17', '09:00', '12:00', 3.0, '已使用'), (11, 4, 11, '2026-04-06', '09:00', '12:00', 3.0, '已使用'), (12, 1, 11, '2026-04-20', '14:00', '16:00', 2.0, '已使用'), (13, 2, 12, '2026-10-12', '09:00', '11:00', 2.0, '已使用'), (14, 1, 1, '2026-11-25', '14:00', '16:00', 2.0, '未使用'), (15, 4, 10, '2026-10-03', '13:00', '15:00', 2.0, '已过期');
INSERT INTO "计费记录表" VALUES (1, 1, 4.72, 13.50, 18.22, '已支付', '2022-05-10'), (2, 2, 100.30, 73.60, 173.90, '已支付', '2022-11-23'), (3, 3, 17.71, 34.50, 52.21, '已支付', '2023-03-17'), (4, 4, 7.97, 21.00, 28.97, '已支付', '2023-06-23'), (5, 6, 31.74, 50.40, 82.14, '已支付', '2024-07-09'), (6, 7, 8.16, 30.40, 38.56, '已支付', '2024-12-11'), (7, 9, 16.38, 30.60, 46.98, '已支付', '2025-06-03'), (8, 10, 5.97, 25.80, 31.77, '已支付', '2025-11-19'), (9, 12, 5.41, 16.50, 21.91, '未支付', NULL), (10, 8, 15.68, 0.00, 15.68, '已减免', NULL);
INSERT INTO "故障工单表" VALUES (1, 1, '2022-08-15', '喷头堵塞', '出料断续需疏通', '已修复', 0.00), (2, 3, '2023-01-20', '树脂槽泄漏', '离型膜破损更换', '已修复', 85.00), (3, 6, '2024-07-05', '主板故障', '主控板烧毁停机', '待处理', 0.00), (4, 2, '2024-09-18', '热床失效', '加热不均温差超10度', '维修中', 260.00), (5, 4, '2025-02-27', '断料检测误报', '光电传感器积灰', '已修复', 15.00), (6, 5, '2025-06-04', '皮带松动', 'X轴定位漂移', '已修复', 40.00), (7, 3, '2025-11-11', '升降异响', 'Z轴丝杠缺脂', '待处理', 0.00), (8, 2, '2026-05-19', '风扇异响', '散热风扇轴承磨损', '维修中', 60.00);
INSERT INTO "作品展示表" VALUES (1, 1, '镂空花纹手机支架', '创客走廊展架', '2022-06-01', '2022-07-15', 86), (2, 2, '流体力学演示叶轮', '创客走廊展架', '2022-12-01', '2023-01-31', 124), (3, 3, '齿轮箱传动演示装置', '大厅中央展柜', '2023-04-01', '2023-06-30', 207), (4, 4, '校徽浮雕笔筒', '大厅中央展柜', '2023-07-05', '2023-08-31', 158), (5, 6, '机械臂夹爪总成', '创客走廊展架', '2024-08-10', '2024-10-20', 96), (6, 7, '缠枝纹首饰蜡模', '大厅中央展柜', '2025-01-06', '2025-02-28', 143), (7, 9, '传感器防水外壳', '线上展厅', '2025-06-15', '2025-08-15', 65), (8, 10, '航模机翼蒙皮样件', '线上展厅', '2025-12-01', '2026-01-31', 78), (9, 12, '便携药品分装盒', '大厅中央展柜', '2026-05-06', '2026-07-06', 112);
INSERT INTO "志愿值班表" VALUES (1, 1, '2022-06-08', '下午', '新手指导', 3.0), (2, 2, '2022-09-14', '晚间', '设备巡检', 2.5), (3, 3, '2022-12-07', '下午', '收尾清理', 2.0), (4, 4, '2023-07-05', '上午', '新手指导', 3.0), (5, 6, '2024-08-14', '晚间', '新手指导', 2.5), (6, 7, '2025-01-08', '下午', '设备巡检', 2.5), (7, 8, '2025-03-12', '上午', '收尾清理', 2.0), (8, 10, '2025-12-10', '晚间', '新手指导', 2.5), (9, 11, '2026-04-29', '下午', '设备巡检', 2.5), (10, 12, '2026-10-21', '上午', '收尾清理', 2.0);
