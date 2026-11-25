/**
 * 角色管理 + 菜单管理路由
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { ok, fail, formatRow } = require('../utils/helper');
const { auth } = require('../middleware/auth');

// ============ 角色 ============
router.get('/roles', auth(), async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const size = parseInt(req.query.size) || 10;
  const { role_name } = req.query;
  const where = []; const params = [];
  if (role_name) { where.push('role_name LIKE ?'); params.push('%' + role_name + '%'); }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  const [c] = await db.query(`SELECT COUNT(*) c FROM t_role ${whereSql}`, params);
  const [rows] = await db.query(`SELECT * FROM t_role ${whereSql} ORDER BY create_time DESC LIMIT ? OFFSET ?`, [...params, size, (page - 1) * size]);
  res.json(ok({ list: formatRow(rows), total: c[0].c, page, size }));
});

router.get('/roles/all', auth(), async (req, res) => {
  const [rows] = await db.query('SELECT * FROM t_role ORDER BY role_id');
  res.json(ok(formatRow(rows)));
});

router.post('/roles', auth(), async (req, res) => {
  const { role_name, role_code, description } = req.body;
  if (!role_name || !role_code) return res.json(fail('必填项缺失'));
  const [r] = await db.query(
    `INSERT INTO t_role(role_name,role_code,description,create_time) VALUES(?,?,?,NOW())`,
    [role_name, role_code, description || '']
  );
  res.json(ok({ role_id: r.insertId }));
});

router.put('/roles/:id', auth(), async (req, res) => {
  const { role_name, role_code, description } = req.body;
  await db.query(`UPDATE t_role SET role_name=?,role_code=?,description=? WHERE role_id=?`, [role_name, role_code, description, req.params.id]);
  res.json(ok());
});

router.delete('/roles/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_role WHERE role_id=?', [req.params.id]);
  await db.query('DELETE FROM t_role_menu WHERE role_id=?', [req.params.id]);
  res.json(ok());
});

// 获取角色已分配菜单ID
router.get('/roles/:id/menus', auth(), async (req, res) => {
  const [rows] = await db.query('SELECT menu_id FROM t_role_menu WHERE role_id=?', [req.params.id]);
  res.json(ok(rows.map(r => r.menu_id)));
});

// 分配菜单
router.put('/roles/:id/menus', auth(), async (req, res) => {
  const { menu_ids } = req.body;
  await db.query('DELETE FROM t_role_menu WHERE role_id=?', [req.params.id]);
  if (Array.isArray(menu_ids) && menu_ids.length) {
    const values = menu_ids.map(mid => [req.params.id, mid]);
    await db.query('INSERT INTO t_role_menu(role_id,menu_id) VALUES ?', [values]);
  }
  res.json(ok());
});

// ============ 菜单 ============
// 树形列表（管理界面用，不过滤 hidden）
router.get('/menus/tree', auth(), async (req, res) => {
  const [rows] = await db.query('SELECT * FROM t_menu ORDER BY sort');
  res.json(ok(buildTree(rows, 0)));
});

// 分配菜单时使用：默认隐藏"菜单管理"
router.get('/menus/assignable', auth(), async (req, res) => {
  // 隐藏 hidden=1 的菜单（菜单管理）以及它的子项
  const [rows] = await db.query('SELECT * FROM t_menu WHERE hidden=0 ORDER BY sort');
  res.json(ok(buildTree(rows, 0)));
});

router.post('/menus', auth(), async (req, res) => {
  const { parent_id = 0, menu_name, path, icon, sort = 0, hidden = 0, type = 'menu' } = req.body;
  if (!menu_name) return res.json(fail('菜单名必填'));
  const [r] = await db.query(
    `INSERT INTO t_menu(parent_id,menu_name,path,icon,sort,hidden,type) VALUES(?,?,?,?,?,?,?)`,
    [parent_id, menu_name, path || '', icon || '', sort, hidden, type]
  );
  res.json(ok({ menu_id: r.insertId }));
});

router.put('/menus/:id', auth(), async (req, res) => {
  const { parent_id, menu_name, path, icon, sort, hidden, type } = req.body;
  await db.query(
    `UPDATE t_menu SET parent_id=?,menu_name=?,path=?,icon=?,sort=?,hidden=?,type=? WHERE menu_id=?`,
    [parent_id, menu_name, path, icon, sort, hidden, type, req.params.id]
  );
  res.json(ok());
});

router.delete('/menus/:id', auth(), async (req, res) => {
  await db.query('DELETE FROM t_menu WHERE menu_id=? OR parent_id=?', [req.params.id, req.params.id]);
  await db.query('DELETE FROM t_role_menu WHERE menu_id=?', [req.params.id]);
  res.json(ok());
});

function buildTree(list, parentId) {
  return list.filter(i => i.parent_id === parentId).map(i => ({ ...i, children: buildTree(list, i.menu_id) }));
}

module.exports = router;
