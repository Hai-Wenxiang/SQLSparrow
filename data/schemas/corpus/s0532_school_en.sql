-- SQLSparrow schema s0532 · 领域=教务 · naming=en · comments=no
-- 子域=高校慕课在线平台（课程章节/选课进度/作业提交/讨论区/结课证书）
-- >>> DDL
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    major TEXT NOT NULL,
    grade_year INTEGER NOT NULL,
    city TEXT NOT NULL,
    signup_date TEXT NOT NULL
);
CREATE TABLE instructors (
    instructor_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    university TEXT NOT NULL,
    field TEXT NOT NULL,
    rating REAL NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    instructor_id INTEGER NOT NULL REFERENCES instructors(instructor_id),
    category TEXT NOT NULL,
    level TEXT NOT NULL,
    price REAL NOT NULL,
    publish_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE chapters (
    chapter_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    chapter_no INTEGER NOT NULL,
    title TEXT NOT NULL,
    duration_min INTEGER NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    enroll_date TEXT NOT NULL,
    status TEXT NOT NULL,
    progress_pct REAL NOT NULL
);
CREATE TABLE watch_records (
    record_id INTEGER PRIMARY KEY,
    enroll_id INTEGER NOT NULL REFERENCES enrollments(enroll_id),
    watch_date TEXT NOT NULL,
    minutes REAL NOT NULL,
    device TEXT NOT NULL
);
CREATE TABLE assignments (
    assignment_id INTEGER PRIMARY KEY,
    chapter_id INTEGER NOT NULL REFERENCES chapters(chapter_id),
    title TEXT NOT NULL,
    full_score INTEGER NOT NULL,
    due_date TEXT NOT NULL
);
CREATE TABLE submissions (
    sub_id INTEGER PRIMARY KEY,
    assignment_id INTEGER NOT NULL REFERENCES assignments(assignment_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    submit_date TEXT NOT NULL,
    score INTEGER,
    status TEXT NOT NULL
);
CREATE TABLE discussion_threads (
    thread_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    title TEXT NOT NULL,
    post_date TEXT NOT NULL,
    reply_count INTEGER NOT NULL,
    like_count INTEGER NOT NULL
);
CREATE TABLE discussion_posts (
    post_id INTEGER PRIMARY KEY,
    thread_id INTEGER NOT NULL REFERENCES discussion_threads(thread_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    content TEXT NOT NULL,
    post_date TEXT NOT NULL,
    like_count INTEGER NOT NULL
);
CREATE TABLE certificates (
    cert_id INTEGER PRIMARY KEY,
    enroll_id INTEGER NOT NULL REFERENCES enrollments(enroll_id),
    issue_date TEXT NOT NULL,
    grade TEXT NOT NULL,
    final_score REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO students VALUES (1,'程一诺','男','计算机科学',2022,'杭州','2022-09-01'),(2,'方雨桐','女','数据科学',2022,'苏州','2022-09-03'),(3,'郭子豪','男','机械工程',2023,'南京','2023-03-02'),(4,'韩梦琪','女','英语',2023,'合肥','2023-09-04'),(5,'何俊杰','男','计算机科学',2021,'上海','2022-02-15'),(6,'蒋依琳','女','金融学',2022,'杭州','2022-09-05'),(7,'孔祥宇','男','自动化',2023,'武汉','2023-04-18'),(8,'李思颖','女','心理学',2024,'成都','2024-03-06'),(9,'刘子墨','男','软件工程',2024,'西安','2024-09-08'),(10,'马嘉懿','女','临床医学',2023,'长沙','2023-10-11'),(11,'彭皓轩','男','计算机科学',2025,'深圳','2025-03-10'),(12,'秦语汐','女','视觉设计',2025,'广州','2025-09-14');
INSERT INTO instructors VALUES (1,'穆正清','教授','浙江大学','机器学习',4.9),(2,'岑允初','副教授','东南大学','嵌入式系统',4.6),(3,'殷若冲','讲师','南京大学','统计学',4.3),(4,'阮明霄','企业导师','华为技术有限公司','软件工程',4.8),(5,'狄善纯','教授','复旦大学','认知心理学',4.7),(6,'宦砚舟','副教授','中国美术学院','交互设计',4.5);
INSERT INTO courses VALUES (1,'Python数据分析实战',1,'编程语言','入门',299.00,'2022-03-15','上线'),(2,'机器学习基础二十讲',1,'人工智能','进阶',499.00,'2022-10-08','上线'),(3,'嵌入式开发从零到一',2,'硬件开发','入门',199.00,'2023-04-20','更新中'),(4,'统计思维与数据可视化',3,'数据科学','进阶',399.00,'2023-09-12','上线'),(5,'大厂工程化编程实践',4,'软件工程','高阶',899.00,'2024-03-01','上线'),(6,'认知心理学与用户体验',5,'心理学','入门',199.00,'2024-09-23','上线'),(7,'交互设计工作坊',6,'设计创意','进阶',599.00,'2025-03-18','更新中'),(8,'深度学习进阶:视觉方向',1,'人工智能','高阶',699.00,'2025-10-15','下架');
INSERT INTO chapters VALUES (1,1,1,'环境搭建与数据类型',42),(2,1,2,'Pandas数据清洗',55),(3,1,3,'Matplotlib图表绘制',48),(4,1,4,'案例:电商销售分析',63),(5,2,1,'线性回归与梯度下降',58),(6,2,2,'决策树与随机森林',66),(7,2,3,'模型评估与调参',71),(8,3,1,'GPIO与外设基础',45),(9,3,2,'中断与定时器',52),(10,3,3,'案例:智能温控',60),(11,4,1,'统计分布直觉',39),(12,4,2,'假设检验实战',57),(13,4,3,'可视化美学',44),(14,5,1,'微服务拆分原则',74),(15,5,2,'CI/CD流水线搭建',81),(16,6,1,'注意力与记忆模型',46),(17,6,2,'问卷设计与访谈',53),(18,7,1,'设计走查方法',38),(19,7,2,'原型可用性测试',59),(20,8,1,'卷积网络调优专题',88);
INSERT INTO enrollments VALUES (1,1,1,'2022-05-10','已完成',100.0),(2,1,2,'2022-11-20','已完成',100.0),(3,2,1,'2023-01-15','已完成',100.0),(4,2,4,'2023-10-02','学习中',62.5),(5,3,3,'2023-05-21','已完成',100.0),(6,3,5,'2024-04-11','学习中',45.0),(7,4,6,'2024-10-15','学习中',30.0),(8,5,2,'2023-03-18','已完成',100.0),(9,5,5,'2024-03-20','已完成',100.0),(10,5,8,'2025-11-01','学习中',15.5),(11,6,1,'2023-04-22','已退课',8.0),(12,6,4,'2024-02-28','已完成',100.0),(13,7,3,'2023-06-30','学习中',78.5),(14,8,6,'2024-11-05','已完成',100.0),(15,8,7,'2025-04-08','学习中',52.0),(16,9,5,'2024-10-01','学习中',24.0),(17,10,4,'2024-01-17','已完成',100.0),(18,11,1,'2025-04-25','学习中',35.5),(19,11,8,'2025-11-03','搁置中',5.0),(20,12,7,'2025-10-12','学习中',20.0);
INSERT INTO watch_records VALUES (1,1,'2022-05-12',45.5,'电脑'),(2,1,'2022-05-15',52.0,'电脑'),(3,2,'2022-11-22',61.5,'平板'),(4,4,'2023-10-08',38.0,'手机'),(5,6,'2023-05-25',47.0,'电脑'),(6,6,'2024-04-13',30.5,'手机'),(7,8,'2023-03-20',59.0,'电脑'),(8,9,'2024-03-23',77.5,'电脑'),(9,10,'2025-11-02',22.0,'手机'),(10,13,'2023-07-01',50.0,'平板'),(11,13,'2024-01-12',53.5,'电脑'),(12,14,'2024-11-07',44.0,'手机'),(13,15,'2025-04-10',57.5,'电脑'),(14,16,'2024-10-05',35.0,'手机'),(15,17,'2024-01-20',55.5,'平板'),(16,18,'2025-04-28',41.0,'手机'),(17,20,'2025-10-15',18.5,'平板'),(18,3,'2023-02-10',43.0,'电脑'),(19,7,'2024-10-20',33.5,'手机'),(20,12,'2024-03-02',60.0,'电脑');
INSERT INTO assignments VALUES (1,1,'数据类型练习',100,'2022-05-30'),(2,2,'清洗泰坦尼克数据',100,'2022-06-20'),(3,5,'手写梯度下降',100,'2022-12-15'),(4,7,'鸢尾花调参实验',100,'2023-01-10'),(5,9,'定时器流水灯',100,'2023-07-05'),(6,12,'A/B检验设计',100,'2024-03-10'),(7,14,'订单服务拆分方案',100,'2024-06-01'),(8,15,'流水线配置作业',100,'2024-07-15'),(9,16,'注意力量表分析',100,'2025-01-20'),(10,17,'用户访谈提纲',100,'2025-02-25'),(11,19,'可用性测试报告',100,'2025-06-10'),(12,20,'分类网络对比实验',100,'2026-01-15');
INSERT INTO submissions VALUES (1,1,1,'2022-05-28',92,'已批改'),(2,2,1,'2022-06-18',85,'已批改'),(3,3,1,'2022-12-13',78,'已批改'),(4,3,5,'2022-12-14',95,'已批改'),(5,4,5,'2023-01-09',88,'已批改'),(6,5,3,'2023-07-04',90,'已批改'),(7,6,2,'2024-03-08',75,'已批改'),(8,6,10,'2024-03-09',82,'已批改'),(9,7,3,'2024-05-30',68,'已批改'),(10,7,5,'2024-05-31',91,'已批改'),(11,8,9,'2024-07-14',NULL,'待批改'),(12,9,8,'2025-01-19',87,'已批改'),(13,10,8,'2025-02-24',NULL,'待批改'),(14,11,12,'2025-06-08',80,'已批改'),(15,12,5,'2026-01-18',60,'逾期补交'),(16,12,11,'2026-01-12',89,'已批改');
INSERT INTO discussion_threads VALUES (1,1,1,'泰坦尼克数据怎么处理Cabin列','2022-05-16',12,35),(2,1,2,'Pandas内存占用优化技巧','2023-02-01',8,27),(3,2,5,'梯度下降不收敛排查思路','2023-03-25',15,66),(4,2,1,'随机森林OOB分数疑问','2022-12-05',6,19),(5,3,3,'串口调试总是乱码','2023-06-10',9,22),(6,4,6,'置信区间到底怎么读','2024-03-05',11,40),(7,4,10,'可视化配色踩坑分享','2024-02-18',7,31),(8,5,3,'拆分粒度过细的代价','2024-04-20',10,48),(9,5,9,'流水线缓存失效问题','2024-10-08',5,17),(10,6,4,'量表信效度入门求助','2024-11-10',8,26),(11,6,8,'访谈录音转写工具推荐','2024-12-02',13,52),(12,7,12,'原型工具选型对比','2025-10-20',6,21),(13,8,5,'视觉任务数据增广心得','2025-11-10',14,73),(14,1,2,'课程案例数据下载链接失效','2025-05-06',4,12);
INSERT INTO discussion_posts VALUES (1,1,1,'我先填了众数,后面发现按舱位分组更好','2022-05-16',5),(2,1,2,'试试按Embarked分组再插值','2022-05-17',8),(3,1,1,'再加一列缺失标记更稳','2022-05-18',2),(4,2,2,'to_parquet省了不少内存','2023-02-02',6),(5,3,1,'检查学习率是不是太大','2023-03-26',9),(6,3,5,'标准化之后收敛快多了','2023-03-27',7),(7,4,5,'OOB接近交叉验证就行','2022-12-06',4),(8,5,7,'波特率设置错了,已解决','2023-06-11',5),(9,6,10,'先看样本量,小于30用t分布','2024-03-06',10),(10,7,10,'我用了Morandi配色方案','2024-02-19',8),(11,8,5,'拆太细链路延迟翻倍','2024-04-21',6),(12,8,3,'网关聚合能缓解一些','2024-04-22',3),(13,9,9,'加了缓存版本号解决了','2024-10-09',4),(14,10,4,'推荐去看那篇信度系数入门','2024-11-11',6),(15,11,8,'转写工具我用的是讯飞','2024-12-03',5),(16,12,12,'Figma对新手更友好','2025-10-21',7),(17,13,11,'Mixup效果最稳','2025-11-11',11),(18,14,11,'换了镜像源好了','2025-05-07',2);
INSERT INTO certificates VALUES (1,1,'2022-08-20','良好',86.5),(2,2,'2023-02-28','优秀',94.0),(3,3,'2023-06-15','良好',83.0),(4,5,'2023-09-10','合格',72.5),(5,8,'2023-07-22','优秀',96.5),(6,9,'2024-08-30','良好',88.0),(7,12,'2024-09-25','合格',70.0),(8,14,'2025-02-14','优秀',92.5);
