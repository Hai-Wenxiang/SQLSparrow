-- SQLSparrow schema s0084 · 领域=物流 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "网点表" (
    "site_id" INTEGER PRIMARY KEY,
    "site_name" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "site_type" TEXT NOT NULL,
    "open_date" TEXT NOT NULL,
    "staff_count" INTEGER NOT NULL
);

CREATE TABLE "客户表" (
    "customer_id" INTEGER PRIMARY KEY,
    "customer_name" TEXT NOT NULL,
    "customer_type" TEXT NOT NULL,
    "contact_phone" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "credit_rating" INTEGER NOT NULL
);

CREATE TABLE "车辆表" (
    "vehicle_id" INTEGER PRIMARY KEY,
    "plate_no" TEXT NOT NULL,
    "vehicle_type" TEXT NOT NULL,
    "load_kg" INTEGER NOT NULL,
    "driver_name" TEXT NOT NULL,
    "driver_phone" TEXT NOT NULL,
    "belong_site_id" INTEGER NOT NULL REFERENCES "网点表"("site_id")
);

CREATE TABLE "仓库表" (
    "warehouse_id" INTEGER PRIMARY KEY,
    "warehouse_name" TEXT NOT NULL,
    "site_id" INTEGER NOT NULL REFERENCES "网点表"("site_id"),
    "area_m2" INTEGER NOT NULL,
    "warehouse_type" TEXT NOT NULL
);

CREATE TABLE "运单表" (
    "waybill_id" INTEGER PRIMARY KEY,
    "waybill_no" TEXT NOT NULL,
    "customer_id" INTEGER NOT NULL REFERENCES "客户表"("customer_id"),
    "from_city" TEXT NOT NULL,
    "to_city" TEXT NOT NULL,
    "goods_name" TEXT NOT NULL,
    "weight_kg" REAL NOT NULL,
    "freight" REAL NOT NULL,
    "created_at" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "vehicle_id" INTEGER REFERENCES "车辆表"("vehicle_id")
);

CREATE TABLE "派送记录表" (
    "delivery_id" INTEGER PRIMARY KEY,
    "waybill_id" INTEGER NOT NULL REFERENCES "运单表"("waybill_id"),
    "courier_name" TEXT NOT NULL,
    "delivered_at" TEXT NOT NULL,
    "signed_by" TEXT NOT NULL,
    "is_signed" INTEGER NOT NULL,
    "delivery_fee" REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO "网点表" VALUES
(1, '杭州转运中心', '杭州', '转运中心', '2022-04-12', 86),
(2, '上海青浦营业部', '上海', '营业部', '2022-08-25', 34),
(3, '南京江宁营业部', '南京', '营业部', '2022-03-17', 28),
(4, '广州白云转运中心', '广州', '转运中心', '2022-11-06', 102),
(5, '成都双流营业部', '成都', '营业部', '2022-05-30', 31),
(6, '武汉汉阳营业部', '武汉', '营业部', '2023-09-14', 25);

INSERT INTO "客户表" VALUES
(1, '杭州锦华食品有限公司', '企业', '0571-86021247', '杭州', 4),
(2, '苏州美伦家居有限公司', '企业', '0512-67258390', '苏州', 3),
(3, '宁波海通五金制品厂', '企业', '0574-87529163', '宁波', 4),
(4, '刘芳', '个人', '15868102234', '杭州', 5),
(5, '合肥星光电器有限公司', '企业', '0551-65372849', '合肥', 2),
(6, '王强', '个人', '13957112568', '上海', 5),
(7, '武汉云仓商贸有限公司', '企业', '027-84612937', '武汉', 4),
(8, '陈丽娟', '个人', '18668103472', '南京', 3);

INSERT INTO "车辆表" VALUES
(1, '浙A·5T821', '厢式货车', 8000, '许志刚', '13805711223', 1),
(2, '浙A·8K463', '冷藏车', 5000, '郭建平', '13905715874', 1),
(3, '沪B·6D985', '厢式货车', 12000, '袁国栋', '13701698452', 2),
(4, '苏A·3F726', '高栏货车', 10000, '秦卫东', '13605153907', 3),
(5, '粤B·9H532', '集装箱车', 20000, '赖文斌', '13510687249', 4),
(6, '川A·2M817', '厢式货车', 8000, '邓伟', '13880415638', 5);

INSERT INTO "仓库表" VALUES
(1, '杭州中心仓A区', 1, 4500, '普通仓'),
(2, '杭州冷链仓', 1, 1800, '冷藏仓'),
(3, '广州保税仓', 4, 6200, '保税仓'),
(4, '成都中心仓', 5, 3000, '普通仓'),
(5, '武汉中心仓', 6, 2600, '普通仓');

INSERT INTO "运单表" VALUES
(1, 'HY2022031500362', 1, '杭州', '南京', '休闲食品', 1250.50, 1650.00, '2022-03-15', '已签收', 1),
(2, 'HY2022062201187', 2, '苏州', '广州', '实木家具', 3480.00, 4200.00, '2022-06-22', '已签收', 4),
(3, 'HY2022110802465', 3, '宁波', '成都', '五金工具', 860.00, 1100.00, '2022-11-08', '已签收', 6),
(4, 'HY2023041703321', 4, '杭州', '武汉', '生鲜水果', 420.00, 780.00, '2023-04-17', '已签收', 2),
(5, 'HY2023092504789', 5, '合肥', '上海', '小家电', 1560.00, 1380.00, '2023-09-25', '已签收', 3),
(6, 'HY2024011205634', 2, '苏州', '成都', '卫浴洁具', 2150.00, 2450.00, '2024-01-12', '已签收', 6),
(7, 'HY2024060306128', 7, '武汉', '杭州', '日用百货', 980.00, 860.00, '2024-06-03', '已签收', 1),
(8, 'HY2024112007453', 8, '南京', '广州', '服装鞋帽', 310.00, 520.00, '2024-11-20', '已签收', 5),
(9, 'HY2025031508216', 1, '杭州', '上海', '休闲食品', 760.00, 620.00, '2025-03-15', '已签收', 3),
(10, 'HY2025080909347', 6, '上海', '成都', '个人行李', 45.00, 120.00, '2025-08-09', '已签收', 6),
(11, 'HY2026011401029', 5, '合肥', '广州', '小家电', 1830.00, 1980.00, '2026-01-14', '已签收', 5),
(12, 'HY2026052102084', 7, '武汉', '南京', '日用百货', 1120.00, 940.00, '2026-05-21', '已签收', 4),
(13, 'HY2026111003167', 3, '宁波', '武汉', '五金工具', 540.00, 680.00, '2026-11-10', '派送中', 4),
(14, 'HY2026111203915', 4, '杭州', '广州', '生鲜水果', 680.00, 1150.00, '2026-11-12', '运输中', 2);

INSERT INTO "派送记录表" VALUES
(1, 1, '沈晓峰', '2022-03-17', '李建国', 1, 45.00),
(2, 2, '何俊伟', '2022-06-25', '黄志强', 1, 120.00),
(3, 3, '罗永康', '2022-11-11', '张明', 1, 38.00),
(4, 4, '邵伟杰', '2023-04-19', '陈国华', 1, 42.00),
(5, 5, '翟晓东', '2023-09-27', '周丽萍', 1, 55.00),
(6, 6, '冯凯', '2024-01-15', '刘德才', 1, 88.00),
(7, 7, '沈晓峰', '2024-06-05', '吴敏', 1, 40.00),
(8, 8, '翟晓东', '2024-11-23', '徐海涛', 1, 36.00),
(9, 9, '何俊伟', '2025-03-17', '王芳', 1, 30.00),
(10, 10, '罗永康', '2025-08-11', '刘芳', 1, 15.00),
(11, 11, '冯凯', '2026-01-16', '林伟强', 1, 92.00),
(12, 12, '邵伟杰', '2026-05-23', '菜鸟驿站（南京仙林店）', 0, 42.00);
