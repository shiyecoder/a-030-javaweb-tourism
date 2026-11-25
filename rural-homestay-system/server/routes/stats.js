/**
 * 数据统计路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { ok } = require('../utils/helper');
const { auth } = require('../middleware/auth');

router.get('/overview', auth(), async (req, res) => {
  // 1. 卡片数据
  const [u] = await db.query('SELECT COUNT(*) c FROM t_user');
  const [h] = await db.query('SELECT COUNT(*) c FROM t_homestay');
  const [o] = await db.query('SELECT COUNT(*) c FROM t_order');
  const [income] = await db.query("SELECT IFNULL(SUM(total_price),0) sum FROM t_order WHERE status IN ('checked_out','checked_in','confirmed')");

  // 2. 月度营业额（最近6个月）
  const [monthly] = await db.query(
    `SELECT DATE_FORMAT(create_time,'%Y-%m') ym, IFNULL(SUM(total_price),0) sum
     FROM t_order WHERE status<>'cancelled' AND create_time >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
     GROUP BY ym ORDER BY ym`
  );

  // 3. 每日入住率（最近7天，订单数）
  const [daily] = await db.query(
    `SELECT DATE_FORMAT(create_time,'%m-%d') d, COUNT(*) c
     FROM t_order WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
     GROUP BY d ORDER BY d`
  );

  // 4. 房型订单占比
  const [roomType] = await db.query(
    `SELECT r.room_type name, COUNT(*) value
     FROM t_order o LEFT JOIN t_room r ON o.room_id=r.room_id
     GROUP BY r.room_type ORDER BY value DESC LIMIT 8`
  );

  // 5. 订单状态分布
  const [statusDist] = await db.query(
    `SELECT status name, COUNT(*) value FROM t_order GROUP BY status`
  );

  // 6. 热门民宿 Top5
  const [hot] = await db.query(
    `SELECT h.name, COUNT(o.order_id) c
     FROM t_homestay h LEFT JOIN t_order o ON h.homestay_id=o.homestay_id
     GROUP BY h.homestay_id ORDER BY c DESC LIMIT 5`
  );

  // 7. 用户增长趋势（最近6个月）
  const [userTrend] = await db.query(
    `SELECT DATE_FORMAT(create_time,'%Y-%m') ym, COUNT(*) c
     FROM t_user WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
     GROUP BY ym ORDER BY ym`
  );

  res.json(ok({
    cards: {
      userCount: u[0].c,
      homestayCount: h[0].c,
      orderCount: o[0].c,
      income: parseFloat(income[0].sum)
    },
    monthly,
    daily,
    roomType,
    statusDist,
    hot,
    userTrend
  }));
});

/* ====== 员工工作台数据 ====== */
router.get('/staff', auth(), async (req, res) => {
  // 待处理订单数
  const [pending] = await db.query("SELECT COUNT(*) c FROM t_order WHERE status='pending'");
  // 今日入住
  const [todayIn] = await db.query("SELECT COUNT(*) c FROM t_order WHERE check_in=CURDATE() AND status IN ('confirmed','checked_in')");
  // 今日离店
  const [todayOut] = await db.query("SELECT COUNT(*) c FROM t_order WHERE check_out=CURDATE() AND status='checked_in'");
  // 在住数
  const [inhouse] = await db.query("SELECT COUNT(*) c FROM t_order WHERE status='checked_in'");
  // 待处理订单列表（前10条）
  const [pendingList] = await db.query(
    `SELECT o.order_id, o.check_in, o.check_out, o.total_price, o.contact_name, o.contact_phone, o.create_time,
            h.name homestay_name, r.room_type
     FROM t_order o
     LEFT JOIN t_homestay h ON o.homestay_id=h.homestay_id
     LEFT JOIN t_room r ON o.room_id=r.room_id
     WHERE o.status='pending'
     ORDER BY o.create_time DESC LIMIT 10`
  );
  // 今日待入住列表
  const [todayInList] = await db.query(
    `SELECT o.order_id, o.check_in, o.check_out, o.contact_name, o.contact_phone,
            h.name homestay_name, r.room_type
     FROM t_order o
     LEFT JOIN t_homestay h ON o.homestay_id=h.homestay_id
     LEFT JOIN t_room r ON o.room_id=r.room_id
     WHERE o.check_in=CURDATE() AND o.status IN ('confirmed','checked_in')
     ORDER BY o.create_time DESC LIMIT 10`
  );
  // 近7天订单趋势
  const [weekTrend] = await db.query(
    `SELECT DATE_FORMAT(create_time,'%m-%d') d, COUNT(*) c
     FROM t_order WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
     GROUP BY d ORDER BY d`
  );

  const { formatRow } = require('../utils/helper');
  res.json(ok({
    cards: {
      pending: pending[0].c,
      todayIn: todayIn[0].c,
      todayOut: todayOut[0].c,
      inhouse: inhouse[0].c
    },
    pendingList: formatRow(pendingList),
    todayInList: formatRow(todayInList),
    weekTrend
  }));
});

module.exports = router;
