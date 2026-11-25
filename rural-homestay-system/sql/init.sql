-- ====================================================================
-- 乡村民宿旅游信息管理系统 数据库初始化脚本
-- ====================================================================

DROP DATABASE IF EXISTS rural_homestay;
CREATE DATABASE rural_homestay DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE rural_homestay;

-- --------------------------------------------------------------------
-- 1. 角色表
-- --------------------------------------------------------------------
CREATE TABLE t_role (
  role_id      INT AUTO_INCREMENT PRIMARY KEY COMMENT '角色ID',
  role_name    VARCHAR(50)  NOT NULL COMMENT '角色名称',
  role_code    VARCHAR(50)  NOT NULL UNIQUE COMMENT '角色编码',
  description  VARCHAR(200) DEFAULT NULL COMMENT '描述',
  create_time  DATETIME     NOT NULL COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

INSERT INTO t_role (role_name, role_code, description, create_time) VALUES
('超级管理员', 'superadmin', '系统最高权限，可管理菜单',         '2024-10-01 10:12:33'),
('管理员',     'admin',      '后台综合管理员',                  '2024-10-05 14:20:11'),
('员工',       'staff',      '民宿员工，仅处理订单',            '2024-11-12 09:30:22'),
('游客',       'user',       '普通注册用户',                    '2024-11-18 16:45:08');

-- --------------------------------------------------------------------
-- 2. 菜单表
-- --------------------------------------------------------------------
CREATE TABLE t_menu (
  menu_id     INT AUTO_INCREMENT PRIMARY KEY COMMENT '菜单ID',
  parent_id   INT          NOT NULL DEFAULT 0 COMMENT '父级ID',
  menu_name   VARCHAR(50)  NOT NULL COMMENT '菜单名称',
  path        VARCHAR(100) DEFAULT NULL COMMENT '前端路径',
  icon        VARCHAR(50)  DEFAULT NULL COMMENT '图标',
  sort        INT          NOT NULL DEFAULT 0 COMMENT '排序',
  hidden      TINYINT      NOT NULL DEFAULT 0 COMMENT '是否在侧边栏隐藏：0否 1是',
  type        VARCHAR(20)  NOT NULL DEFAULT 'menu' COMMENT '类型 menu/button'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

INSERT INTO t_menu (menu_id, parent_id, menu_name, path, icon, sort, hidden) VALUES
(1,  0, '工作台',     'index.html',     'bi-speedometer2', 1, 0),
(2,  0, '业务管理',   '',               'bi-briefcase',    2, 0),
(3,  2, '民宿管理',   'homestay.html',  'bi-house',        1, 0),
(4,  2, '房间管理',   'room.html',      'bi-door-open',    2, 0),
(5,  2, '订单管理',   'order.html',     'bi-receipt',      3, 0),
(6,  2, '评价管理',   'comment.html',   'bi-chat-dots',    4, 0),
(7,  0, '系统管理',   '',               'bi-gear',         3, 0),
(8,  7, '用户管理',   'user.html',      'bi-people',       1, 0),
(9,  7, '角色管理',   'role.html',      'bi-person-badge', 2, 0),
(10, 7, '菜单管理',   'menu.html',      'bi-list-ul',      3, 1),  -- 隐藏菜单管理
(11, 0, '个人中心',   'profile.html',   'bi-person',       4, 0);

-- --------------------------------------------------------------------
-- 3. 角色菜单关联表
-- --------------------------------------------------------------------
CREATE TABLE t_role_menu (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  role_id INT NOT NULL,
  menu_id INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色菜单关联表';

-- 超级管理员：全部菜单
INSERT INTO t_role_menu (role_id, menu_id) VALUES
(1,1),(1,2),(1,3),(1,4),(1,5),(1,6),(1,7),(1,8),(1,9),(1,10),(1,11);
-- 管理员：除菜单管理外
INSERT INTO t_role_menu (role_id, menu_id) VALUES
(2,1),(2,2),(2,3),(2,4),(2,5),(2,6),(2,7),(2,8),(2,9),(2,11);
-- 员工：业务管理 + 个人中心
INSERT INTO t_role_menu (role_id, menu_id) VALUES
(3,1),(3,2),(3,5),(3,6),(3,11);

-- --------------------------------------------------------------------
-- 4. 用户表
-- --------------------------------------------------------------------
CREATE TABLE t_user (
  user_id     INT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
  username    VARCHAR(50)  NOT NULL UNIQUE COMMENT '登录用户名',
  password    VARCHAR(32)  NOT NULL COMMENT 'MD5密码',
  real_name   VARCHAR(20)  DEFAULT NULL COMMENT '真实姓名',
  phone       VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
  role_id     INT          NOT NULL COMMENT '角色ID',
  avatar      VARCHAR(255) DEFAULT NULL COMMENT '头像路径',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 1正常 0禁用',
  create_time DATETIME     NOT NULL COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 全部账号密码统一为 123456 -> MD5: e10adc3949ba59abbe56e057f20f883e
-- 用户注册时间使用相对当前日期，确保统计图表永远有近期数据
INSERT INTO t_user (username, password, real_name, phone, role_id, avatar, status, create_time) VALUES
('superadmin','e10adc3949ba59abbe56e057f20f883e','超级管理员','13800000001',1,NULL,1, DATE_SUB(NOW(), INTERVAL 380 DAY)),
('admin',     'e10adc3949ba59abbe56e057f20f883e','张管理',    '13800000002',2,NULL,1, DATE_SUB(NOW(), INTERVAL 360 DAY)),
('staff01',   'e10adc3949ba59abbe56e057f20f883e','李员工',    '13800000003',3,NULL,1, DATE_SUB(NOW(), INTERVAL 300 DAY)),
('staff02',   'e10adc3949ba59abbe56e057f20f883e','王员工',    '13800000004',3,NULL,1, DATE_SUB(NOW(), INTERVAL 250 DAY)),
('user001',   'e10adc3949ba59abbe56e057f20f883e','陈小慧',    '13900000001',4,NULL,1, DATE_SUB(NOW(), INTERVAL 175 DAY)),
('user002',   'e10adc3949ba59abbe56e057f20f883e','刘伟',      '13900000002',4,NULL,1, DATE_SUB(NOW(), INTERVAL 165 DAY)),
('user003',   'e10adc3949ba59abbe56e057f20f883e','赵敏',      '13900000003',4,NULL,1, DATE_SUB(NOW(), INTERVAL 150 DAY)),
('user004',   'e10adc3949ba59abbe56e057f20f883e','孙佳',      '13900000004',4,NULL,1, DATE_SUB(NOW(), INTERVAL 135 DAY)),
('user005',   'e10adc3949ba59abbe56e057f20f883e','周强',      '13900000005',4,NULL,1, DATE_SUB(NOW(), INTERVAL 120 DAY)),
('user006',   'e10adc3949ba59abbe56e057f20f883e','吴芳',      '13900000006',4,NULL,1, DATE_SUB(NOW(), INTERVAL 100 DAY)),
('user007',   'e10adc3949ba59abbe56e057f20f883e','郑亮',      '13900000007',4,NULL,1, DATE_SUB(NOW(), INTERVAL 85 DAY)),
('user008',   'e10adc3949ba59abbe56e057f20f883e','秦悦',      '13900000008',4,NULL,1, DATE_SUB(NOW(), INTERVAL 70 DAY)),
('user009',   'e10adc3949ba59abbe56e057f20f883e','黄磊',      '13900000009',4,NULL,1, DATE_SUB(NOW(), INTERVAL 55 DAY)),
('user010',   'e10adc3949ba59abbe56e057f20f883e','冯娟',      '13900000010',4,NULL,1, DATE_SUB(NOW(), INTERVAL 38 DAY)),
('user011',   'e10adc3949ba59abbe56e057f20f883e','蒋雪',      '13900000011',4,NULL,1, DATE_SUB(NOW(), INTERVAL 20 DAY));

-- --------------------------------------------------------------------
-- 5. 民宿表
-- --------------------------------------------------------------------
CREATE TABLE t_homestay (
  homestay_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '民宿ID',
  name        VARCHAR(80)  NOT NULL COMMENT '名称',
  address     VARCHAR(200) NOT NULL COMMENT '地址',
  phone       VARCHAR(20)  NOT NULL COMMENT '联系电话',
  intro       TEXT         COMMENT '简介',
  pic_url     VARCHAR(255) DEFAULT NULL COMMENT '主图',
  score       FLOAT        NOT NULL DEFAULT 5.0 COMMENT '评分',
  create_time DATETIME     NOT NULL COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='民宿表';

INSERT INTO t_homestay (name, address, phone, intro, pic_url, score, create_time) VALUES
('青山隐隐民宿', '南京市江宁区汤山街道青林路18号', '13700000001', '依山而建，远眺青山，享受田园生活。', '/uploads/seed/h1.jpg', 4.8, '2024-10-12 09:30:22'),
('溪畔人家',     '南京市浦口区永宁街道滨溪路66号', '13700000002', '溪水潺潺，鸟语花香，体验慢生活。',     '/uploads/seed/h2.jpg', 4.6, '2024-10-25 11:15:38'),
('竹林雅居',     '苏州市吴中区东山镇翠竹巷9号',   '13700000003', '万亩竹林环抱，远离喧嚣，享受静谧时光。', '/uploads/seed/h3.jpg', 4.9, '2024-11-03 15:42:11'),
('稻田之家',     '杭州市临安区昌化镇稻香村101号', '13700000004', '一望无际的稻田，秋季金黄一片，浪漫至极。', '/uploads/seed/h4.jpg', 4.5, '2024-11-22 10:08:55'),
('海边小筑',     '宁波市象山县石浦镇海湾路23号',   '13700000005', '面朝大海，春暖花开，最适合度假。',     '/uploads/seed/h5.jpg', 4.7, '2024-12-08 16:30:42'),
('云山别院',     '黄山市屯溪区云谷镇山顶8号',     '13700000006', '云海日出，徽派建筑，感受千年古韵。',   '/uploads/seed/h6.jpg', 4.9, '2024-12-19 08:50:09'),
('荷塘月色',     '扬州市瘦西湖畔荷花村7号',       '13700000007', '夏荷盛开，月光如水，江南水乡韵味。',   '/uploads/seed/h7.jpg', 4.4, '2025-01-15 13:20:18'),
('松涛别墅',     '北京市怀柔区雁栖湖镇松林路5号', '13700000008', '松林环绕，空气清新，京郊度假首选。',   '/uploads/seed/h8.jpg', 4.6, '2025-02-10 19:45:33'),
('柚香小院',     '福建省龙岩市永定区客家土楼旁',   '13700000009', '客家风情，柚子飘香，体验非遗文化。',   '/uploads/seed/h9.jpg', 4.7, '2025-03-02 09:15:50'),
('雪域木屋',     '吉林省长白山池北区温泉路11号',  '13700000010', '冬季滑雪、夏季避暑，全年皆宜。',       '/uploads/seed/h10.jpg', 4.8, '2025-03-28 14:08:27');

-- --------------------------------------------------------------------
-- 6. 房间表
-- --------------------------------------------------------------------
CREATE TABLE t_room (
  room_id     INT AUTO_INCREMENT PRIMARY KEY COMMENT '房间ID',
  homestay_id INT          NOT NULL COMMENT '所属民宿',
  room_type   VARCHAR(30)  NOT NULL COMMENT '房型',
  price       DECIMAL(10,2) NOT NULL COMMENT '单价',
  area        FLOAT        DEFAULT NULL COMMENT '面积',
  facilities  VARCHAR(200) DEFAULT NULL COMMENT '设施',
  stock       INT          NOT NULL DEFAULT 1 COMMENT '库存',
  pic_url     VARCHAR(255) DEFAULT NULL COMMENT '房间图片',
  create_time DATETIME     NOT NULL COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间表';

INSERT INTO t_room (homestay_id, room_type, price, area, facilities, stock, pic_url, create_time) VALUES
(1, '大床房',   288.00, 28, 'WiFi,空调,独立卫浴,智能电视', 5, '/uploads/seed/r1.jpg', '2024-10-13 10:11:22'),
(1, '双床房',   338.00, 32, 'WiFi,空调,独立卫浴,迷你吧',   3, '/uploads/seed/r2.jpg', '2024-10-15 11:33:18'),
(2, '亲子套房', 458.00, 45, 'WiFi,空调,儿童设施,玩具',     2, '/uploads/seed/r3.jpg', '2024-10-28 09:18:55'),
(2, '观景房',   388.00, 30, 'WiFi,空调,独立阳台',           4, '/uploads/seed/r4.jpg', '2024-11-02 14:41:09'),
(3, '榻榻米房', 268.00, 26, 'WiFi,空调,日式风格',           6, '/uploads/seed/r5.jpg', '2024-11-08 16:22:08'),
(3, '行政套房', 588.00, 60, 'WiFi,空调,办公区,迷你吧',     2, '/uploads/seed/r6.jpg', '2024-11-20 19:50:13'),
(4, '稻香大床房',308.00, 30, 'WiFi,空调,稻田景观',           5, '/uploads/seed/r7.jpg', '2024-12-01 10:30:44'),
(5, '海景双床房',468.00, 35, 'WiFi,空调,海景阳台',           4, '/uploads/seed/r8.jpg', '2024-12-15 15:11:09'),
(6, '徽派庭院房',558.00, 50, 'WiFi,空调,庭院,古典家具',     3, '/uploads/seed/r9.jpg', '2024-12-25 08:33:50'),
(7, '荷塘亲子房',428.00, 38, 'WiFi,空调,儿童玩具',           4, '/uploads/seed/r10.jpg','2025-01-20 11:55:31'),
(8, '松林别墅房',888.00, 80, 'WiFi,空调,壁炉,泳池',         2, '/uploads/seed/r11.jpg','2025-02-15 17:20:18'),
(9, '土楼特色房',358.00, 28, 'WiFi,空调,客家文化',           5, '/uploads/seed/r12.jpg','2025-03-08 10:05:42'),
(10,'温泉木屋',  768.00, 55, 'WiFi,空调,私汤,壁炉',         3, '/uploads/seed/r13.jpg','2025-04-01 19:30:11');

-- --------------------------------------------------------------------
-- 7. 订单表
-- --------------------------------------------------------------------
CREATE TABLE t_order (
  order_id     VARCHAR(30)  PRIMARY KEY COMMENT '订单号',
  user_id      INT          NOT NULL COMMENT '用户ID',
  homestay_id  INT          NOT NULL COMMENT '民宿ID',
  room_id      INT          NOT NULL COMMENT '房间ID',
  check_in     DATE         NOT NULL COMMENT '入住日期',
  check_out    DATE         NOT NULL COMMENT '离店日期',
  status       VARCHAR(20)  NOT NULL COMMENT '状态: pending/confirmed/checked_in/checked_out/cancelled',
  total_price  DECIMAL(10,2) NOT NULL COMMENT '总金额',
  contact_name VARCHAR(20)  NOT NULL COMMENT '联系人',
  contact_phone VARCHAR(20) NOT NULL COMMENT '联系电话',
  create_time  DATETIME     NOT NULL COMMENT '下单时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- 订单表：使用相对当前日期的订单数据（近180天内 ~100 条）以保证图表始终有数据
INSERT INTO t_order VALUES
-- ===== 近7天（待处理/已确认/入住中） =====
('O00001', 5, 1, 1, DATE_ADD(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY), 'pending',     576.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 0 DAY)),
('O00002', 6, 2, 3, DATE_ADD(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 7 DAY), 'pending',     916.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 0 DAY)),
('O00003', 7, 3, 5, DATE_ADD(CURDATE(), INTERVAL 4 DAY), DATE_ADD(CURDATE(), INTERVAL 6 DAY), 'pending',     536.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 1 DAY)),
('O00004', 8, 4, 7, DATE_ADD(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 9 DAY), 'pending',     616.00, '孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 1 DAY)),
('O00005', 9, 5, 8, DATE_ADD(CURDATE(), INTERVAL 6 DAY), DATE_ADD(CURDATE(), INTERVAL 9 DAY), 'pending',    1404.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 2 DAY)),
('O00006',10, 6, 9, DATE_ADD(CURDATE(), INTERVAL 8 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY),'confirmed',  1116.00, '吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 2 DAY)),
('O00007',11, 7,10, DATE_ADD(CURDATE(), INTERVAL 4 DAY), DATE_ADD(CURDATE(), INTERVAL 6 DAY), 'confirmed',   856.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 3 DAY)),
('O00008',12, 8,11, DATE_ADD(CURDATE(), INTERVAL 9 DAY), DATE_ADD(CURDATE(), INTERVAL 12 DAY),'confirmed',  2664.00, '秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 3 DAY)),
('O00009',13, 9,12, DATE_ADD(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 7 DAY), 'confirmed',   716.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 4 DAY)),
('O00010',14,10,13, DATE_ADD(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 9 DAY), 'confirmed',  1536.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 4 DAY)),
('O00011',15, 1, 2, DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 1 DAY), 'checked_in',  676.00, '蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('O00012', 5, 2, 4, DATE_SUB(CURDATE(), INTERVAL 2 DAY), DATE_ADD(CURDATE(), INTERVAL 1 DAY), 'checked_in',  776.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('O00013', 6, 3, 6, DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY), 'checked_in', 1176.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 6 DAY)),
('O00014', 7, 4, 7, CURDATE(),                          DATE_ADD(CURDATE(), INTERVAL 2 DAY), 'checked_in',  616.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 6 DAY)),
('O00015', 8, 5, 8, DATE_SUB(CURDATE(), INTERVAL 3 DAY), CURDATE(),                          'checked_out', 936.00, '孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 6 DAY)),

-- ===== 7-29 天前（近一个月，多为已离店） =====
('O00016', 9, 6, 9, DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_SUB(CURDATE(), INTERVAL 3 DAY),'checked_out',1116.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 8 DAY)),
('O00017',10, 7,10, DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_SUB(CURDATE(), INTERVAL 4 DAY),'checked_out', 856.00, '吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 9 DAY)),
('O00018',11, 8,11, DATE_SUB(CURDATE(), INTERVAL 8 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY),'checked_out',2664.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 10 DAY)),
('O00019',12, 9,12, DATE_SUB(CURDATE(), INTERVAL 7 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY),'checked_out', 716.00, '秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 11 DAY)),
('O00020',13,10,13, DATE_SUB(CURDATE(), INTERVAL 9 DAY), DATE_SUB(CURDATE(), INTERVAL 7 DAY),'checked_out',1536.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 12 DAY)),
('O00021',14, 1, 1, DATE_SUB(CURDATE(), INTERVAL 11 DAY),DATE_SUB(CURDATE(), INTERVAL 9 DAY),'checked_out', 576.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 13 DAY)),
('O00022',15, 2, 3, DATE_SUB(CURDATE(), INTERVAL 12 DAY),DATE_SUB(CURDATE(), INTERVAL 10 DAY),'checked_out',916.00, '蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 14 DAY)),
('O00023', 5, 3, 5, DATE_SUB(CURDATE(), INTERVAL 13 DAY),DATE_SUB(CURDATE(), INTERVAL 11 DAY),'checked_out',536.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 15 DAY)),
('O00024', 6, 4, 7, DATE_SUB(CURDATE(), INTERVAL 14 DAY),DATE_SUB(CURDATE(), INTERVAL 11 DAY),'checked_out',924.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 16 DAY)),
('O00025', 7, 5, 8, DATE_SUB(CURDATE(), INTERVAL 15 DAY),DATE_SUB(CURDATE(), INTERVAL 13 DAY),'checked_out',936.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 17 DAY)),
('O00026', 8, 6, 9, DATE_SUB(CURDATE(), INTERVAL 16 DAY),DATE_SUB(CURDATE(), INTERVAL 13 DAY),'checked_out',1674.00,'孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 18 DAY)),
('O00027', 9, 7,10, DATE_SUB(CURDATE(), INTERVAL 17 DAY),DATE_SUB(CURDATE(), INTERVAL 15 DAY),'checked_out',856.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 19 DAY)),
('O00028',10, 8,11, DATE_SUB(CURDATE(), INTERVAL 18 DAY),DATE_SUB(CURDATE(), INTERVAL 15 DAY),'checked_out',2664.00,'吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 20 DAY)),
('O00029',11, 9,12, DATE_SUB(CURDATE(), INTERVAL 19 DAY),DATE_SUB(CURDATE(), INTERVAL 17 DAY),'checked_out',716.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 21 DAY)),
('O00030',12,10,13, DATE_SUB(CURDATE(), INTERVAL 20 DAY),DATE_SUB(CURDATE(), INTERVAL 18 DAY),'checked_out',1536.00,'秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 22 DAY)),
('O00031',13, 1, 2, DATE_SUB(CURDATE(), INTERVAL 21 DAY),DATE_SUB(CURDATE(), INTERVAL 19 DAY),'checked_out',676.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 23 DAY)),
('O00032',14, 2, 4, DATE_SUB(CURDATE(), INTERVAL 22 DAY),DATE_SUB(CURDATE(), INTERVAL 20 DAY),'checked_out',776.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 24 DAY)),
('O00033',15, 3, 6, DATE_SUB(CURDATE(), INTERVAL 23 DAY),DATE_SUB(CURDATE(), INTERVAL 20 DAY),'checked_out',1176.00,'蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 25 DAY)),
('O00034', 5, 4, 7, DATE_SUB(CURDATE(), INTERVAL 24 DAY),DATE_SUB(CURDATE(), INTERVAL 22 DAY),'checked_out',616.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 26 DAY)),
('O00035', 6, 5, 8, DATE_SUB(CURDATE(), INTERVAL 25 DAY),DATE_SUB(CURDATE(), INTERVAL 23 DAY),'cancelled',  936.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 27 DAY)),
('O00036', 7, 6, 9, DATE_SUB(CURDATE(), INTERVAL 26 DAY),DATE_SUB(CURDATE(), INTERVAL 24 DAY),'checked_out',1116.00,'赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 28 DAY)),
('O00037', 8, 7,10, DATE_SUB(CURDATE(), INTERVAL 27 DAY),DATE_SUB(CURDATE(), INTERVAL 25 DAY),'checked_out',856.00, '孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 29 DAY)),

-- ===== 30-59 天前 =====
('O00038', 9, 8,11, DATE_SUB(CURDATE(), INTERVAL 32 DAY),DATE_SUB(CURDATE(), INTERVAL 29 DAY),'checked_out',2664.00,'周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 35 DAY)),
('O00039',10, 9,12, DATE_SUB(CURDATE(), INTERVAL 33 DAY),DATE_SUB(CURDATE(), INTERVAL 31 DAY),'checked_out',716.00, '吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 36 DAY)),
('O00040',11,10,13, DATE_SUB(CURDATE(), INTERVAL 34 DAY),DATE_SUB(CURDATE(), INTERVAL 32 DAY),'checked_out',1536.00,'郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 37 DAY)),
('O00041',12, 1, 1, DATE_SUB(CURDATE(), INTERVAL 36 DAY),DATE_SUB(CURDATE(), INTERVAL 34 DAY),'checked_out',576.00, '秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 38 DAY)),
('O00042',13, 2, 3, DATE_SUB(CURDATE(), INTERVAL 37 DAY),DATE_SUB(CURDATE(), INTERVAL 35 DAY),'checked_out',916.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 40 DAY)),
('O00043',14, 3, 5, DATE_SUB(CURDATE(), INTERVAL 38 DAY),DATE_SUB(CURDATE(), INTERVAL 36 DAY),'cancelled',  536.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 42 DAY)),
('O00044',15, 4, 7, DATE_SUB(CURDATE(), INTERVAL 39 DAY),DATE_SUB(CURDATE(), INTERVAL 36 DAY),'checked_out',924.00, '蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 44 DAY)),
('O00045', 5, 5, 8, DATE_SUB(CURDATE(), INTERVAL 41 DAY),DATE_SUB(CURDATE(), INTERVAL 39 DAY),'checked_out',936.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 46 DAY)),
('O00046', 6, 6, 9, DATE_SUB(CURDATE(), INTERVAL 42 DAY),DATE_SUB(CURDATE(), INTERVAL 39 DAY),'checked_out',1674.00,'刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 48 DAY)),
('O00047', 7, 7,10, DATE_SUB(CURDATE(), INTERVAL 44 DAY),DATE_SUB(CURDATE(), INTERVAL 42 DAY),'checked_out',856.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 49 DAY)),
('O00048', 8, 8,11, DATE_SUB(CURDATE(), INTERVAL 45 DAY),DATE_SUB(CURDATE(), INTERVAL 42 DAY),'checked_out',2664.00,'孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 50 DAY)),
('O00049', 9, 9,12, DATE_SUB(CURDATE(), INTERVAL 46 DAY),DATE_SUB(CURDATE(), INTERVAL 44 DAY),'checked_out',716.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 52 DAY)),
('O00050',10,10,13, DATE_SUB(CURDATE(), INTERVAL 48 DAY),DATE_SUB(CURDATE(), INTERVAL 46 DAY),'checked_out',1536.00,'吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 53 DAY)),
('O00051',11, 1, 2, DATE_SUB(CURDATE(), INTERVAL 50 DAY),DATE_SUB(CURDATE(), INTERVAL 48 DAY),'checked_out',676.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 55 DAY)),
('O00052',12, 3, 6, DATE_SUB(CURDATE(), INTERVAL 52 DAY),DATE_SUB(CURDATE(), INTERVAL 49 DAY),'checked_out',1176.00,'秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 57 DAY)),

-- ===== 60-89 天前 =====
('O00053',13, 4, 7, DATE_SUB(CURDATE(), INTERVAL 62 DAY),DATE_SUB(CURDATE(), INTERVAL 60 DAY),'checked_out',616.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 64 DAY)),
('O00054',14, 5, 8, DATE_SUB(CURDATE(), INTERVAL 64 DAY),DATE_SUB(CURDATE(), INTERVAL 62 DAY),'checked_out',936.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 66 DAY)),
('O00055',15, 6, 9, DATE_SUB(CURDATE(), INTERVAL 65 DAY),DATE_SUB(CURDATE(), INTERVAL 62 DAY),'checked_out',1674.00,'蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 68 DAY)),
('O00056', 5, 7,10, DATE_SUB(CURDATE(), INTERVAL 67 DAY),DATE_SUB(CURDATE(), INTERVAL 65 DAY),'checked_out',856.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 70 DAY)),
('O00057', 6, 8,11, DATE_SUB(CURDATE(), INTERVAL 68 DAY),DATE_SUB(CURDATE(), INTERVAL 65 DAY),'checked_out',2664.00,'刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 71 DAY)),
('O00058', 7, 9,12, DATE_SUB(CURDATE(), INTERVAL 70 DAY),DATE_SUB(CURDATE(), INTERVAL 68 DAY),'checked_out',716.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 73 DAY)),
('O00059', 8,10,13, DATE_SUB(CURDATE(), INTERVAL 72 DAY),DATE_SUB(CURDATE(), INTERVAL 70 DAY),'cancelled', 1536.00,'孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 74 DAY)),
('O00060', 9, 1, 1, DATE_SUB(CURDATE(), INTERVAL 73 DAY),DATE_SUB(CURDATE(), INTERVAL 71 DAY),'checked_out',576.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 76 DAY)),
('O00061',10, 2, 3, DATE_SUB(CURDATE(), INTERVAL 75 DAY),DATE_SUB(CURDATE(), INTERVAL 73 DAY),'checked_out',916.00, '吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 77 DAY)),
('O00062',11, 3, 5, DATE_SUB(CURDATE(), INTERVAL 76 DAY),DATE_SUB(CURDATE(), INTERVAL 74 DAY),'checked_out',536.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 78 DAY)),
('O00063',12, 4, 7, DATE_SUB(CURDATE(), INTERVAL 78 DAY),DATE_SUB(CURDATE(), INTERVAL 75 DAY),'checked_out',924.00, '秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 80 DAY)),
('O00064',13, 5, 8, DATE_SUB(CURDATE(), INTERVAL 80 DAY),DATE_SUB(CURDATE(), INTERVAL 78 DAY),'checked_out',936.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 82 DAY)),
('O00065',14, 6, 9, DATE_SUB(CURDATE(), INTERVAL 82 DAY),DATE_SUB(CURDATE(), INTERVAL 79 DAY),'checked_out',1674.00,'冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 84 DAY)),
('O00066',15, 7,10, DATE_SUB(CURDATE(), INTERVAL 84 DAY),DATE_SUB(CURDATE(), INTERVAL 82 DAY),'checked_out',856.00, '蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 86 DAY)),
('O00067', 5, 8,11, DATE_SUB(CURDATE(), INTERVAL 86 DAY),DATE_SUB(CURDATE(), INTERVAL 83 DAY),'checked_out',2664.00,'陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 88 DAY)),

-- ===== 90-119 天前 =====
('O00068', 6, 9,12, DATE_SUB(CURDATE(), INTERVAL 92 DAY),DATE_SUB(CURDATE(), INTERVAL 90 DAY),'checked_out',716.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 95 DAY)),
('O00069', 7,10,13, DATE_SUB(CURDATE(), INTERVAL 94 DAY),DATE_SUB(CURDATE(), INTERVAL 92 DAY),'checked_out',1536.00,'赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 96 DAY)),
('O00070', 8, 1, 2, DATE_SUB(CURDATE(), INTERVAL 95 DAY),DATE_SUB(CURDATE(), INTERVAL 93 DAY),'checked_out',676.00, '孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 97 DAY)),
('O00071', 9, 2, 4, DATE_SUB(CURDATE(), INTERVAL 97 DAY),DATE_SUB(CURDATE(), INTERVAL 95 DAY),'checked_out',776.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 99 DAY)),
('O00072',10, 3, 6, DATE_SUB(CURDATE(), INTERVAL 99 DAY),DATE_SUB(CURDATE(), INTERVAL 96 DAY),'checked_out',1176.00,'吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 101 DAY)),
('O00073',11, 4, 7, DATE_SUB(CURDATE(), INTERVAL 101 DAY),DATE_SUB(CURDATE(), INTERVAL 99 DAY),'checked_out',616.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 103 DAY)),
('O00074',12, 5, 8, DATE_SUB(CURDATE(), INTERVAL 103 DAY),DATE_SUB(CURDATE(), INTERVAL 101 DAY),'checked_out',936.00, '秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 105 DAY)),
('O00075',13, 6, 9, DATE_SUB(CURDATE(), INTERVAL 105 DAY),DATE_SUB(CURDATE(), INTERVAL 102 DAY),'cancelled', 1674.00,'黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 107 DAY)),
('O00076',14, 7,10, DATE_SUB(CURDATE(), INTERVAL 107 DAY),DATE_SUB(CURDATE(), INTERVAL 105 DAY),'checked_out',856.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 109 DAY)),
('O00077',15, 8,11, DATE_SUB(CURDATE(), INTERVAL 109 DAY),DATE_SUB(CURDATE(), INTERVAL 106 DAY),'checked_out',2664.00,'蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 111 DAY)),
('O00078', 5, 9,12, DATE_SUB(CURDATE(), INTERVAL 111 DAY),DATE_SUB(CURDATE(), INTERVAL 109 DAY),'checked_out',716.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 113 DAY)),
('O00079', 6,10,13, DATE_SUB(CURDATE(), INTERVAL 113 DAY),DATE_SUB(CURDATE(), INTERVAL 111 DAY),'checked_out',1536.00,'刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 115 DAY)),
('O00080', 7, 1, 1, DATE_SUB(CURDATE(), INTERVAL 115 DAY),DATE_SUB(CURDATE(), INTERVAL 113 DAY),'checked_out',576.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 117 DAY)),

-- ===== 120-149 天前 =====
('O00081', 8, 2, 3, DATE_SUB(CURDATE(), INTERVAL 122 DAY),DATE_SUB(CURDATE(), INTERVAL 120 DAY),'checked_out',916.00, '孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 124 DAY)),
('O00082', 9, 3, 5, DATE_SUB(CURDATE(), INTERVAL 124 DAY),DATE_SUB(CURDATE(), INTERVAL 122 DAY),'checked_out',536.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 126 DAY)),
('O00083',10, 4, 7, DATE_SUB(CURDATE(), INTERVAL 126 DAY),DATE_SUB(CURDATE(), INTERVAL 123 DAY),'checked_out',924.00, '吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 128 DAY)),
('O00084',11, 5, 8, DATE_SUB(CURDATE(), INTERVAL 128 DAY),DATE_SUB(CURDATE(), INTERVAL 126 DAY),'checked_out',936.00, '郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 130 DAY)),
('O00085',12, 6, 9, DATE_SUB(CURDATE(), INTERVAL 130 DAY),DATE_SUB(CURDATE(), INTERVAL 127 DAY),'checked_out',1674.00,'秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 132 DAY)),
('O00086',13, 7,10, DATE_SUB(CURDATE(), INTERVAL 132 DAY),DATE_SUB(CURDATE(), INTERVAL 130 DAY),'checked_out',856.00, '黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 134 DAY)),
('O00087',14, 8,11, DATE_SUB(CURDATE(), INTERVAL 134 DAY),DATE_SUB(CURDATE(), INTERVAL 131 DAY),'checked_out',2664.00,'冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 136 DAY)),
('O00088',15, 9,12, DATE_SUB(CURDATE(), INTERVAL 136 DAY),DATE_SUB(CURDATE(), INTERVAL 134 DAY),'checked_out',716.00, '蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 138 DAY)),
('O00089', 5,10,13, DATE_SUB(CURDATE(), INTERVAL 138 DAY),DATE_SUB(CURDATE(), INTERVAL 136 DAY),'checked_out',1536.00,'陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 140 DAY)),
('O00090', 6, 1, 2, DATE_SUB(CURDATE(), INTERVAL 140 DAY),DATE_SUB(CURDATE(), INTERVAL 138 DAY),'checked_out',676.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 142 DAY)),
('O00091', 7, 2, 4, DATE_SUB(CURDATE(), INTERVAL 142 DAY),DATE_SUB(CURDATE(), INTERVAL 140 DAY),'checked_out',776.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 144 DAY)),
('O00092', 8, 3, 6, DATE_SUB(CURDATE(), INTERVAL 144 DAY),DATE_SUB(CURDATE(), INTERVAL 141 DAY),'checked_out',1176.00,'孙佳',  '13900000004', DATE_SUB(NOW(), INTERVAL 146 DAY)),

-- ===== 150-179 天前 =====
('O00093', 9, 4, 7, DATE_SUB(CURDATE(), INTERVAL 152 DAY),DATE_SUB(CURDATE(), INTERVAL 150 DAY),'checked_out',616.00, '周强',  '13900000005', DATE_SUB(NOW(), INTERVAL 154 DAY)),
('O00094',10, 5, 8, DATE_SUB(CURDATE(), INTERVAL 154 DAY),DATE_SUB(CURDATE(), INTERVAL 152 DAY),'checked_out',936.00, '吴芳',  '13900000006', DATE_SUB(NOW(), INTERVAL 156 DAY)),
('O00095',11, 6, 9, DATE_SUB(CURDATE(), INTERVAL 156 DAY),DATE_SUB(CURDATE(), INTERVAL 153 DAY),'checked_out',1674.00,'郑亮',  '13900000007', DATE_SUB(NOW(), INTERVAL 158 DAY)),
('O00096',12, 7,10, DATE_SUB(CURDATE(), INTERVAL 158 DAY),DATE_SUB(CURDATE(), INTERVAL 156 DAY),'checked_out',856.00, '秦悦',  '13900000008', DATE_SUB(NOW(), INTERVAL 160 DAY)),
('O00097',13, 8,11, DATE_SUB(CURDATE(), INTERVAL 160 DAY),DATE_SUB(CURDATE(), INTERVAL 157 DAY),'checked_out',2664.00,'黄磊',  '13900000009', DATE_SUB(NOW(), INTERVAL 162 DAY)),
('O00098',14, 9,12, DATE_SUB(CURDATE(), INTERVAL 162 DAY),DATE_SUB(CURDATE(), INTERVAL 160 DAY),'checked_out',716.00, '冯娟',  '13900000010', DATE_SUB(NOW(), INTERVAL 164 DAY)),
('O00099',15,10,13, DATE_SUB(CURDATE(), INTERVAL 165 DAY),DATE_SUB(CURDATE(), INTERVAL 163 DAY),'checked_out',1536.00,'蒋雪',  '13900000011', DATE_SUB(NOW(), INTERVAL 167 DAY)),
('O00100', 5, 1, 1, DATE_SUB(CURDATE(), INTERVAL 168 DAY),DATE_SUB(CURDATE(), INTERVAL 166 DAY),'checked_out',576.00, '陈小慧','13900000001', DATE_SUB(NOW(), INTERVAL 170 DAY)),
('O00101', 6, 2, 3, DATE_SUB(CURDATE(), INTERVAL 171 DAY),DATE_SUB(CURDATE(), INTERVAL 169 DAY),'checked_out',916.00, '刘伟',  '13900000002', DATE_SUB(NOW(), INTERVAL 173 DAY)),
('O00102', 7, 3, 5, DATE_SUB(CURDATE(), INTERVAL 174 DAY),DATE_SUB(CURDATE(), INTERVAL 172 DAY),'checked_out',536.00, '赵敏',  '13900000003', DATE_SUB(NOW(), INTERVAL 176 DAY));

-- --------------------------------------------------------------------
-- 8. 评价表
-- --------------------------------------------------------------------
CREATE TABLE t_comment (
  comment_id   INT AUTO_INCREMENT PRIMARY KEY COMMENT '评价ID',
  order_id     VARCHAR(30) NOT NULL COMMENT '订单号',
  user_id      INT         NOT NULL COMMENT '用户ID',
  homestay_id  INT         NOT NULL COMMENT '民宿ID',
  score        INT         NOT NULL COMMENT '评分1-5',
  content      TEXT        COMMENT '内容',
  comment_time DATETIME    NOT NULL COMMENT '评价时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评价表';

INSERT INTO t_comment (order_id, user_id, homestay_id, score, content, comment_time) VALUES
('O00015', 8, 5, 5, '环境非常好，老板热情周到，下次还来！',                          DATE_SUB(NOW(), INTERVAL 5 DAY)),
('O00016', 9, 6, 4, '云山面评价很高，环境不错，服务热情。',                                 DATE_SUB(NOW(), INTERVAL 7 DAY)),
('O00017',10, 7, 5, '荷塘亲子房宝宝特别喜欢，下次还来。',                                  DATE_SUB(NOW(), INTERVAL 8 DAY)),
('O00018',11, 8, 5, '松林别墅太震撞了，静谧优雅。',                                              DATE_SUB(NOW(), INTERVAL 9 DAY)),
('O00019',12, 9, 4, '土楼特色十足，客家饮食也很地道。',                                      DATE_SUB(NOW(), INTERVAL 11 DAY)),
('O00020',13,10, 5, '温泉木屋绝了，私汤舒服，雪景超美。',                                  DATE_SUB(NOW(), INTERVAL 13 DAY)),
('O00021',14, 1, 5, '青山环抱，环境优美，价格实惠。',                                          DATE_SUB(NOW(), INTERVAL 15 DAY)),
('O00022',15, 2, 4, '溪边的风景很美，装修也不错。',                                              DATE_SUB(NOW(), INTERVAL 17 DAY)),
('O00023', 5, 3, 5, '竹林环抱太赞了，孩子玩得很开心。',                                      DATE_SUB(NOW(), INTERVAL 19 DAY)),
('O00024', 6, 4, 4, '稻田的景色独特，晚上很安静。',                                              DATE_SUB(NOW(), INTERVAL 22 DAY)),
('O00025', 7, 5, 5, '海边日出绝美，房间整洁。',                                                  DATE_SUB(NOW(), INTERVAL 24 DAY)),
('O00026', 8, 6, 5, '云海日出美得不真实，徽派建筑韵味十足。',                              DATE_SUB(NOW(), INTERVAL 26 DAY)),
('O00027', 9, 7, 4, '荷塘景色宜人，亲子设施齐全。',                                          DATE_SUB(NOW(), INTERVAL 28 DAY)),
('O00029',11, 9, 4, '面积很大，设施齐全，下次还来。',                                          DATE_SUB(NOW(), INTERVAL 30 DAY)),
('O00031',13, 1, 5, '二次入住，服务始终如一，强烈推荐。',                                  DATE_SUB(NOW(), INTERVAL 32 DAY)),
('O00033',15, 3, 5, '竹林静谧，吹着山风谈心太棒了。',                                          DATE_SUB(NOW(), INTERVAL 34 DAY)),
('O00038', 9, 8, 5, '顶级享受，服务超赞。',                                                          DATE_SUB(NOW(), INTERVAL 42 DAY)),
('O00040',11,10, 5, '温泉 + 雪景，冬季试过一次就忘不了。',                                      DATE_SUB(NOW(), INTERVAL 50 DAY)),
('O00045', 5, 5, 4, '海风贴面，都市人的完美退避所。',                                          DATE_SUB(NOW(), INTERVAL 60 DAY)),
('O00050',10,10, 5, '果然名不虚传。',                                                                  DATE_SUB(NOW(), INTERVAL 65 DAY)),
('O00056', 5, 7, 4, '可爱的荷塘房型。',                                                              DATE_SUB(NOW(), INTERVAL 75 DAY)),
('O00060', 9, 1, 5, '静谧、干净、菜好吃。',                                                          DATE_SUB(NOW(), INTERVAL 80 DAY)),
('O00064',13, 5, 4, '都市人的完美退避所，下次会再来。',                                          DATE_SUB(NOW(), INTERVAL 88 DAY)),
('O00070', 8, 1, 5, '三次入住了，始终保持高水准。',                                              DATE_SUB(NOW(), INTERVAL 100 DAY)),
('O00074',12, 5, 5, '全家都喜欢。',                                                                      DATE_SUB(NOW(), INTERVAL 108 DAY)),
('O00080', 7, 1, 4, '闹中取静的理想之地。',                                                          DATE_SUB(NOW(), INTERVAL 120 DAY)),
('O00086',13, 7, 5, '亲子体验丰富。',                                                                  DATE_SUB(NOW(), INTERVAL 138 DAY)),
('O00092', 8, 3, 5, '特色鲜明，下次会再来。',                                                      DATE_SUB(NOW(), INTERVAL 148 DAY)),
('O00097',13, 8, 5, '太豪华了，下次还来。',                                                          DATE_SUB(NOW(), INTERVAL 165 DAY));

-- --------------------------------------------------------------------
-- 9. 轮播图表
-- --------------------------------------------------------------------
CREATE TABLE t_banner (
  banner_id  INT AUTO_INCREMENT PRIMARY KEY,
  title      VARCHAR(100) NOT NULL,
  image_url  VARCHAR(255) NOT NULL,
  link_url   VARCHAR(255) DEFAULT NULL,
  sort       INT NOT NULL DEFAULT 0,
  create_time DATETIME NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='首页轮播图';

INSERT INTO t_banner (title, image_url, link_url, sort, create_time) VALUES
('青山民宿欢迎您',   '/uploads/seed/banner1.jpg', 'homestay-detail.html?id=1', 1, DATE_SUB(NOW(), INTERVAL 200 DAY)),
('海边度假首选',     '/uploads/seed/banner2.jpg', 'homestay-detail.html?id=5', 2, DATE_SUB(NOW(), INTERVAL 150 DAY)),
('云山徽派古韵',     '/uploads/seed/banner3.jpg', 'homestay-detail.html?id=6', 3, DATE_SUB(NOW(), INTERVAL 90 DAY));
