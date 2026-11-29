-- SQLSparrow smoke fixture smk01 · 领域=便利店 · naming=cn · comments=no
-- 用途：train/sft.py 冒烟训练（--data tests/fixtures/smoke_train.jsonl），非真实语料
-- >>> DDL
CREATE TABLE "商品" (
    "商品编号" INTEGER PRIMARY KEY,
    "名称" TEXT NOT NULL,
    "类别" TEXT NOT NULL,        -- 饮料/零食/日用
    "售价" REAL NOT NULL
);
CREATE TABLE "门店" (
    "门店编号" INTEGER PRIMARY KEY,
    "城市" TEXT NOT NULL,
    "开业年份" INTEGER NOT NULL
);
CREATE TABLE "销售" (
    "流水号" INTEGER PRIMARY KEY,
    "商品编号" INTEGER NOT NULL REFERENCES "商品"("商品编号"),
    "门店编号" INTEGER NOT NULL REFERENCES "门店"("门店编号"),
    "销售日期" TEXT NOT NULL,    -- YYYY-MM-DD
    "件数" INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO "商品" VALUES (1, '可乐', '饮料', 3.5), (2, '薯片', '零食', 8.0), (3, '洗衣液', '日用', 39.9), (4, '绿茶', '饮料', 5.0), (5, '坚果', '零食', 25.5), (6, '纸巾', '日用', 12.0);
INSERT INTO "门店" VALUES (1, '杭州', 2018), (2, '上海', 2021), (3, '北京', 2023), (4, '广州', 2020);
INSERT INTO "销售" VALUES (1, 1, 1, '2025-03-14', 2), (2, 1, 1, '2025-06-01', 1), (3, 2, 2, '2023-11-20', 3), (4, 3, 2, '2025-06-15', 5), (5, 3, 3, '2025-01-10', 1), (6, 4, 1, '2025-06-30', 4), (7, 5, 2, '2025-05-05', 10), (8, 2, 3, '2024-08-09', 2), (9, 4, 4, '2025-02-02', 6), (10, 6, 4, '2024-12-25', 3), (11, 5, 1, '2025-04-18', 2), (12, 1, 3, '2025-06-12', 8);
