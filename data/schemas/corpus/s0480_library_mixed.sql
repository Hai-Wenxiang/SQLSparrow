-- SQLSparrow schema s0480 · 领域=图书馆 · naming=mixed · comments=no
-- 子域=口述历史采集与编目
-- >>> DDL
CREATE TABLE "受访人表" (
    narrator_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_year INTEGER NOT NULL,
    hometown TEXT NOT NULL,
    occupation_history TEXT NOT NULL,
    contact TEXT NOT NULL,
    health_status TEXT NOT NULL
);
CREATE TABLE "采访团队表" (
    interviewer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    specialty TEXT NOT NULL,
    joined_date TEXT NOT NULL,
    sessions_done INTEGER NOT NULL
);
CREATE TABLE "采集计划表" (
    plan_id INTEGER PRIMARY KEY,
    theme TEXT NOT NULL,
    target_narrators INTEGER NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    plan_status TEXT NOT NULL
);
CREATE TABLE "访谈场次表" (
    session_id INTEGER PRIMARY KEY,
    plan_id INTEGER NOT NULL REFERENCES "采集计划表"(plan_id),
    narrator_id INTEGER NOT NULL REFERENCES "受访人表"(narrator_id),
    session_date TEXT NOT NULL,
    location TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    session_status TEXT NOT NULL
);
CREATE TABLE "录音素材表" (
    audio_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES "访谈场次表"(session_id),
    file_no TEXT NOT NULL,
    audio_hours REAL NOT NULL,
    quality_grade TEXT NOT NULL,
    transcribe_status TEXT NOT NULL
);
CREATE TABLE "影像素材表" (
    video_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES "访谈场次表"(session_id),
    file_no TEXT NOT NULL,
    resolution TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL,
    footage_status TEXT NOT NULL
);
CREATE TABLE "整理文稿表" (
    transcript_id INTEGER PRIMARY KEY,
    audio_id INTEGER NOT NULL REFERENCES "录音素材表"(audio_id),
    word_count INTEGER NOT NULL,
    editor TEXT NOT NULL,
    compile_date TEXT NOT NULL,
    review_status TEXT NOT NULL
);
CREATE TABLE "授权书表" (
    release_id INTEGER PRIMARY KEY,
    narrator_id INTEGER NOT NULL REFERENCES "受访人表"(narrator_id),
    session_id INTEGER NOT NULL REFERENCES "访谈场次表"(session_id),
    sign_date TEXT NOT NULL,
    license_type TEXT NOT NULL,
    authorized_minutes INTEGER NOT NULL,
    release_status TEXT NOT NULL
);
CREATE TABLE "著录条目表" (
    catalog_id INTEGER PRIMARY KEY,
    transcript_id INTEGER NOT NULL REFERENCES "整理文稿表"(transcript_id),
    subject_head TEXT NOT NULL,
    start_minute REAL NOT NULL,
    catalog_no TEXT NOT NULL,
    cataloger TEXT NOT NULL,
    catalog_date TEXT NOT NULL,
    catalog_status TEXT NOT NULL
);
CREATE TABLE "利用登记表" (
    usage_id INTEGER PRIMARY KEY,
    catalog_id INTEGER NOT NULL REFERENCES "著录条目表"(catalog_id),
    user_name TEXT NOT NULL,
    usage_purpose TEXT NOT NULL,
    usage_date TEXT NOT NULL,
    copies INTEGER NOT NULL,
    approval_status TEXT NOT NULL
);
CREATE TABLE "数字化批次表" (
    digitize_id INTEGER PRIMARY KEY,
    batch_no TEXT NOT NULL,
    item_count INTEGER NOT NULL,
    audio_hours REAL NOT NULL,
    digitize_date TEXT NOT NULL,
    operator TEXT NOT NULL,
    device TEXT NOT NULL,
    batch_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "受访人表" VALUES (1, '赵广发', '男', 1942, '杭州拱墅', '杭州第一棉纺织厂挡车工 班组长', '13805711023', '良好'), (2, '钱月珍', '女', 1945, '绍兴诸暨', '诸暨丝厂缫丝车间工人 幼儿园保育员', '15868103245', '良好'), (3, '孙永康', '男', 1938, '宁波镇海', '镇海搬运公会装卸工 航运公司水手长', '13906820456', '一般'), (4, '李梅仙', '女', 1948, '嘉兴海宁', '海宁许村被面织户 供销社售货员', '18605740987', '不便出镜'), (5, '周立冬', '男', 1952, '金华兰溪', '兰溪化肥厂锅炉工 厂工会干事', '13706580921', '良好'), (6, '吴菊香', '女', 1956, '温州瑞安', '瑞安提花编织社社员 街道缝纫社组长', '15906680134', '良好'), (7, '郑守拙', '男', 1940, '湖州南浔', '辑里湖丝手工缫丝技艺传承人', '13587208765', '一般'), (8, '王阿毛', '男', 1944, '台州临海', '临海渔业公社船员 水产冷库装卸班长', '18768124567', '不便出镜'), (9, '冯秀娟', '女', 1950, '丽水青田', '青田侨眷 公社粮站出纳', '18069830012', '良好'), (10, '陈松年', '男', 1946, '衢州江山', '江山水泥厂化验室主任 厂志编纂员', '15068903456', '良好');
INSERT INTO "采访团队表" VALUES (1, '裴知远', '主访', '口述史方法论', '2022-05-10', 14), (2, '容海蓝', '文字整理', '方言记音转写', '2022-05-10', 12), (3, '邹竞帆', '摄像', '纪录片摄制', '2022-06-01', 11), (4, '闻嘉树', '录音', '同期声与降噪', '2022-06-01', 13), (5, '柳映真', '主访', '工业史研究', '2023-03-15', 8), (6, '池念安', '文字整理', '档案考证', '2023-03-15', 7), (7, '俞澄泓', '摄像', '光影布设', '2024-04-20', 5);
INSERT INTO "采集计划表" VALUES (1, '运河船民生活记忆', 6, '2022-06-01', '2023-05-31', '已结项'), (2, '老棉纺厂职工口述', 8, '2022-09-01', '2023-12-31', '已结项'), (3, '传统丝织技艺传承口述', 5, '2023-06-15', '2024-12-31', '已结项'), (4, '县城供销社与票证年代', 6, '2024-03-01', '2025-10-31', '采集中'), (5, '渔村公社岁月', 6, '2025-05-01', '2026-12-31', '采集中');
INSERT INTO "访谈场次表" VALUES (1, 1, 3, '2022-06-18', '镇海区招宝山街道受访人家中', 95, '已完成'), (2, 1, 3, '2022-07-02', '镇海区招宝山街道受访人家中', 110, '已完成'), (3, 2, 1, '2022-09-24', '拱墅区运河文化图书馆口述室', 90, '已完成'), (4, 2, 1, '2022-10-15', '拱墅区运河文化图书馆口述室', 85, '已完成'), (5, 3, 7, '2023-07-08', '南浔镇辑里湖丝馆会议室', 100, '已完成'), (6, 3, 7, '2023-08-05', '南浔镇辑里湖丝馆会议室', 95, '已完成'), (7, 2, 2, '2023-09-16', '诸暨暨阳街道社区活动室', 88, '已完成'), (8, 4, 9, '2024-04-20', '青田县瓯南街道粮站旧址', 92, '已完成'), (9, 4, 4, '2024-06-15', '海宁许村受访人家中', 75, '延期'), (10, 3, 6, '2024-09-07', '瑞安飞云街道缝纫社旧址', 86, '已完成'), (11, 5, 8, '2025-06-21', '临海桃渚渔港码头值班室', 93, '已完成'), (12, 5, 8, '2025-07-12', '临海桃渚渔港码头值班室', 101, '已完成'), (13, 4, 10, '2026-03-14', '江山市贺村镇老厂房陈列室', 90, '已完成'), (14, 5, 2, '2026-05-16', '诸暨丝厂旧址陈列馆', 80, '已预约');
INSERT INTO "录音素材表" VALUES (1, 1, 'OR2022-0601', 1.6, '优', '已成文'), (2, 2, 'OR2022-0602', 1.8, '良', '已成文'), (3, 3, 'OR2022-0911', 1.5, '良', '已成文'), (4, 4, 'OR2022-1012', 1.4, '可用', '已成文'), (5, 5, 'OR2023-0715', 1.7, '优', '已成文'), (6, 6, 'OR2023-0812', 1.6, '良', '已成文'), (7, 7, 'OR2023-0914', 1.5, '良', '已成文'), (8, 8, 'OR2024-0418', 1.5, '优', '已成文'), (9, 10, 'OR2024-0906', 1.4, '良', '整理中'), (10, 11, 'OR2025-0612', 1.6, '优', '整理中'), (11, 12, 'OR2025-0710', 1.7, '良', '未整理'), (12, 13, 'OR2026-0311', 1.5, '良', '未整理');
INSERT INTO "影像素材表" VALUES (1, 1, 'VD2022-0601', '4K', 95, '原片'), (2, 3, 'VD2022-0911', '1080P', 90, '精剪成片'), (3, 4, 'VD2022-1012', '1080P', 85, '粗剪'), (4, 5, 'VD2023-0715', '4K', 100, '精剪成片'), (5, 7, 'VD2023-0914', '1080P', 88, '粗剪'), (6, 8, 'VD2024-0418', '4K', 92, '精剪成片'), (7, 10, 'VD2024-0906', '4K', 86, '粗剪'), (8, 11, 'VD2025-0612', '4K', 93, '原片'), (9, 12, 'VD2025-0710', '4K', 101, '原片'), (10, 13, 'VD2026-0311', '1080P', 90, '原片');
INSERT INTO "整理文稿表" VALUES (1, 1, 28600, '容海蓝', '2022-09-12', '定稿'), (2, 2, 31200, '容海蓝', '2022-10-20', '定稿'), (3, 3, 26400, '容海蓝', '2022-12-18', '定稿'), (4, 4, 24800, '池念安', '2023-01-15', '定稿'), (5, 5, 30100, '池念安', '2023-10-22', '定稿'), (6, 6, 27500, '池念安', '2023-11-30', '复核'), (7, 7, 25900, '容海蓝', '2023-12-12', '定稿'), (8, 8, 26800, '池念安', '2024-06-10', '定稿'), (9, 9, 21400, '容海蓝', '2024-10-25', '初审'), (10, 10, 22800, '容海蓝', '2024-11-20', '初审');
INSERT INTO "授权书表" VALUES (1, 3, 1, '2022-06-18', '全部授权', 95, '已签署'), (2, 3, 2, '2022-07-02', '全部授权', 110, '已签署'), (3, 1, 3, '2022-09-24', '研究使用', 90, '已签署'), (4, 7, 5, '2023-07-08', '限馆藏', 100, '已签署'), (5, 2, 7, '2023-09-16', '全部授权', 88, '已签署'), (6, 9, 8, '2024-04-20', '研究使用', 92, '已签署'), (7, 6, 10, '2024-09-07', '限馆藏', 86, '已签署'), (8, 8, 11, '2025-06-21', '全部授权', 93, '已签署'), (9, 8, 12, '2025-07-12', '全部授权', 101, '已签署'), (10, 10, 13, '2026-03-14', '研究使用', 90, '已签署');
INSERT INTO "著录条目表" VALUES (1, 1, '运河航运', 0.0, 'K295.51/KY2022-001/1', '柳映真', '2022-10-08', '已发布'), (2, 1, '码头装卸', 52.5, 'K295.51/KY2022-001/2', '柳映真', '2022-10-08', '已发布'), (3, 2, '水手生活', 18.0, 'K295.51/KY2022-001/3', '柳映真', '2022-11-05', '已发布'), (4, 3, '棉纺车间', 0.0, 'K261.4/KY2022-002/1', '池念安', '2023-01-10', '已发布'), (5, 4, '工会活动', 35.5, 'K261.4/KY2022-002/2', '池念安', '2023-01-25', '已发布'), (6, 5, '手工缫丝', 0.0, 'TS141/KY2023-003/1', '容海蓝', '2023-11-08', '已发布'), (7, 6, '丝厂岁月', 12.0, 'TS141/KY2023-003/2', '容海蓝', '2023-12-04', '已校'), (8, 7, '缫丝技艺', 8.5, 'TS141/KY2023-003/3', '容海蓝', '2023-12-20', '已发布'), (9, 8, '粮站账房', 0.0, 'F324/KY2024-004/1', '池念安', '2024-07-02', '已发布'), (10, 9, '缝纫社记忆', 22.0, 'F426.4/KY2024-005/1', '池念安', '2024-12-06', '已发布'), (11, 10, '侨乡家书', 40.5, 'K918/KY2024-005/2', '柳映真', '2024-12-18', '待校'), (12, 9, '票证年代', 65.0, 'F324/KY2024-004/2', '池念安', '2024-07-16', '已发布');
INSERT INTO "利用登记表" VALUES (1, 1, '浙江大学人文学院博士生', '学术研究', '2023-03-10', 2, '已批准'), (2, 4, '纪录片《运河人家》剧组', '纪录片制作', '2023-06-20', 1, '已批准'), (3, 6, '中国丝绸博物馆研究员', '学术研究', '2024-02-15', 2, '已批准'), (4, 9, '浙江日报专题记者', '展览策划', '2024-08-08', 1, '审批中'), (5, 1, '杭州师范大学历史系学生', '课程教学', '2024-10-12', 1, '已批准'), (6, 5, '南浔古镇展陈中心', '展览策划', '2025-04-18', 2, '已批准'), (7, 10, '温州大学硕士生', '学术研究', '2025-09-05', 1, '未通过'), (8, 3, '浙江省档案馆编研处', '学术研究', '2026-02-27', 2, '已批准');
INSERT INTO "数字化批次表" VALUES (1, 'DH2023-01', 18, 21.5, '2023-02-20', '虞岸', '专业磁带数字转换工作站', '已验收'), (2, 'DH2023-02', 12, 16.8, '2023-08-14', '虞岸', '专业磁带数字转换工作站', '已验收'), (3, 'DH2024-01', 15, 20.2, '2024-05-09', '华清越', '黑胶唱盘采集台', '已验收'), (4, 'DH2024-02', 9, 12.6, '2024-11-18', '华清越', '黑胶唱盘采集台', '已验收'), (5, 'DH2025-01', 22, 28.4, '2025-06-30', '虞岸', '专业磁带数字转换工作站', '处理中'), (6, 'DH2026-01', 16, 18.9, '2026-03-12', '华清越', '盒式磁带采集机', '待处理');
