/**
 * 评价路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { ok, fail, formatRow } = require('../utils/helper');
const { auth } = require('../middleware/auth');

router.get('/', async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const size = parseInt(req.query.size) || 10;
  const { homestay_id, score } = req.query;
  const where = []; const params = [];
  if (homestay_id) { where.push('c.homestay_id=?'); params.push(homestay_id); }
  if (score) { where.push('c.score=?'); params.push(score); }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  const [cnt] = await db.query(`SELECT COUNT(*) c FROM t_comment c ${whereSql}`, params);
  const [rows] = await db.query(
    `SELECT c.*, u.username, u.real_name, h.name AS homestay_name
     FROM t_comment c
     LEFT JOIN t_user u ON c.user_id=u.user_id
     LEFT JOIN t_homestay h ON c.homestay_id=h.homestay_id
     ${whereSql} ORDER BY c.comment_time DESC LIMIT ? OFFSET ?`,
    [...params, size, (page - 1) * size]
  );
  res.json(ok({ list: formatRow(rows), total: cnt[0].c, page, size }));
});

router.post('/', auth(), async (req, res) => {
  const { order_id, score, content } = req.body;
  let { homestay_id } = req.body;
  if (!order_id || !score) return res.json(fail('参数错误'));
  // 查询订单获取 homestay_id 并校验权限
  const [orders] = await db.query('SELECT user_id, homestay_id, status FROM t_order WHERE order_id=?', [order_id]);
  if (!orders.length) return res.json(fail('订单不存在'));
  const order = orders[0];
  if (order.user_id !== req.user.user_id) return res.json(fail('无权评价该订单'));
  if (order.status !== 'checked_out') return res.json(fail('订单未完成入住，暂不可评价'));
  homestay_id = homestay_id || order.homestay_id;
  // 查重：同一订单只能评价一次
  const [exist] = await db.query('SELECT comment_id FROM t_comment WHERE order_id=?', [order_id]);
  if (exist.length) return res.json(fail('该订单已评价过，无需重复评价'));
  await db.query(
    `INSERT INTO t_comment(order_id,user_id,homestay_id,score,content,comment_time)
     VALUES(?,?,?,?,?,NOW())`,
    [order_id, req.user.user_id, homestay_id, score, content || '']
  );
  // 更新民宿平均分
  const [avg] = await db.query('SELECT AVG(score) avg FROM t_comment WHERE homestay_id=?', [homestay_id]);
  await db.query('UPDATE t_homestay SET score=? WHERE homestay_id=?', [Math.round(avg[0].avg * 10) / 10, homestay_id]);
  res.json(ok());
});

router.delete('/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_comment WHERE comment_id=?', [req.params.id]);
  res.json(ok());
});

module.exports = router;
