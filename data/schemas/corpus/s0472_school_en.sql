-- SQLSparrow schema s0472 · 领域=教务 · naming=en · comments=no
-- 子域=高校实验室安全准入与设备预约
-- >>> DDL
CREATE TABLE labs (
    lab_id INTEGER PRIMARY KEY,
    lab_no TEXT NOT NULL,
    building TEXT NOT NULL,
    category TEXT NOT NULL,
    hazard_level TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    safety_officer TEXT NOT NULL,
    lab_status TEXT NOT NULL
);
CREATE TABLE equipment (
    equip_id INTEGER PRIMARY KEY,
    lab_id INTEGER NOT NULL REFERENCES labs(lab_id),
    equip_name TEXT NOT NULL,
    asset_no TEXT NOT NULL,
    price REAL NOT NULL,
    purchase_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_no TEXT NOT NULL,
    name TEXT NOT NULL,
    major TEXT NOT NULL,
    grade_year INTEGER NOT NULL,
    college TEXT NOT NULL,
    email TEXT NOT NULL,
    safety_level TEXT NOT NULL
);
CREATE TABLE training_courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    course_type TEXT NOT NULL,
    hours REAL NOT NULL,
    instructor TEXT NOT NULL,
    exam_pass_score INTEGER NOT NULL
);
CREATE TABLE training_records (
    record_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES training_courses(course_id),
    attend_date TEXT NOT NULL,
    exam_score INTEGER NOT NULL,
    pass_status TEXT NOT NULL
);
CREATE TABLE access_permits (
    permit_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    lab_id INTEGER NOT NULL REFERENCES labs(lab_id),
    issue_date TEXT NOT NULL,
    expire_date TEXT NOT NULL,
    lab_hours_quota INTEGER NOT NULL,
    permit_status TEXT NOT NULL
);
CREATE TABLE reservations (
    reserve_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    equip_id INTEGER NOT NULL REFERENCES equipment(equip_id),
    reserve_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    purpose TEXT NOT NULL,
    headcount INTEGER NOT NULL,
    reserve_status TEXT NOT NULL
);
CREATE TABLE usage_logs (
    log_id INTEGER PRIMARY KEY,
    reserve_id INTEGER NOT NULL REFERENCES reservations(reserve_id),
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    duration_hours REAL NOT NULL,
    usage_fee REAL NOT NULL,
    device_condition TEXT NOT NULL
);
CREATE TABLE hazmat_records (
    hazmat_id INTEGER PRIMARY KEY,
    lab_id INTEGER NOT NULL REFERENCES labs(lab_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    chem_name TEXT NOT NULL,
    amount_grams REAL NOT NULL,
    issue_date TEXT NOT NULL,
    approval_status TEXT NOT NULL
);
CREATE TABLE incidents (
    incident_id INTEGER PRIMARY KEY,
    lab_id INTEGER NOT NULL REFERENCES labs(lab_id),
    incident_date TEXT NOT NULL,
    incident_type TEXT NOT NULL,
    severity TEXT NOT NULL,
    loss_amount REAL NOT NULL,
    handling_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO labs VALUES (1, '化学合成实验室A301', '化学楼', '化学实验室', '一级高危', 24, '孙慧芳', '运行中'), (2, '有机分析实验室A305', '化学楼', '化学实验室', '二级', 18, '孙慧芳', '运行中'), (3, '生物安全实验室B201', '生科楼', '生物安全实验室', '二级', 16, '李国安', '运行中'), (4, '细胞培养室B203', '生科楼', '生物安全实验室', '一级高危', 12, '李国安', '临时关闭'), (5, '材料加工实验室C102', '工程楼', '材料加工实验室', '三级', 30, '王振宇', '运行中'), (6, '电子电工实验室C205', '工程楼', '电子电工实验室', '三级', 28, '王振宇', '运行中'), (7, '物理光学实验室D401', '理学楼', '物理实验室', '普通', 20, '陈立群', '改造中'), (8, '力学实验室D105', '理学楼', '物理实验室', '普通', 22, '陈立群', '运行中');
INSERT INTO equipment VALUES (1, 1, '通风橱系统', 'HX-TFC-0101', 96000.00, '2021-06-15', '在用'), (2, 1, '旋转蒸发仪', 'HX-RE-0212', 38500.00, '2022-03-08', '在用'), (3, 2, '高效液相色谱仪', 'HX-HPLC-0321', 386000.00, '2020-11-20', '维修中'), (4, 2, '气相色谱质谱联用仪', 'HX-GCMS-0322', 512000.00, '2021-09-02', '在用'), (5, 3, '生物安全柜', 'SK-BSC-0115', 78000.00, '2022-05-30', '在用'), (6, 3, '高压蒸汽灭菌锅', 'SK-AUT-0116', 46000.00, '2021-04-11', '在用'), (7, 4, 'CO2细胞培养箱', 'SK-INC-0208', 89000.00, '2022-08-19', '闲置'), (8, 5, '数控车床', 'GC-CL-0333', 215000.00, '2020-06-25', '在用'), (9, 5, '马弗炉', 'GC-MF-0334', 15600.00, '2023-01-17', '在用'), (10, 5, '万能试验机', 'GC-UT-0335', 168000.00, '2021-12-09', '在用'), (11, 6, '数字示波器', 'DG-OS-0417', 23500.00, '2022-10-14', '在用'), (12, 6, '可编程直流电源', 'DG-PW-0418', 12800.00, '2023-03-21', '在用'), (13, 7, '激光干涉仪', 'WL-LI-0522', 320000.00, '2021-07-07', '在用'), (14, 8, '冲击试验机', 'WL-IT-0523', 98000.00, '2022-02-26', '报废');
INSERT INTO students VALUES (1, '32201001', '许志远', '化学工程与工艺', 3, '化学工程学院', 'xuzhiyuan@uni.edu.cn', '准入'), (2, '32201002', '沈月娥', '应用化学', 3, '化学工程学院', 'shenyuee@uni.edu.cn', '准入'), (3, '32302015', '顾晨旭', '生物科学', 2, '生命科学学院', 'guchenxu@uni.edu.cn', '限用'), (4, '32302021', '钱雨薇', '生物技术', 2, '生命科学学院', 'qianyuwei@uni.edu.cn', '准入'), (5, '32103008', '周子昂', '材料科学与工程', 4, '材料科学与工程学院', 'zhouziang@uni.edu.cn', '准入'), (6, '32103011', '罗静姝', '材料成型及控制工程', 4, '材料科学与工程学院', 'luojingshu@uni.edu.cn', '准入'), (7, '32204005', '黄启铭', '电子信息工程', 3, '电子信息学院', 'huangqiming@uni.edu.cn', '准入'), (8, '32204018', '宋雅娴', '通信工程', 3, '电子信息学院', 'songyaxian@uni.edu.cn', '限用'), (9, '32305010', '唐皓宇', '应用物理学', 2, '理学院', 'tanghaoyu@uni.edu.cn', '准入'), (10, '32305023', '冯芷晴', '应用物理学', 2, '理学院', 'fengzhiqing@uni.edu.cn', '禁入'), (11, '32006006', '曹景行', '机械工程', 4, '机械工程学院', 'caojingxing@uni.edu.cn', '准入'), (12, '32401002', '殷若彤', '化学工程与工艺', 1, '化学工程学院', 'yinruotong@uni.edu.cn', '限用');
INSERT INTO training_courses VALUES (1, '实验室安全通识教育', '通识安全', 8.0, '保卫处安全教育中心', 60), (2, '危险化学品安全管理', '化学安全', 12.0, '化学工程学院', 75), (3, '生物安全与无菌操作', '生物安全', 10.0, '生命科学学院', 70), (4, '用电安全与静电防护', '通识安全', 4.0, '电子信息学院', 60), (5, '机械加工安全操作', '机电安全', 6.0, '机械工程学院', 65), (6, '激光与光学设备安全', '机电安全', 4.0, '理学院', 60);
INSERT INTO training_records VALUES (1, 1, 1, '2022-09-14', 88, '通过'), (2, 2, 1, '2022-09-14', 92, '通过'), (3, 3, 1, '2023-09-12', 79, '通过'), (4, 4, 1, '2023-09-12', 85, '通过'), (5, 5, 2, '2022-10-20', 91, '通过'), (6, 6, 2, '2022-10-20', 66, '未通过'), (7, 10, 1, '2025-02-27', 71, '补考'), (8, 5, 5, '2023-11-16', 83, '通过'), (9, 9, 1, '2024-09-10', 90, '通过'), (10, 10, 1, '2024-09-10', 58, '未通过'), (11, 11, 5, '2022-11-08', 87, '通过'), (12, 12, 2, '2025-04-22', 77, '通过'), (13, 4, 3, '2024-05-15', 81, '通过'), (14, 3, 3, '2024-05-15', 72, '通过'), (15, 7, 6, '2025-06-18', 69, '补考'), (16, 8, 4, '2023-12-06', 86, '通过');
INSERT INTO access_permits VALUES (1, 1, 1, '2022-10-01', '2026-09-30', 60, '有效'), (2, 2, 2, '2022-10-15', '2026-09-30', 48, '有效'), (3, 3, 3, '2023-11-01', '2025-10-31', 40, '已过期'), (4, 4, 3, '2024-06-01', '2026-05-31', 40, '有效'), (5, 5, 5, '2022-11-20', '2026-11-19', 80, '有效'), (6, 6, 5, '2022-11-20', '2026-11-19', 80, '有效'), (7, 7, 6, '2023-04-10', '2026-04-09', 56, '有效'), (8, 8, 6, '2023-04-10', '2026-04-09', 56, '暂停'), (9, 9, 7, '2024-09-01', '2026-08-31', 36, '有效'), (10, 11, 8, '2023-05-12', '2026-05-11', 48, '有效'), (11, 12, 1, '2025-10-08', '2026-10-07', 30, '有效'), (12, 4, 4, '2025-03-15', '2026-03-14', 24, '已注销');
INSERT INTO reservations VALUES (1, 1, 2, '2023-03-10', '上午', '常压蒸馏提纯实验', 2, '已通过'), (2, 2, 2, '2023-05-22', '下午', '减压浓缩操作练习', 2, '已通过'), (3, 5, 10, '2023-09-18', '上午', '拉伸力学性能测试', 3, '已通过'), (4, 6, 10, '2024-03-06', '下午', '疲劳寿命试验', 3, '已通过'), (5, 5, 9, '2024-05-14', '上午', '灰分测定', 2, '已通过'), (6, 11, 8, '2024-10-21', '上午', '阶梯轴车削加工', 2, '已通过'), (7, 7, 11, '2024-11-25', '下午', '信号波形采集实验', 2, '已通过'), (8, 8, 11, '2025-03-17', '晚间', '课程设计电路调试', 2, '已驳回'), (9, 9, 13, '2025-05-09', '上午', '迈克尔逊干涉测量', 2, '已通过'), (10, 4, 5, '2025-09-16', '下午', '无菌接种操作', 2, '已通过'), (11, 12, 2, '2025-11-11', '上午', '旋转蒸发观摩学习', 2, '待审核'), (12, 10, 13, '2025-11-19', '下午', '光学平台调试', 2, '已驳回'), (13, 6, 8, '2026-03-03', '上午', '车削精度训练', 2, '已通过'), (14, 1, 3, '2026-10-08', '下午', 'HPLC样品检测', 2, '已通过');
INSERT INTO usage_logs VALUES (1, 1, '08:30', '11:30', 3.0, 45.00, '正常'), (2, 2, '14:00', '17:00', 3.0, 45.00, '正常'), (3, 3, '08:30', '12:00', 3.5, 210.00, '正常'), (4, 4, '14:00', '18:00', 4.0, 240.00, '轻微异常'), (5, 5, '08:30', '10:30', 2.0, 0.00, '正常'), (6, 6, '08:30', '12:00', 3.5, 105.00, '正常'), (7, 7, '09:00', '11:30', 2.5, 38.00, '正常'), (8, 8, '14:00', '17:30', 3.5, 52.00, '正常'), (9, 9, '08:30', '11:00', 2.5, 265.00, '正常'), (10, 10, '14:00', '16:30', 2.5, 60.00, '正常'), (11, 13, '08:30', '11:30', 3.0, 42.00, '正常'), (12, 14, '14:00', '17:00', 3.0, 265.00, '故障报修');
INSERT INTO hazmat_records VALUES (1, 1, 1, '无水乙醚', 500, '2023-04-12', '已批准'), (2, 1, 2, '浓硫酸(98%)', 1000, '2023-06-08', '已批准'), (3, 1, 1, '氢氧化钠', 2000, '2024-03-19', '已批准'), (4, 2, 2, '乙腈(色谱纯)', 4000, '2024-04-25', '已批准'), (5, 3, 4, 'Trizol试剂', 300, '2025-05-06', '已批准'), (6, 3, 3, '氨苄青霉素', 50, '2025-05-20', '已批准'), (7, 5, 5, '切削液', 8000, '2023-11-02', '已批准'), (8, 5, 6, '试件腐蚀用稀盐酸', 1500, '2024-06-11', '已驳回'), (9, 1, 12, '丙酮', 1000, '2025-11-25', '待审批'), (10, 2, 2, '甲醇', 2000, '2026-09-14', '已批准');
INSERT INTO incidents VALUES (1, 1, '2023-05-16', '化学品洒漏', '轻微', 300.00, '已整改'), (2, 5, '2023-12-08', '设备故障', '一般', 4200.00, '已整改'), (3, 1, '2024-10-22', '违反操作规程', '一般', 800.00, '已整改'), (4, 6, '2025-04-03', '轻微灼伤', '轻微', 600.00, '处理中'), (5, 5, '2026-04-17', '设备故障', '严重', 15600.00, '已上报'), (6, 2, '2026-09-28', '化学品洒漏', '轻微', 450.00, '处理中');
