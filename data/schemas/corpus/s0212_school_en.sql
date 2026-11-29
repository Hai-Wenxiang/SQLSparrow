-- SQLSparrow schema s0212 · 领域=教务 · naming=en · comments=no
-- 业务子域：实验室开放与大型仪器共享预约
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    building TEXT NOT NULL,
    phone TEXT NOT NULL,
    faculty_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE labs (
    lab_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    lab_name TEXT NOT NULL,
    room_no TEXT NOT NULL,
    safety_level TEXT NOT NULL,
    capacity INTEGER NOT NULL DEFAULT 0,
    manager_name TEXT NOT NULL
);
CREATE TABLE instructors (
    instructor_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    email TEXT NOT NULL,
    annual_teaching_hours INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    name TEXT NOT NULL,
    grade INTEGER NOT NULL,
    major TEXT NOT NULL,
    gender TEXT NOT NULL
);
CREATE TABLE instruments (
    instrument_id INTEGER PRIMARY KEY,
    lab_id INTEGER NOT NULL REFERENCES labs(lab_id),
    name TEXT NOT NULL,
    model TEXT NOT NULL,
    purchase_date TEXT NOT NULL,
    price REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE training_records (
    train_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    instrument_id INTEGER NOT NULL REFERENCES instruments(instrument_id),
    exam_score INTEGER NOT NULL,
    passed TEXT NOT NULL,
    certified_date TEXT NOT NULL
);
CREATE TABLE reservations (
    resv_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    instrument_id INTEGER NOT NULL REFERENCES instruments(instrument_id),
    resv_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    purpose TEXT NOT NULL,
    peers INTEGER NOT NULL DEFAULT 1,
    status TEXT NOT NULL
);
CREATE TABLE usage_logs (
    log_id INTEGER PRIMARY KEY,
    resv_id INTEGER NOT NULL REFERENCES reservations(resv_id),
    actual_hours REAL NOT NULL,
    sample_name TEXT NOT NULL,
    remark TEXT NOT NULL
);
CREATE TABLE consumables (
    consumable_id INTEGER PRIMARY KEY,
    instrument_id INTEGER NOT NULL REFERENCES instruments(instrument_id),
    name TEXT NOT NULL,
    spec TEXT NOT NULL,
    unit TEXT NOT NULL,
    stock_qty INTEGER NOT NULL DEFAULT 0,
    unit_price REAL NOT NULL
);
CREATE TABLE maintenance_records (
    maint_id INTEGER PRIMARY KEY,
    instrument_id INTEGER NOT NULL REFERENCES instruments(instrument_id),
    maint_type TEXT NOT NULL,
    maint_date TEXT NOT NULL,
    cost REAL NOT NULL,
    vendor TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1,'材料科学与工程学院','明德楼','0571-87952101',186),(2,'机械工程学院','工程馆','0571-87952223',204),(3,'化学工程与生物工程学院','月牙楼','0571-87953312',178),(4,'电子信息学院','信电大楼','0571-87952876',165),(5,'生命科学学院','生科院楼','0571-87953666',142);
INSERT INTO labs VALUES (1,1,'材料测试中心','明德楼301','A',32,'王慧敏'),(2,1,'电镜中心','明德楼B107','A',24,'郑亚楠'),(3,2,'力学实验室','工程馆201','B',40,'孙立军'),(4,2,'精密加工实验室','工程馆305','B',16,'吴涛'),(5,3,'有机合成实验室','月牙楼412','A',28,'蒋立诚'),(6,3,'分析测试中心','月牙楼205','A',36,'何静怡'),(7,4,'射频与微波实验室','信电大楼512','B',18,'方启明'),(8,5,'细胞培养室','生科院楼118','A',20,'常玉洁');
INSERT INTO instructors VALUES (1,1,'王慧敏','高级实验师','wanghm@uni.edu.cn',320),(2,1,'郑亚楠','实验师','zhengyn@uni.edu.cn',288),(3,2,'孙立军','副教授','sunlj@uni.edu.cn',256),(4,2,'吴涛','讲师','wutao@uni.edu.cn',192),(5,3,'蒋立诚','教授','jianglc@uni.edu.cn',340),(6,3,'何静怡','高级实验师','hejy@uni.edu.cn',300),(7,4,'方启明','副教授','fangqm@uni.edu.cn',264),(8,5,'常玉洁','实验师','changyj@uni.edu.cn',224);
INSERT INTO students VALUES (1,1,'何俊杰',2022,'材料科学与工程','男'),(2,1,'马雪宁',2023,'材料物理','女'),(3,2,'罗志强',2022,'机械工程','男'),(4,2,'黄雅雯',2023,'机械电子工程','女'),(5,3,'徐子谦',2022,'化学工程与工艺','男'),(6,3,'邓晓芸',2024,'应用化学','女'),(7,4,'冯启航',2023,'电子信息工程','男'),(8,4,'白若溪',2022,'通信工程','女'),(9,5,'杨昊然',2023,'生物技术','男'),(10,5,'蒋依琳',2024,'生物科学','女'),(11,1,'秦朗',2024,'材料成型及控制工程','男'),(12,3,'施佳琪',2022,'化学工程与工艺','女');
INSERT INTO instruments VALUES (1,2,'场发射扫描电镜','Sigma 500','2022-03-15',3850000.00,'正常运行'),(2,1,'X射线衍射仪','SmartLab 9kW','2022-11-08',1580000.00,'正常运行'),(3,3,'万能试验机','INSTRON 5982','2023-04-20',920000.00,'正常运行'),(4,4,'五轴加工中心','DMG MORI DMU 50','2023-09-12',1650000.00,'维护中'),(5,6,'核磁共振波谱仪','Bruker AVANCE III 400M','2022-06-30',2680000.00,'正常运行'),(6,6,'高效液相色谱仪','Agilent 1260','2024-03-18',485000.00,'正常运行'),(7,7,'矢量网络分析仪','Keysight N5227B','2024-10-25',1320000.00,'正常运行'),(8,8,'激光共聚焦显微镜','Leica TCS SP8','2025-05-16',1780000.00,'正常运行'),(9,3,'疲劳试验机','MTS 810','2022-08-02',1230000.00,'报废'),(10,8,'流式细胞仪','BD FACSAria III','2025-11-27',890000.00,'调试中');
INSERT INTO training_records VALUES (1,1,1,92,'通过','2024-03-21'),(2,2,1,88,'通过','2024-03-21'),(3,3,3,85,'通过','2023-11-10'),(4,4,3,90,'通过','2023-11-12'),(5,5,5,94,'通过','2023-05-15'),(6,6,6,87,'通过','2024-04-26'),(7,7,7,91,'通过','2025-01-08'),(8,8,7,55,'未通过','2025-01-08'),(9,9,8,89,'通过','2025-06-20'),(10,10,8,93,'通过','2025-06-22'),(11,11,2,82,'通过','2025-10-14'),(12,12,6,86,'通过','2024-04-15');
INSERT INTO reservations VALUES (1,1,1,'2024-04-10','09:00','12:00','观察陶瓷烧结后断面形貌',1,'已完成'),(2,2,1,'2024-04-12','14:00','17:00','喷金后观察涂层界面',1,'已完成'),(3,5,5,'2023-05-20','09:00','12:00','测定聚合物核磁谱图',2,'已完成'),(4,12,6,'2024-05-09','09:00','11:00','测定中间体纯度',1,'已完成'),(5,6,6,'2024-06-18','14:00','16:00','反应产物HPLC定量',2,'已完成'),(6,7,7,'2025-02-13','09:00','12:00','滤波器S参数测试',1,'已完成'),(7,8,7,'2025-03-03','14:00','17:00','天线阻抗匹配调试',3,'已取消'),(8,9,8,'2025-07-04','09:00','12:00','细胞凋亡成像',2,'已完成'),(9,10,8,'2025-08-15','09:00','12:00','荧光标记细胞观察',2,'已完成'),(10,11,2,'2025-11-20','09:00','12:00','钙钛矿薄膜物相分析',1,'待审核'),(11,1,1,'2026-03-16','09:00','12:00','拉伸断口SEM观察',3,'已批准'),(12,4,3,'2026-04-08','14:00','17:00','铝合金压缩试验',1,'已批准'),(13,3,3,'2026-04-15','09:00','12:00','复合材料三点弯曲',2,'已拒绝'),(14,10,10,'2026-05-06','09:00','12:00','免疫表型分析',1,'待审核');
INSERT INTO usage_logs VALUES (1,1,2.5,'陶瓷断面','涂层脱落严重，已通知导师'),(2,2,2.8,'镀金涂层截面','界面结合良好'),(3,3,2.9,'PEEK聚合物','谱线清晰'),(4,4,1.8,'中间体M3','纯度98.2%'),(5,5,1.9,'产物P7','主峰保留时间12.6min'),(6,6,2.7,'SAW滤波器','插损1.2dB'),(7,8,2.6,'HeLa细胞','凋亡率31%'),(8,9,2.4,'CD45标记细胞','纯度92%');
INSERT INTO consumables VALUES (1,1,'喷金靶材','金靶','个',3,2680.00),(2,1,'导电胶','双面碳导电','轴',12,45.00),(3,2,'样品板','石英','片',40,120.00),(4,5,'核磁管','5mm','支',60,18.00),(5,5,'氘代氯仿','10g','瓶',8,320.00),(6,6,'色谱柱','C18','根',2,4650.00),(7,7,'校准件','3.5mm','套',4,1560.00),(8,8,'培养皿','60mm','盒',25,85.00);
INSERT INTO maintenance_records VALUES (1,1,'校准','2024-07-15',8600.00,'热电服务部'),(2,1,'维修','2025-09-03',12600.00,'电镜厂家售后'),(3,3,'校准','2024-05-28',5200.00,'英斯特朗中国'),(4,4,'维修','2025-02-11',28500.00,'德马吉售后'),(5,5,'校准','2025-04-22',15800.00,'布鲁克售后'),(6,6,'维修','2025-08-17',6800.00,'安捷伦工程师'),(7,7,'校准','2026-01-20',9600.00,'是德科技'),(8,3,'预防性维护','2022-10-12',3600.00,'实验室自检'),(9,8,'校准','2026-02-26',8200.00,'徕卡显微系统'),(10,2,'预防性维护','2023-12-05',4500.00,'理学电机');
