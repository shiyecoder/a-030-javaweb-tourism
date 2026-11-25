/**
 * 房间路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { ok, fail, formatRow } = require('../utils/helper');
const { auth } = require('../middleware/auth');

router.get('/', async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const size = parseInt(req.query.size) || 10;
  const { homestay_id, room_type } = req.query;
  const where = []; const params = [];
  if (homestay_id) { where.push('r.homestay_id=?'); params.push(homestay_id); }
  if (room_type) { where.push('r.room_type LIKE ?'); params.push('%' + room_type + '%'); }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  const [c] = await db.query(`SELECT COUNT(*) c FROM t_room r ${whereSql}`, params);
  const [rows] = await db.query(
    `SELECT r.*, h.name AS homestay_name FROM t_room r
     LEFT JOIN t_homestay h ON r.homestay_id=h.homestay_id
     ${whereSql} ORDER BY r.create_time DESC LIMIT ? OFFSET ?`,
    [...params, size, (page - 1) * size]
  );
  res.json(ok({ list: formatRow(rows), total: c[0].c, page, size }));
});

router.get('/:id', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM t_room WHERE room_id=?', [req.params.id]);
  if (!rows.length) return res.json(fail('房间不存在'));
  res.json(ok(formatRow(rows[0])));
});

router.post('/', auth(), async (req, res) => {
  const { homestay_id, room_type, price, area, facilities, stock, pic_url } = req.body;
  if (!homestay_id || !room_type || !price) return res.json(fail('必填项缺失'));
  const [r] = await db.query(
    `INSERT INTO t_room(homestay_id,room_type,price,area,facilities,stock,pic_url,create_time)
     VALUES(?,?,?,?,?,?,?,NOW())`,
    [homestay_id, room_type, price, area || 0, facilities || '', stock || 1, pic_url || '']
  );
  res.json(ok({ room_id: r.insertId }));
});

router.put('/:id', auth(), async (req, res) => {
  const { homestay_id, room_type, price, area, facilities, stock, pic_url } = req.body;
  await db.query(
    `UPDATE t_room SET homestay_id=?,room_type=?,price=?,area=?,facilities=?,stock=?,pic_url=? WHERE room_id=?`,
    [homestay_id, room_type, price, area, facilities, stock, pic_url, req.params.id]
  );
  res.json(ok());
});

router.delete('/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_room WHERE room_id=?', [req.params.id]);
  res.json(ok());
});

module.exports = router;
