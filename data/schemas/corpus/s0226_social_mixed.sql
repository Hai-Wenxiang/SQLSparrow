-- SQLSparrow schema s0226 · 领域=社交 · naming=mixed · comments=no
-- 业务子域：宠物社群平台（圈子/帖子/线下活动/领养寄养/医疗疫苗/宠物相亲/走失互助）
-- >>> DDL
CREATE TABLE pet_owner (
    owner_id INTEGER PRIMARY KEY,
    "昵称" TEXT NOT NULL,
    "城市" TEXT NOT NULL,
    "注册日期" TEXT NOT NULL,
    "养宠年限" INTEGER NOT NULL,
    "信用分" REAL NOT NULL
);
CREATE TABLE pet (
    pet_id INTEGER PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "宠物名" TEXT NOT NULL,
    "物种" TEXT NOT NULL,
    "品种" TEXT NOT NULL,
    "性别" TEXT NOT NULL,
    "出生日期" TEXT NOT NULL,
    "绝育状态" TEXT NOT NULL,
    "体重" REAL NOT NULL
);
CREATE TABLE circle (
    circle_id INTEGER PRIMARY KEY,
    "圈子名称" TEXT NOT NULL,
    "城市" TEXT NOT NULL,
    "主题" TEXT NOT NULL,
    "成立日期" TEXT NOT NULL,
    "成员数" INTEGER NOT NULL,
    "圈子状态" TEXT NOT NULL
);
CREATE TABLE membership (
    member_id INTEGER PRIMARY KEY,
    circle_id INTEGER NOT NULL REFERENCES circle(circle_id),
    owner_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "加入日期" TEXT NOT NULL,
    "圈内身份" TEXT NOT NULL,
    "发帖数" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE post (
    post_id INTEGER PRIMARY KEY,
    circle_id INTEGER NOT NULL REFERENCES circle(circle_id),
    owner_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "标题" TEXT NOT NULL,
    "内容类型" TEXT NOT NULL,
    "发布日期" TEXT NOT NULL,
    "浏览量" INTEGER NOT NULL DEFAULT 0,
    "点赞数" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE comment (
    comment_id INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES post(post_id),
    owner_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "评论日期" TEXT NOT NULL,
    "评论内容" TEXT NOT NULL,
    "点赞数" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE meetup (
    meetup_id INTEGER PRIMARY KEY,
    circle_id INTEGER NOT NULL REFERENCES circle(circle_id),
    organizer_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "活动名称" TEXT NOT NULL,
    "活动日期" TEXT NOT NULL,
    "场地" TEXT NOT NULL,
    "报名费" REAL NOT NULL,
    "活动状态" TEXT NOT NULL
);
CREATE TABLE meetup_signup (
    signup_id INTEGER PRIMARY KEY,
    meetup_id INTEGER NOT NULL REFERENCES meetup(meetup_id),
    owner_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "报名日期" TEXT NOT NULL,
    "随行宠物数" INTEGER NOT NULL,
    "签到状态" TEXT NOT NULL
);
CREATE TABLE adoption (
    adoption_id INTEGER PRIMARY KEY,
    publisher_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    adopter_id INTEGER REFERENCES pet_owner(owner_id),
    "宠物描述" TEXT NOT NULL,
    "领养要求" TEXT NOT NULL,
    "发布日期" TEXT NOT NULL,
    "领养日期" TEXT,
    "回访次数" INTEGER NOT NULL DEFAULT 0,
    "领养状态" TEXT NOT NULL
);
CREATE TABLE foster (
    foster_id INTEGER PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id),
    host_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    "开始日期" TEXT NOT NULL,
    "结束日期" TEXT,
    "每日费用" REAL NOT NULL,
    "寄养状态" TEXT NOT NULL
);
CREATE TABLE clinic (
    clinic_id INTEGER PRIMARY KEY,
    "医院名称" TEXT NOT NULL,
    "城市" TEXT NOT NULL,
    "特色科室" TEXT NOT NULL,
    "评分" REAL NOT NULL
);
CREATE TABLE medical_record (
    record_id INTEGER PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id),
    clinic_id INTEGER NOT NULL REFERENCES clinic(clinic_id),
    "就诊日期" TEXT NOT NULL,
    "就诊类型" TEXT NOT NULL,
    "费用" REAL NOT NULL,
    "诊断摘要" TEXT NOT NULL,
    "复诊日期" TEXT
);
CREATE TABLE vaccine (
    vaccine_id INTEGER PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id),
    "疫苗类型" TEXT NOT NULL,
    "接种日期" TEXT NOT NULL,
    "有效期至" TEXT NOT NULL,
    "价格" REAL NOT NULL,
    "接种状态" TEXT NOT NULL
);
CREATE TABLE pet_match (
    match_id INTEGER PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id),
    target_pet_id INTEGER NOT NULL REFERENCES pet(pet_id),
    "发起日期" TEXT NOT NULL,
    "互动次数" INTEGER NOT NULL DEFAULT 0,
    "匹配状态" TEXT NOT NULL,
    "见面地点" TEXT NOT NULL
);
CREATE TABLE lost_found (
    lf_id INTEGER PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES pet_owner(owner_id),
    pet_id INTEGER REFERENCES pet(pet_id),
    "类型" TEXT NOT NULL,
    "发现地点" TEXT NOT NULL,
    "登记日期" TEXT NOT NULL,
    "悬赏金额" REAL NOT NULL DEFAULT 0,
    "状态" TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO pet_owner VALUES (1,'柴犬家长阿凯','杭州','2022-04-18',3,96.0),(2,'橘座大人','成都','2022-08-06',4,88.5),(3,'布偶姐姐琳达','上海','2023-01-30',3,92.0),(4,'边牧司令','北京','2023-05-21',2,85.0),(5,'仓鼠队长','南京','2023-11-12',2,80.5),(6,'柯基短腿星人','杭州','2024-03-09',2,90.0),(7,'流浪猫投喂者小艾','武汉','2024-07-16',1,75.0),(8,'雪纳瑞爸爸老唐','重庆','2024-12-25',1,87.0),(9,'鹦鹉学舌小赵','广州','2025-06-14',1,82.0),(10,'兔子洞Alice','深圳','2025-10-08',0,78.0);
INSERT INTO pet VALUES (1,1,'大黄','犬','柴犬','公','2022-03-14','已绝育',13.5),(2,1,'麻糬','犬','柴犬','母','2023-06-30','已绝育',10.2),(3,2,'橘座','猫','中华田园橘猫','公','2022-11-05','已绝育',6.8),(4,3,'雪宝','猫','布偶','母','2022-09-12','已绝育',4.5),(5,3,'年糕','猫','布偶','公','2024-04-02','未绝育',4.0),(6,4,'闪电','犬','边境牧羊犬','公','2022-05-25','已绝育',17.5),(7,5,'糯米','仓鼠','金丝熊','母','2025-02-10','不适用',0.15),(8,6,'短腿奥利奥','犬','柯基','公','2023-08-19','已绝育',12.8),(9,7,'煤球','猫','中华田园黑猫','母','2023-12-01','已绝育',3.6),(10,8,'小雪','犬','雪纳瑞','母','2022-07-07','已绝育',8.4),(11,9,'蓝莓','鸟','虎皮鹦鹉','公','2024-10-22','不适用',0.05),(12,10,'豆包','兔','垂耳兔','母','2025-05-15','未绝育',2.1);
INSERT INTO circle VALUES (1,'杭州柴犬互助会','杭州','犬种交流','2022-05-20',2600,'活跃'),(2,'布偶猫之家','上海','猫种交流','2022-10-15',4200,'活跃'),(3,'城市流浪猫救助站','武汉','公益救助','2023-03-08',8800,'活跃'),(4,'周末遛狗团','北京','线下活动','2023-09-01',1500,'静默'),(5,'异宠玩家俱乐部','南京','异宠交流','2024-06-18',980,'已解散');
INSERT INTO membership VALUES (1,1,1,'2022-06-01','圈主',180),(2,1,6,'2024-04-12','管理员',95),(3,2,3,'2022-11-01','圈主',240),(4,2,2,'2023-02-14','普通成员',12),(5,3,7,'2024-08-02','圈主',310),(6,3,5,'2024-09-20','普通成员',8),(7,4,4,'2023-10-05','管理员',66),(8,4,2,'2023-11-11','普通成员',5),(9,5,5,'2024-07-01','普通成员',3),(10,5,9,'2025-07-20','普通成员',2);
INSERT INTO post VALUES (1,1,1,'柴犬换毛季掉毛自救指南','图文','2025-03-12',8500,412),(2,1,6,'奥利奥的第一次泳池派对','视频','2025-07-20',12000,866),(3,2,3,'布偶猫爆毛喂养经验谈','图文','2024-11-05',15600,1023),(4,2,2,'橘猫减肥失败实录第N弹','图文','2025-05-30',6800,354),(5,3,7,'江滩TNR行动招募志愿者','求助','2025-10-11',4300,208),(6,3,7,'煤球领养成功回访帖','领养启事','2026-01-08',5200,301),(7,3,5,'捡到受伤幼猫求助协议医院','求助','2026-03-15',2100,96),(8,4,4,'周六清晨奥森遛狗召集','图文','2025-04-18',1900,88),(9,4,2,'遛狗团春秋季合影','视频','2025-10-02',2400,130),(10,5,5,'金丝熊垫料选购避坑','图文','2024-08-25',3100,142),(11,5,9,'虎皮鹦鹉学说话训练日记','视频','2025-12-19',5600,277),(12,1,1,'大黄七岁生日全家福','图文','2026-02-14',3400,190),(13,2,3,'年糕绝育手术前后对比','图文','2026-04-06',7100,388),(14,3,7,'冬季投喂点地图更新','图文','2024-12-05',2600,117);
INSERT INTO comment VALUES (1,1,6,'鱼油真的有用，亲测有效','2025-03-13',45),(2,2,1,'下次派对带大黄一起！','2025-07-21',23),(3,3,2,'收藏了，橘座也该控制体重','2024-11-06',18),(4,4,4,'减肥失败+1，同款橘猪','2025-05-31',31),(5,5,5,'报名周六的TNR行动','2025-10-12',12),(6,6,3,'煤球气色好多了，恭喜','2026-01-09',27),(7,7,7,'已送到协议医院，谢谢大家','2026-03-16',19),(8,8,2,'带橘座凑热闹','2025-04-19',8),(9,10,5,'垫料推荐很实用','2024-08-26',15),(10,11,10,'蓝莓什么时候开始学？','2025-12-20',11),(11,12,6,'生日快乐大黄！','2026-02-15',22),(12,13,4,'手术恢复得真快','2026-04-07',14);
INSERT INTO meetup VALUES (1,1,1,'西湖草坪柴犬见面会','2025-04-13','太子湾公园大草坪',30.00,'已举办'),(2,1,6,'良渚文化村宠物友好市集','2025-11-08','良渚文化艺术中心',45.00,'已举办'),(3,1,1,'春季柴犬赛跑趣味赛','2026-03-21','湘湖三期草坪',50.00,'已满员'),(4,2,3,'布偶猫品鉴交流会','2025-06-14','上海宠博会N5馆',80.00,'已举办'),(5,3,7,'江滩流浪猫TNR志愿行动','2025-10-18','汉口江滩三期',0.00,'已举办'),(6,4,4,'奥森晨间遛狗第50期','2026-05-10','奥林匹克森林公园',20.00,'已取消');
INSERT INTO meetup_signup VALUES (1,1,1,'2025-03-20',2,'已签到'),(2,1,6,'2025-03-25',1,'已签到'),(3,1,2,'2025-04-01',1,'请假'),(4,2,6,'2025-10-15',1,'已签到'),(5,2,1,'2025-10-20',2,'已签到'),(6,3,6,'2026-02-10',1,'已签到'),(7,3,1,'2026-02-18',2,'待签到'),(8,4,3,'2025-05-20',1,'已签到'),(9,5,7,'2025-10-12',0,'已签到'),(10,6,4,'2026-04-11',1,'待签到');
INSERT INTO adoption VALUES (1,7,5,'两个月狸花幼猫，已驱虫','限武汉本地，科学喂养','2025-08-01','2025-08-20',2,'已领养'),(2,7,NULL,'三个月三花猫待领养','有独立住房，同意回访','2026-02-05',NULL,0,'待领养'),(3,7,8,'黑猫煤球，两岁温顺','签领养协议，定期反馈','2025-12-10','2026-01-06',1,'已领养'),(4,3,NULL,'一岁金渐层寻新家','限上海，有养猫经验','2026-04-22',NULL,0,'审核中'),(5,7,NULL,'哺乳期母猫及四只幼崽','整窝领养，不拆分','2025-05-16',NULL,0,'已下架'),(6,4,NULL,'边牧幼犬寻有经验家庭','每天运动两小时以上','2026-05-28',NULL,0,'待领养'),(7,1,7,'柴犬麻糬的两只幼犬','限杭州，白天有人在家','2023-07-11','2023-08-02',3,'已领养');
INSERT INTO foster VALUES (1,1,8,'2026-01-20','2026-02-02',80.00,'已完成'),(2,3,3,'2026-05-01','2026-05-09',60.00,'已完成'),(3,4,10,'2026-06-10','2026-06-20',70.00,'进行中'),(4,9,3,'2026-04-15','2026-04-25',55.00,'已完成'),(5,12,5,'2026-06-12','2026-06-19',45.00,'已取消'),(6,8,4,'2026-06-15','2026-06-22',65.00,'纠纷中');
INSERT INTO clinic VALUES (1,'杭州联合动物医院','杭州','内科',4.8),(2,'上海安安宠医静安店','上海','外科',4.6),(3,'武汉瑞派宠物医院','武汉','猫科',4.7),(4,'北京芭比堂动物医院','北京','骨科',4.5),(5,'南京农业大学教学动物医院','南京','异宠科',4.9);
INSERT INTO medical_record VALUES (1,1,1,'2025-04-02','体检',380.00,'各项指标正常',NULL),(2,3,2,'2025-06-11','绝育手术',1280.00,'手术顺利',NULL),(3,5,2,'2026-04-04','绝育手术',1350.00,'术后恢复良好',NULL),(4,9,3,'2025-12-08','皮肤病',260.00,'真菌感染，药浴治疗',NULL),(5,6,4,'2026-02-19','急诊',860.00,'运动扭伤前腿，静养',NULL),(6,2,1,'2026-03-10','疫苗',120.00,'接种狂犬疫苗加强',NULL),(7,10,1,'2025-09-21','皮肤病',310.00,'过敏性皮炎，换低敏粮',NULL),(8,12,5,'2026-05-06','体检',180.00,'牙齿过长，磨牙处理','2026-08-06'),(9,4,2,'2026-05-15','体检',420.00,'轻度脂肪肝，控制饮食','2026-08-15'),(10,7,5,'2026-01-12','急诊',150.00,'颊囊卡食处理',NULL);
INSERT INTO vaccine VALUES (1,1,'狂犬','2025-03-05','2026-03-05',80.00,'待加强'),(2,2,'狂犬','2025-11-10','2026-11-10',80.00,'有效'),(3,2,'犬四联','2025-11-08','2026-11-08',160.00,'有效'),(4,6,'狂犬','2025-12-20','2026-12-20',80.00,'有效'),(5,8,'犬四联','2025-12-18','2026-12-18',160.00,'有效'),(6,3,'猫三联','2024-10-02','2025-10-02',150.00,'已过期'),(7,4,'猫三联','2025-10-15','2026-10-15',150.00,'有效'),(8,9,'狂犬','2025-04-18','2026-04-18',80.00,'待加强'),(9,11,'多联灭活疫苗','2025-08-08','2026-08-08',60.00,'有效'),(10,12,'兔瘟疫苗','2025-06-20','2026-06-20',45.00,'有效');
INSERT INTO pet_match VALUES (1,1,8,'2026-02-16',5,'已匹配','太子湾公园宠物区'),(2,2,10,'2026-03-01',2,'已婉拒','视频连线'),(3,8,1,'2026-02-20',5,'已匹配','良渚文化村宠物公园'),(4,6,10,'2026-04-12',1,'待回应','视频连线'),(5,9,12,'2026-05-06',3,'已取消','视频连线'),(6,5,7,'2026-05-20',0,'待回应','视频连线');
INSERT INTO lost_found VALUES (1,4,6,'走失','海淀区清河附近','2025-08-14',500.00,'已找回'),(2,9,11,'走失','天河区体育西小区','2026-04-02',200.00,'寻找中'),(3,7,NULL,'捡到','武昌区积玉桥','2025-12-20',0.00,'已关闭'),(4,6,8,'走失','余杭区未来科技城','2026-01-25',300.00,'已找回'),(5,10,12,'走失','南山区蛇口街心公园','2025-11-03',150.00,'已找回'),(6,2,NULL,'捡到','锦江区东湖公园','2026-05-18',0.00,'寻找中');
