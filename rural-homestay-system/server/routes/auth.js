/**
 * 认证路由：登录、注册、获取菜单、获取当前用户
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { md5, ok, fail, formatRow } = require('../utils/helper');
const { signToken, auth } = require('../middleware/auth');

// 登录
router.post('/login', async (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) return res.json(fail('用户名/密码必填'));
  const [rows] = await db.query(
    `SELECT u.*, r.role_code, r.role_name FROM t_user u
     LEFT JOIN t_role r ON u.role_id=r.role_id
     WHERE u.username=? AND u.password=?`,
    [username, md5(password)]
  );
  if (!rows.length) return res.json(fail('用户名或密码错误'));
  const user = rows[0];
  if (user.status !== 1) return res.json(fail('账号已被禁用'));
  const token = signToken({ user_id: user.user_id, username: user.username, role_id: user.role_id, role_code: user.role_code });
  delete user.password;
  res.json(ok({ token, user: formatRow(user) }));
});

// 注册（默认角色：游客）
router.post('/register', async (req, res) => {
  const { username, password, real_name, phone } = req.body;
  if (!username || !password) return res.json(fail('用户名/密码必填'));
  const [exists] = await db.query('SELECT user_id FROM t_user WHERE username=?', [username]);
  if (exists.length) return res.json(fail('用户名已存在'));
  await db.query(
    `INSERT INTO t_user(username,password,real_name,phone,role_id,status,create_time)
     VALUES(?,?,?,?,?,1,NOW())`,
    [username, md5(password), real_name || '', phone || '', 4]
  );
  res.json(ok(null, '注册成功'));
});

// 获取当前用户的菜单（按角色动态返回）
router.get('/menus', auth(), async (req, res) => {
  const { role_id, role_code } = req.user;
  // 所有角色（包括 superadmin）侧边栏均不显示 hidden=1 的菜单（如菜单管理）
  let rows;
  if (role_code === 'superadmin') {
    [rows] = await db.query(`SELECT * FROM t_menu WHERE hidden=0 ORDER BY sort ASC`);
  } else {
    [rows] = await db.query(
      `SELECT m.* FROM t_menu m
       INNER JOIN t_role_menu rm ON m.menu_id=rm.menu_id
       WHERE rm.role_id=? AND m.hidden=0 ORDER BY m.sort ASC`,
      [role_id]
    );
  }
  // 转树
  const tree = buildTree(rows, 0);
  res.json(ok(tree));
});

function buildTree(list, parentId) {
  return list
    .filter(i => i.parent_id === parentId)
    .map(i => ({ ...i, children: buildTree(list, i.menu_id) }));
}

// 当前用户信息
router.get('/me', auth(), async (req, res) => {
  const [rows] = await db.query(
    `SELECT u.user_id,u.username,u.real_name,u.phone,u.avatar,u.role_id,u.create_time,r.role_name,r.role_code
     FROM t_user u LEFT JOIN t_role r ON u.role_id=r.role_id WHERE u.user_id=?`,
    [req.user.user_id]
  );
  if (!rows.length) return res.json(fail('用户不存在'));
  res.json(ok(formatRow(rows[0])));
});

module.exports = router;
