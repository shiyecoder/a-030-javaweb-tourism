/**
 * 订单路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { ok, fail, formatRow, generateOrderId } = require('../utils/helper');
const { auth } = require('../middleware/auth');
const dayjs = require('dayjs');

// 列表（分页+搜索）
router.get('/', auth(), async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const size = parseInt(req.query.size) || 10;
  const { order_id, status, startDate, endDate, mine } = req.query;
  const where = []; const params = [];
  // 普通用户只能看自己的
  if (mine === '1' || req.user.role_code === 'user') {
    where.push('o.user_id=?'); params.push(req.user.user_id);
  }
  if (order_id) { where.push('o.order_id LIKE ?'); params.push('%' + order_id + '%'); }
  if (status) { where.push('o.status=?'); params.push(status); }
  if (startDate) { where.push('o.create_time >= ?'); params.push(startDate + ' 00:00:00'); }
  if (endDate) { where.push('o.create_time <= ?'); params.push(endDate + ' 23:59:59'); }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  const [c] = await db.query(`SELECT COUNT(*) c FROM t_order o ${whereSql}`, params);
  const [rows] = await db.query(
    `SELECT o.*,
            DATEDIFF(o.check_out, o.check_in) AS nights,
            h.name AS homestay_name, h.pic_url,
            r.room_type,
            u.username, u.real_name,
            EXISTS(SELECT 1 FROM t_comment c WHERE c.order_id=o.order_id) AS has_comment
     FROM t_order o
     LEFT JOIN t_homestay h ON o.homestay_id=h.homestay_id
     LEFT JOIN t_room r ON o.room_id=r.room_id
     LEFT JOIN t_user u ON o.user_id=u.user_id
     ${whereSql} ORDER BY o.create_time DESC LIMIT ? OFFSET ?`,
    [...params, size, (page - 1) * size]
  );
  res.json(ok({ list: formatRow(rows), total: c[0].c, page, size }));
});

// 创建订单
router.post('/', auth(), async (req, res) => {
  const { homestay_id, room_id, check_in, check_out, contact_name, contact_phone } = req.body;
  if (!homestay_id || !room_id || !check_in || !check_out) return res.json(fail('参数错误'));
  if (check_in >= check_out) return res.json(fail('离店日期必须晚于入住日期'));
  const [rooms] = await db.query('SELECT * FROM t_room WHERE room_id=?', [room_id]);
  if (!rooms.length) return res.json(fail('房间不存在'));
  const room = rooms[0];
  if (room.stock <= 0) return res.json(fail('房间已无库存'));

  // 冲突检测：同一房间在请求区间内已有有效订单（pending/confirmed/checked_in）
  // 区间重叠判定：existing.check_in < new.check_out AND existing.check_out > new.check_in
  const [conflict] = await db.query(
    `SELECT COUNT(*) c FROM t_order
     WHERE room_id=? AND status IN ('pending','confirmed','checked_in')
       AND check_in < ? AND check_out > ?`,
    [room_id, check_out, check_in]
  );
  if (conflict[0].c >= room.stock) {
    return res.json(fail('该房型在所选日期区间已被预订满，请选择其他日期或房型'));
  }

  const days = Math.max(1, dayjs(check_out).diff(dayjs(check_in), 'day'));
  const total = parseFloat(room.price) * days;
  const orderId = generateOrderId();
  await db.query(
    `INSERT INTO t_order(order_id,user_id,homestay_id,room_id,check_in,check_out,status,total_price,contact_name,contact_phone,create_time)
     VALUES(?,?,?,?,?,?,?,?,?,?,NOW())`,
    [orderId, req.user.user_id, homestay_id, room_id, check_in, check_out, 'pending', total, contact_name, contact_phone]
  );
  res.json(ok({ order_id: orderId, total_price: total }));
});

// 修改订单状态（管理后台）
router.put('/:id/status', auth(), async (req, res) => {
  const { status } = req.body;
  const valid = ['pending', 'confirmed', 'checked_in', 'checked_out', 'cancelled'];
  if (!valid.includes(status)) return res.json(fail('状态非法'));
  await db.query('UPDATE t_order SET status=? WHERE order_id=?', [status, req.params.id]);
  res.json(ok());
});

// 用户取消订单
router.post('/:id/cancel', auth(), async (req, res) => {
  const [rows] = await db.query('SELECT user_id, status FROM t_order WHERE order_id=?', [req.params.id]);
  if (!rows.length) return res.json(fail('订单不存在'));
  // 普通用户只能取消自己的订单
  if (req.user.role_code === 'user' && rows[0].user_id !== req.user.user_id) return res.json(fail('无权操作'));
  if (!['pending', 'confirmed'].includes(rows[0].status)) return res.json(fail('当前状态不可取消'));
  await db.query('UPDATE t_order SET status=? WHERE order_id=?', ['cancelled', req.params.id]);
  res.json(ok());
});

// 删除
router.delete('/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_order WHERE order_id=?', [req.params.id]);
  res.json(ok());
});

module.exports = router;
