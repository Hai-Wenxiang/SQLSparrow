-- SQLSparrow schema s0412 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    dept TEXT NOT NULL,
    mentor_quota INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE topics (
    topic_id INTEGER PRIMARY KEY,
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    quota INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE selections (
    selection_id INTEGER PRIMARY KEY,
    student_no TEXT NOT NULL,
    student_name TEXT NOT NULL,
    topic_id INTEGER NOT NULL REFERENCES topics(topic_id),
    preference_rank INTEGER NOT NULL,
    submit_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE proposals (
    proposal_id INTEGER PRIMARY KEY,
    selection_id INTEGER NOT NULL REFERENCES selections(selection_id),
    submit_date TEXT NOT NULL,
    score REAL,
    status TEXT NOT NULL
);
CREATE TABLE mid_checks (
    check_id INTEGER PRIMARY KEY,
    selection_id INTEGER NOT NULL REFERENCES selections(selection_id),
    check_date TEXT NOT NULL,
    progress_pct REAL NOT NULL,
    remark TEXT,
    status TEXT NOT NULL
);
CREATE TABLE thesis_docs (
    doc_id INTEGER PRIMARY KEY,
    selection_id INTEGER NOT NULL REFERENCES selections(selection_id),
    version_no INTEGER NOT NULL,
    submit_date TEXT NOT NULL,
    dup_ratio REAL NOT NULL,
    word_count INTEGER NOT NULL
);
CREATE TABLE defense_groups (
    group_id INTEGER PRIMARY KEY,
    group_name TEXT NOT NULL,
    room TEXT NOT NULL,
    defense_date TEXT NOT NULL,
    slots INTEGER NOT NULL
);
CREATE TABLE defense_assignments (
    assign_id INTEGER PRIMARY KEY,
    selection_id INTEGER NOT NULL REFERENCES selections(selection_id),
    group_id INTEGER NOT NULL REFERENCES defense_groups(group_id),
    session_no INTEGER NOT NULL
);
CREATE TABLE defense_results (
    result_id INTEGER PRIMARY KEY,
    selection_id INTEGER NOT NULL REFERENCES selections(selection_id),
    final_score REAL NOT NULL,
    grade TEXT NOT NULL,
    chair_teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id)
);
-- >>> SEEDS
INSERT INTO teachers VALUES (1, '张明华', '教授', '计算机学院', 4), (2, '李国强', '副教授', '机械工程学院', 5), (3, '王丽娟', '讲师', '经济管理学院', 6), (4, '陈立群', '教授', '电子信息学院', 3), (5, '赵晓梅', '副教授', '计算机学院', 4), (6, '刘建军', '讲师', '机械工程学院', 6), (7, '孙玉芳', '教授', '经济管理学院', 2), (8, '周文斌', '副教授', '电子信息学院', 5);
INSERT INTO topics VALUES (1, 1, '基于深度学习的校园垃圾分类识别系统', '智能识别', 3, '开放'), (2, 1, '分布式爬虫与数据清洗平台', '大数据', 2, '开放'), (3, 5, '高并发抢票系统的缓存优化', '后端开发', 3, '满员'), (4, 2, '工业机器人轨迹规划与仿真', '机器人', 2, '开放'), (5, 6, '冷链物流装备的状态监测设计', '嵌入式', 2, '满员'), (6, 3, '直播电商对大学生消费行为的影响研究', '市场分析', 4, '开放'), (7, 7, '中小企业融资困境的案例分析', '金融研究', 3, '关闭'), (8, 4, '低功耗蓝牙Mesh组网性能测试', '物联网', 2, '开放'), (9, 8, '光伏逆变器效率优化仿真', '电力电子', 2, '满员'), (10, 3, '校园二手交易平台的产品设计', '产品设计', 3, '开放');
INSERT INTO selections VALUES (1, '2021050232', '陈晨', 1, 1, '2022-01-10', '已通过'), (2, '2021050245', '林悦', 1, 2, '2022-01-11', '已通过'), (3, '2021050318', '黄浩然', 3, 1, '2022-01-14', '已通过'), (4, '2021030108', '徐静怡', 6, 1, '2022-01-15', '已通过'), (5, '2022030544', '罗俊', 4, 1, '2023-01-12', '已通过'), (6, '2022030876', '何雨欣', 6, 1, '2023-01-13', '已通过'), (7, '2022030665', '高翔', 5, 1, '2023-01-16', '已驳回'), (8, '2023041110', '郑博文', 2, 1, '2024-01-09', '已通过'), (9, '2023041128', '吴思琪', 8, 1, '2024-01-10', '已通过'), (10, '2023041287', '沈涛', 9, 1, '2024-01-12', '已通过'), (11, '2024052019', '韩雪', 1, 1, '2025-01-08', '已通过'), (12, '2024052055', '方志远', 10, 1, '2026-01-09', '待定');
INSERT INTO proposals VALUES (1, 1, '2022-03-02', 88.5, '已通过'), (2, 2, '2022-03-04', 82.0, '已通过'), (3, 3, '2022-03-06', 76.5, '需修改'), (4, 4, '2022-03-08', 90.0, '已通过'), (5, 5, '2023-03-03', 85.5, '已通过'), (6, 6, '2023-03-05', 79.0, '已通过'), (7, 8, '2024-03-04', 88.0, '已通过'), (8, 9, '2024-03-06', 81.5, '已通过'), (9, 10, '2024-03-08', 72.0, '需修改'), (10, 11, '2025-03-05', 92.0, '已通过'), (11, 12, '2026-03-10', NULL, '待审核');
INSERT INTO mid_checks VALUES (1, 1, '2022-04-20', 55.0, '论文第二章初稿完成', '正常'), (2, 2, '2022-04-21', 48.0, '实验数据不足', '滞后'), (3, 3, '2022-04-22', 60.0, '爬虫框架搭建完成', '正常'), (4, 4, '2022-04-25', 35.0, '问卷回收进度缓慢', '严重滞后'), (5, 5, '2023-04-19', 58.0, '仿真环境已部署', '正常'), (6, 6, '2023-04-21', 44.0, '访谈样本偏少', '滞后'), (7, 8, '2024-04-18', 62.0, '节点组网测试通过', '正常'), (8, 9, '2024-04-20', 52.0, '测试用例覆盖不全', '正常'), (9, 10, '2024-04-22', 30.0, '逆变器模型未收敛', '严重滞后'), (10, 11, '2025-04-18', 65.0, '识别准确率达标', '正常');
INSERT INTO thesis_docs VALUES (1, 1, 1, '2022-04-01', 0.182, 15200), (2, 1, 2, '2022-05-10', 0.093, 21800), (3, 2, 1, '2022-04-03', 0.215, 14600), (4, 3, 1, '2022-04-05', 0.142, 16800), (5, 3, 2, '2022-05-12', 0.089, 21400), (6, 4, 1, '2022-04-06', 0.067, 19300), (7, 5, 1, '2023-04-02', 0.156, 17200), (8, 6, 1, '2023-04-04', 0.128, 15800), (9, 8, 1, '2024-04-02', 0.173, 16400), (10, 9, 1, '2024-04-04', 0.121, 17600), (11, 10, 1, '2024-04-06', 0.249, 13900), (12, 10, 2, '2024-05-09', 0.111, 18500), (13, 11, 1, '2025-04-03', 0.074, 20600), (14, 12, 1, '2026-03-25', 0.098, 9800);
INSERT INTO defense_groups VALUES (1, '第一答辩组', '教学楼A-301', '2022-05-25', 6), (2, '第二答辩组', '教学楼A-302', '2022-05-26', 6), (3, '第三答辩组', '实验楼B-108', '2023-05-24', 5), (4, '第四答辩组', '实验楼B-109', '2024-05-23', 6), (5, '第五答辩组', '图书馆报告厅', '2025-05-22', 8);
INSERT INTO defense_assignments VALUES (1, 1, 1, 1), (2, 2, 1, 2), (3, 3, 1, 3), (4, 4, 2, 1), (5, 5, 3, 1), (6, 6, 3, 2), (7, 8, 4, 1), (8, 9, 4, 2), (9, 10, 4, 3), (10, 11, 5, 1);
INSERT INTO defense_results VALUES (1, 1, 92.5, '优秀', 1), (2, 2, 84.0, '良好', 2), (3, 3, 76.0, '合格', 3), (4, 4, 68.5, '合格', 4), (5, 5, 88.0, '良好', 2), (6, 6, 73.5, '合格', 7), (7, 8, 90.5, '优秀', 6), (8, 9, 82.0, '良好', 8), (9, 10, 71.0, '合格', 5), (10, 11, 95.0, '优秀', 1);
