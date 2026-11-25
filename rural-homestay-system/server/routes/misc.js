/**
 * 个人信息路由 + 文件上传
 */
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { md5, ok, fail, formatRow } = require('../utils/helper');
const { auth } = require('../middleware/auth');
const { upload } = require('../middleware/upload');

// 上传文件（通用）
router.post('/upload', auth(), upload.single('file'), (req, res) => {
  if (!req.file) return res.json(fail('没有文件'));
  const sub = req.query.type === 'avatar' ? 'avatar/' : '';
  const url = '/uploads/' + sub + req.file.filename;
  res.json(ok({ url }));
});

// 修改个人信息
router.put('/profile', auth(), async (req, res) => {
  const { real_name, phone } = req.body;
  await db.query('UPDATE t_user SET real_name=?, phone=? WHERE user_id=?', [real_name, phone, req.user.user_id]);
  res.json(ok());
});

// 修改密码
router.put('/profile/password', auth(), async (req, res) => {
  const { oldPwd, newPwd } = req.body;
  if (!oldPwd || !newPwd) return res.json(fail('参数错误'));
  const [rows] = await db.query('SELECT password FROM t_user WHERE user_id=?', [req.user.user_id]);
  if (!rows.length || rows[0].password !== md5(oldPwd)) return res.json(fail('原密码错误'));
  await db.query('UPDATE t_user SET password=? WHERE user_id=?', [md5(newPwd), req.user.user_id]);
  res.json(ok());
});

// 上传头像（注入 query.type='avatar' 让 multer 存到 avatar 子目录）
router.post('/profile/avatar', auth(), (req, res, next) => { req.query.type = 'avatar'; next(); }, upload.single('file'), async (req, res) => {
  if (!req.file) return res.json(fail('未上传'));
  const url = '/uploads/avatar/' + req.file.filename;
  await db.query('UPDATE t_user SET avatar=? WHERE user_id=?', [url, req.user.user_id]);
  res.json(ok({ url }));
});

// 轮播图（首页）
router.get('/banners', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM t_banner ORDER BY sort ASC');
  res.json(ok(formatRow(rows)));
});

module.exports = router;
