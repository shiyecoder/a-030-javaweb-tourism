/**
 * 应用入口
 * 端口 3000
 */
const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = 3000;
const UPLOAD_ROOT = path.join(__dirname, '..', 'uploads');
if (!fs.existsSync(UPLOAD_ROOT)) fs.mkdirSync(UPLOAD_ROOT, { recursive: true });

app.use(cors());
app.use(express.json({ limit: '20mb' }));
app.use(express.urlencoded({ extended: true, limit: '20mb' }));

// 静态资源：上传文件 + 前端
app.use('/uploads', express.static(UPLOAD_ROOT));
app.use(express.static(path.join(__dirname, '../public')));

// 路由
app.use('/api/auth', require('./routes/auth'));
app.use('/api/homestays', require('./routes/homestay'));
app.use('/api/rooms', require('./routes/room'));
app.use('/api/orders', require('./routes/order'));
app.use('/api/comments', require('./routes/comment'));
app.use('/api/users', require('./routes/user'));
app.use('/api/rbac', require('./routes/rbac'));
app.use('/api/stats', require('./routes/stats'));
app.use('/api', require('./routes/misc'));

// 全局错误处理
app.use((err, req, res, next) => {
  console.error('[ERROR]', err);
  res.json({ code: 500, msg: err.message || 'server error', data: null });
});

app.listen(PORT, () => {
  console.log(`[Server] 后端服务启动: http://localhost:${PORT}`);
  console.log(`[Server] 前台首页: http://localhost:${PORT}/`);
  console.log(`[Server] 后台首页: http://localhost:${PORT}/admin/`);
});
