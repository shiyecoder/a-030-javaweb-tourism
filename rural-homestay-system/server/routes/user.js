/**
 * 用户管理路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { md5, ok, fail, formatRow } = require('../utils/helper');
const { auth } = require('../middleware/auth');

router.get('/', auth(), async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const size = parseInt(req.query.size) || 10;
  const { username, role_id } = req.query;
  const where = []; const params = [];
  if (username) { where.push('u.username LIKE ?'); params.push('%' + username + '%'); }
  if (role_id) { where.push('u.role_id=?'); params.push(role_id); }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  const [c] = await db.query(`SELECT COUNT(*) c FROM t_user u ${whereSql}`, params);
  const [rows] = await db.query(
    `SELECT u.user_id,u.username,u.real_name,u.phone,u.avatar,u.role_id,u.status,u.create_time,r.role_name
     FROM t_user u LEFT JOIN t_role r ON u.role_id=r.role_id
     ${whereSql} ORDER BY u.create_time DESC LIMIT ? OFFSET ?`,
    [...params, size, (page - 1) * size]
  );
  res.json(ok({ list: formatRow(rows), total: c[0].c, page, size }));
});

router.post('/', auth(), async (req, res) => {
  const { username, password, real_name, phone, role_id } = req.body;
  if (!username || !password || !role_id) return res.json(fail('必填项缺失'));
  const [exists] = await db.query('SELECT user_id FROM t_user WHERE username=?', [username]);
  if (exists.length) return res.json(fail('用户名已存在'));
  await db.query(
    `INSERT INTO t_user(username,password,real_name,phone,role_id,status,create_time)
     VALUES(?,?,?,?,?,1,NOW())`,
    [username, md5(password), real_name || '', phone || '', role_id]
  );
  res.json(ok());
});

router.put('/:id', auth(), async (req, res) => {
  const { real_name, phone, role_id, status } = req.body;
  await db.query(
    `UPDATE t_user SET real_name=?,phone=?,role_id=?,status=? WHERE user_id=?`,
    [real_name, phone, role_id, status, req.params.id]
  );
  res.json(ok());
});

router.put('/:id/password', auth(), async (req, res) => {
  const { password } = req.body;
  if (!password) return res.json(fail('密码必填'));
  await db.query('UPDATE t_user SET password=? WHERE user_id=?', [md5(password), req.params.id]);
  res.json(ok());
});

router.delete('/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_user WHERE user_id=?', [req.params.id]);
  res.json(ok());
});

module.exports = router;
