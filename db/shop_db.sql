-- ============================================================
-- 小型店铺收支记账与库存管理系统  数据库初始化脚本
-- 数据库：shop_db   字符集：utf8mb4
-- ============================================================
DROP DATABASE IF EXISTS shop_db;
CREATE DATABASE shop_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE shop_db;

-- ------------------------------------------------------------
-- 1. 系统用户表
-- ------------------------------------------------------------
CREATE TABLE sys_user (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    username    VARCHAR(50)  NOT NULL UNIQUE COMMENT '登录账号',
    password    VARCHAR(100) NOT NULL COMMENT '登录密码',
    real_name   VARCHAR(50)  COMMENT '真实姓名',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP
) COMMENT '系统用户';

-- ------------------------------------------------------------
-- 2. 商品分类表
-- ------------------------------------------------------------
CREATE TABLE goods_category (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(50) NOT NULL COMMENT '分类名称',
    remark      VARCHAR(200) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP
) COMMENT '商品分类';

-- ------------------------------------------------------------
-- 3. 供应商表
-- ------------------------------------------------------------
CREATE TABLE supplier (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL COMMENT '供应商名称',
    contact     VARCHAR(50)  COMMENT '联系人',
    phone       VARCHAR(30)  COMMENT '联系电话',
    address     VARCHAR(200) COMMENT '地址',
    remark      VARCHAR(200) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP
) COMMENT '供应商';

-- ------------------------------------------------------------
-- 4. 商品档案表
-- ------------------------------------------------------------
CREATE TABLE goods (
    id             INT PRIMARY KEY AUTO_INCREMENT,
    name           VARCHAR(100) NOT NULL COMMENT '商品名称',
    category_id    INT COMMENT '所属分类',
    spec           VARCHAR(100) COMMENT '规格',
    purchase_price DECIMAL(10,2) DEFAULT 0 COMMENT '进价',
    sale_price     DECIMAL(10,2) DEFAULT 0 COMMENT '售价',
    stock          INT DEFAULT 0 COMMENT '当前库存',
    warn_stock     INT DEFAULT 0 COMMENT '库存预警值',
    create_time    DATETIME DEFAULT CURRENT_TIMESTAMP
) COMMENT '商品档案';

-- ------------------------------------------------------------
-- 5. 入库主单
-- ------------------------------------------------------------
CREATE TABLE stock_in (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    in_no        VARCHAR(40) NOT NULL UNIQUE COMMENT '入库单号',
    supplier_id  INT COMMENT '供应商',
    in_time      DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
    total_amount DECIMAL(12,2) DEFAULT 0 COMMENT '入库总金额',
    remark       VARCHAR(200) COMMENT '备注'
) COMMENT '采购入库主单';

-- ------------------------------------------------------------
-- 6. 入库明细
-- ------------------------------------------------------------
CREATE TABLE stock_in_item (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    stock_in_id INT NOT NULL COMMENT '入库主单id',
    goods_id    INT NOT NULL COMMENT '商品id',
    quantity    INT NOT NULL COMMENT '数量',
    price       DECIMAL(10,2) NOT NULL COMMENT '单价',
    amount      DECIMAL(12,2) NOT NULL COMMENT '小计'
) COMMENT '采购入库明细';

-- ------------------------------------------------------------
-- 7. 出库主单
-- ------------------------------------------------------------
CREATE TABLE stock_out (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    out_no       VARCHAR(40) NOT NULL UNIQUE COMMENT '出库单号',
    out_type     VARCHAR(20) NOT NULL COMMENT '出库类型：销售出库/报损出库',
    out_time     DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '出库时间',
    total_amount DECIMAL(12,2) DEFAULT 0 COMMENT '出库总金额',
    remark       VARCHAR(200) COMMENT '备注'
) COMMENT '出库主单';

-- ------------------------------------------------------------
-- 8. 出库明细
-- ------------------------------------------------------------
CREATE TABLE stock_out_item (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    stock_out_id INT NOT NULL COMMENT '出库主单id',
    goods_id     INT NOT NULL COMMENT '商品id',
    quantity     INT NOT NULL COMMENT '数量',
    price        DECIMAL(10,2) NOT NULL COMMENT '单价',
    amount       DECIMAL(12,2) NOT NULL COMMENT '小计'
) COMMENT '出库明细';

-- ------------------------------------------------------------
-- 9. 收支流水表
-- ------------------------------------------------------------
CREATE TABLE finance (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    type        VARCHAR(10) NOT NULL COMMENT '收支类型：收入/支出',
    amount      DECIMAL(12,2) NOT NULL COMMENT '金额',
    source      VARCHAR(10) NOT NULL COMMENT '来源：自动/手动',
    biz_type    VARCHAR(30) COMMENT '业务类型：销售出库/采购入库/房租/水电/其他',
    ref_id      INT COMMENT '关联单据id',
    remark      VARCHAR(200) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '发生时间'
) COMMENT '收支流水';

-- ============================================================
-- 初始数据
-- ============================================================
-- 默认演示账号 admin / 123456（密码明文存储仅用于课程演示环境，生产环境应改为哈希存储）
INSERT INTO sys_user (username, password, real_name) VALUES
('admin', '123456', '系统管理员');

INSERT INTO goods_category (name, remark) VALUES
('饮料', '各类瓶装、罐装饮品'),
('零食', '休闲食品'),
('日用品', '生活日用品'),
('粮油', '米面粮油');

INSERT INTO supplier (name, contact, phone, address, remark) VALUES
('康师傅本地经销商', '王经理', '13800000001', '城东食品批发市场A区', '饮料、方便面'),
('旺旺食品商行',     '李老板', '13800000002', '城西副食批发城2栋', '休闲零食'),
('洁美日化用品店',   '张女士', '13800000003', '城南日化街18号',   '洗护日用品');

INSERT INTO goods (name, category_id, spec, purchase_price, sale_price, stock, warn_stock) VALUES
('农夫山泉矿泉水', 1, '550ml/瓶',  1.00,  2.00, 60, 20),
('可口可乐',       1, '500ml/瓶',  2.50,  3.50, 15, 20),
('康师傅红烧牛肉面', 2, '桶装',     3.50,  5.00, 30, 10),
('乐事薯片',       2, '70g/袋',   4.00,  6.00,  8, 15),
('立白洗衣液',     3, '2kg/瓶',  18.00, 25.00, 12,  5),
('金龙鱼大米',     4, '5kg/袋',  28.00, 39.00,  6, 10);

-- 一张示例采购入库单（同时生成支出流水）
INSERT INTO stock_in (in_no, supplier_id, in_time, total_amount, remark) VALUES
('RK202601010001', 1, DATE_SUB(NOW(), INTERVAL 5 DAY), 135.00, '期初备货');

INSERT INTO stock_in_item (stock_in_id, goods_id, quantity, price, amount) VALUES
(1, 1, 60, 1.00, 60.00),
(1, 2, 30, 2.50, 75.00);

INSERT INTO finance (type, amount, source, biz_type, ref_id, remark, create_time) VALUES
('支出', 135.00, '自动', '采购入库', 1, '入库单 RK202601010001 自动生成', DATE_SUB(NOW(), INTERVAL 5 DAY));

-- 一张示例销售出库单（同时生成收入流水）
INSERT INTO stock_out (out_no, out_type, out_time, total_amount, remark) VALUES
('CK202601020001', '销售出库', DATE_SUB(NOW(), INTERVAL 3 DAY), 34.00, '日常零售');

INSERT INTO stock_out_item (stock_out_id, goods_id, quantity, price, amount) VALUES
(1, 1, 10, 2.00, 20.00),
(1, 2, 4, 3.50, 14.00);

INSERT INTO finance (type, amount, source, biz_type, ref_id, remark, create_time) VALUES
('收入', 34.00, '自动', '销售出库', 1, '出库单 CK202601020001 自动生成', DATE_SUB(NOW(), INTERVAL 3 DAY));

-- 手动收支示例
INSERT INTO finance (type, amount, source, biz_type, remark, create_time) VALUES
('支出', 1200.00, '手动', '房租', '本月店铺房租', DATE_SUB(NOW(), INTERVAL 2 DAY)),
('支出',  260.00, '手动', '水电', '本月水电费',   DATE_SUB(NOW(), INTERVAL 1 DAY));
