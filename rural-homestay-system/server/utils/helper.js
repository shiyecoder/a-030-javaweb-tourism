/**
 * 通用工具函数
 * - md5 密码加密
 * - 时间格式化（全局唯一处理时间格式的函数）
 * - 统一响应格式
 * - 订单号生成
 */
const crypto = require('crypto');
const dayjs = require('dayjs');

// MD5 加密
function md5(text) {
  return crypto.createHash('md5').update(String(text)).digest('hex');
}

/**
 * 全局时间格式化函数
 * 所有时间字段输出前都通过此函数处理
 * @param {*} date 日期对象/字符串
 * @param {string} fmt 格式 默认 YYYY-MM-DD HH:mm:ss
 */
function formatTime(date, fmt = 'YYYY-MM-DD HH:mm:ss') {
  if (!date) return '';
  const d = dayjs(date);
  if (!d.isValid()) return '';
  return d.format(fmt);
}

/**
 * 递归处理对象/数组中的所有时间字段（含 _time 后缀、check_in、check_out）
 */
function formatRow(row) {
  if (!row) return row;
  if (Array.isArray(row)) return row.map(formatRow);
  if (typeof row !== 'object') return row;
  const out = { ...row };
  for (const key of Object.keys(out)) {
    const v = out[key];
    if (v instanceof Date) {
      // 日期类字段输出 YYYY-MM-DD，时间字段输出完整格式
      if (/^check_(in|out)$|_date$|^date$/.test(key)) {
        out[key] = formatTime(v, 'YYYY-MM-DD');
      } else {
        out[key] = formatTime(v);
      }
    }
  }
  return out;
}

// 统一响应
function ok(data = null, msg = 'success') {
  return { code: 200, msg, data };
}
function fail(msg = 'error', code = 500) {
  return { code, msg, data: null };
}

// 生成订单号 yyyyMMddHHmmss + 3位随机
function generateOrderId() {
  return dayjs().format('YYYYMMDDHHmmss') + Math.floor(Math.random() * 900 + 100);
}

module.exports = { md5, formatTime, formatRow, ok, fail, generateOrderId };
