-- SQLSparrow schema s0462 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE advisors (
    advisor_id INTEGER PRIMARY KEY,
    advisor_name TEXT NOT NULL,
    title TEXT NOT NULL,
    department TEXT NOT NULL,
    annual_quota INTEGER NOT NULL
);
CREATE TABLE graduate_students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    department TEXT NOT NULL,
    program TEXT NOT NULL,
    enroll_year INTEGER NOT NULL,
    advisor_id INTEGER NOT NULL REFERENCES advisors(advisor_id)
);
CREATE TABLE defense_rooms (
    room_id INTEGER PRIMARY KEY,
    room_name TEXT NOT NULL,
    building TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    equipment TEXT NOT NULL
);
CREATE TABLE thesis_topics (
    topic_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES graduate_students(student_id),
    topic_title TEXT NOT NULL,
    research_field TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE topic_reviews (
    review_id INTEGER PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES thesis_topics(topic_id),
    expert_name TEXT NOT NULL,
    expert_unit TEXT NOT NULL,
    score INTEGER NOT NULL,
    review_date TEXT NOT NULL
);
CREATE TABLE midterm_checks (
    check_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES graduate_students(student_id),
    check_date TEXT NOT NULL,
    progress_level TEXT NOT NULL,
    summary TEXT NOT NULL
);
CREATE TABLE blind_reviews (
    blind_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES graduate_students(student_id),
    reviewer_code TEXT NOT NULL,
    score INTEGER NOT NULL,
    grade TEXT NOT NULL,
    send_date TEXT NOT NULL,
    back_date TEXT NOT NULL
);
CREATE TABLE final_defenses (
    defense_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES graduate_students(student_id),
    room_id INTEGER NOT NULL REFERENCES defense_rooms(room_id),
    defense_date TEXT NOT NULL,
    session_group TEXT NOT NULL,
    defense_result TEXT NOT NULL
);
CREATE TABLE examiners (
    examiner_id INTEGER PRIMARY KEY,
    defense_id INTEGER NOT NULL REFERENCES final_defenses(defense_id),
    examiner_name TEXT NOT NULL,
    organization TEXT NOT NULL,
    role TEXT NOT NULL
);
CREATE TABLE defense_scores (
    score_id INTEGER PRIMARY KEY,
    defense_id INTEGER NOT NULL REFERENCES final_defenses(defense_id),
    examiner_id INTEGER NOT NULL REFERENCES examiners(examiner_id),
    thesis_score INTEGER NOT NULL,
    presentation_score INTEGER NOT NULL
);
CREATE TABLE degree_applications (
    application_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES graduate_students(student_id),
    apply_date TEXT NOT NULL,
    materials_complete TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE outstanding_theses (
    award_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES graduate_students(student_id),
    award_level TEXT NOT NULL,
    award_date TEXT NOT NULL,
    nomination_score INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO advisors VALUES (1, '崔明远', '教授', '计算机学院', 3), (2, '郑砚农', '副教授', '机械工程学院', 2), (3, '唐建平', '教授', '经济管理学院', 2), (4, '梅若青', '教授', '电子信息学院', 3), (5, '石开济', '副教授', '化学工程学院', 2), (6, '竺韵秋', '副教授', '计算机学院', 2), (7, '蒲正则', '教授', '机械工程学院', 2), (8, '卫萧然', '讲师', '电子信息学院', 2);
INSERT INTO graduate_students VALUES (1, '罗嘉树', '男', '计算机学院', '学术硕士', 2022, 1), (2, '沈亦楠', '女', '计算机学院', '学术硕士', 2022, 1), (3, '顾清源', '男', '机械工程学院', '专业硕士', 2022, 2), (4, '桑雨晴', '女', '经济管理学院', '学术硕士', 2022, 3), (5, '韩牧野', '男', '机械工程学院', '博士', 2022, 7), (6, '郁芷兰', '女', '电子信息学院', '学术硕士', 2023, 4), (7, '凌天泽', '男', '电子信息学院', '专业硕士', 2023, 4), (8, '简楚瑶', '女', '化学工程学院', '学术硕士', 2023, 5), (9, '岑浩然', '男', '计算机学院', '专业硕士', 2023, 6), (10, '秦语汐', '女', '经济管理学院', '专业硕士', 2023, 3), (11, '柏景行', '男', '机械工程学院', '学术硕士', 2024, 2), (12, '阮思彤', '女', '电子信息学院', '学术硕士', 2024, 8), (13, '涂子昂', '男', '化学工程学院', '专业硕士', 2024, 5), (14, '齐悦然', '女', '计算机学院', '学术硕士', 2024, 6), (15, '樊星野', '男', '机械工程学院', '博士', 2024, 7);
INSERT INTO defense_rooms VALUES (1, '明德楼302', '明德楼', 40, '投影+录播'), (2, '明德楼303', '明德楼', 30, '投影'), (3, '格物楼B1报告厅', '格物楼', 80, '投影+录播'), (4, '致远楼601', '致远楼', 25, '投影'), (5, '致远楼602', '致远楼', 25, '白板'), (6, '图书馆研讨室5', '图书馆', 12, '投影');
INSERT INTO thesis_topics VALUES (1, 1, '基于图神经网络的代码缺陷预测方法研究', '软件工程', '2022-11-15', '已通过'), (2, 2, '面向自动驾驶的多传感器融合定位算法', '智能交通', '2022-12-06', '已通过'), (3, 3, '机床主轴热误差补偿模型优化研究', '精密加工', '2022-12-18', '已通过'), (4, 4, '供应链金融信用风险传导机制研究', '金融工程', '2023-01-10', '已通过'), (5, 5, '高熵合金高温抗氧化涂层制备工艺', '材料加工', '2023-02-01', '已通过'), (6, 6, '联邦学习下的医疗影像隐私保护计算', '医学信息', '2023-11-20', '已通过'), (7, 7, '城市轨道交通客流时空分布预测', '城市规划', '2023-12-08', '已通过'), (8, 8, '锂电池热失控早期预警模型研究', '动力电池', '2024-01-16', '已通过'), (9, 9, '直播电商中主播信任对购买意愿的影响', '电子商务', '2024-02-27', '已通过'), (10, 10, '供应链韧性评价指标体系构建', '企业管理', '2024-03-15', '已通过'), (11, 11, '齿轮箱故障声发射信号诊断方法', '故障诊断', '2025-11-20', '已通过'), (12, 12, '毫米波雷达生命体征监测算法研究', '生物传感', '2025-12-10', '待审核'), (13, 13, '茶多酚基可降解保鲜膜制备与性能', '食品科学', '2026-01-14', '已通过'), (14, 14, '基于代码大模型的单元测试生成方法', '软件工程', '2026-02-20', '已通过'), (15, 15, '无人机群协同巡检路径优化方法', '智能巡检', '2026-03-08', '需修改');
INSERT INTO topic_reviews VALUES (1, 1, '周柏龄', '华东计算技术研究所', 88, '2022-12-05'), (2, 1, '沈望舒', '浙江大学', 92, '2022-12-08'), (3, 2, '韩东旭', '智加科技研究院', 85, '2023-01-06'), (4, 2, '阮清风', '同济大学', 90, '2023-01-09'), (5, 3, '穆春霖', '西安交通大学', 87, '2022-12-18'), (6, 3, '齐雁声', '合肥工业大学', 83, '2022-12-20'), (7, 4, '白慕鸿', '上海财经大学', 91, '2023-01-15'), (8, 4, '屠维良', '中信证券风控部', 86, '2023-01-18'), (9, 5, '尹雪松', '中科院金属研究所', 89, '2023-02-06'), (10, 5, '荀慧敏', '哈尔滨工业大学', 84, '2023-02-08'), (11, 6, '楚天阔', '东南大学', 90, '2024-01-20'), (12, 7, '陶书言', '北京交通大学', 78, '2024-01-25'), (13, 8, '尚进华', '清华大学', 88, '2024-02-18'), (14, 9, '席慕橙', '对外经济贸易大学', 85, '2024-03-05'), (15, 10, '蔚少华', '中国人民大学', 82, '2024-03-12'), (16, 11, '冀鸿飞', '重庆大学', 86, '2025-12-10'), (17, 13, '麦穗青', '江南大学', 88, '2026-02-10'), (18, 14, '程知许', '南京大学', 91, '2026-03-12');
INSERT INTO midterm_checks VALUES (1, 1, '2024-06-18', '良好', '已完成核心模块实验，论文第二章初稿完成'), (2, 2, '2024-06-18', '优秀', '融合算法实测精度超预期，已投一篇EI会议'), (3, 3, '2024-06-25', '合格', '实验平台搭建完成，进度符合计划'), (4, 4, '2024-06-25', '良好', '访谈数据回收过半，模型待细化'), (5, 5, '2024-07-02', '合格', '涂层样品制备完成两批，表征排队中'), (6, 6, '2025-06-17', '良好', '联邦框架跑通两个数据集'), (7, 7, '2025-06-17', '预警', '客流数据清洗滞后，需限期整改'), (8, 8, '2025-06-24', '优秀', '预警模型专利已受理'), (9, 9, '2025-06-24', '良好', '问卷回收1200份，信效度达标'), (10, 10, '2025-07-01', '合格', '指标体系初稿完成，案例企业待补充'), (11, 11, '2026-06-16', '良好', '声发射信号库构建完成'), (12, 13, '2026-06-16', '优秀', '保鲜膜中试线验证顺利');
INSERT INTO blind_reviews VALUES (1, 1, 'BJ2025-0311', 86, '良好', '2025-03-10', '2025-04-02'), (2, 2, 'BJ2025-0312', 91, '优秀', '2025-03-10', '2025-04-05'), (3, 3, 'BJ2025-0313', 75, '合格', '2025-03-11', '2025-04-08'), (4, 4, 'BJ2025-0314', 88, '良好', '2025-03-12', '2025-04-09'), (5, 5, 'BJ2025-0315', 62, '不合格', '2025-03-14', '2025-04-20'), (6, 6, 'BJ2026-0106', 84, '良好', '2026-01-15', '2026-02-10'), (7, 7, 'BJ2026-0107', 79, '合格', '2026-01-15', '2026-02-12'), (8, 8, 'BJ2026-0108', 90, '优秀', '2026-01-16', '2026-02-14'), (9, 9, 'BJ2026-0109', 83, '良好', '2026-01-17', '2026-02-18'), (10, 10, 'BJ2026-0110', 77, '合格', '2026-01-19', '2026-02-20');
INSERT INTO final_defenses VALUES (1, 1, 1, '2025-05-24', '上午场', '通过'), (2, 2, 1, '2025-05-24', '上午场', '通过'), (3, 3, 2, '2025-05-24', '下午场', '通过'), (4, 4, 3, '2025-05-25', '上午场', '通过'), (5, 5, 3, '2025-05-25', '下午场', '暂缓通过'), (6, 6, 1, '2026-05-23', '上午场', '通过'), (7, 7, 2, '2026-05-23', '下午场', '通过'), (8, 8, 2, '2026-05-24', '上午场', '通过'), (9, 9, 4, '2026-05-24', '下午场', '暂缓通过'), (10, 10, 4, '2026-05-30', '上午场', '通过');
INSERT INTO examiners VALUES (1, 1, '华建勋', '之江实验室', '主席'), (2, 1, '阮明轩', '研究生院', '秘书'), (3, 2, '蓝启铭', '杭州电子科技大学', '主席'), (4, 2, '逄书语', '研究生院', '秘书'), (5, 3, '穆怀瑾', '江苏大学', '主席'), (6, 3, '阮明轩', '研究生院', '秘书'), (7, 4, '蔚松年', '上海财经大学', '主席'), (8, 4, '逄书语', '经济管理学院办公室', '秘书'), (9, 5, '穆怀瑾', '江苏大学', '主席'), (10, 5, '阮明轩', '研究生院', '秘书'), (11, 6, '楚望舒', '东南大学', '主席'), (12, 6, '逄书语', '研究生院', '秘书'), (13, 7, '陶书言', '北京交通大学', '主席'), (14, 7, '阮明轩', '研究生院', '秘书'), (15, 8, '尚进华', '清华大学', '主席'), (16, 8, '逄书语', '研究生院', '秘书'), (17, 9, '席慕橙', '对外经济贸易大学', '主席'), (18, 9, '阮明轩', '研究生院', '秘书'), (19, 10, '蔚少华', '中国人民大学', '主席'), (20, 10, '逄书语', '经济管理学院办公室', '秘书');
INSERT INTO defense_scores VALUES (1, 1, 1, 88, 85), (2, 1, 2, 86, 84), (3, 2, 3, 91, 89), (4, 2, 4, 88, 86), (5, 3, 5, 84, 82), (6, 3, 6, 83, 85), (7, 4, 7, 89, 87), (8, 4, 8, 90, 88), (9, 5, 9, 58, 62), (10, 5, 10, 61, 65), (11, 6, 11, 86, 85), (12, 6, 12, 84, 83), (13, 7, 13, 80, 78), (14, 7, 14, 81, 82), (15, 8, 15, 90, 88), (16, 8, 16, 89, 90), (17, 9, 17, 60, 63), (18, 9, 18, 63, 66), (19, 10, 19, 79, 81), (20, 10, 20, 77, 80);
INSERT INTO degree_applications VALUES (1, 1, '2025-06-02', '是', '已批准'), (2, 2, '2025-06-02', '是', '已批准'), (3, 3, '2025-06-03', '是', '已批准'), (4, 4, '2025-06-03', '是', '已批准'), (5, 5, '2025-06-05', '否', '退回补正'), (6, 6, '2026-06-01', '是', '已批准'), (7, 7, '2026-06-01', '是', '已批准'), (8, 8, '2026-06-02', '是', '已批准'), (9, 9, '2026-06-04', '是', '受理中'), (10, 10, '2026-06-04', '是', '已批准');
INSERT INTO outstanding_theses VALUES (1, 2, '校级', '2025-06-20', 92), (2, 4, '校级', '2025-06-20', 90), (3, 1, '院级', '2025-06-20', 88), (4, 8, '校级', '2026-06-18', 91), (5, 6, '院级', '2026-06-18', 90);
