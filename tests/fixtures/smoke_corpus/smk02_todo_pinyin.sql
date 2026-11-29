-- SQLSparrow smoke fixture smk02 · 领域=待办清单 · naming=pinyin · comments=no
-- 用途：train/sft.py 冒烟训练（--data tests/fixtures/smoke_train.jsonl），非真实语料
-- >>> DDL
CREATE TABLE user_account (
    id INTEGER PRIMARY KEY,
    username TEXT NOT NULL,
    dept TEXT NOT NULL          -- 部门
);
CREATE TABLE todo_item (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    status TEXT NOT NULL,       -- todo/doing/done
    priority INTEGER NOT NULL,  -- 1-5，5 最高
    due_date TEXT,              -- YYYY-MM-DD，可为空
    owner_id INTEGER NOT NULL REFERENCES user_account(id)
);
-- >>> SEEDS
INSERT INTO user_account VALUES (1, 'zhangsan', '研发部'), (2, 'lisi', '销售部'), (3, 'wangwu', '研发部'), (4, 'zhaoliu', '人事部');
INSERT INTO todo_item VALUES (1, '核对季度报表', 'done', 3, '2025-05-30', 1), (2, '联系供应商报价', 'todo', 4, '2025-07-15', 2), (3, '修复登录超时', 'doing', 5, '2025-07-01', 1), (4, '整理新人手册', 'todo', 2, NULL, 4), (5, '更新产品页面', 'todo', 3, '2025-08-10', 3), (6, '季度预算复核', 'done', 5, '2025-06-20', 3), (7, '回复客户邮件', 'doing', 1, NULL, 2), (8, '代码评审', 'todo', 4, '2025-07-22', 1), (9, '会议室预约', 'done', 1, '2025-05-01', 1), (10, '数据备份演练', 'todo', 3, '2025-09-01', 3);
