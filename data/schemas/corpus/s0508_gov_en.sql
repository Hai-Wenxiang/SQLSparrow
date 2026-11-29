-- SQLSparrow schema s0508 · 领域=政务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE registration_offices (
    office_id INTEGER PRIMARY KEY,
    office_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT NOT NULL,
    phone TEXT NOT NULL,
    windows INTEGER NOT NULL
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    staff_name TEXT NOT NULL,
    role TEXT NOT NULL,
    work_years INTEGER NOT NULL
);
CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    appointment_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    service_type TEXT NOT NULL,
    applicant_a TEXT NOT NULL,
    applicant_b TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE marriage_records (
    record_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    register_date TEXT NOT NULL,
    groom_name TEXT NOT NULL,
    bride_name TEXT NOT NULL,
    groom_birth TEXT NOT NULL,
    bride_birth TEXT NOT NULL,
    certificate_no TEXT NOT NULL,
    marriage_type TEXT NOT NULL
);
CREATE TABLE divorce_records (
    record_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    application_date TEXT NOT NULL,
    cooling_start TEXT NOT NULL,
    cooling_end TEXT NOT NULL,
    finalize_date TEXT,
    husband_name TEXT NOT NULL,
    wife_name TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE reissues (
    reissue_id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES appointments(appointment_id),
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    apply_date TEXT NOT NULL,
    holder_name TEXT NOT NULL,
    cert_type TEXT NOT NULL,
    reason TEXT NOT NULL,
    issue_date TEXT NOT NULL,
    fee REAL NOT NULL
);
CREATE TABLE ceremony_services (
    service_id INTEGER PRIMARY KEY,
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    service_date TEXT NOT NULL,
    ceremony_type TEXT NOT NULL,
    couple_count INTEGER NOT NULL,
    host TEXT NOT NULL
);
CREATE TABLE premarital_checkups (
    check_id INTEGER PRIMARY KEY,
    office_id INTEGER NOT NULL REFERENCES registration_offices(office_id),
    check_date TEXT NOT NULL,
    check_site TEXT NOT NULL,
    man_name TEXT NOT NULL,
    woman_name TEXT NOT NULL,
    man_age INTEGER NOT NULL,
    woman_age INTEGER NOT NULL,
    result TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO registration_offices VALUES (1, '杭州市上城区民政局婚姻登记处', '上城区', '庆春中路288号', '0571-87021111', 4), (2, '杭州市西湖区民政局婚姻登记处', '西湖区', '文一西路300号', '0571-87952222', 4), (3, '宁波市鄞州区婚姻登记服务中心', '鄞州区', '首南路1222号', '0574-87853333', 5), (4, '温州市鹿城区婚姻登记处', '鹿城区', '人民东路505号', '0577-88364444', 3), (5, '合肥市包河区婚姻登记处', '包河区', '宿松路127号', '0551-63495555', 3), (6, '苏州市姑苏区婚姻登记处', '姑苏区', '平泷路1001号', '0512-65236666', 4);
INSERT INTO staff VALUES (1, 1, '宋叙白', '受理员', 4), (2, 1, '华清晏', '审查员', 6), (3, 1, '温书宁', '颁证员', 3), (4, 2, '骆云笙', '受理员', 5), (5, 2, '桂未央', '颁证员', 4), (6, 3, '岑既白', '受理员', 3), (7, 3, '简萌', '审查员', 7), (8, 4, '温梨落', '受理员', 2), (9, 5, '简云舟', '颁证员', 5), (10, 6, '闻采薇', '受理员', 3);
INSERT INTO appointments VALUES (1, 1, '2022-03-18', '09:00-09:30', '结婚登记', '陆呈骁', '苏蔓纾', '已办理'), (2, 2, '2022-05-20', '09:30-10:00', '结婚登记', '蒋屹深', '明棠玥', '已办理'), (3, 3, '2022-09-09', '10:00-10:30', '结婚登记', '商陆屿', '桑晚照', '已办理'), (4, 4, '2023-02-14', '09:00-09:30', '结婚登记', '傅临川', '阮清梧', '已办理'), (5, 5, '2023-05-21', '10:30-11:00', '结婚登记', '韩景铄', '蔚初雯', '已办理'), (6, 6, '2023-08-08', '09:30-10:00', '结婚登记', '池晏舟', '葛馥宁', '已办理'), (7, 1, '2023-12-12', '10:00-10:30', '结婚登记', '蒙嘉树', '官芷若', '已办理'), (8, 2, '2024-03-10', '09:30-10:00', '离婚登记', '岑霄阔', '华幼薇', '已办理'), (9, 3, '2024-07-15', '10:00-10:30', '离婚登记', '聂正霄', '华清悦', '已办理'), (10, 1, '2025-01-16', '09:00-09:30', '离婚登记', '任砚舟', '柳含烟', '已办理'), (11, 4, '2025-08-08', '10:30-11:00', '离婚登记', '麦贯中', '孟织夏', '已办理'), (12, 2, '2026-11-02', '09:30-10:00', '离婚登记', '童怀瑾', '桂香彤', '已办理'), (13, 1, '2025-03-14', '09:00-09:30', '补领结婚证', '陆呈骁', '苏蔓纾', '已办理'), (14, 2, '2025-06-20', '09:30-10:00', '补领结婚证', '蒋屹深', '明棠玥', '已办理'), (15, 3, '2026-01-09', '10:00-10:30', '补领结婚证', '商陆屿', '桑晚照', '已办理'), (16, 4, '2026-05-18', '09:00-09:30', '补领结婚证', '傅临川', '阮清梧', '已办理'), (17, 5, '2026-10-27', '10:30-11:00', '补领结婚证', '韩景铄', '蔚初雯', '已办理'), (18, 1, '2026-11-08', '09:00-09:30', '结婚登记', '华清越', '骆书宁', '已取消'), (19, 3, '2026-11-12', '10:00-10:30', '离婚登记', '帅煜城', '劳静姝', '未到场'), (20, 2, '2026-12-01', '09:30-10:00', '结婚登记', '岳擎宇', '温素秋', '已预约');
INSERT INTO marriage_records VALUES (1, 1, 1, '2022-03-18', '陆呈骁', '苏蔓纾', '1995-04-12', '1997-08-23', 'J330102-2022-001234', '初婚'), (2, 2, 2, '2022-05-20', '蒋屹深', '明棠玥', '1993-11-02', '1996-02-14', 'J330106-2022-000877', '初婚'), (3, 3, 3, '2022-09-09', '商陆屿', '桑晚照', '1990-06-18', '1993-12-05', 'J330212-2022-002056', '再婚'), (4, 4, 4, '2023-02-14', '傅临川', '阮清梧', '1996-09-30', '1998-04-17', 'J330302-2023-001145', '初婚'), (5, 5, 5, '2023-05-21', '韩景铄', '蔚初雯', '1992-01-08', '1994-10-26', 'J340111-2023-000932', '初婚'), (6, 6, 6, '2023-08-08', '池晏舟', '葛馥宁', '1988-07-19', '1991-03-11', 'J320508-2023-001563', '复婚'), (7, 7, 1, '2023-12-12', '蒙嘉树', '官芷若', '1994-05-25', '1995-09-02', 'J330102-2023-002104', '初婚');
INSERT INTO divorce_records VALUES (1, 8, 2, '2024-03-10', '2024-03-10', '2024-04-09', '2024-04-22', '岑霄阔', '华幼薇', '已发离婚证'), (2, 9, 3, '2024-07-15', '2024-07-15', '2024-08-14', '2024-08-26', '聂正霄', '华清悦', '已发离婚证'), (3, 10, 1, '2025-01-16', '2025-01-16', '2025-02-15', NULL, '任砚舟', '柳含烟', '已撤回'), (4, 11, 4, '2025-08-08', '2025-08-08', '2025-09-07', '2025-09-18', '麦贯中', '孟织夏', '已发离婚证'), (5, 12, 2, '2026-11-02', '2026-11-02', '2026-12-02', NULL, '童怀瑾', '桂香彤', '冷静期内');
INSERT INTO reissues VALUES (1, 13, 1, '2025-03-14', '苏蔓纾', '结婚证', '遗失', '2025-03-14', 0.00), (2, 14, 2, '2025-06-20', '明棠玥', '结婚证', '损毁', '2025-06-20', 0.00), (3, 15, 3, '2026-01-09', '商陆屿', '结婚证', '信息更正', '2026-02-11', 0.00), (4, 16, 4, '2026-05-18', '阮清梧', '结婚证', '遗失', '2026-05-18', 0.00), (5, 17, 5, '2026-10-27', '蔚初雯', '结婚证', '损毁', '2026-10-27', 0.00);
INSERT INTO ceremony_services VALUES (1, 1, '2022-05-20', '集体颁证', 18, '温书宁'), (2, 2, '2023-05-20', '集体颁证', 22, '桂未央'), (3, 1, '2024-05-20', '新婚宣誓', 6, '温书宁'), (4, 3, '2025-05-21', '集体颁证', 15, '岑既白'), (5, 6, '2026-05-20', '金婚纪念', 4, '闻采薇'), (6, 4, '2026-10-10', '新婚宣誓', 5, '温梨落');
INSERT INTO premarital_checkups VALUES (1, 1, '2022-03-11', '上城区妇保院婚检点', '陆呈骁', '苏蔓纾', 26, 24, '未见异常'), (2, 2, '2022-05-18', '西湖区妇保院婚检点', '蒋屹深', '明棠玥', 28, 26, '未见异常'), (3, 3, '2022-09-07', '鄞州三院婚检点', '商陆屿', '桑晚照', 32, 28, '建议复查'), (4, 4, '2023-02-12', '鹿城区妇幼婚检点', '傅临川', '阮清梧', 26, 24, '未见异常'), (5, 1, '2023-12-10', '上城区妇保院婚检点', '蒙嘉树', '官芷若', 29, 28, '转诊随访'), (6, 2, '2024-03-13', '西湖区妇保院婚检点', '荆云开', '涂月娴', 30, 27, '未见异常'), (7, 5, '2025-08-06', '包河区妇幼婚检点', '麦贯中', '孟织夏', 33, 31, '建议复查'), (8, 2, '2026-11-01', '西湖区妇保院婚检点', '童怀瑾', '桂香彤', 35, 32, '未见异常');
