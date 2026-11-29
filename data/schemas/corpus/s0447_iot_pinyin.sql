-- SQLSparrow schema s0447 · 领域=IoT · naming=pinyin · comments=yes
-- 子域=城市环境噪声在线监测
-- >>> DDL
CREATE TABLE gnqzb (
    qb_id INTEGER PRIMARY KEY,          -- 功能区类别ID
    lb TEXT NOT NULL,                   -- 声环境功能区 0类康复疗养区/1类居民住宅区/2类商住混合区/3类工业区/4类交通干线两侧
    zjxz REAL NOT NULL,                 -- 昼间限值 dB(A)
    yjxz REAL NOT NULL                  -- 夜间限值 dB(A)
);
CREATE TABLE jcb (
    jc_id INTEGER PRIMARY KEY,          -- 监测站点ID
    jcbh TEXT NOT NULL,                 -- 站点编号
    wzwz TEXT NOT NULL,                 -- 位置描述
    qb_id INTEGER NOT NULL REFERENCES gnqzb(qb_id),   -- 所属功能区ID
    azrq TEXT NOT NULL,                 -- 启用日期 YYYY-MM-DD
    zt TEXT NOT NULL                    -- 站点状态 在线/离线/检修
);
CREATE TABLE cgqb (
    cgq_id INTEGER PRIMARY KEY,         -- 传感器ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 所属站点ID
    cglx TEXT NOT NULL,                 -- 传感器类型 声级计/风速仪/雨量计
    xy TEXT NOT NULL,                   -- 量程
    zt TEXT NOT NULL                    -- 设备状态 正常/故障/待校准
);
CREATE TABLE zsjlb (
    sj_id INTEGER PRIMARY KEY,          -- 噪声数据ID
    cgq_id INTEGER NOT NULL REFERENCES cgqb(cgq_id),   -- 传感器ID
    cjsj TEXT NOT NULL,                 -- 采集时间 YYYY-MM-DD HH:MM
    djx REAL NOT NULL,                  -- 等效声级 dB(A)
    zdx REAL NOT NULL                   -- 最大声级 dB(A)
);
CREATE TABLE mjdb (
    md_id INTEGER PRIMARY KEY,          -- 敏感点ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 就近站点ID
    mdmc TEXT NOT NULL,                 -- 敏感点名称
    mdlx TEXT NOT NULL,                 -- 敏感点类型 学校/医院/养老院/居民区
    jl INTEGER NOT NULL                 -- 距站点距离（米）
);
CREATE TABLE bzjlb (
    jz_id INTEGER PRIMARY KEY,          -- 校准记录ID
    cgq_id INTEGER NOT NULL REFERENCES cgqb(cgq_id),   -- 传感器ID
    jzrq TEXT NOT NULL,                 -- 校准日期 YYYY-MM-DD
    qpd REAL NOT NULL,                  -- 校准前偏差 dB
    jzjg TEXT NOT NULL,                 -- 校准结果 合格/调修后合格/不合格
    jzdw TEXT NOT NULL                  -- 校准机构
);
CREATE TABLE gjjlb (
    gj_id INTEGER PRIMARY KEY,          -- 超标告警ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 站点ID
    gjsj TEXT NOT NULL,                 -- 告警时间 YYYY-MM-DD HH:MM
    djx REAL NOT NULL,                  -- 触发等效声级 dB(A)
    gjlx TEXT NOT NULL,                 -- 告警类型 昼间超标/夜间超标/突发脉冲
    clcs TEXT NOT NULL,                 -- 处置措施
    clzt TEXT NOT NULL                  -- 处置状态 待处置/处置中/已闭环
);
CREATE TABLE ywgdb (
    gd_id INTEGER PRIMARY KEY,          -- 运维工单ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 站点ID
    gdlx TEXT NOT NULL,                 -- 工单类型 设备故障/数据异常/例行巡检
    pdrq TEXT,                          -- 派单日期 未派单为NULL
    wcrq TEXT,                          -- 完成日期 未完成为NULL
    clr TEXT,                           -- 处理人
    gdzt TEXT NOT NULL                  -- 工单状态 待派单/处理中/已完结
);
CREATE TABLE sbwxjl (
    wx_id INTEGER PRIMARY KEY,          -- 维修记录ID
    cgq_id INTEGER NOT NULL REFERENCES cgqb(cgq_id),   -- 传感器ID
    gzms TEXT NOT NULL,                 -- 故障描述
    wxrq TEXT NOT NULL,                 -- 维修日期 YYYY-MM-DD
    fy REAL NOT NULL,                   -- 维修费用（元）
    wxs TEXT NOT NULL                   -- 维修商
);
CREATE TABLE tsjlb (
    ts_id INTEGER PRIMARY KEY,          -- 投诉记录ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 就近站点ID
    tsly TEXT NOT NULL,                 -- 投诉来源 12345热线/居民来电/社区转办
    tslx TEXT NOT NULL,                 -- 噪声类型 施工噪声/交通噪声/社会生活噪声/工业噪声
    tssj TEXT NOT NULL,                 -- 投诉时间 YYYY-MM-DD HH:MM
    cljg TEXT NOT NULL                  -- 处理结果
);
CREATE TABLE sgdwb (
    zy_id INTEGER PRIMARY KEY,          -- 噪声源ID
    zymc TEXT NOT NULL,                 -- 噪声源名称
    zylx TEXT NOT NULL,                 -- 噪声源类型 建筑工地/交通干道/工业厂区/商业街区
    ssq TEXT NOT NULL,                  -- 所属区
    wsxk TEXT NOT NULL,                 -- 夜间施工许可 有/无/不适用
    zjjc_id INTEGER NOT NULL REFERENCES jcb(jc_id)   -- 就近监测站点ID
);
CREATE TABLE ydjlb (
    tj_id INTEGER PRIMARY KEY,          -- 月度统计ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 站点ID
    tjyf TEXT NOT NULL,                 -- 统计月份 YYYY-MM
    zjjz REAL NOT NULL,                 -- 昼间等效声级均值 dB(A)
    yjjz REAL NOT NULL,                 -- 夜间等效声级均值 dB(A)
    cbts INTEGER NOT NULL,              -- 超标天数
    dbrl TEXT NOT NULL                  -- 达标结论 达标/不达标
);
CREATE TABLE jyxdb (
    hx_id INTEGER PRIMARY KEY,          -- 静音护考行动ID
    nd INTEGER NOT NULL,                -- 年度
    qzrq TEXT NOT NULL,                 -- 起始日期 YYYY-MM-DD
    jzrq TEXT NOT NULL,                 -- 截止日期 YYYY-MM-DD
    zdqy TEXT NOT NULL,                 -- 重点区域
    csyq TEXT NOT NULL                  -- 措施要求
);
CREATE TABLE xsppb (
    xp_id INTEGER PRIMARY KEY,          -- LED显示屏ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 所属站点ID
    dsnr TEXT NOT NULL,                 -- 当前显示内容
    dsms TEXT NOT NULL,                 -- 亮度模式 自动/手动/夜间节能
    zt TEXT NOT NULL                    -- 屏幕状态 在线/离线
);
CREATE TABLE sjzhjlb (
    jh_id INTEGER PRIMARY KEY,          -- 数据稽核ID
    jc_id INTEGER NOT NULL REFERENCES jcb(jc_id),   -- 站点ID
    jhrq TEXT NOT NULL,                 -- 稽核日期 YYYY-MM-DD
    qshs INTEGER NOT NULL,              -- 缺失小时数
    ychs INTEGER NOT NULL,              -- 异常小时数
    jl TEXT NOT NULL                    -- 稽核结论 合格/需补传/数据无效
);
-- >>> SEEDS
INSERT INTO gnqzb VALUES (1, '0类 康复疗养区', 50, 40), (2, '1类 居民住宅区', 55, 45), (3, '2类 商住混合区', 60, 50), (4, '3类 工业区', 65, 55), (5, '4类 交通干线两侧', 70, 55);
INSERT INTO jcb VALUES (1, 'HZ-NS-01', '拱墅区祥符街道亲人家园小区北侧', 2, '2022-03-15', '在线'), (2, 'HZ-NS-02', '上城区秋涛路秋石高架旁', 5, '2022-03-15', '在线'), (3, 'HZ-NS-03', '萧山区宁围街道盈丰路商业街', 3, '2022-06-20', '在线'), (4, 'HZ-NS-04', '余杭区仓前街道海创园东侧', 4, '2023-04-18', '在线'), (5, 'HZ-NS-05', '西湖区转塘街道疗养院片区', 1, '2023-09-26', '在线'), (6, 'HZ-NS-06', '滨江区滨盛路地铁施工段', 4, '2024-05-10', '检修'), (7, 'HZ-NS-07', '拱墅区大关路主干道旁', 5, '2025-04-22', '在线'), (8, 'HZ-NS-08', '余杭区良渚街道文化村居民区', 2, '2026-03-11', '离线');
INSERT INTO cgqb VALUES (1, 1, '声级计', '30~130dB(A)', '正常'), (2, 2, '声级计', '30~130dB(A)', '正常'), (3, 3, '声级计', '35~130dB(A)', '正常'), (4, 4, '声级计', '35~130dB(A)', '正常'), (5, 5, '声级计', '28~120dB(A)', '正常'), (6, 6, '声级计', '35~130dB(A)', '待校准'), (7, 7, '声级计', '30~130dB(A)', '正常'), (8, 8, '声级计', '30~130dB(A)', '故障'), (9, 2, '风速仪', '0~60m/s', '正常'), (10, 4, '雨量计', '0~240mm/h', '正常');
INSERT INTO zsjlb VALUES (1, 1, '2022-04-11 14:00', 52.3, 61.0), (2, 1, '2022-04-11 22:00', 44.6, 52.0), (3, 2, '2022-05-09 18:30', 71.8, 79.5), (4, 2, '2022-05-09 23:00', 57.2, 66.0), (5, 3, '2023-06-18 15:00', 63.4, 72.0), (6, 4, '2023-11-20 20:00', 66.9, 74.0), (7, 5, '2024-03-15 10:00', 47.8, 55.0), (8, 5, '2024-03-15 21:00', 41.2, 48.0), (9, 7, '2025-05-06 08:00', 68.9, 76.5), (10, 7, '2025-05-06 23:30', 58.4, 67.0), (11, 3, '2025-08-12 14:00', 64.1, 71.0), (12, 6, '2026-01-15 19:00', 69.7, 78.0), (13, 1, '2026-04-20 22:15', 46.8, 54.5), (14, 4, '2026-06-09 02:00', 61.3, 70.0), (15, 5, '2026-06-09 21:30', 44.9, 51.0), (16, 3, '2026-09-01 12:00', 62.6, 70.0), (17, 2, '2026-10-24 22:00', 56.8, 63.0), (18, 6, '2026-11-05 10:30', 70.4, 77.5);
INSERT INTO mjdb VALUES (1, 1, '亲人家园小区', '居民区', 120), (2, 2, '秋涛路第一小学', '学校', 85), (3, 3, '盈丰路沿街商铺住宅', '居民区', 60), (4, 4, '海创园人才公寓', '居民区', 200), (5, 5, '转塘疗养院', '医院', 150), (6, 6, '滨盛路安置房', '居民区', 90), (7, 7, '大关街道社区卫生服务中心', '医院', 130), (8, 5, '转塘中心幼儿园', '学校', 310);
INSERT INTO bzjlb VALUES (1, 1, '2024-09-16', 0.3, '合格', '杭州市计量院'), (2, 2, '2024-09-16', 0.8, '合格', '杭州市计量院'), (3, 3, '2024-12-18', 1.6, '调修后合格', '设备厂商售后'), (4, 4, '2024-10-18', 0.5, '合格', '杭州市计量院'), (5, 5, '2024-11-20', 2.4, '调修后合格', '设备厂商售后'), (6, 7, '2025-05-23', 0.2, '合格', '杭州市计量院'), (7, 8, '2026-07-01', 6.8, '不合格', '杭州市计量院'), (8, 6, '2026-11-20', 1.1, '合格', '杭州市计量院');
INSERT INTO gjjlb VALUES (1, 2, '2022-05-09 23:10', 57.2, '夜间超标', '联系交警大队加强夜间巡查', '已闭环'), (2, 4, '2023-11-20 20:05', 66.9, '夜间超标', '责令工地停工整改', '已闭环'), (3, 7, '2025-05-06 23:35', 58.4, '夜间超标', '排查为大型货车鸣笛 建议增设禁鸣标志', '已闭环'), (4, 4, '2026-06-09 02:05', 61.3, '夜间超标', '无夜间施工许可 已立案查处', '已闭环'), (5, 2, '2026-10-24 22:05', 56.8, '夜间超标', '夜市摊点疏导 限定营业时间', '处置中'), (6, 6, '2026-11-05 10:35', 70.4, '昼间超标', '施工方调整作业时序 错峰施工', '待处置'), (7, 2, '2025-02-14 15:20', 72.6, '突发脉冲', '核实为婚礼车队鸣笛 无需处置', '已闭环');
INSERT INTO ywgdb VALUES (1, 1, '例行巡检', '2023-04-10', '2023-04-11', '钟伟', '已完结'), (2, 3, '例行巡检', '2023-12-15', '2023-12-16', '钟伟', '已完结'), (3, 5, '设备故障', '2024-11-25', '2024-11-27', '孔令仪', '已完结'), (4, 2, '数据异常', '2025-02-15', '2025-02-17', '孔令仪', '已完结'), (5, 7, '例行巡检', '2025-10-20', '2025-10-21', '钟伟', '已完结'), (6, 6, '设备故障', '2026-05-18', NULL, '孔令仪', '处理中'), (7, 8, '设备故障', NULL, NULL, NULL, '待派单'), (8, 4, '例行巡检', '2026-09-25', '2026-09-26', '孔令仪', '已完结');
INSERT INTO sbwxjl VALUES (1, 3, '传声器受潮灵敏度下降', '2024-12-19', 860.00, '声学设备服务中心'), (2, 5, '前置放大器接触不良', '2024-11-27', 640.00, '声学设备服务中心'), (3, 8, '声级计进水电路短路', '2026-07-03', 1280.00, '设备厂商售后'), (4, 1, '防风罩老化更换', '2025-04-15', 120.00, '设备厂商售后'), (5, 6, '供电模块雷击损坏', '2026-05-20', 1580.00, '声学设备服务中心'), (6, 9, '风速仪轴承卡滞', '2025-08-12', 320.00, '设备厂商售后');
INSERT INTO tsjlb VALUES (1, 4, '12345热线', '施工噪声', '2023-11-21 09:15', '工地被责令停工整改 处罚1万元'), (2, 6, '居民来电', '施工噪声', '2026-01-16 20:40', '要求错峰作业 已转住建部门'), (3, 2, '12345热线', '交通噪声', '2025-02-16 10:05', '已加装限速标志与禁鸣标牌'), (4, 3, '社区转办', '社会生活噪声', '2025-08-13 11:30', '夜市摊点限定22点前收市'), (5, 1, '居民来电', '社会生活噪声', '2026-04-21 08:50', '广场舞音响已引导降低音量'), (6, 8, '12345热线', '施工噪声', '2026-06-10 09:20', '涉事工地无夜间许可 已查处'), (7, 7, '12345热线', '交通噪声', '2025-05-07 09:40', '联合交警开展夜查整治');
INSERT INTO sgdwb VALUES (1, '海创园二期桩基工程', '建筑工地', '余杭区', '无', 4), (2, '秋石高架提升改造段', '交通干道', '上城区', '不适用', 2), (3, '盈丰路夜市街区', '商业街区', '萧山区', '不适用', 3), (4, '滨盛路地铁铺轨基地', '建筑工地', '滨江区', '无', 6), (5, '良渚文化村南侧道路施工', '建筑工地', '余杭区', '有', 8), (6, '转塘街道广场舞集聚点', '商业街区', '西湖区', '不适用', 5), (7, '大关路货运通道', '交通干道', '拱墅区', '不适用', 7);
INSERT INTO ydjlb VALUES (1, 1, '2022-04', 51.8, 43.9, 1, '达标'), (2, 2, '2022-05', 69.6, 56.8, 4, '不达标'), (3, 3, '2023-06', 62.5, 51.2, 2, '达标'), (4, 4, '2023-11', 64.8, 58.7, 6, '不达标'), (5, 5, '2024-03', 47.2, 41.5, 0, '达标'), (6, 7, '2025-05', 67.9, 57.3, 3, '不达标'), (7, 3, '2025-08', 63.1, 50.8, 1, '达标'), (8, 6, '2026-01', 68.4, 55.2, 2, '不达标'), (9, 5, '2026-06', 46.9, 42.1, 0, '达标'), (10, 2, '2026-10', 70.1, 56.4, 5, '不达标'), (11, 1, '2026-04', 51.2, 44.3, 0, '达标'), (12, 3, '2026-09', 61.7, 49.9, 0, '达标');
INSERT INTO jyxdb VALUES (1, 2022, '2022-06-01', '2022-06-18', '考点周边500米', '夜间停止产生噪声的施工作业'), (2, 2023, '2023-06-05', '2023-06-20', '考点及居民区周边', '午后及夜间禁止渣土运输'), (3, 2024, '2024-06-03', '2024-06-19', '考点周边500米', '护考期间工地白名单管理'), (4, 2025, '2025-06-02', '2025-06-18', '考点及养老机构周边', '广场舞暂停 音响设备限音量'), (5, 2026, '2026-06-01', '2026-06-17', '考点周边500米', '施工许可一律暂停 夜间巡查加密');
INSERT INTO xsppb VALUES (1, 1, '当前噪声52dB 昼间限值55dB', '自动', '在线'), (2, 2, '当前噪声68dB 昼间限值70dB', '自动', '在线'), (3, 3, '当前噪声63dB 请降低音响音量', '自动', '在线'), (4, 4, '工地夜间施工已被查处', '手动', '在线'), (5, 5, '当前噪声47dB 疗养区限值50dB', '夜间节能', '在线'), (6, 6, '设备检修中', '夜间节能', '离线'), (7, 7, '当前噪声66dB 请勿鸣笛', '自动', '在线'), (8, 8, '站点维护中 数据暂停更新', '自动', '离线');
INSERT INTO sjzhjlb VALUES (1, 1, '2023-01-10', 2, 0, '合格'), (2, 3, '2023-07-12', 6, 1, '需补传'), (3, 5, '2024-04-15', 0, 0, '合格'), (4, 6, '2025-03-18', 18, 3, '数据无效'), (5, 7, '2025-11-20', 1, 0, '合格'), (6, 2, '2026-03-15', 0, 2, '合格'), (7, 4, '2026-08-12', 4, 0, '需补传'), (8, 8, '2026-10-15', 52, 6, '数据无效');
