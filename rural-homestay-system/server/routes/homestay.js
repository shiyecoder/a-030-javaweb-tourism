/**
 * 民宿路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { ok, fail, formatRow } = require('../utils/helper');
const { auth } = require('../middleware/auth');

// 列表（分页 + 搜索）
router.get('/', async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const size = parseInt(req.query.size) || 10;
  const { keyword = '', address = '', minPrice, maxPrice, sortBy } = req.query;
  const where = []; const params = [];
  if (keyword) { where.push('h.name LIKE ?'); params.push('%' + keyword + '%'); }
  if (address) { where.push('h.address LIKE ?'); params.push('%' + address + '%'); }
  // 价格筛选基于关联房间最低价
  let priceJoin = '';
  if (minPrice || maxPrice) {
    priceJoin = 'INNER JOIN (SELECT homestay_id, MIN(price) min_price FROM t_room GROUP BY homestay_id) p ON p.homestay_id=h.homestay_id';
    if (minPrice) { where.push('p.min_price >= ?'); params.push(parseFloat(minPrice)); }
    if (maxPrice) { where.push('p.min_price <= ?'); params.push(parseFloat(maxPrice)); }
  }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  let orderSql = 'ORDER BY h.create_time DESC';
  if (sortBy === 'score') orderSql = 'ORDER BY h.score DESC';
  if (sortBy === 'price') orderSql = 'ORDER BY (SELECT MIN(price) FROM t_room WHERE homestay_id=h.homestay_id) ASC';

  const [countRows] = await db.query(`SELECT COUNT(*) c FROM t_homestay h ${priceJoin} ${whereSql}`, params);
  const total = countRows[0].c;
  const [rows] = await db.query(
    `SELECT h.*, (SELECT MIN(price) FROM t_room WHERE homestay_id=h.homestay_id) AS min_price
     FROM t_homestay h ${priceJoin} ${whereSql} ${orderSql} LIMIT ? OFFSET ?`,
    [...params, size, (page - 1) * size]
  );
  res.json(ok({ list: formatRow(rows), total, page, size }));
});

// 详情
router.get('/:id', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM t_homestay WHERE homestay_id=?', [req.params.id]);
  if (!rows.length) return res.json(fail('民宿不存在'));
  const homestay = formatRow(rows[0]);
  const [rooms] = await db.query('SELECT * FROM t_room WHERE homestay_id=?', [req.params.id]);
  const [comments] = await db.query(
    `SELECT c.*, u.username, u.real_name, u.avatar FROM t_comment c
     LEFT JOIN t_user u ON c.user_id=u.user_id
     WHERE c.homestay_id=? ORDER BY c.comment_time DESC`,
    [req.params.id]
  );
  res.json(ok({ ...homestay, rooms: formatRow(rooms), comments: formatRow(comments) }));
});

// 新增
router.post('/', auth(), async (req, res) => {
  const { name, address, phone, intro, pic_url, score = 5 } = req.body;
  if (!name || !address || !phone) return res.json(fail('必填项缺失'));
  const [r] = await db.query(
    `INSERT INTO t_homestay(name,address,phone,intro,pic_url,score,create_time) VALUES(?,?,?,?,?,?,NOW())`,
    [name, address, phone, intro || '', pic_url || '', score]
  );
  res.json(ok({ homestay_id: r.insertId }));
});

// 修改
router.put('/:id', auth(), async (req, res) => {
  const { name, address, phone, intro, pic_url, score } = req.body;
  await db.query(
    `UPDATE t_homestay SET name=?,address=?,phone=?,intro=?,pic_url=?,score=? WHERE homestay_id=?`,
    [name, address, phone, intro, pic_url, score, req.params.id]
  );
  res.json(ok());
});

// 删除
router.delete('/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_homestay WHERE homestay_id=?', [req.params.id]);
  await db.query('DELETE FROM t_room WHERE homestay_id=?', [req.params.id]);
  res.json(ok());
});

module.exports = router;
