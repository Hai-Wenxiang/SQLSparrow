-- SQLSparrow schema s0298 · 领域=政务 · naming=en · comments=no
-- 业务子域：河长制巡河管理（河道分段/河长体系/巡河计划与记录/问题清单与处置/水质采样/清漂作业/督办通知/公众举报/年度考核）
-- >>> DDL
CREATE TABLE river_segments (
    segment_id INTEGER PRIMARY KEY,
    segment_name TEXT NOT NULL,
    river_name TEXT NOT NULL,
    district TEXT NOT NULL,
    length_km REAL NOT NULL,
    water_target TEXT NOT NULL,
    segment_status TEXT NOT NULL
);
CREATE TABLE river_chiefs (
    chief_id INTEGER PRIMARY KEY,
    segment_id INTEGER NOT NULL REFERENCES river_segments(segment_id),
    chief_name TEXT NOT NULL,
    chief_title TEXT NOT NULL,
    phone TEXT NOT NULL,
    appointed_date TEXT NOT NULL,
    yearly_patrol_km REAL NOT NULL,
    chief_status TEXT NOT NULL
);
CREATE TABLE patrol_plans (
    plan_id INTEGER PRIMARY KEY,
    segment_id INTEGER NOT NULL REFERENCES river_segments(segment_id),
    chief_id INTEGER NOT NULL REFERENCES river_chiefs(chief_id),
    plan_month TEXT NOT NULL,
    patrol_frequency INTEGER NOT NULL,
    plan_status TEXT NOT NULL
);
CREATE TABLE patrol_records (
    patrol_id INTEGER PRIMARY KEY,
    plan_id INTEGER NOT NULL REFERENCES patrol_plans(plan_id),
    chief_id INTEGER NOT NULL REFERENCES river_chiefs(chief_id),
    patrol_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    mileage_km REAL NOT NULL,
    patrol_result TEXT NOT NULL
);
CREATE TABLE found_issues (
    issue_id INTEGER PRIMARY KEY,
    patrol_id INTEGER NOT NULL REFERENCES patrol_records(patrol_id),
    issue_type TEXT NOT NULL,
    severity TEXT NOT NULL,
    found_date TEXT NOT NULL,
    issue_status TEXT NOT NULL
);
CREATE TABLE disposal_tasks (
    task_id INTEGER PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES found_issues(issue_id),
    assign_dept TEXT NOT NULL,
    assigned_date TEXT NOT NULL,
    deadline TEXT NOT NULL,
    task_status TEXT NOT NULL
);
CREATE TABLE water_quality_samples (
    sample_id INTEGER PRIMARY KEY,
    segment_id INTEGER NOT NULL REFERENCES river_segments(segment_id),
    sample_date TEXT NOT NULL,
    dissolved_oxygen REAL NOT NULL,
    ammonia_nitrogen REAL NOT NULL,
    quality_grade TEXT NOT NULL
);
CREATE TABLE cleanup_operations (
    cleanup_id INTEGER PRIMARY KEY,
    segment_id INTEGER NOT NULL REFERENCES river_segments(segment_id),
    op_date TEXT NOT NULL,
    op_type TEXT NOT NULL,
    vessels_used INTEGER NOT NULL,
    waste_tons REAL NOT NULL,
    op_status TEXT NOT NULL
);
CREATE TABLE supervision_notices (
    notice_id INTEGER PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES found_issues(issue_id),
    notice_no TEXT NOT NULL,
    issued_date TEXT NOT NULL,
    reply_deadline TEXT NOT NULL,
    spot_count INTEGER NOT NULL,
    notice_status TEXT NOT NULL
);
CREATE TABLE public_reports (
    report_id INTEGER PRIMARY KEY,
    segment_id INTEGER NOT NULL REFERENCES river_segments(segment_id),
    reporter_phone TEXT NOT NULL,
    report_type TEXT NOT NULL,
    report_date TEXT NOT NULL,
    photo_count INTEGER NOT NULL,
    verify_result TEXT NOT NULL,
    report_status TEXT NOT NULL
);
CREATE TABLE annual_assessments (
    assessment_id INTEGER PRIMARY KEY,
    chief_id INTEGER NOT NULL REFERENCES river_chiefs(chief_id),
    assess_year INTEGER NOT NULL,
    patrol_score INTEGER NOT NULL,
    issue_score INTEGER NOT NULL,
    water_score INTEGER NOT NULL,
    total_score REAL NOT NULL,
    grade TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO river_segments VALUES (1, '秦淮河鼓楼段', '秦淮河', '鼓楼区', 6.8, 'Ⅳ类', '达标'), (2, '金川河玄武段', '金川河', '玄武区', 4.2, 'Ⅳ类', '考核中'), (3, '运粮河秦淮段', '运粮河', '秦淮区', 5.5, 'Ⅳ类', '不达标'), (4, '外秦淮河建邺段', '外秦淮河', '建邺区', 9.3, 'Ⅲ类', '达标'), (5, '珍珠河栖霞段', '珍珠河', '栖霞区', 3.6, 'Ⅴ类', '达标'), (6, '七乡河江宁段', '七乡河', '江宁区', 7.9, 'Ⅳ类', '考核中'), (7, '板桥河雨花段', '板桥河', '雨花台区', 6.1, 'Ⅳ类', '达标');
INSERT INTO river_chiefs VALUES (1, 1, '沈砚清', '区级河长', '13805160021', '2022-03-01', 96.5, '在任'), (2, 1, '顾庭川', '镇级河长', '13905160035', '2022-03-01', 132.0, '在任'), (3, 2, '裴云舟', '区级河长', '13705160048', '2022-06-15', 88.0, '在任'), (4, 3, '翟明烛', '村级河长', '13605160052', '2023-01-10', 64.5, '调整'), (5, 4, '温叙白', '区级河长', '13505160067', '2022-03-01', 110.5, '在任'), (6, 5, '桂听雨', '镇级河长', '13405160079', '2023-05-20', 78.0, '在任'), (7, 6, '岑既明', '村级河长', '13305160083', '2024-04-08', 104.0, '在任'), (8, 7, '祁照野', '镇级河长', '13205160096', '2022-03-01', 52.5, '离任');
INSERT INTO patrol_plans VALUES (1, 1, 1, '2025-03', 4, '已归档'), (2, 1, 2, '2025-03', 8, '已归档'), (3, 2, 3, '2025-06', 4, '已归档'), (4, 3, 4, '2025-08', 8, '已归档'), (5, 4, 5, '2025-09', 4, '已归档'), (6, 6, 7, '2026-01', 8, '执行中'), (7, 5, 6, '2026-02', 8, '执行中'), (8, 7, 8, '2026-03', 4, '已发布');
INSERT INTO patrol_records VALUES (1, 1, 1, '2025-03-06', '08:30', '10:10', 7.2, '无问题'), (2, 2, 2, '2025-03-12', '14:00', '15:30', 6.5, '发现问题'), (3, 2, 2, '2025-03-19', '09:00', '10:20', 6.8, '发现问题已整改'), (4, 3, 3, '2025-06-09', '08:00', '09:40', 4.5, '发现问题'), (5, 3, 3, '2025-06-21', '08:10', '09:35', 4.4, '发现问题已整改'), (6, 4, 4, '2025-08-04', '07:50', '09:30', 5.6, '发现问题'), (7, 4, 4, '2025-08-18', '08:00', '09:25', 5.4, '无问题'), (8, 5, 5, '2025-09-10', '08:20', '10:35', 9.5, '无问题'), (9, 6, 7, '2026-01-15', '08:30', '10:05', 8.1, '发现问题'), (10, 7, 6, '2026-02-11', '08:40', '10:00', 3.7, '无问题'), (11, 7, 6, '2026-02-25', '08:35', '09:55', 3.8, '发现问题已整改'), (12, 6, 7, '2026-03-02', '08:25', '09:58', 8.0, '发现问题');
INSERT INTO found_issues VALUES (1, 2, '水面漂浮物', '一般', '2025-03-12', '已销号'), (2, 4, '非法排污', '严重', '2025-06-09', '挂账督办'), (3, 6, '河岸垃圾堆放', '轻微', '2025-08-04', '已销号'), (4, 9, '非法捕捞', '一般', '2026-01-15', '处置中'), (5, 11, '水面漂浮物', '轻微', '2026-02-25', '已销号'), (6, 12, '岸线违建', '严重', '2026-03-02', '待处置'), (7, 4, '水面漂浮物', '轻微', '2025-06-09', '已销号'), (8, 2, '河岸垃圾堆放', '轻微', '2025-03-12', '已销号'), (9, 9, '非法排污', '严重', '2026-01-15', '处置中');
INSERT INTO disposal_tasks VALUES (1, 1, '鼓楼区水务局', '2025-03-12', '2025-03-19', '已验收'), (2, 2, '秦淮区生态环境局', '2025-06-09', '2025-07-09', '整改中'), (3, 3, '栖霞区城管局', '2025-08-04', '2025-08-11', '已验收'), (4, 4, '江宁区农业农村局', '2026-01-16', '2026-02-15', '整改中'), (5, 5, '玄武区水务局', '2026-02-25', '2026-03-04', '已验收'), (6, 6, '雨花台区城管局', '2026-03-03', '2026-04-02', '待接收'), (7, 7, '秦淮区水务局', '2025-06-10', '2025-06-17', '已验收'), (8, 8, '鼓楼区城管局', '2025-03-13', '2025-03-20', '已验收'), (9, 9, '江宁区生态环境局', '2026-01-17', '2026-03-17', '已反馈');
INSERT INTO water_quality_samples VALUES (1, 1, '2025-03-15', 6.8, 0.92, 'Ⅲ类'), (2, 1, '2025-09-12', 7.1, 0.85, 'Ⅲ类'), (3, 2, '2025-06-18', 5.2, 1.36, 'Ⅳ类'), (4, 3, '2025-08-20', 4.1, 1.88, 'Ⅴ类'), (5, 3, '2025-11-14', 4.6, 1.52, 'Ⅴ类'), (6, 4, '2025-09-16', 8.2, 0.41, 'Ⅱ类'), (7, 5, '2025-10-09', 5.8, 1.10, 'Ⅳ类'), (8, 6, '2026-01-20', 5.5, 1.25, 'Ⅳ类'), (9, 7, '2025-07-15', 5.0, 1.41, 'Ⅳ类'), (10, 2, '2025-12-16', 5.6, 1.18, 'Ⅳ类');
INSERT INTO cleanup_operations VALUES (1, 1, '2025-03-14', '清漂', 3, 4.6, '已完成'), (2, 2, '2025-06-22', '清漂', 2, 3.1, '已完成'), (3, 3, '2025-08-26', '清淤', 4, 58.0, '已完成'), (4, 4, '2025-09-20', '岸线整治', 1, 2.4, '已完成'), (5, 6, '2026-01-18', '清漂', 3, 5.2, '进行中'), (6, 5, '2025-10-15', '清漂', 2, 2.8, '已完成'), (7, 7, '2025-07-22', '清淤', 3, 35.5, '暂停'), (8, 3, '2025-12-08', '岸线整治', 1, 1.9, '已完成');
INSERT INTO supervision_notices VALUES (1, 2, '总河长办督〔2025〕12号', '2025-06-20', '2025-07-20', 2, '已回复'), (2, 9, '总河长办督〔2026〕3号', '2026-01-25', '2026-02-25', 1, '已回复'), (3, 6, '总河长办督〔2026〕7号', '2026-03-05', '2026-04-05', 3, '已下发'), (4, 4, '总河长办督〔2026〕5号', '2026-02-01', '2026-03-01', 2, '已逾期'), (5, 2, '总河长办督〔2025〕18号', '2025-08-10', '2025-09-10', 1, '已回复'), (6, 4, '总河长办督〔2025〕22号', '2025-06-25', '2025-08-25', 2, '已回复');
INSERT INTO public_reports VALUES (1, 1, '138****2671', '漂浮物', '2025-04-02', 2, '属实', '已办结'), (2, 3, '139****8834', '排污', '2025-07-08', 3, '属实', '已办结'), (3, 2, '137****4519', '垃圾', '2025-09-14', 2, '部分属实', '已办结'), (4, 6, '136****7702', '捕捞', '2026-01-22', 4, '属实', '已核实'), (5, 4, '135****3308', '违建', '2025-10-05', 1, '不属实', '已办结'), (6, 5, '134****9526', '漂浮物', '2026-02-18', 3, '属实', '待核实'), (7, 7, '133****6145', '排污', '2026-03-03', 2, '部分属实', '待核实'), (8, 2, '132****2087', '违建', '2025-11-21', 5, '属实', '已办结');
INSERT INTO annual_assessments VALUES (1, 1, 2025, 95, 92, 90, 92.3, '优秀'), (2, 2, 2025, 88, 85, 88, 86.9, '良好'), (3, 3, 2025, 90, 78, 74, 80.6, '良好'), (4, 4, 2025, 82, 70, 65, 72.4, '合格'), (5, 5, 2025, 96, 94, 95, 95.0, '优秀'), (6, 6, 2025, 91, 89, 87, 89.0, '良好'), (7, 7, 2025, 85, 80, 76, 80.3, '合格'), (8, 8, 2024, 78, 65, 60, 67.8, '不合格');
