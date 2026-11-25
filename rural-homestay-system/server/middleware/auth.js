/**
 * JWT 鉴权中间件
 */
const jwt = require('jsonwebtoken');
const { fail } = require('../utils/helper');

const JWT_SECRET = 'rural_homestay_secret_2025';
const JWT_EXPIRE = '7d';

function signToken(payload) {
  return jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRE });
}

// 鉴权中间件：从 Authorization 头解析
function auth(required = true) {
  return (req, res, next) => {
    const token = (req.headers.authorization || '').replace('Bearer ', '');
    if (!token) {
      if (!required) return next();
      return res.json(fail('未登录', 401));
    }
    try {
      req.user = jwt.verify(token, JWT_SECRET);
      next();
    } catch (e) {
      return res.json(fail('登录已过期', 401));
    }
  };
}

module.exports = { signToken, auth, JWT_SECRET };
