-- SQLSparrow schema s0490 · 领域=图书馆 · naming=mixed · comments=no
-- 子域=名人手稿征集鉴定与展览
-- >>> DDL
CREATE TABLE authors (
    author_id INTEGER PRIMARY KEY,
    author_name TEXT NOT NULL,
    author_type TEXT NOT NULL,
    era TEXT NOT NULL,
    lifespan TEXT NOT NULL
);
CREATE TABLE acquisitions (
    acquisition_id INTEGER PRIMARY KEY,
    batch_name TEXT NOT NULL,
    channel TEXT NOT NULL,
    acquire_date TEXT NOT NULL,
    budget REAL NOT NULL,
    appraiser TEXT NOT NULL,
    batch_status TEXT NOT NULL
);
CREATE TABLE manuscripts (
    manuscript_id INTEGER PRIMARY KEY,
    acquisition_id INTEGER NOT NULL REFERENCES acquisitions(acquisition_id),
    author_id INTEGER NOT NULL REFERENCES authors(author_id),
    title TEXT NOT NULL,
    manuscript_type TEXT NOT NULL,
    carrier TEXT NOT NULL,
    page_count INTEGER NOT NULL,
    condition_grade TEXT NOT NULL,
    location TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE appraisals (
    appraisal_id INTEGER PRIMARY KEY,
    manuscript_id INTEGER NOT NULL REFERENCES manuscripts(manuscript_id),
    appraiser TEXT NOT NULL,
    appraisal_date TEXT NOT NULL,
    appraisal_fee REAL NOT NULL,
    authenticity TEXT NOT NULL,
    appraisal_note TEXT NOT NULL
);
CREATE TABLE condition_checks (
    check_id INTEGER PRIMARY KEY,
    manuscript_id INTEGER NOT NULL REFERENCES manuscripts(manuscript_id),
    check_date TEXT NOT NULL,
    checker TEXT NOT NULL,
    room_temperature REAL NOT NULL,
    issue_type TEXT NOT NULL,
    severity TEXT NOT NULL,
    suggestion TEXT NOT NULL
);
CREATE TABLE restorations (
    restoration_id INTEGER PRIMARY KEY,
    manuscript_id INTEGER NOT NULL REFERENCES manuscripts(manuscript_id),
    start_date TEXT NOT NULL,
    finish_date TEXT,
    restoration_type TEXT NOT NULL,
    craftsman TEXT NOT NULL,
    cost REAL NOT NULL,
    result TEXT NOT NULL
);
CREATE TABLE digitizations (
    digitize_id INTEGER PRIMARY KEY,
    manuscript_id INTEGER NOT NULL REFERENCES manuscripts(manuscript_id),
    scan_date TEXT NOT NULL,
    scanner_device TEXT NOT NULL,
    image_count INTEGER NOT NULL,
    resolution_dpi INTEGER NOT NULL,
    digitize_status TEXT NOT NULL
);
CREATE TABLE exhibitions (
    exhibition_id INTEGER PRIMARY KEY,
    exhibition_name TEXT NOT NULL,
    venue TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    curator TEXT NOT NULL,
    visitor_count INTEGER NOT NULL,
    exhibition_status TEXT NOT NULL
);
CREATE TABLE exhibition_items (
    item_id INTEGER PRIMARY KEY,
    exhibition_id INTEGER NOT NULL REFERENCES exhibitions(exhibition_id),
    manuscript_id INTEGER NOT NULL REFERENCES manuscripts(manuscript_id),
    display_case TEXT NOT NULL,
    insurance_value REAL NOT NULL,
    item_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO authors VALUES (1, '沈默之', '作家', '民国时期', '1901—1988'), (2, '陆秉文', '学者', '当代', '1935—'), (3, '顾雪蘅', '诗人', '当代', '1948—'), (4, '齐鹤年', '戏剧家', '民国时期', '1898—1982'), (5, '白慕荆', '作家', '新时期', '1952—'), (6, '程砚舟', '学者', '当代', '1940—2019'), (7, '聂晚棠', '诗人', '新时期', '1956—'), (8, '柳介眉', '戏剧家', '当代', '1932—2015'), (9, '霍松筠', '学者', '新时期', '1958—'), (10, '谭云微', '作家', '当代', '1961—');
INSERT INTO acquisitions VALUES (1, '2022年春季手稿征集', '家属捐赠', '2022-04-16', 180000.00, '特藏部韩孟章', '已入库'), (2, '2022年秋季手稿征集', '拍卖购回', '2022-10-22', 260000.00, '特藏部韩孟章', '已入库'), (3, '2023年名人书信专项征集', '旧书店购得', '2023-05-18', 95000.00, '古籍部魏蘅芜', '已入库'), (4, '2024年手稿征集', '家属捐赠', '2024-03-29', 150000.00, '特藏部韩孟章', '已入库'), (5, '2025年手稿与信札征集', '拍卖购回', '2025-11-06', 320000.00, '古籍部魏蘅芜', '已入库'), (6, '2026年手稿征集', '机构移交', '2026-05-14', 60000.00, '特藏部韩孟章', '洽谈中');
INSERT INTO manuscripts VALUES (1, 1, 1, '长篇小说《潮声》手稿', '小说手稿', '纸本', 326, '轻微老化', '特藏库A区', '在库'), (2, 1, 2, '致友人书信十二通', '书信', '卡纸', 24, '完好', '外借市美术馆', '借展中'), (3, 2, 4, '话剧《残雪》剧本手稿', '剧本手稿', '纸本', 98, '破损', '特藏库A区', '在库'), (4, 2, 3, '诗集《雪线之上》手稿', '诗稿', '纸本', 64, '轻微老化', '特藏库A区', '数字化中'), (5, 3, 2, '治学札记一册', '日记', '纸本', 142, '轻微老化', '恒湿柜B区', '在库'), (6, 3, 6, '学术通信十八通', '书信', '卡纸', 36, '完好', '恒湿柜B区', '在库'), (7, 4, 5, '中篇小说《荆棘岭》手稿', '小说手稿', '纸本', 180, '完好', '展柜C区', '在库'), (8, 4, 9, '田野笔记三册', '日记', '纸本', 210, '轻微老化', '恒湿柜B区', '在库'), (9, 5, 7, '组诗《晚棠十二咏》手稿', '诗稿', '纸本', 48, '完好', '特藏库A区', '在库'), (10, 5, 1, '《潮声》创作日记', '日记', '纸本', 88, '破损', '特藏库A区', '修复中'), (11, 5, 10, '长篇散文《云微集》手稿', '散文手稿', '纸本', 156, '完好', '特藏库A区', '数字化中'), (12, 2, 8, '《残雪》排练场记手稿', '剧本手稿', '纸本', 52, '重度破损', '特藏库A区', '在库'), (13, 3, 3, '诗稿补遗七页', '诗稿', '纸本', 7, '轻微老化', '恒湿柜B区', '在库'), (14, 4, 6, '书信底稿九通', '书信', '卡纸', 18, '完好', '恒湿柜B区', '在库'), (15, 5, 2, '手迹题跋一册', '题跋', '卡纸', 12, '完好', '恒湿柜B区', '在库'), (16, 3, 5, '早期短篇《渡口》手稿', '小说手稿', '纸本', 76, '轻微老化', '特藏库A区', '在库');
INSERT INTO appraisals VALUES (1, 1, '特邀鉴定人岑蔚然', '2022-05-10', 3000.00, '真迹', '笔迹与已刊行文本一致'), (2, 2, '特邀鉴定人岑蔚然', '2022-05-11', 2000.00, '真迹', '信封邮戳与年谱吻合'), (3, 3, '省文物鉴定站章衡之', '2022-11-08', 5000.00, '真迹', '纸墨时代特征相符'), (4, 4, '省文物鉴定站章衡之', '2022-11-09', 4000.00, '真迹', '修改笔迹层次清晰'), (5, 6, '特邀鉴定人闻兰舟', '2023-06-20', 2500.00, '真迹', '钤印齐全'), (6, 12, '省文物鉴定站章衡之', '2023-02-14', 6000.00, '存疑', '部分页年代待进一步检测'), (7, 7, '特邀鉴定人闻兰舟', '2024-04-11', 3500.00, '真迹', '题跋相互印证'), (8, 9, '特邀鉴定人岑蔚然', '2025-11-20', 2800.00, '真迹', '稿纸为作者惯用款'), (9, 10, '省文物鉴定站章衡之', '2025-11-25', 4500.00, '待复鉴', '需取样测年'), (10, 5, '特邀鉴定人闻兰舟', '2023-06-21', 2600.00, '真迹', '装帧形制符合时代'), (11, 11, '特邀鉴定人岑蔚然', '2025-11-26', 3200.00, '真迹', '签名字迹比对一致'), (12, 8, '省文物鉴定站章衡之', '2024-04-12', 5200.00, '真迹', '场记格式与剧团档案同源');
INSERT INTO condition_checks VALUES (1, 1, '2022-05-12', '保护技术部施砚青', 19.5, '无异常', '无', '持续观察'), (2, 3, '2022-11-10', '保护技术部施砚青', 20.2, '虫蛀', '中度', '尽快修复'), (3, 4, '2022-11-10', '保护技术部施砚青', 20.2, '酸化脆裂', '轻度', '控制温湿度'), (4, 10, '2025-11-28', '保护技术部施砚青', 21.0, '酸化脆裂', '重度', '尽快修复'), (5, 12, '2023-02-16', '保护技术部施砚青', 19.8, '霉斑', '重度', '尽快修复'), (6, 5, '2023-06-23', '保护技术部覃叙冬', 19.2, '无异常', '无', '持续观察'), (7, 8, '2024-04-14', '保护技术部覃叙冬', 20.5, '无异常', '无', '持续观察'), (8, 2, '2023-01-15', '保护技术部覃叙冬', 18.8, '酸化脆裂', '轻度', '控制温湿度'), (9, 9, '2025-11-22', '保护技术部施砚青', 20.8, '无异常', '无', '持续观察'), (10, 16, '2023-07-08', '保护技术部覃叙冬', 22.4, '霉斑', '轻度', '控制温湿度'), (11, 6, '2024-09-05', '保护技术部施砚青', 20.0, '虫蛀', '轻度', '尽快修复'), (12, 11, '2025-12-02', '保护技术部覃叙冬', 19.6, '无异常', '无', '持续观察');
INSERT INTO restorations VALUES (1, 3, '2023-03-06', '2023-05-18', '补纸', '修复师危青梧', 8600.00, '成功'), (2, 12, '2023-04-10', '2023-07-02', '除霉', '修复师危青梧', 5400.00, '部分改善'), (3, 12, '2023-09-12', '2023-12-20', '装裱', '修复师卞沐阳', 7200.00, '成功'), (4, 10, '2026-01-15', '2026-03-28', '去酸', '修复师危青梧', 9800.00, '部分改善'), (5, 4, '2023-02-08', '2023-03-30', '去酸', '修复师卞沐阳', 6200.00, '成功'), (6, 11, '2024-10-20', '2024-11-15', '装裱', '修复师危青梧', 3800.00, '成功'), (7, 6, '2024-10-22', '2024-12-10', '补纸', '修复师卞沐阳', 4600.00, '成功'), (8, 10, '2026-06-02', NULL, '补纸', '修复师危青梧', 7400.00, '待复修');
INSERT INTO digitizations VALUES (1, 1, '2023-08-14', '书刊扫描仪', 334, 600, '已发布'), (2, 2, '2023-08-16', '平板扫描仪', 26, 600, '已发布'), (3, 4, '2023-09-05', '书刊扫描仪', 68, 600, '已发布'), (4, 5, '2023-09-07', '书刊扫描仪', 148, 300, '已校对'), (5, 6, '2024-01-18', '平板扫描仪', 40, 600, '已发布'), (6, 7, '2024-05-22', '书刊扫描仪', 186, 600, '已校对'), (7, 8, '2024-06-03', '书刊扫描仪', 216, 300, '已校对'), (8, 9, '2025-12-10', '平板扫描仪', 52, 600, '扫描中'), (9, 11, '2025-12-14', '书刊扫描仪', 162, 600, '扫描中'), (10, 3, '2023-09-09', '书刊扫描仪', 104, 600, '已发布'), (11, 13, '2026-04-08', '平板扫描仪', 9, 600, '待扫描'), (12, 16, '2026-04-10', '书刊扫描仪', 82, 300, '待扫描');
INSERT INTO exhibitions VALUES (1, '近代文人手迹特展', '本馆特展厅', '2023-10-01', '2023-11-30', '策展人牧晚舟', 12800, '已撤展'), (2, '书信里的家国记忆', '市美术馆', '2024-04-12', '2024-06-10', '策展人牧晚舟', 35600, '已撤展'), (3, '手稿中的时代笔锋', '本馆特展厅', '2025-05-18', '2025-07-20', '策展人薄今语', 15400, '已撤展'), (4, '诗人与他的草稿', '省图书馆展厅', '2025-10-15', '2025-12-14', '策展人牧晚舟', 21000, '已撤展'), (5, '春日手迹小品展', '本馆特展厅', '2026-03-20', '2026-04-26', '策展人薄今语', 9600, '已撤展'), (6, '纪念抗战胜利书信特展', '本馆特展厅', '2026-11-06', '2026-12-20', '策展人牧晚舟', 3200, '展出中');
INSERT INTO exhibition_items VALUES (1, 1, 1, '甲-01', 880000.00, '借展归还'), (2, 1, 4, '甲-02', 520000.00, '借展归还'), (3, 1, 3, '乙-01', 300000.00, '借展归还'), (4, 2, 2, 'A-01', 260000.00, '借展归还'), (5, 2, 6, 'A-02', 180000.00, '借展归还'), (6, 2, 14, 'A-03', 120000.00, '借展归还'), (7, 3, 5, '甲-01', 150000.00, '已撤回'), (8, 3, 16, '甲-02', 200000.00, '已撤回'), (9, 4, 9, '丙-01', 240000.00, '已撤回'), (10, 4, 13, '丙-02', 60000.00, '已撤回'), (11, 6, 7, '甲-01', 420000.00, '已布展'), (12, 6, 11, '甲-02', 280000.00, '已布展');
