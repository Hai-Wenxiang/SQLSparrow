-- SQLSparrow 演示默认库：紧凑中文电商 schema（3 表 18 行种子）
-- 与语料库同约定：-- >>> DDL 之前/之间/之后的分段供 split_ddl 使用；
-- demo 专用库，不属于 train/val/bench 任何集合（防泄漏铁律天然满足）。
-- >>> DDL
CREATE TABLE "商品" (
  "商品ID" INTEGER PRIMARY KEY,
  "商品名称" TEXT NOT NULL,
  "类别" TEXT NOT NULL,
  "售价" REAL NOT NULL,
  "库存" INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE "客户" (
  "客户ID" INTEGER PRIMARY KEY,
  "姓名" TEXT NOT NULL,
  "城市" TEXT NOT NULL
);
CREATE TABLE "订单" (
  "订单ID" INTEGER PRIMARY KEY,
  "客户ID" INTEGER NOT NULL REFERENCES "客户"("客户ID"),
  "商品ID" INTEGER NOT NULL REFERENCES "商品"("商品ID"),
  "数量" INTEGER NOT NULL,
  "下单日期" TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "商品" ("商品ID","商品名称","类别","售价","库存") VALUES
  (1,'无线鼠标','外设',199.0,320),
  (2,'机械键盘','外设',399.0,150),
  (3,'显示器','电脑配件',899.0,80),
  (4,'固态硬盘','电脑配件',549.0,210),
  (5,'网卡','电脑配件',129.0,400),
  (6,'USB集线器','外设',89.0,260);
INSERT INTO "客户" ("客户ID","姓名","城市") VALUES
  (1,'王小明','杭州'),
  (2,'李华','上海'),
  (3,'张伟','北京'),
  (4,'赵敏','广州');
INSERT INTO "订单" ("订单ID","客户ID","商品ID","数量","下单日期") VALUES
  (1,1,2,1,'2026-11-01'),
  (2,1,3,2,'2026-11-03'),
  (3,2,1,3,'2026-11-05'),
  (4,3,4,1,'2026-11-08'),
  (5,4,6,2,'2026-11-10'),
  (6,2,5,1,'2026-11-12');
