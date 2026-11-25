/**
 * 文件上传中间件
 * 上传到 D:\rural-homestay-system\uploads
 */
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const UPLOAD_ROOT = path.join(__dirname, '..', '..', 'uploads');
if (!fs.existsSync(UPLOAD_ROOT)) {
  fs.mkdirSync(UPLOAD_ROOT, { recursive: true });
}
// 头像目录
const AVATAR_DIR = path.join(UPLOAD_ROOT, 'avatar');
if (!fs.existsSync(AVATAR_DIR)) fs.mkdirSync(AVATAR_DIR, { recursive: true });

const storage = multer.diskStorage({
  destination(req, file, cb) {
    const sub = req.query.type === 'avatar' ? AVATAR_DIR : UPLOAD_ROOT;
    cb(null, sub);
  },
  filename(req, file, cb) {
    const ext = path.extname(file.originalname);
    const name = Date.now() + '_' + Math.floor(Math.random() * 10000) + ext;
    cb(null, name);
  }
});

const upload = multer({
  storage,
  limits: { fileSize: 10 * 1024 * 1024 } // 10MB
});

module.exports = { upload, UPLOAD_ROOT };
