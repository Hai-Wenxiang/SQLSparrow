-- SQLSparrow schema s0590 · 领域=图书馆 · naming=mixed · comments=no
-- 子域：高校图书馆古籍特藏管理
-- >>> DDL
CREATE TABLE "古籍登记表" (
    book_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    dynasty TEXT NOT NULL,
    edition_type TEXT NOT NULL,
    volume_count INTEGER NOT NULL,
    grade TEXT NOT NULL,
    book_status TEXT NOT NULL
);
CREATE TABLE "库房表" (
    storage_id INTEGER PRIMARY KEY,
    storage_name TEXT NOT NULL,
    temp_limit REAL NOT NULL,
    humidity_limit REAL NOT NULL,
    area_m2 REAL NOT NULL,
    keeper TEXT NOT NULL
);
CREATE TABLE "架位表" (
    shelf_id INTEGER PRIMARY KEY,
    storage_id INTEGER NOT NULL REFERENCES "库房表"(storage_id),
    shelf_code TEXT NOT NULL,
    layer_count INTEGER NOT NULL,
    capacity_volumes INTEGER NOT NULL,
    shelf_type TEXT NOT NULL
);
CREATE TABLE "存放记录表" (
    locate_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES "古籍登记表"(book_id),
    shelf_id INTEGER NOT NULL REFERENCES "架位表"(shelf_id),
    in_date TEXT NOT NULL,
    case_no TEXT NOT NULL
);
CREATE TABLE "读者证表" (
    reader_id INTEGER PRIMARY KEY,
    holder_name TEXT NOT NULL,
    institution TEXT NOT NULL,
    title TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    valid_until TEXT NOT NULL,
    reader_status TEXT NOT NULL
);
CREATE TABLE "阅览预约表" (
    reservation_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES "古籍登记表"(book_id),
    reader_id INTEGER NOT NULL REFERENCES "读者证表"(reader_id),
    apply_date TEXT NOT NULL,
    visit_date TEXT NOT NULL,
    purpose TEXT NOT NULL,
    res_status TEXT NOT NULL
);
CREATE TABLE "到馆签到表" (
    checkin_id INTEGER PRIMARY KEY,
    reservation_id INTEGER NOT NULL REFERENCES "阅览预约表"(reservation_id),
    checkin_time TEXT NOT NULL,
    checkout_time TEXT NOT NULL,
    room_name TEXT NOT NULL
);
CREATE TABLE "修复申请表" (
    repair_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES "古籍登记表"(book_id),
    apply_date TEXT NOT NULL,
    damage_type TEXT NOT NULL,
    priority TEXT NOT NULL,
    req_status TEXT NOT NULL
);
CREATE TABLE "修复工序表" (
    process_id INTEGER PRIMARY KEY,
    repair_id INTEGER NOT NULL REFERENCES "修复申请表"(repair_id),
    process_name TEXT NOT NULL,
    start_date TEXT,
    finish_date TEXT,
    technician TEXT,
    process_status TEXT NOT NULL
);
CREATE TABLE "数字化任务表" (
    digitize_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES "古籍登记表"(book_id),
    task_date TEXT NOT NULL,
    dpi INTEGER NOT NULL,
    page_count INTEGER NOT NULL,
    digitize_status TEXT NOT NULL,
    operator TEXT NOT NULL
);
CREATE TABLE "影像记录表" (
    image_id INTEGER PRIMARY KEY,
    digitize_id INTEGER NOT NULL REFERENCES "数字化任务表"(digitize_id),
    volume_no INTEGER NOT NULL,
    file_format TEXT NOT NULL,
    file_size_mb REAL NOT NULL,
    color_mode TEXT NOT NULL
);
CREATE TABLE "展览表" (
    exhibition_id INTEGER PRIMARY KEY,
    exhibition_name TEXT NOT NULL,
    venue TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    curator TEXT NOT NULL,
    exhibition_status TEXT NOT NULL
);
CREATE TABLE "展品清单表" (
    exhibit_id INTEGER PRIMARY KEY,
    exhibition_id INTEGER NOT NULL REFERENCES "展览表"(exhibition_id),
    book_id INTEGER NOT NULL REFERENCES "古籍登记表"(book_id),
    mount_date TEXT,
    return_date TEXT,
    exhibit_status TEXT NOT NULL
);
CREATE TABLE "咨询工单表" (
    ref_id INTEGER PRIMARY KEY,
    reader_id INTEGER NOT NULL REFERENCES "读者证表"(reader_id),
    submit_date TEXT NOT NULL,
    ref_topic TEXT NOT NULL,
    ref_status TEXT NOT NULL
);
CREATE TABLE "培训讲座表" (
    lecture_id INTEGER PRIMARY KEY,
    lecture_name TEXT NOT NULL,
    speaker TEXT NOT NULL,
    lecture_date TEXT NOT NULL,
    room TEXT NOT NULL,
    attendee_count INTEGER NOT NULL,
    lecture_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "古籍登记表" VALUES (1, '本草纲目（金陵本）', '李时珍', '明代', '刻本', 52, '一级', '在库'), (2, '天工开物·崇祯刻本', '宋应星', '明代', '刻本', 12, '一级', '修复中'), (3, '杜工部集（明汲古阁本）', '杜甫', '明代', '刻本', 16, '二级', '在库'), (4, '徐霞客游记（季会明抄本）', '徐霞客', '明代', '抄本', 10, '一级', '在库'), (5, '农政全书（崇祯原刊）', '徐光启', '明代', '刻本', 24, '二级', '在库'), (6, '聊斋志异（青柯亭本）', '蒲松龄', '清代', '刻本', 16, '一级', '展出中'), (7, '康熙字典（武英殿本）', '张玉书等', '清代', '刻本', 40, '二级', '在库'), (8, '红楼梦（程甲本）', '曹雪芹', '清代', '活字本', 24, '一级', '在库'), (9, '四库全书总目（浙本）', '永瑢等', '清代', '刻本', 60, '二级', '在库'), (10, '全唐诗（扬州诗局本）', '彭定求等', '清代', '刻本', 120, '一级', '在库'), (11, '知不足斋丛书（影宋抄本）', '鲍廷博', '清代', '抄本', 30, '三级', '在库'), (12, '梅花百咏（铜活字本）', '华燧', '明代', '活字本', 4, '二级', '修复中'), (13, '武英殿聚珍版丛书零种', '佚名', '清代', '活字本', 8, '三级', '在库'), (14, '方志萃编·浙西水利书', '佚名', '清代', '影印本', 6, '三级', '在库');
INSERT INTO "库房表" VALUES (1, '特藏甲库（地下）', 20.0, 55.0, 320.0, '桑守拙'), (2, '特藏乙库（地上恒温）', 22.0, 50.0, 260.0, '竺清悦'), (3, '缩微与数字化周转库', 23.0, 45.0, 90.0, '严慕荷'), (4, '展厅库前室', 21.0, 50.0, 60.0, '桑守拙'), (5, '修复工作室恒湿柜', 20.0, 42.0, 30.0, '严慕荷');
INSERT INTO "架位表" VALUES (1, 1, 'TJ-A-01', 6, 600, '密集架'), (2, 1, 'TJ-A-02', 6, 600, '密集架'), (3, 1, 'TJ-B-01', 4, 200, '樟木柜'), (4, 2, 'TZ-C-01', 5, 400, '函套柜'), (5, 2, 'TZ-C-02', 5, 400, '樟木柜'), (6, 3, 'SZ-D-01', 3, 150, '函套柜'), (7, 4, 'ZT-E-01', 4, 100, '函套柜'), (8, 1, 'TJ-B-02', 4, 220, '樟木柜');
INSERT INTO "存放记录表" VALUES (1, 1, 1, '2022-03-15', 'HT-A-0012'), (2, 3, 1, '2022-04-02', 'HT-A-0018'), (3, 5, 1, '2022-05-20', 'HT-A-0025'), (4, 7, 2, '2022-06-11', 'HT-A-0031'), (5, 9, 2, '2022-08-08', 'HT-A-0040'), (6, 10, 2, '2022-09-15', 'HT-A-0044'), (7, 11, 8, '2022-10-20', 'HT-A-0052'), (8, 13, 1, '2022-11-30', 'HT-A-0058'), (9, 14, 8, '2022-01-12', 'HT-A-0061'), (10, 8, 3, '2022-03-01', 'HT-B-0007'), (11, 12, 3, '2022-05-09', 'HT-B-0011'), (12, 6, 7, '2026-04-28', 'TZ-E-0002'), (13, 2, 6, '2026-05-06', 'SZ-D-0009'), (14, 4, 1, '2026-05-12', 'HT-A-0020');
INSERT INTO "读者证表" VALUES (1, '桑砚舟', '浙江大学人文学院', '教授', '特藏读者证', '2026-12-31', '正常'), (2, '池晚晴', '浙江图书馆', '副研究馆员', '特藏读者证', '2026-10-31', '正常'), (3, '纪云舒', '中国美术学院', '讲师', '特藏读者证', '2026-08-31', '正常'), (4, '蔺初阳', '复旦大学古籍所', '副研究员', '特藏读者证', '2026-12-31', '正常'), (5, '宓文君', '杭州师范大学', '博士研究生', '特藏读者证', '2026-06-30', '正常'), (6, '蒯思齐', '自由撰稿人', '社会读者', '普通读者证', '2026-05-31', '正常'), (7, '山佳琪', '浙江大学人文学院', '硕士研究生', '普通读者证', '2026-09-30', '正常'), (8, '蔚少卿', '南京图书馆', '研究馆员', '特藏读者证', '2026-11-30', '正常'), (9, '湛若溪', '西泠印社', '副研究员', '特藏读者证', '2026-04-30', '冻结'), (10, '柳听澜', '湖州博物馆', '馆员', '特藏读者证', '2026-11-30', '注销');
INSERT INTO "阅览预约表" VALUES (1, 1, 1, '2022-04-01', '2022-04-12', '学术研究', '已办结'), (2, 3, 8, '2022-06-15', '2022-06-22', '版本比对', '已办结'), (3, 8, 4, '2022-09-08', '2022-09-15', '学术研究', '已办结'), (4, 5, 2, '2023-03-20', '2023-03-27', '课程教学', '已办结'), (5, 10, 4, '2023-07-11', '2023-07-18', '版本比对', '已办结'), (6, 6, 3, '2026-04-10', '2026-04-29', '展览策划', '已办结'), (7, 1, 4, '2026-05-08', '2026-05-20', '学术研究', '已批准'), (8, 12, 5, '2026-05-15', '2026-05-28', '学术研究', '待审核'), (9, 4, 1, '2026-05-18', '2026-05-26', '版本比对', '已批准'), (10, 9, 8, '2026-05-20', '2026-06-03', '学术研究', '待审核'), (11, 13, 2, '2026-05-22', '2026-06-05', '课程教学', '已取消'), (12, 7, 5, '2026-05-25', '2026-06-08', '学术研究', '待审核'), (13, 14, 2, '2026-05-26', '2026-06-10', '学术研究', '待审核'), (14, 3, 7, '2026-05-27', '2026-06-12', '课程教学', '已取消');
INSERT INTO "到馆签到表" VALUES (1, 1, '2022-04-12 09:05', '2022-04-12 11:40', '特藏阅览一室'), (2, 1, '2022-04-13 09:00', '2022-04-13 10:30', '特藏阅览一室'), (3, 2, '2022-06-22 14:10', '2022-06-22 16:35', '特藏阅览二室'), (4, 2, '2022-06-23 13:50', '2022-06-23 15:20', '特藏阅览二室'), (5, 3, '2022-09-15 09:20', '2022-09-15 12:05', '特藏阅览一室'), (6, 4, '2023-03-27 08:55', '2023-03-27 11:20', '特藏阅览一室'), (7, 5, '2023-07-18 13:30', '2023-07-18 17:00', '特藏阅览二室'), (8, 6, '2026-04-29 09:10', '2026-04-29 15:40', '特藏阅览一室');
INSERT INTO "修复申请表" VALUES (1, 2, '2026-04-06', '酸化', '紧急', '修复中'), (2, 12, '2026-04-15', '虫蛀', '高', '已立项'), (3, 10, '2022-05-18', '断裂', '常规', '已完工'), (4, 1, '2023-08-21', '虫蛀', '常规', '已完工'), (5, 7, '2024-11-12', '霉变', '高', '已完工'), (6, 13, '2025-03-04', '断裂', '常规', '已完工'), (7, 4, '2026-05-10', '絮化', '高', '待评估'), (8, 6, '2026-05-14', '酸化', '常规', '待评估'), (9, 9, '2023-02-27', '霉变', '常规', '已终止'), (10, 5, '2026-05-20', '虫蛀', '常规', '待评估');
INSERT INTO "修复工序表" VALUES (1, 3, '脱酸', '2022-06-02', '2022-06-20', '计怀瑶', '已完成'), (2, 3, '托裱', '2022-06-21', '2022-07-15', '计怀瑶', '已完成'), (3, 3, '装帧', '2022-07-16', '2022-08-02', '詹慕陶', '已完成'), (4, 4, '补纸', '2023-09-05', '2023-09-26', '荣和玉', '已完成'), (5, 4, '托裱', '2023-09-27', '2023-10-18', '荣和玉', '已完成'), (6, 5, '脱酸', '2025-01-06', '2025-02-14', '计怀瑶', '已完成'), (7, 5, '压平', '2025-02-15', '2025-03-01', '詹慕陶', '已完成'), (8, 6, '补纸', '2025-04-02', '2025-04-25', '荣和玉', '已完成'), (9, 6, '装帧', '2025-04-26', '2025-05-12', '詹慕陶', '已完成'), (10, 1, '揭页', '2026-04-20', '2026-05-08', '计怀瑶', '已完成'), (11, 1, '脱酸', '2026-05-09', NULL, '计怀瑶', '进行中'), (12, 2, '补纸', NULL, NULL, NULL, '待开始'), (13, 8, '揭页', NULL, NULL, NULL, '待开始'), (14, 10, '补纸', NULL, NULL, NULL, '待开始');
INSERT INTO "数字化任务表" VALUES (1, 4, '2026-05-06', 600, 986, '已入库', '骆知远'), (2, 12, '2026-05-11', 600, 128, '扫描中', '骆知远'), (3, 14, '2026-05-18', 400, 256, '待审校', '缪书瑶'), (4, 1, '2025-04-14', 600, 1043, '已入库', '骆知远'), (5, 8, '2025-06-20', 600, 721, '已入库', '缪书瑶'), (6, 10, '2024-09-11', 600, 2540, '已入库', '骆知远'), (7, 9, '2024-10-15', 400, 1870, '已入库', '缪书瑶'), (8, 13, '2025-09-08', 400, 512, '待审校', '缪书瑶'), (9, 7, '2026-05-20', 600, 1612, '扫描中', '骆知远'), (10, 5, '2026-05-22', 400, 834, '待扫描', '骆知远');
INSERT INTO "影像记录表" VALUES (1, 1, 1, 'JP2', 812.50, '彩色'), (2, 1, 2, 'JP2', 796.30, '彩色'), (3, 4, 1, 'JP2', 1206.80, '彩色'), (4, 5, 1, 'TIFF', 655.20, '彩色'), (5, 5, 2, 'TIFF', 671.90, '彩色'), (6, 6, 1, 'TIFF', 3120.40, '彩色'), (7, 6, 2, 'TIFF', 3055.70, '彩色'), (8, 7, 1, 'JP2', 2210.60, '灰度'), (9, 3, 1, 'PDF', 452.30, '彩色'), (10, 8, 1, 'PDF', 391.80, '灰度'), (11, 10, 1, 'JP2', 512.40, '彩色'), (12, 2, 1, 'TIFF', 98.60, '彩色');
INSERT INTO "展览表" VALUES (1, '宋刻元椠：馆藏刻本珍品展', '一层特展厅', '2022-09-16', '2022-12-15', '麦清嘉', '已闭幕'), (2, '尺牍之间：明清文人生活展', '二层临展厅', '2024-05-18', '2024-08-17', '麦清嘉', '已闭幕'), (3, '书衣百影：古籍装帧艺术展', '一层特展厅', '2026-04-22', '2026-07-21', '简怀瑾', '展出中'), (4, '本草拾遗：医药典籍专题展', '二层临展厅', '2026-08-05', '2026-10-28', '简怀瑾', '筹备中'), (5, '浙水遗珍：浙江水利文献展', '二层临展厅', '2025-03-20', '2025-06-19', '麦清嘉', '已闭幕');
INSERT INTO "展品清单表" VALUES (1, 1, 1, '2022-09-10', '2022-12-18', '已撤展'), (2, 1, 3, '2022-09-10', '2022-12-18', '已撤展'), (3, 1, 5, '2022-09-12', '2022-12-18', '已撤展'), (4, 2, 11, '2024-05-12', '2024-08-21', '已撤展'), (5, 2, 13, '2024-05-12', '2024-08-21', '已撤展'), (6, 3, 6, '2026-04-18', NULL, '展出中'), (7, 3, 14, NULL, NULL, '待布展'), (8, 4, 10, NULL, NULL, '待布展');
INSERT INTO "咨询工单表" VALUES (1, 1, '2022-03-18', '版本考证', '已办结'), (2, 8, '2023-05-09', '版本考证', '已办结'), (3, 6, '2024-03-14', '复制服务', '已办结'), (4, 5, '2025-04-21', '捐赠咨询', '已办结'), (5, 2, '2026-05-12', '查档协查', '答复中'), (6, 4, '2026-05-16', '复制服务', '已受理'), (7, 3, '2026-05-19', '版本考证', '答复中'), (8, 7, '2026-05-23', '查档协查', '已受理');
INSERT INTO "培训讲座表" VALUES (1, '古籍版本鉴定入门', '计怀瑶', '2023-04-15', '一层报告厅', 128, '已举办'), (2, '文献修复的日常', '荣和玉', '2024-06-08', '一层报告厅', 156, '已举办'), (3, '古籍数字化实践', '骆知远', '2025-05-17', '二层培训室', 89, '已举办'), (4, '家谱查阅与整理', '桑砚舟', '2025-11-22', '一层报告厅', 143, '已举办'), (5, '善本保护的环境控制', '竺清悦', '2026-06-06', '二层培训室', 60, '预告中'), (6, '碑帖拓片鉴赏', '詹慕陶', '2026-03-14', '一层报告厅', 0, '已取消');
